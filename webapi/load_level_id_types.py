"""String ID request fields; services convert them to BIGINT-compatible ints."""
from typing import Annotated
from pydantic import BeforeValidator
from services.model_update.analysis.load_level_scope import scope_ids


def _condition(value):
    scope_ids(value, 1)
    return str(value)


def _measurement(value):
    scope_ids(0, value)
    return str(value)


WorkConditionId = Annotated[str, BeforeValidator(_condition)]
MeasurementId = Annotated[str, BeforeValidator(_measurement)]
