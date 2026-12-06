import json
import runpy
from pathlib import Path

import pytest


CONFIG_SOURCE = Path(__file__).resolve().parents[1] / "config.py"


def load_config(tmp_path, payload):
    script = tmp_path / "config.py"
    script.write_text(CONFIG_SOURCE.read_text(encoding="utf-8"), encoding="utf-8")
    (tmp_path / "service_config.json").write_text(json.dumps(payload), encoding="utf-8")
    return runpy.run_path(str(script))


def test_config_uses_application_file_despite_cwd_and_environment(monkeypatch, tmp_path):
    other = tmp_path / "other"
    other.mkdir()
    (other / "service_config.json").write_text('{"DB_HOST": "wrong-host"}')
    monkeypatch.chdir(other)
    monkeypatch.setenv("CONFIG_FILE", str(other / "service_config.json"))
    monkeypatch.setenv("DB_HOST", "environment-host")
    result = load_config(tmp_path, {"DB_HOST": "file-host", "DB_PORT": 3307})
    assert result["DB_CONFIG"]["host"] == "file-host"
    assert result["DB_CONFIG"]["port"] == 3307


def test_invalid_config_fails_instead_of_using_defaults(tmp_path):
    script = tmp_path / "config.py"
    script.write_text(CONFIG_SOURCE.read_text(encoding="utf-8"), encoding="utf-8")
    path = tmp_path / "service_config.json"
    path.write_text("{broken", encoding="utf-8")
    with pytest.raises(json.JSONDecodeError):
        runpy.run_path(str(script))
    path.write_text("[]", encoding="utf-8")
    with pytest.raises(ValueError, match="JSON object"):
        runpy.run_path(str(script))
