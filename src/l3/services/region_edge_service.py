"""
区域边线（color-code/{instance}/region-mesh-edges、region-outline）与按分类显示的
几何类缓存预热。

区域 = 某着色方案（etype / material / section …，或单个单元集合）下的一个图例取值。
边线 / 外轮廓只依赖模型几何，但大区域每次现算要数秒（241 万节点模型整模型区域
约 10 s / 2.6 s）→ 最终 L3BE 响应包走统一缓存（model 桶，key = 面分类 key + 边/坐标
文件签名）。warm_color_views 在导入时把着色包、图例条目、区域边线一起预算。
"""
import logging
import time
from typing import Optional, Tuple

import h5py
import numpy as np

from ..core.errors import NotFoundError, ValidationError
from ..infra.l3be import build as l3be_build
from ..infra.manifest_repo import ManifestRepo
from . import cache_store, elset_views
from . import color_service
from .mesh_edge_service import _surface_h5, edge_source, instance_unique_edges

logger = logging.getLogger(__name__)


def _region_sets(scheme: str, region: str):
    # elset 方案的区域就是集合名本身，分类按 [region] 单独计算（与 region_face_mask 一致）
    return [region] if scheme == "elset" else None


def mesh_edges_key(idx, instance: str, scheme: str, region: str) -> Optional[tuple]:
    vkey = color_service.view_key(idx, instance, scheme, _region_sets(scheme, region))
    if vkey is None:
        return None
    ws = idx.workspace
    src = edge_source(ws, instance)
    return ("region_mesh_edges_v1", vkey, region, src, cache_store.file_sig(src),
            cache_store.file_sig(_surface_h5(ws, instance)))


def outline_key(idx, instance: str, scheme: str, region: str) -> Optional[tuple]:
    vkey = color_service.view_key(idx, instance, scheme, _region_sets(scheme, region))
    if vkey is None:
        return None
    return ("region_outline_v1", vkey, region,
            cache_store.file_sig(_surface_h5(idx.workspace, instance)))


def _cached(workspace: str, key: Optional[tuple]):
    if key is None:
        return None
    payload = cache_store.payload_get(workspace, cache_store.MODEL_BUCKET, key)
    count = cache_store.json_get(workspace, cache_store.MODEL_BUCKET, key + ("count",))
    if payload is None or count is cache_store.MISS:
        return None
    return payload, int(count), True


def _store(workspace: str, key: Optional[tuple], payload: bytes, count: int):
    if key is not None:
        cache_store.json_put(workspace, cache_store.MODEL_BUCKET, key + ("count",), count)
        cache_store.payload_put(workspace, cache_store.MODEL_BUCKET, key, payload)
    return payload, count, False


def _edge_payload(coords_global: np.ndarray, edges: np.ndarray) -> bytes:
    E = len(edges)
    edge_positions = np.ascontiguousarray(
        coords_global[edges.ravel()].reshape(E * 2, 3).astype(np.float32)
    )
    return l3be_build([("edge_positions", edge_positions)])


def _region_arrays(idx, instance: str, scheme: str, region: str):
    """→ (face_mask, render_indices, vtx_node_row, coords_global)；区域为空或缺数据时 None。"""
    face_mask = color_service.region_face_mask(idx, instance, scheme, region)
    if face_mask is None or not np.any(face_mask):
        return None
    render_indices = idx.render_indices.get(instance)
    vtx_node_row   = idx.vtx_node_row.get(instance)
    coords_global  = idx.coords_global.get(instance)
    if render_indices is None or vtx_node_row is None or coords_global is None:
        return None
    return face_mask, render_indices, vtx_node_row, coords_global


def region_mesh_edges(idx, instance: str, scheme: str,
                      region: str) -> Optional[Tuple[bytes, int, bool]]:
    """区域内的单元边 → (L3BE 包 edge_positions [E*2, 3] float32, E, 是否命中缓存)；空区域 None。

    两个端点都属于区域渲染顶点的边保留（四边形单元显示为四边形，不显示三角剖分对角线）。
    """
    key = mesh_edges_key(idx, instance, scheme, region)
    if scheme == "elset":
        packed = _packed_edges(idx, instance, key, region, "mesh")
        if packed is not None:
            return packed
    hit = _cached(idx.workspace, key)
    if hit is not None:
        return hit
    arrays = _region_arrays(idx, instance, scheme, region)
    if arrays is None:
        return None
    coords_global = arrays[3]
    edges = instance_unique_edges(idx.workspace, instance, len(coords_global))
    if edges is None:
        return None
    filtered = _filter_edges(arrays, edges)
    return _store(idx.workspace, key, _edge_payload(coords_global, filtered), len(filtered))


