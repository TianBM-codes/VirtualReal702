"""Insert CSV static measuring points and displacements using the project's DB config.

Example (run from the repository root):
  python tools/import_manual_static_test_data.py tools/examples/static_test_points.csv --project-id 123 --source synthetic --unit mm --dry-run
  python tools/import_manual_static_test_data.py tools/examples/static_test_points.csv --project-id 123 --source synthetic --unit mm --apply

CSV columns: point,x,y,z,ux,uy,uz. Coordinates and displacements must already
use the FEM model's length unit. No unit conversion or FEM matching is done.
Synthetic values are explicitly marked as such; they are not measurements.
"""

import argparse
import csv
import json
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

NUMERIC_COLUMNS = ("x", "y", "z", "ux", "uy", "uz")


def read_points(csv_path):
    rows = []
    names = set()
    with Path(csv_path).open(encoding="utf-8-sig", newline="") as stream:
        reader = csv.DictReader(stream)
        required = {"point", *NUMERIC_COLUMNS}
        if not required.issubset(reader.fieldnames or []):
            raise ValueError("CSV 必须包含 point,x,y,z,ux,uy,uz 列")
        for raw in reader:
            try:
                point = (raw["point"] or "").strip()
                if not point or len(point) > 64:
                    raise ValueError("point 必须为 1 至 64 个字符")
                if point.casefold() in names:
                    raise ValueError(f"测点名称重复（忽略大小写）：{point}")
                row = {"point": point}
                for column in NUMERIC_COLUMNS:
                    value = float(raw[column] or "")
                    if not math.isfinite(value):
                        raise ValueError(f"{column} 必须为有限数值")
                    row[column] = value
                names.add(point.casefold())
                rows.append(row)
            except (ValueError, TypeError) as exc:
                raise ValueError(f"CSV 第 {reader.line_num} 行：{exc}") from exc
    if not rows:
        raise ValueError("CSV 没有数据行")
    return rows


