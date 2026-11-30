import json

import pytest

from tools import import_manual_static_test_data as script


def test_read_points_accepts_bom_and_keeps_signed_displacements(tmp_path):
    csv = tmp_path / "test.csv"
    csv.write_text("point,x,y,z,ux,uy,uz\nWY4,1,2,3,-0.2,0.58,0.01\n", encoding="utf-8-sig")
    assert script.read_points(csv) == [
        {"point": "WY4", "x": 1.0, "y": 2.0, "z": 3.0, "ux": -0.2, "uy": 0.58, "uz": 0.01},
    ]


@pytest.mark.parametrize("contents", [
    "point,x,y,z,ux,uy\nWY1,0,0,0,0,1\n",
    "point,x,y,z,ux,uy,uz\n",
    "point,x,y,z,ux,uy,uz\nWY1,0,0,0,0,nan,0\n",
    "point,x,y,z,ux,uy,uz\nWY1,inf,0,0,0,1,0\n",
    "point,x,y,z,ux,uy,uz\nWY1,0,0,0,,1,0\n",
    "point,x,y,z,ux,uy,uz\n,0,0,0,0,1,0\n",
    "point,x,y,z,ux,uy,uz\nWY1,0,0,0,0,1,0\nwy1,0,0,0,0,2,0\n",
])
def test_read_points_rejects_incomplete_or_invalid_data(tmp_path, contents):
    csv = tmp_path / "test.csv"
    csv.write_text(contents, encoding="utf-8")
    with pytest.raises(ValueError):
        script.read_points(csv)


class Cursor:
    def __init__(self, existing=False, fail_business=False):
        self.calls = []
        self.sql = ""
        self.existing = existing
        self.fail_business = fail_business
        self.closed = False

    def execute(self, sql, params):
        self.sql = sql
        self.calls.append((sql, params))
        if self.fail_business and "INSERT INTO t_mt_static_test_data" in sql:
            raise RuntimeError("Simulated business table insertion failure")

    def fetchone(self):
        if "SELECT project_id, project_type" in self.sql:
            return {"project_id": 123, "project_type": "JLXZ"}
        if "COUNT(*)" in self.sql:
            return {"n": int(self.existing)}
        return None

    def close(self):
        self.closed = True


class Connection:
    def __init__(self, **kwargs):
        self.current_cursor = Cursor(**kwargs)
        self.committed = False
        self.rolled_back = False

    def cursor(self, **kwargs):
        return self.current_cursor

    def commit(self):
        self.committed = True

    def rollback(self):
        self.rolled_back = True


def do_insert(connection):
    return script.insert_points(
        connection,
        [{"point": "WY4", "x": 1., "y": 2., "z": 3., "ux": -0.2, "uy": 0.58, "uz": 0.01}],
        project_id=123, file_id=456, load_case_no=1, result_no=1,
        source="synthetic", unit="mm", source_path="test.csv",
    )


def test_insert_consistent_point_identifiers_and_vector_payload():
    connection = Connection()
    assert do_insert(connection) == 1
    assert connection.committed and not connection.rolled_back
    assert connection.current_cursor.closed
    writes = {sql.split("INSERT INTO ")[1].split()[0]: params
              for sql, params in connection.current_cursor.calls if "INSERT INTO " in sql}
    assert writes["t_mt_measuring_point_info"][0] == "WY4"
    assert writes["t_mt_py_test_node"][0] == "WY4"
    static = writes["t_mt_py_test_static_result"]
    assert static[:8] == (123, 456, 1, 1, "WY4", -0.2, 0.58, 0.01)
    assert json.loads(static[-1])["synthetic"] is True
    business = writes["t_mt_static_test_data"]
    payload = json.loads(business[2])
    assert payload[0]["sensor_label"] == "WY4"
    assert payload[0]["data"] == {"ux": -0.2, "uy": 0.58, "uz": 0.01}
    from services.model_update.analysis.fem_correlation_service import _extract_static_test_entry_components
    assert _extract_static_test_entry_components(payload[0]["data"])[:3] == (-0.2, 0.58, 0.01)


def test_existing_data_is_rejected_before_writes():
    connection = Connection(existing=True)
    with pytest.raises(ValueError, match="已有试验数据"):
        do_insert(connection)
    assert connection.rolled_back and not connection.committed
    assert not any("INSERT" in sql or "DELETE" in sql for sql, _ in connection.current_cursor.calls)


def test_late_failure_rolls_back_instead_of_partial_commit():
    connection = Connection(fail_business=True)
    with pytest.raises(RuntimeError, match="insertion failure"):
        do_insert(connection)
    assert connection.rolled_back and not connection.committed
    assert connection.current_cursor.closed
