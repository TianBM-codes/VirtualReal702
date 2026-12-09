"""Import measured load-level readings from CSV into the configured MySQL DB.

python tools/import_test_load_levels.py --project-id 2026101601 --csv readings.csv
Optional scope: --work-condition-id condition-001 --measurement-id measurement-001
CSV columns: sensor,load_level,value; optional: unit,remark.
Blank values are stored as SQL NULL. Repeated load levels are allowed.
--update-existing replaces matching CSV rows in the selected scope. All readings commit in one transaction.
"""
import argparse
import csv
import json
import math
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from db import ensure_test_load_level_schema, get_connection
from services.model_update.analysis.load_level_scope import scope_ids


def read_rows(path):
    rows = []
    with open(path, "r", encoding="utf-8-sig", newline="") as stream:
        reader = csv.DictReader(stream)
        if not {"sensor", "load_level", "value"}.issubset(reader.fieldnames or []):
            raise ValueError("CSV requires sensor,load_level,value columns")
        for line, row in enumerate(reader, 2):
            sensor = (row.get("sensor") or "").strip()
            unit = (row.get("unit") or "").strip() or None
            remark = (row.get("remark") or "").strip() or None
            try:
                level = (row.get("load_level") or "").strip()
                if not level or len(level) > 100:
                    raise ValueError("load_level must contain 1 to 100 characters")
                raw = (row.get("value") or "").strip()
                value = float(raw) if raw else None
                if value is not None and not math.isfinite(value):
                    raise ValueError("value must be finite or blank")
            except ValueError as exc:
                raise ValueError("CSV line %s: %s" % (line, exc)) from exc
            if not sensor or len(sensor) > 100 or (unit and len(unit) > 32) or (remark and len(remark) > 255):
                raise ValueError("CSV line %s: invalid sensor/unit/remark length" % line)
            rows.append((sensor, level, value, unit, remark))
    if not rows:
        raise ValueError("CSV contains no readings")
    units = {}
    for sensor, _, _, unit, _ in rows:
        if unit:
            units.setdefault(sensor, set()).add(unit)
    if any(len(values) > 1 for values in units.values()):
        raise ValueError("Each sensor must use one unit")
    return rows


def store_rows(project_id, rows, update_existing=False, work_condition_id=None, measurement_id=None):
    condition, measurement = scope_ids(work_condition_id, measurement_id)
    if project_id <= 0 or project_id > 9223372036854775807:
        raise ValueError("project_id must be a positive BIGINT")
    connection = get_connection()
    cursor = connection.cursor()
    try:
        ensure_test_load_level_schema(cursor)
        connection.commit()
        sql = """INSERT INTO t_py_test_load_level_data
            (project_id, sensor, load_level, reading_value, unit, remark, work_condition_id, measurement_id)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s)"""
        if update_existing:
            for sensor, level in dict.fromkeys((row[0], str(row[1])) for row in rows):
                cursor.execute("DELETE FROM t_py_test_load_level_data WHERE project_id=%s "
                               "AND sensor=%s AND load_level=%s AND work_condition_id=%s "
                               "AND measurement_id=%s AND sample_index IS NULL",
                               (project_id, sensor, level, condition, measurement))
        for row in rows:
            cursor.execute(sql, (project_id, *row, condition, measurement))
        connection.commit()
        return {"project_id": project_id, "work_condition_id": condition, "measurement_id": measurement,
                "row_count": len(rows), "sensor_count": len({row[0] for row in rows})}
    except Exception:
        connection.rollback()
        raise
    finally:
        cursor.close()
        connection.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project-id", type=int, required=True)
    parser.add_argument("--csv", required=True)
    parser.add_argument("--work-condition-id")
    parser.add_argument("--measurement-id")
    parser.add_argument("--update-existing", action="store_true")
    args = parser.parse_args()
    try:
        result = store_rows(args.project_id, read_rows(args.csv), args.update_existing,
                            args.work_condition_id, args.measurement_id)
    except Exception as exc:
        parser.exit(1, "Import failed: %s\n" % exc)
    print(json.dumps(result, ensure_ascii=True))


if __name__ == "__main__":
    main()