def insert_points(connection, rows, *, project_id, file_id, load_case_no,
                  result_no, source, unit, source_path):
    """All tables must already exist. Fail closed on existing test data."""
    from services.model_update.analysis.project_config_service import (
        save_test_data_mode, save_test_model_dimensions,
    )

    cursor = connection.cursor(dictionary=True)
    try:
        # Serializes this script's imports for one project; it never creates a
        # business project or overwrites another import's measurements.
        cursor.execute(
            "SELECT project_id, project_type FROM t_mt_work_condition_project "
            "WHERE project_id = %s FOR UPDATE", (project_id,),
        )
        project = cursor.fetchone()
        if not project:
            raise ValueError(f"工程 {project_id} 不存在，请先在平台创建工程")
        if str(project.get("project_type") or "").upper() == "MTXZ":
            raise ValueError("该工程是模态修正工程，请使用静力修正工程导入静力位移")

        for table, project_column in (
            ("t_mt_measuring_point_info", "project_id"),
            ("t_mt_py_test_node", "pid"),
            ("t_mt_py_test_static_result", "pid"),
            ("t_mt_py_test_modal_frequency", "pid"),
            ("t_mt_static_test_data", "project_id"),
        ):
            cursor.execute(
                f"SELECT COUNT(*) AS n FROM {table} WHERE {project_column} = %s",
                (project_id,),
            )
            if int(cursor.fetchone()["n"]):
                raise ValueError(f"工程 {project_id} 的 {table} 已有试验数据，已取消；脚本不覆盖已有数据")

        metadata = {
            "source": f"{source}_csv", "synthetic": source == "synthetic",
            "length_unit": unit, "source_file": str(source_path),
            "load_case_no": load_case_no, "result_no": result_no,
        }
        business_rows = []
        for row in rows:
            point = row["point"]
            coords = tuple(row[key] for key in ("x", "y", "z"))
            cursor.execute(
                """INSERT INTO t_mt_measuring_point_info
                (measuring_point_name, project_id, sensor_type_id,
                 x_position, y_position, z_position, x_position_ori, y_position_ori, z_position_ori,
                 x_angle, y_angle, z_angle, data_source)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                (point, project_id, 21, *coords, *coords, 0.0, 0.0, 0.0, "LOCAL"),
            )
            cursor.execute(
                """INSERT INTO t_mt_py_test_node
                (nid,pid,fid,ics,ocs,x,y,z,origin_x,origin_y,origin_z)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                (point, project_id, file_id, 0, 0, *coords, *coords),
            )
            displacement = {key: row[key] for key in ("ux", "uy", "uz")}
            cursor.execute(
                """INSERT INTO t_mt_py_test_static_result
                (pid,fid,load_case_no,result_no,point,ux,uy,uz,load_factor,extra_json)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                (project_id, file_id, load_case_no, result_no, point,
                 row["ux"], row["uy"], row["uz"], 1.0,
                 json.dumps(metadata, ensure_ascii=False, allow_nan=False)),
            )
            # The Python static-correlation reader supports vector data objects.
            business_rows.append({
                "sensor_label": point, "measuringPointName": point,
                "data": displacement, "source_metadata": metadata,
            })

        cursor.execute(
            """INSERT INTO t_mt_static_test_data
            (project_id, `time`, sensor_type, data, data_source, test_measure_id,
             remark, create_time)
            VALUES (%s,CURRENT_TIMESTAMP,%s,%s,%s,%s,%s,CURRENT_TIMESTAMP)""",
            (project_id, "位移", json.dumps(business_rows, ensure_ascii=False, allow_nan=False),
             "LOCAL", file_id, f"{source}_csv; unit={unit}; case={load_case_no}; result={result_no}"),
        )
        save_test_data_mode(
            project_id, test_data_mode="static_manual",
            test_data_source=f"{source}_csv", cursor=cursor,
        )
        save_test_model_dimensions(
            project_id,
            points=[(row["x"], row["y"], row["z"]) for row in rows],
            cursor=cursor,
        )
        cursor.execute(
            "UPDATE t_mt_work_condition_project "
            "SET test_data_status = %s, test_modal_data_type = %s "
            "WHERE project_id = %s", (1, "STATIC", project_id),
        )
        connection.commit()
    except Exception:
        connection.rollback()
        raise
    finally:
        cursor.close()
    return len(rows)


def positive_int(value):
    number = int(value)
    if not 0 < number <= 9223372036854775807:
        raise argparse.ArgumentTypeError("必须为正整数，且不能超过 BIGINT 范围")
    return number


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("csv", type=Path)
    parser.add_argument("--project-id", required=True, type=positive_int)
    parser.add_argument("--file-id", type=positive_int, help="数据批次标识，默认与工程号相同；不创建文件记录")
    parser.add_argument("--load-case-no", type=positive_int, default=1)
    parser.add_argument("--result-no", type=positive_int, default=1)
    parser.add_argument("--source", choices=("manual", "synthetic"), required=True,
                        help="manual=手工录入实测值；synthetic=功能验证用示例值")
    parser.add_argument("--unit", required=True, help="模型长度单位标签，例如 mm 或 m；不做换算")
    action = parser.add_mutually_exclusive_group()
    action.add_argument("--dry-run", action="store_true", help="仅校验 CSV，不连接数据库（默认）")
    action.add_argument("--apply", action="store_true", help="正式写入配置中的业务数据库")
    args = parser.parse_args()
    try:
        if not args.unit.strip() or len(args.unit) > 32:
            raise ValueError("--unit 必须为 1 至 32 个字符")
        rows = read_points(args.csv)
        print(f"工程 {args.project_id}；测点 {len(rows)}；工况 {args.load_case_no}；结果 {args.result_no}；单位 {args.unit}；来源 {args.source}")
        for row in rows[:5]:
            print(json.dumps(row, ensure_ascii=False))
        if not args.apply:
            print("CSV 校验通过，未连接或修改数据库。正式导入请加 --apply。")
            return
        # Lazy imports make --help / --dry-run usable without a DB connection.
        from db import get_connection
        connection = get_connection()
        try:
            insert_points(
                connection, rows, project_id=args.project_id,
                file_id=args.file_id or args.project_id, load_case_no=args.load_case_no,
                result_no=args.result_no, source=args.source, unit=args.unit,
                source_path=args.csv.resolve(),
            )
        finally:
            connection.close()
        print(f"已提交：{len(rows)} 个测点及静力位移。尚未执行有限元节点匹配。")
    except Exception as exc:
        parser.exit(1, f"导入失败：{type(exc).__name__}: {exc}\n")


if __name__ == "__main__":
    main()
