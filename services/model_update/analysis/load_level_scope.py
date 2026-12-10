"""Integer scope IDs and measurement-scoped TXT metadata."""
import re


def scope_ids(work_condition_id=None, measurement_id=None):
    result = []
    for name, value in (("work_condition_id", work_condition_id), ("measurement_id", measurement_id)):
        if value is None or value == "":
            value = 0
        if isinstance(value, bool) or not re.fullmatch(r"[0-9]+", str(value)):
            raise ValueError(name + " must be a nonnegative BIGINT")
        value = int(value)
        if value > 9223372036854775807 or (name == "measurement_id" and value == 0):
            raise ValueError(name + " is outside the supported BIGINT range")
        result.append(value)
    return tuple(result)


def import_metadata(extra, work_condition_id=None, measurement_id=None):
    condition, measurement = scope_ids(work_condition_id, measurement_id)
    return (extra.get("test_load_level_imports", {}).get(str(condition), {}).get(str(measurement))
            or (extra.get("test_load_level_import", {}) if condition == 0 else {}))
