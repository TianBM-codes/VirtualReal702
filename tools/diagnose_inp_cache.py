"""Read-only INP diagnostics. Run in the application directory, or pass a workspace."""
import argparse
from collections import Counter, defaultdict
from contextlib import closing
import json
import os
from pathlib import Path
import shutil
import sqlite3

GIB = 1024 ** 3


def connect(path):
    db = sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)
    db.execute("PRAGMA query_only=ON")
    return db


def registry(path, project, workspace, root):
    if not path.is_file():
        if workspace:
            print("未找到 registry.db，跳过状态和日志")
            return workspace
        raise SystemExit("未找到 registry.db，请传工作区路径或 --registry 文件路径")
    with closing(connect(path)) as db:
        rows = db.execute("""
            SELECT project_id,workspace,geom_status,updated_at,error_message
            FROM projects WHERE source_type='inp' ORDER BY updated_at DESC
        """).fetchall()
        if not project and not workspace:
            print("最近的 INP 项目（ID、状态、时间、工作区、错误）")
            for pid, ws, status, ts, error in rows[:30]:
                print(pid, status, ts, ws, (error or "")[:300])
            return None
        for pid, ws, status, ts, error in rows:
            if project and str(pid) != project:
                continue
            if workspace and (root / ws).resolve() != workspace.resolve():
                continue
            print("项目", pid, status, ts, error or "")
            for row in db.execute("""
                SELECT ts,stage,level,message FROM job_logs
                WHERE odb_id=? ORDER BY id DESC LIMIT 12
            """, (pid,)):
                print(*row[:3], row[3][-500:])
            return root / ws
        if project:
            raise SystemExit("找不到指定 INP 项目 ID")
        print("无法匹配注册记录，仅检查工作区")
        return workspace


def geometry(ws):
    path = ws / "manifest.db"
    if not path.is_file():
        print("缺少 manifest.db，无法统计几何，请检查上方导入日志")
        return
    with closing(connect(path)) as db:
        instances = db.execute("""
            SELECT instance_name,part_name,node_count,elem_count FROM instances
        """).fetchall()
        sets = db.execute("""
            SELECT instance_name,COUNT(*),SUM(elem_count),SUM(is_internal)
            FROM element_sets GROUP BY instance_name
        """).fetchall()
        print("集合范围、记录数、不同名称数、内部集合数、累计成员数")
        for row in db.execute("""
            SELECT set_scope,COUNT(*),COUNT(DISTINCT set_name),SUM(is_internal),SUM(elem_count)
            FROM element_sets GROUP BY set_scope
        """):
            print(*row)
    parts = Counter(p for _, p, _, _ in instances if p)
    total_sets = sum(s[1] for s in sets)
    print("实例数", len(instances), "关联的不同 Part 数", len(parts),
          "没有 Part 名的实例数", sum(not p for _, p, _, _ in instances))
    print("节点数", sum(r[2] or 0 for r in instances), "单元数", sum(r[3] or 0 for r in instances))
    print("按实例展开的 ELSET 记录数", total_sets, "其中内部集合", sum(s[3] or 0 for s in sets))
    print("复用最多的 Part 及实例数", parts.most_common(10))
    print("集合最多的实例、集合数、累计成员数、内部集合数")
    for row in sorted(sets, key=lambda r: -r[1])[:10]:
        print(*row)
    print("旧版实例×集合组合粗估", len(instances) * total_sets,
          "（manifest 与显示列表范围可能不同）")
    try:
        import h5py
    except ImportError:
        print("当前 Python 无 h5py，跳过渲染顶点数估算")
        return
    vertices = {}
    for name, *_ in instances:
        fpath = ws / "l2" / "render" / (name + "_render.h5")
        if not fpath.is_file():
            continue
        try:
            with h5py.File(fpath, "r") as f:
                if "render/vtx_tri_idx" in f:
                    vertices[name] = len(f["render/vtx_tri_idx"])
                elif "render/source_elem_row" in f:
                    vertices[name] = len(f["render/source_elem_row"]) * 3
        except OSError as e:
            print("渲染文件读取失败", e)
    if vertices:
        print("读取渲染实例数", len(vertices), "总顶点数", sum(vertices.values()))
        print("顶点最多的实例", Counter(vertices).most_common(10))
        rgb = sum(vertices.values()) * 12
        print(f"一次全模型 RGB {rgb/2**20:.2f} MiB，旧版所有集合 RGB 粗估 {rgb*total_sets/GIB:.3f} GiB")
        print("以上为旧版模型估算，未计边线、图例、失效旧文件和其他方案，不等于实测占用。")


