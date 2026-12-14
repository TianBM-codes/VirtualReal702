import pytest
from services.model_update.analysis.load_level_scope import scope_ids, import_metadata
from services.model_update.analysis import test_load_level_service as service


@pytest.mark.parametrize("condition,measurement", [(1.5, 2), (1, True), (1, 9223372036854775808), ("x", 2), (0, 0)])
def test_invalid_ids(condition, measurement):
    with pytest.raises(ValueError):
        scope_ids(condition, measurement)


def test_metadata_scope_isolation():
    extra = {"test_load_level_imports": {"1": {"100": {"sample_count": 2}}, "2": {"100": {"sample_count": 3}}}}
    assert import_metadata(extra, 1, 100)["sample_count"] == 2
    assert import_metadata(extra, 2, 100)["sample_count"] == 3
    assert import_metadata(extra, 3, 100) == {}


@pytest.mark.parametrize("header,expected", [("应力数据", "应力"), ("Strain", "Strain")])
def test_sensor_type_and_string_level_from_txt(tmp_path, header, expected):
    path = tmp_path / "sample.txt"
    lines = [f"Test {header} Unit 2026.09.12 01:10:03", "-----",
             f"{'Level':19}1", "Number Name", f"{1:6d}{'A':13}{2:15}"]
    path.write_bytes("\r\n".join(lines).encode("gb18030"))
    _, rows = service.prepare_import(path, str(path), unit="MPa", ignore_last_reading=False)
    assert rows == [("A", 0, "1.0", 2.0, "MPa", expected)]


def test_txt_import_uses_measurement_and_condition(monkeypatch, tmp_path):
    class Cursor:
        def __init__(self): self.executed = []
        def execute(self, sql, params=None): self.executed.append((sql, params))
        def executemany(self, sql, rows): self.executed.append((sql, rows))
        def fetchall(self): return [{"extra_json": {"test_load_level_imports": {"8": {"100": {"keep": True}}}}}]
        def close(self): pass
    class Connection:
        def cursor(self, **kwargs): return cursor
        def commit(self): pass
        def rollback(self): pass
        def close(self): pass
    cursor = Cursor()
    monkeypatch.setattr(service, "get_connection", Connection)
    monkeypatch.setattr(service, "ensure_test_load_level_schema", lambda q: None)
    monkeypatch.setattr(service, "resolve_project_workspace", lambda pid: str(tmp_path))
    monkeypatch.setattr(service, "materialize_source_file", lambda *a, **kw: "source.txt")
    monkeypatch.setattr(service, "prepare_import", lambda *a: ({"sensor_names": ["A"], "sample_count": 1}, [("A", 0, "stage A", 2.0, "MPa", "应力")]))
    saved = []
    monkeypatch.setattr(service, "upsert_project_config", lambda pid, **kw: saved.append((pid, kw)))
    result = service.import_test_load_level(7, "source.txt", measurement_id="100", work_condition_id="9")
    delete = next(item for item in cursor.executed if item[0].startswith("DELETE"))
    assert delete[1] == (100, 9)
    assert "project_id" not in delete[0]
    insert = next(item for item in cursor.executed if "TXT import" in item[0])
    assert "sensor_type" in insert[0] and insert[0].count("%s") == 8
    assert insert[1] == [(100, 9, "A", 0, "stage A", 2.0, "MPa", "应力")]
    assert saved[0][1]["extra_json"]["test_load_level_imports"]["8"]["100"]["keep"]
    assert result["measurement_id"] == 100 and result["work_condition_id"] == 9


def test_bigint_scope_boundaries():
    assert scope_ids(2147483648, 9223372036854775807) == (2147483648, 9223372036854775807)
    with pytest.raises(ValueError):
        scope_ids(9223372036854775808, 1)


@pytest.mark.parametrize("model_name", ["ImportTestLoadLevelRequest", "SimrightLoadLevelComparisonRequest", "SensorCurveRequest"])
def test_request_string_ids(model_name):
    from webapi import models, load_level_models
    cls = getattr(models, model_name, None) or getattr(load_level_models, model_name)
    extra = {"file_path": "source.txt"} if model_name == "ImportTestLoadLevelRequest" else ({"sensor": "A"} if model_name == "SensorCurveRequest" else {})
    for condition, measurement in [("001", "9223372036854775807"), (1, 100)]:
        request = cls(project_id=7, work_condition_id=condition, measurement_id=measurement, **extra)
        assert isinstance(request.work_condition_id, str)
        assert isinstance(request.measurement_id, str)
        assert scope_ids(request.work_condition_id, request.measurement_id) == (int(condition), int(measurement))
    for invalid in [True, "abc", "1.5", "9223372036854775808"]:
        with pytest.raises(ValueError):
            cls(project_id=7, measurement_id=invalid, **extra)
