"""Linear Nastran spring targets shared by deck generation and BDF writeback.

K addresses PELAS or inline CELAS2/4. K1..K6 address PBUSH local axes.
Values are absolute stiffnesses in the source model's consistent units.
"""
import copy
import math

from src.l3.core.errors import ValidationError

SPRING_TYPES = frozenset({"K", "K1", "K2", "K3", "K4", "K5", "K6"})


def spring_target(parameter):
    extra = parameter.get("extra_json") or {}
    row = {**extra, **parameter}
    kind = str(row.get("type") or row.get("param_type") or row.get("parameter_type") or "").upper()
    card = str(row.get("target_type") or "").upper()
    if not card:
        card = "PBUSH" if kind in SPRING_TYPES - {"K"} else "PELAS"
    allowed = {"PBUSH"} if kind in SPRING_TYPES - {"K"} else {"PELAS", "CELAS2", "CELAS4"}
    if kind not in SPRING_TYPES or card not in allowed:
        raise ValidationError("invalid linear spring target", {"parameter": row})
    key = "element_id" if card in {"CELAS2", "CELAS4"} else "property_id"
    target_id = row.get(key)
    if target_id is None:
        raise ValidationError(f"{card} requires {key}", {"parameter": row})
    return card, int(target_id), kind


def validate_spring_value(value):
    value = float(value)
    if not math.isfinite(value) or value < 0:
        raise ValidationError("linear modal spring stiffness must be finite and non-negative", {"value": value})
    return value


def apply_spring_value(model, parameter, value):
    card, target_id, kind = spring_target(parameter)
    value = validate_spring_value(value)
    targets = model.elements if card in {"CELAS2", "CELAS4"} else model.properties
    target = targets.get(target_id)
    if target is None or target.type != card:
        raise ValidationError("spring target missing or card type mismatch", {"target_type": card, "target_id": target_id})
    if card == "PBUSH":
        target.Ki[int(kind[1:]) - 1] = value
        if "K" not in target.vars:
            target.vars.append("K")
    else:
        target.k = value


def localize_spring_parameters(model, parameters):
    """Copy shared properties once per selected element, preserving other axes."""
    localized = {}
    next_pid = max(model.properties, default=0) + 1
    for row in parameters:
        kind = str(row.get("type") or "").upper()
        if kind not in SPRING_TYPES:
            continue
        card, pid, _ = spring_target(row)
        if card not in {"PELAS", "PBUSH"} or row.get("element_id") is None:
            continue
        eid = int(row["element_id"])
        element = model.elements.get(eid)
        if element is None or element.type not in ({"CBUSH"} if card == "PBUSH" else {"CELAS1", "CELAS3"}):
            raise ValidationError("invalid spring element for property localization", {"element_id": eid})
        if eid not in localized:
            if int(element.pid) != pid or pid not in model.properties or model.properties[pid].type != card:
                raise ValidationError("spring property does not match element", {"element_id": eid, "property_id": pid})
            prop = copy.deepcopy(model.properties[pid])
            prop.pid = next_pid
            model.properties[next_pid] = prop
            element.pid = next_pid
            localized[eid] = (pid, next_pid)
            next_pid += 1
        source_pid, new_pid = localized[eid]
        if pid != source_pid:
            raise ValidationError("conflicting spring property targets", {"element_id": eid})
        row["source_property_id"] = source_pid
        row["property_id"] = new_pid
    return localized
