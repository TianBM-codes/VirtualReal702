import inspect

import pytest

from webapi import models
from webapi.routers import sensitivity
from services.model_update.analysis import sensitivity_service
from src.l3.core.errors import AppError


@pytest.mark.parametrize("request_type,builder,workflow,fields", [
    (models.SensitivityStoreDsaRequest, sensitivity._store_dsa_kwargs,
     sensitivity_service.store_dsa_sensitivity_results, {}),
    (models.SensitivityRunAndStoreRequest, sensitivity._run_and_store_kwargs,
     sensitivity_service.run_sensitivity_inp_and_store,
     {"step": "LC1", "instances": ["PART-1"], "field_prefix": "d_U_",
      "response_component": "U1", "position": "NODAL"}),
    (models.SensitivityGenerateRunAndStoreRequest, sensitivity._generate_run_and_store_kwargs,
     sensitivity_service.generate_sensitivity_inp_and_store, {}),
])
def test_workflow_kwargs_resolve_aliases_and_match_service(monkeypatch, request_type, builder, workflow, fields):
    monkeypatch.setattr(sensitivity, "resolve_project_input_file", lambda *a, **k: "/project/model.inp")
    monkeypatch.setattr(sensitivity, "resolve_project_output_dir", lambda *a, **k: "/project/sensitivity")
    body = request_type(project_id=1, input_inp_name="model.inp", async_submit=True,
                        abaqus="request-abaqus", python3="request-python", **fields)
    kwargs = builder(body)
    assert kwargs["input_inp"] == "/project/model.inp"
    assert kwargs["output_dir"] == "/project/sensitivity"
    assert not {"input_inp_name", "async_submit", "abaqus", "python3"} & kwargs.keys()
    inspect.signature(workflow).bind(**kwargs)


def test_generation_can_resolve_input_from_project(monkeypatch):
    monkeypatch.setattr(sensitivity, "resolve_project_output_dir", lambda *a, **k: "/project/sensitivity")
    result = sensitivity._generate_run_and_store_kwargs(models.SensitivityGenerateRunAndStoreRequest(project_id=1))
    assert result["input_inp"] is None
    with pytest.raises(AppError, match="input_inp"):
        sensitivity._run_and_store_kwargs(models.SensitivityRunAndStoreRequest(
            project_id=1, step="LC1", instances=[], field_prefix="d_U_",
            response_component="U1", position="NODAL"))