def usage(ws, headers):
    print("工作区", ws, "当前剩余磁盘空间 %.2f GiB" % (shutil.disk_usage(ws).free / GIB))
    totals = Counter()
    counts = Counter()
    sizes = Counter()
    kinds = Counter()
    skipped = []
    def scan(folder):
        try:
            with os.scandir(folder) as entries:
                for entry in entries:
                    try:
                        if entry.is_dir(follow_symlinks=False):
                            scan(Path(entry.path))
                        elif entry.is_file(follow_symlinks=False):
                            size = entry.stat(follow_symlinks=False).st_size
                            key = folder.relative_to(ws).as_posix()
                            if key.startswith("l3_cache/groups/"):
                                key = "l3_cache/groups/*/" + folder.name
                            totals[key] += size
                            counts[key] += 1
                            if key == "l3_cache/model/payloads" and entry.name.endswith(".bin"):
                                sizes[size] += 1
                                if headers:
                                    with open(entry.path, "rb", buffering=0) as f:
                                        head = f.read(72)
                                    kind = head[40:72].split(b"\0")[0] if head[:4] == b"L3BE" else b"unknown"
                                    kinds[kind.decode("ascii", "replace")] += size
                    except OSError as exc:
                        skipped.append(str(exc))
        except OSError as exc:
            skipped.append(str(exc))
    for sub in ("l3_cache", "l1", "l2", "l1_raw"):
        if (ws / sub).is_dir():
            scan(ws / sub)
    print("目录占用（逻辑文件大小）")
    for sub in ("l3_cache", "l1", "l2", "l1_raw"):
        size = sum(v for k, v in totals.items() if k.split("/")[0] == sub)
        print(f"{sub}: {size/GIB:.4f} GiB")
    for key, size in totals.most_common():
        if key.startswith("l3_cache/"):
            print(f"{key}: {counts[key]} 文件, {size/GIB:.5f} GiB")
    if sizes:
        print("model/payloads 按文件大小汇总，合计最大前 8 类（同大小不代表内容相同）")
        for size, count in sorted(sizes.items(), key=lambda x: -x[0]*x[1])[:8]:
            print(f"{size} 字节 × {count} = {size*count/GIB:.4f} GiB")
    for kind, size in kinds.most_common():
        print(f"model/payloads 首段 {kind}: {size/GIB:.5f} GiB")
    if skipped:
        print("无法读取，统计可能不完整", len(skipped), skipped[:3])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    select = parser.add_mutually_exclusive_group()
    select.add_argument("workspace", nargs="?", type=Path)
    select.add_argument("--project", help="INP project ID")
    parser.add_argument("--registry", type=Path)
    parser.add_argument("--config", type=Path)
    parser.add_argument("--headers", action="store_true", help="Inspect each model .bin header (slower)")
    args = parser.parse_args()
    config = args.config or Path("service_config.json")
    if not args.config and not config.is_file():
        config = Path(__file__).resolve().parents[1] / "service_config.json"
    cfg = json.loads(config.read_text(encoding="utf-8-sig")) if config.is_file() else {}
    reg = args.registry or Path(cfg.get("APP_REGISTRY_DB_PATH", config.parent / "model" / "registry.db"))
    if args.workspace and not args.registry and (args.workspace.parent / "registry.db").is_file():
        reg = args.workspace.parent / "registry.db"
    root = reg.parent if args.registry or args.workspace else Path(cfg.get("APP_DATA_ROOT", reg.parent))
    print("注册库", reg)
    if config.is_file() and not args.registry and not args.workspace:
        print("本次读取配置", config.resolve(), "缓存上限 MiB", cfg.get("APP_SCALAR_DISK_CACHE_MB", 102400))
    ws = registry(reg, args.project, args.workspace, root)
    if ws is None:
        return
    if not ws.is_dir():
        raise SystemExit(f"工作区不存在 {ws}")
    try:
        geometry(ws)
    except sqlite3.Error as e:
        print("manifest.db 查询失败", e)
    print("正在统计文件，请稍候", flush=True)
    usage(ws, args.headers)


if __name__ == "__main__":
    main()