def _filter_edges(arrays, edge_nodes):
    face_mask, render_indices, vtx_node_row, coords_global = arrays
    node_in_region = np.zeros(len(coords_global), dtype=bool)
    node_in_region[vtx_node_row[render_indices[face_mask]]] = True

    # 边表已去重且有序，筛选后与原 np.unique(np.sort(...), axis=0) 结果一致
    edge_mask = node_in_region[edge_nodes[:, 0]] & node_in_region[edge_nodes[:, 1]]
    return edge_nodes[edge_mask]


def region_outline(idx, instance: str, scheme: str,
                   region: str) -> Optional[Tuple[bytes, int, bool]]:
    """区域外边界 → (L3BE 包, 边数 E, 是否命中缓存)；空区域 None。

    只属于一个区域三角形的边是边界边。三角剖分对角线自动排除：四边形的两个
    子三角形属于同一区域，对角线出现两次。
    """
    key = outline_key(idx, instance, scheme, region)
    if scheme == "elset":
        packed = _packed_edges(idx, instance, key, region, "outline")
        if packed is not None:
            return packed
    hit = _cached(idx.workspace, key)
    if hit is not None:
        return hit
    arrays = _region_arrays(idx, instance, scheme, region)
    if arrays is None:
        return None
    boundary = _boundary(arrays)
    return _store(idx.workspace, key, _edge_payload(arrays[3], boundary), len(boundary))


def _boundary(arrays):
    face_mask, render_indices, vtx_node_row, coords_global = arrays

    region_tris = render_indices[face_mask]          # [Rf_reg, 3] vertex indices
    v0, v1, v2 = region_tris[:, 0], region_tris[:, 1], region_tris[:, 2]

    # Convert to node rows: vertices are NOT shared across element boundaries,
    # but same-position vertices of adjacent elements have the same vtx_node_row.
    # Deduplicating edges by node-row pairs correctly collapses interior edges
    # (which appear in two adjacent triangles) and retains only boundary edges.
    n0 = vtx_node_row[v0]
    n1 = vtx_node_row[v1]
    n2 = vtx_node_row[v2]

    edges = np.concatenate([
        np.stack([np.minimum(n0, n1), np.maximum(n0, n1)], axis=1),
        np.stack([np.minimum(n1, n2), np.maximum(n1, n2)], axis=1),
        np.stack([np.minimum(n0, n2), np.maximum(n0, n2)], axis=1),
    ])   # [3*Rf_reg, 2]  — node row pairs

    N_nodes = len(coords_global)
    packed = edges[:, 0].astype(np.int64) * N_nodes + edges[:, 1].astype(np.int64)
    unique_packed, counts = np.unique(packed, return_counts=True)
    boundary_packed = unique_packed[counts == 1]

    boundary_edges = np.stack([
        (boundary_packed // N_nodes).astype(np.int32),
        (boundary_packed %  N_nodes).astype(np.int32),
    ], axis=1)   # [E_boundary, 2]  — node row pairs
    return boundary_edges


def _elset_records(idx, inst, names):
    # Resolve the costly per-face geometry -> element label mapping once per instance.
    etypes = idx.source_elem_etype[inst]
    rows = idx.render_source_elem_row[inst]
    labels = np.full(len(rows), -1, dtype=np.int64)
    types, inv = color_service._etype_groups(etypes)
    with h5py.File(color_service._geom_h5_path(idx, inst), "r") as f:
        elements = {et: g["labels"][:] for et, g in f.get("elements", {}).items() if "labels" in g}
        all_labels = np.concatenate(list(elements.values())) if elements else np.empty(0, dtype=np.int64)
        all_labels.sort()
        for i, et in enumerate(types):
            ds = elements.get(et)
            if ds is not None:
                mask = inv == i
                labels[mask] = ds[rows[mask]]
    palette = color_service._build_global_color_map(idx, "elset")
    coords = idx.coords_global.get(inst)
    edges = instance_unique_edges(idx.workspace, inst, len(coords)) if coords is not None else None
    for local in names:
        name = f"{inst}.{local}"
        try:
            _, pairs = color_service._elset_labels(idx, inst, [name])
        except (ValidationError, NotFoundError):
            continue
        members = np.unique(pairs[0][1])
        faces = np.isin(labels, members)
        n = int(faces.sum())
        count = int((np.searchsorted(all_labels, members, "right") -
                     np.searchsorted(all_labels, members, "left")).sum())
        vals, colors, face, elem = [], [], [], []
        if n:
            vals.append(name)
            colors.append(palette.get(local, color_service._GREY))
            face.append(n)
            elem.append(count)
        if n < len(rows):
            vals.append("other")
            colors.append(color_service._GREY)
            face.append(len(rows) - n)
            elem.append(len(all_labels) - count)
        base = dict(vals=vals, titles=vals, colors=colors, face=face, elem=elem)
        mesh = outline = None
        if n and coords is not None and inst in idx.render_indices and inst in idx.vtx_node_row:
            arrays = faces, idx.render_indices[inst], idx.vtx_node_row[inst], coords
            if edges is not None:
                mesh = _filter_edges(arrays, edges)
            outline = _boundary(arrays)
        yield name, base, faces, mesh, outline


def _packed_edges(idx, instance, key, region, kind):
    if key is None or not cache_store.disk_enabled():
        return None
    hit = cache_store.mem_get(key)
    if hit is not None:
        return hit
    edges = elset_views.lookup(idx, instance, key[1], region, kind)
    if edges is None:
        return None
    result = _edge_payload(idx.coords_global[instance], edges), len(edges), True
    cache_store.mem_put(key, result)
    return result


def warm_color_views(idx, strict: bool = False) -> dict:
    """每个实例只打包本地非内部集合的面索引、图例和边索引。内部集合按需计算。
    其余方案预计算着色包、图例与图例条目，
    以及每个区域的单元边线 / 外轮廓。已在磁盘上的大条目只检查存在、不重读。

    请求本身就会报参数错误的组合（ValidationError / NotFoundError，例如集合
    在 L1 中查不到）记为跳过，与接口行为一致；其他异常 strict 时抛出。
    多选单元集合的任意组合不穷举，首次请求时计算并缓存。
    返回 {"color_code", "legend", "legend_entries", "region_mesh_edges", "region_outline",
          "internal_deferred", "skipped", "seconds"}。
    """
    t0 = time.time()
    stats = {"color_code": 0, "legend": 0, "legend_entries": 0, "region_mesh_edges": 0,
             "region_outline": 0, "internal_deferred": 0, "skipped": 0}
    ws = idx.workspace
    internal = ManifestRepo(ws).internal_element_sets() if cache_store.disk_enabled() else set()

    def _done(kind, key):
        if key is None or not cache_store.payload_exists(ws, cache_store.MODEL_BUCKET, key):
            return False
        return kind == "color_code" or cache_store.json_get(
            ws, cache_store.MODEL_BUCKET, key + ("count",)) is not cache_store.MISS

    def _run(kind, key, fn, *args):
        try:
            if _done(kind, key):
                stats[kind] += 1
                return
            fn(*args)
            stats[kind] += 1
        except (ValidationError, NotFoundError) as exc:
            stats["skipped"] += 1
            logger.info("color views %s %s skipped: %s", kind, args[1:], exc)
        except Exception:
            if strict:
                raise
            stats["skipped"] += 1
            logger.exception("color views %s %s failed", kind, args[1:])

    for inst in sorted(idx.source_elem_etype.keys()):
        etype_arr    = idx.source_elem_etype.get(inst)
        elem_row_arr = idx.render_source_elem_row.get(inst)
        if etype_arr is None or elem_row_arr is None:
            continue
        try:
            info = color_service.get_schemes(idx, inst)
            schemes = [sc for sc in info["schemes"] if sc != "elset"]
            names = [name for name in info["elsets"] if (inst, name) not in internal]
            stats["internal_deferred"] += len(info["elsets"]) - len(names)
            if names and cache_store.disk_enabled():
                view = color_service.view_key(idx, inst, "elset", [names[0]])
                count = elset_views.prepare(idx, inst, view, _elset_records(idx, inst, names))
                for kind in ("color_code", "legend", "legend_entries", "region_mesh_edges", "region_outline"):
                    stats[kind] += count
                stats["skipped"] += len(names) - count
        except Exception:
            if strict:
                raise
            logger.exception("ELSET preparation failed for %s", inst)
            schemes = ["etype"]
        for scheme in schemes:
            sets = None
            _run("color_code", color_service.color_code_payload_key(idx, inst, scheme, sets),
                 color_service.color_code_payload, idx, inst, scheme, sets)
            _run("legend", None, color_service.get_legend, idx, inst, scheme, sets)
            _run("legend_entries", None, color_service.get_legend_entries, idx, inst, scheme, sets)
            try:
                _, regions = color_service._face_codes(
                    idx, inst, scheme, None, etype_arr, elem_row_arr)
            except (ValidationError, NotFoundError):
                regions = []
            for region in regions:
                _run("region_mesh_edges", mesh_edges_key(idx, inst, scheme, region),
                     region_mesh_edges, idx, inst, scheme, region)
                _run("region_outline", outline_key(idx, inst, scheme, region),
                     region_outline, idx, inst, scheme, region)
    stats["seconds"] = round(time.time() - t0, 1)
    return stats
