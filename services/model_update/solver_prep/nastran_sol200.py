from pathlib import Path
from typing import Any, Dict, List, Optional

from src.l3.core.errors import ValidationError

from .nastran_sol103 import (
    build_displacement_request,
    build_eigrl_fields,
    format_float_like_bas,
    read_lines,
    resolve_dynamic_norm,
    resolve_post_value,
    resolve_result_target,
    split_bdf,
    write_lines,
)

SKIP_SOL200_PARAM_NAMES = {
    "POST",
    "K6ROT",
    "GRDPNT",
    "COUPMASS",
    "SPARSEDR",
}


def _normalize_sol200_parameter_type(value: Any) -> str:
    token = str(value or "").strip().upper()
    mapping = {
        "T": "H",
        "H": "H",
        "E": "E",
        "RHO": "RHO",
        **{key: key for key in ("K", "K1", "K2", "K3", "K4", "K5", "K6")},
    }
    resolved = mapping.get(token)
    if not resolved:
        raise ValidationError(
            "unsupported SOL200 parameter type",
            {"supported_types": ["H", "T", "E", "RHO", "K", "K1", "K2", "K3", "K4", "K5", "K6"], "parameter_type": token},
        )
    return resolved


def _normalize_sol200_settings(settings: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    resolved = dict(settings or {})
    if resolved.get("dynamic.norm") in (None, ""):
        resolved["dynamic.norm"] = "MASS"
    if str(resolved.get("dynamic.norm", "")).strip().upper() not in {"2", "MASS"}:
        raise ValidationError(
            "SOL200 sensitivity requires MASS-normalized eigenvectors",
            {
                "dynamic.norm": resolved.get("dynamic.norm"),
                "allowed_values": [2, "MASS"],
            },
        )
    if resolved.get("result.target") in (None, ""):
        resolved["result.target"] = "OP2"
    return resolved


def _resolve_sol200_deck_mode(settings: Optional[Dict[str, Any]] = None) -> str:
    token = str((settings or {}).get("sol200.deck_mode", "inline")).strip().lower()
    if token not in {"inline", "include"}:
        raise ValidationError(
            "sol200.deck_mode must be one of: inline, include",
            {"sol200.deck_mode": (settings or {}).get("sol200.deck_mode")},
        )
    return token


def _resolve_sol200_csv_output(
    output_bdf: Optional[str],
    settings: Optional[Dict[str, Any]] = None,
) -> Optional[str]:
    resolved_settings = settings or {}
    enabled = bool(resolved_settings.get("sol200.sensitivity_csv", False))
    if not enabled:
        return None
    explicit = resolved_settings.get("sol200.sensitivity_csv_path")
    if explicit:
        return str(Path(str(explicit)).expanduser().resolve())
    if output_bdf:
        output_path = Path(output_bdf).expanduser().resolve()
        return str(output_path.parent / "sol200_sens.csv")
    return None


def _normalize_card_name(line: str) -> str:
    stripped = line.lstrip()
    if not stripped or stripped.startswith("$"):
        return ""
    token = stripped.split(",", 1)[0].split()[0]
    return token.rstrip("*").upper()


def _split_bdf_fields(line: str) -> List[str]:
    stripped = str(line or "").rstrip("\n")
    if "," in stripped:
        return [part.strip() for part in stripped.split(",")]
    chunks = [stripped[i:i + 8].strip() for i in range(0, len(stripped), 8)]
    while chunks and chunks[-1] == "":
        chunks.pop()
    return chunks


def _parse_eigrl_card(line: str) -> Optional[Dict[str, str]]:
    fields = _split_bdf_fields(line)
    if not fields:
        return None
    if str(fields[0]).strip().upper() != "EIGRL":
        return None

    def _field(index: int) -> str:
        return str(fields[index]).strip() if index < len(fields) else ""

    return {
        "sid": _field(1) or "1",
        "v1": _field(2),
        "v2": _field(3),
        "nd": _field(4),
        "maxset": _field(6),
        "shfscl": _field(7),
        "normalization": _field(8) or "MASS",
    }


def _find_existing_eigrl_fields(bulk_lines: List[str]) -> Optional[Dict[str, str]]:
    for line in list(bulk_lines or []):
        card = _normalize_card_name(line)
        if card != "EIGRL":
            continue
        parsed = _parse_eigrl_card(line)
        if parsed is not None:
            return parsed
    return None


def _parse_param_name(line: str) -> str:
    stripped = line.strip()
    if not stripped:
        return ""
    if stripped.upper().startswith("PARAM,"):
        parts = [p.strip().upper() for p in stripped.split(",")]
        if len(parts) >= 2:
            return parts[1]
    parts = stripped.split()
    if len(parts) >= 2 and parts[0].upper() == "PARAM":
        return parts[1].upper()
    return ""


def _is_continuation_line(line: str) -> bool:
    stripped = line.lstrip()
    if not stripped:
        return False
    return stripped[0] in {"+", "*", ","} or (len(line) > 8 and not line[:8].strip())


def _format_desvar_line(index: int, parameter: Dict[str, Any]) -> str:
    name = str(parameter.get("name") or "").strip()
    if not name:
        raise ValidationError("SOL200 parameter name is required", {"parameter": parameter})
    initial = parameter.get("initial")
    if initial is None:
        raise ValidationError("SOL200 parameter initial is required", {"parameter": parameter})
    lower = parameter.get("lower")
    upper = parameter.get("upper")
    fields = [
        "DESVAR",
        str(int(index)),
        name,
        format_float_like_bas(float(initial)),
        format_float_like_bas(float(lower)) if lower is not None else "",
        format_float_like_bas(float(upper)) if upper is not None else "",
    ]
    return ",".join(fields).rstrip(",")


def _format_relation_header_line(
    *,
    card_name: str,
    relation_id: int,
    target_type: str,
    target_id: int,
    field_name: str,
) -> str:
    return (
        f"{card_name:<8}"
        f"{int(relation_id):>8}"
        f"{target_type:<8}"
        f"{int(target_id):>8}"
        f"{field_name:<8}"
        f"{'':>8}"
        f"{'':>8}"
        f"{'':>8}"
    ).rstrip()


def _format_relation_continuation_line(*, desvar_id: int, coefficient: float = 1.0) -> str:
    return f"{'':<8}{int(desvar_id):>8}{format_float_like_bas(float(coefficient)):>8}".rstrip()


def _normalize_sol200_response_label(name: object, *, fallback_prefix: str, index: int) -> str:
    raw = str(name or "").strip().upper()
    cleaned = "".join(ch for ch in raw if ch.isalnum() or ch == "_")
    if cleaned and len(cleaned) <= 8:
        return cleaned

    fallback = f"{fallback_prefix}{int(index)}"
    if len(fallback) <= 8:
        return fallback
    return f"R{int(index)}"[:8]


def _build_parameter_relation_lines(index: int, parameter: Dict[str, Any]) -> List[str]:
    ptype = _normalize_sol200_parameter_type(parameter.get("type"))
    from .spring_parameters import SPRING_TYPES, spring_target, validate_spring_value
    if ptype in SPRING_TYPES:
        card, target_id, field = spring_target(parameter)
        for key in ("initial", "lower", "upper"):
            if parameter.get(key) is not None:
                validate_spring_value(parameter[key])
        return [
            _format_relation_header_line(
                card_name="DVCREL1" if card in {"CELAS2", "CELAS4"} else "DVPREL1",
                relation_id=index, target_type=card, target_id=target_id,
                field_name="3" if card == "PELAS" else field,
            ),
            _format_relation_continuation_line(desvar_id=index),
        ]
    if ptype == "H":
        property_id = parameter.get("property_id")
        if property_id is None:
            raise ValidationError("H parameter requires property_id", {"parameter": parameter})
        return [
            _format_relation_header_line(
                card_name="DVPREL1",
                relation_id=index,
                target_type="PSHELL",
                target_id=int(property_id),
                field_name="T",
            ),
            _format_relation_continuation_line(desvar_id=index),
        ]
    if ptype == "E":
        material_id = parameter.get("material_id")
        if material_id is None:
            raise ValidationError("E parameter requires material_id", {"parameter": parameter})
        return [
            _format_relation_header_line(
                card_name="DVMREL1",
                relation_id=index,
                target_type="MAT1",
                target_id=int(material_id),
                field_name="E",
            ),
            _format_relation_continuation_line(desvar_id=index),
        ]
    if ptype == "RHO":
        material_id = parameter.get("material_id")
        if material_id is None:
            raise ValidationError("RHO parameter requires material_id", {"parameter": parameter})
        return [
            _format_relation_header_line(
                card_name="DVMREL1",
                relation_id=index,
                target_type="MAT1",
                target_id=int(material_id),
                field_name="RHO",
            ),
            _format_relation_continuation_line(desvar_id=index),
        ]
    raise ValidationError(
        "unsupported SOL200 parameter type",
        {"supported_types": ["H", "T", "E", "RHO", "K", "K1", "K2", "K3", "K4", "K5", "K6"], "parameter_type": ptype},
    )


def _build_response_lines(index: int, response: Dict[str, Any]) -> List[str]:
    rtype = str(response.get("type") or "").upper()
    if rtype == "MODAL_FREQUENCY":
        rtype = "FREQ"
    elif rtype in {"MODAL_DISPLACEMENT", "NODAL_DISPLACEMENT"}:
        rtype = "DISP"
    if rtype not in {"FREQ", "DISP"}:
        raise ValidationError(
            "unsupported SOL200 response type",
            {"supported_types": ["FREQ", "MODAL_FREQUENCY", "DISP", "MODAL_DISPLACEMENT", "NODAL_DISPLACEMENT"], "response_type": rtype},
        )
    mode_number = response.get("mode_number")
    if mode_number is None:
        raise ValidationError(f"{rtype} response requires mode_number", {"response": response})

    if rtype == "FREQ":
        name = _normalize_sol200_response_label(
            response.get("name") or f"FREQ_MODE_{int(mode_number)}",
            fallback_prefix="FREQ",
            index=int(index),
        )
        return [
            f"DRESP1,{int(index)},{name},FREQ,,,{int(mode_number)}",
            f"DCONSTR,1,{int(index)},-1.0E30,1.0E30",
        ]

    node_id = response.get("node_id")
    if node_id is None:
        node_id = response.get("fem_node_label")
    if node_id is None:
        raise ValidationError("DISP response requires node_id", {"response": response})

    component = response.get("component")
    if component is None:
        component = response.get("dof")
    if component is None:
        raise ValidationError("DISP response requires component", {"response": response})
    component_text = str(component).strip().upper()
    component_map = {
        "1": "1",
        "2": "2",
        "3": "3",
        "X": "1",
        "Y": "2",
        "Z": "3",
        "U1": "1",
        "U2": "2",
        "U3": "3",
        "UX": "1",
        "UY": "2",
        "UZ": "3",
        "T1": "1",
        "T2": "2",
        "T3": "3",
    }
    resolved_component = component_map.get(component_text)
    if not resolved_component:
        raise ValidationError(
            "unsupported DISP response component",
            {"component": component, "allowed": sorted(component_map)},
        )
    name = _normalize_sol200_response_label(
        response.get("name") or f"DISP_MODE_{int(mode_number)}_N{int(node_id)}_{component_text}",
        fallback_prefix="DISP",
        index=int(index),
    )
    return [
        f"DRESP1,{int(index)},{name},DISP,,,{resolved_component},{int(mode_number)},{int(node_id)}",
        f"DCONSTR,1,{int(index)},-1.0E30,1.0E30",
    ]


def _resolve_sol200_eigrl_fields(settings: Optional[Dict[str, Any]] = None, *, bulk_lines: Optional[List[str]] = None) -> Dict[str, str]:
    settings = dict(settings or {})
    existing = _find_existing_eigrl_fields(list(bulk_lines or []))
    if existing is None:
        return build_eigrl_fields(settings)

    resolved = dict(existing)
    if "dynamic.sid" in settings and settings.get("dynamic.sid") not in (None, ""):
        resolved["sid"] = str(int(settings.get("dynamic.sid")))
    if "dynamic.fmin" in settings and settings.get("dynamic.fmin") not in (None, ""):
        resolved["v1"] = format_float_like_bas(float(settings.get("dynamic.fmin")))
    if "dynamic.fmax" in settings:
        fmax_raw = settings.get("dynamic.fmax")
        if fmax_raw in (None, ""):
            resolved["v2"] = ""
        else:
            fmax = float(fmax_raw)
            resolved["v2"] = "" if fmax <= 0 else format_float_like_bas(fmax)
    if "dynamic.vectors" in settings:
        vectors_raw = settings.get("dynamic.vectors")
        if vectors_raw in (None, ""):
            resolved["nd"] = ""
        else:
            vectors = int(vectors_raw)
            resolved["nd"] = "" if vectors <= 0 else str(vectors)
    if "dynamic.size" in settings:
        size_raw = settings.get("dynamic.size")
        size = 0 if size_raw in (None, "") else int(size_raw)
        resolved["maxset"] = str(size) if size > 0 else ""
    if "dynamic.norm" in settings and settings.get("dynamic.norm") not in (None, ""):
        resolved["normalization"] = resolve_dynamic_norm(settings.get("dynamic.norm", 2))
    else:
        resolved["normalization"] = resolve_dynamic_norm(resolved.get("normalization", "MASS"))
    return resolved


def build_sol200_controls(
    settings: Optional[Dict[str, Any]] = None,
    *,
    objective_response_id: Optional[int] = None,
    sensitivity_csv_path: Optional[str] = None,
    csv_assign_text: Optional[str] = None,
    bulk_lines: Optional[List[str]] = None,
) -> List[str]:
    settings = _normalize_sol200_settings(settings)
    eigrl = _resolve_sol200_eigrl_fields(settings, bulk_lines=bulk_lines)
    result_target = resolve_result_target(settings.get("result.target", "OP2"))
    displacement_line = build_displacement_request(settings.get("displacement", "ALL"), result_target)
    post = resolve_post_value(settings, result_target=result_target, default_post=-5)

    k6rot = float(settings.get("fem.k6rot", -1.0))
    if k6rot < 0:
        k6rot_text = "10.0"
    else:
        k6rot_text = format_float_like_bas(k6rot)

    lumped = bool(settings.get("compute.lumped", True))
    coupmass = "-1" if lumped else "1"

    lines: List[str] = []
    if sensitivity_csv_path:
        csv_text = str(csv_assign_text or Path(sensitivity_csv_path).name).replace("\\", "/")
        lines.append(f"ASSIGN USERFILE='{csv_text}' FORM=FORMATTED STATUS=UNKNOWN UNIT=52")

    lines.extend([
        "SOL 200",
        "CEND",
        f"METHOD = {eigrl['sid']}",
        displacement_line,
        "DSAPRT(FORMATTED,EXPORT,END=SENS)" if sensitivity_csv_path else "DSAPRT(NOPRINT,EXPORT,END=SENS)",
        "",
        "SUBCASE 1",
        "  ANALYSIS = MODES",
        "  DESSUB = 1",
        f"  DESOBJ(MIN) = {int(objective_response_id)}" if objective_response_id is not None else "",
        "BEGIN BULK",
        f"PARAM,POST,{post}",
        "PARAM,GRDPNT,0",
        f"PARAM,K6ROT,{k6rot_text}",
        f"PARAM,COUPMASS,{coupmass}",
        "PARAM,SPARSEDR,NO",
        "PARAM,XYUNIT,52" if sensitivity_csv_path else "",
        "EIGRL,{sid},{v1},{v2},{nd},{blank},{maxset},{shfscl},{norm}".format(
            sid=eigrl["sid"],
            v1=eigrl["v1"],
            v2=eigrl["v2"],
            nd=eigrl["nd"],
            blank="",
            maxset=eigrl["maxset"],
            shfscl=eigrl["shfscl"],
            norm=eigrl["normalization"],
        ),
        "DOPTPRM,DESMAX,0",
    ])
    return [line for line in lines if line != ""]


def build_sol200_design_lines(
    *,
    parameters: List[Dict[str, Any]],
    responses: List[Dict[str, Any]],
) -> Dict[str, Any]:
    if not parameters:
        raise ValidationError("SOL200 parameters are required", {"parameters": parameters})
    if not responses:
        raise ValidationError("SOL200 responses are required", {"responses": responses})

    desvar_lines: List[str] = []
    relation_lines: List[str] = []
    response_lines: List[str] = []
    for index, parameter in enumerate(parameters, start=1):
        desvar_lines.append(_format_desvar_line(index, parameter))
        relation_lines.extend(_build_parameter_relation_lines(index, parameter))

    has_frequency_response = False
    has_displacement_response = False
    first_mode_number: Optional[int] = None
    for index, response in enumerate(responses, start=1):
        response_type = str(response.get("type") or "").strip().upper()
        mode_number = response.get("mode_number")
        if first_mode_number is None and mode_number is not None:
            first_mode_number = int(mode_number)
        if response_type in {"FREQ", "MODAL_FREQUENCY"}:
            has_frequency_response = True
        if response_type in {"DISP", "MODAL_DISPLACEMENT", "NODAL_DISPLACEMENT"}:
            has_displacement_response = True
        response_lines.extend(_build_response_lines(index, response))

    # DSCREEN is a global screening control card. Frequency and displacement
    # responses both need screening disabled here, otherwise non-objective
    # modal responses can be dropped from the exported sensitivity blocks.
    if has_frequency_response:
        response_lines.append("DSCREEN  FREQ    -1.0E30")
    if has_displacement_response:
        response_lines.append("DSCREEN  DISP    -1.0E30")
    objective_response_id: Optional[int] = None
    if first_mode_number is not None:
        objective_response_id = int(len(responses)) + 1
        response_lines.append(
            f"DRESP1,{int(objective_response_id)},OBJ_DUMM,FREQ,,,{int(first_mode_number)}"
        )
    design_lines = [
        "$ -----------------------------------------------------------------------------",
        "$ Phase-1 SOL200 design model include",
        "$ -----------------------------------------------------------------------------",
        *desvar_lines,
        *relation_lines,
        *response_lines,
    ]
    return {
        "desvar_lines": desvar_lines,
        "relation_lines": relation_lines,
        "response_lines": response_lines,
        "design_lines": design_lines,
        "objective_response_id": objective_response_id,
    }


def _format_include_line(main_bdf_path: str, design_bdf_path: str) -> str:
    main_path = Path(main_bdf_path).resolve()
    design_path = Path(design_bdf_path).resolve()
    if design_path.parent == main_path.parent:
        rel_path = Path(design_path.name)
    else:
        rel_path = Path(design_path.as_posix())
    rel_text = str(rel_path).replace("\\", "/")
    return f"INCLUDE '{rel_text}'"


def build_sol200_lines(
    *,
    input_bdf: str,
    parameters: List[Dict[str, Any]],
    responses: List[Dict[str, Any]],
    settings: Optional[Dict[str, Any]] = None,
    output_bdf: Optional[str] = None,
    output_design_bdf: Optional[str] = None,
) -> Dict[str, Any]:
    settings = _normalize_sol200_settings(settings)
    deck_mode = _resolve_sol200_deck_mode(settings)
    sensitivity_csv_path = _resolve_sol200_csv_output(output_bdf, settings)
    csv_assign_text = None
    if sensitivity_csv_path:
        csv_assign_text = "sens.csv"

    lines = read_lines(input_bdf)
    _, bulk_lines = split_bdf(lines)

    design_payload = build_sol200_design_lines(parameters=parameters, responses=responses)
    control_lines = build_sol200_controls(
        settings,
        objective_response_id=design_payload.get("objective_response_id"),
        sensitivity_csv_path=sensitivity_csv_path,
        csv_assign_text=csv_assign_text,
        bulk_lines=bulk_lines,
    )
    filtered_bulk_lines = filter_sol200_bulk_lines(bulk_lines)
    desvar_lines = design_payload["desvar_lines"]
    relation_lines = design_payload["relation_lines"]
    response_lines = design_payload["response_lines"]
    design_lines = design_payload["design_lines"]

    if deck_mode == "include":
        if not output_bdf or not output_design_bdf:
            raise ValidationError(
                "include deck mode requires output_bdf and output_design_bdf",
                {
                    "output_bdf": output_bdf,
                    "output_design_bdf": output_design_bdf,
                },
            )
        include_line = _format_include_line(output_bdf, output_design_bdf)
        output_lines = control_lines + [include_line, ""] + filtered_bulk_lines
    else:
        output_lines = control_lines + design_lines + filtered_bulk_lines
    return {
        "deck_mode": deck_mode,
        "control_lines": control_lines,
        "desvar_lines": desvar_lines,
        "relation_lines": relation_lines,
        "response_lines": response_lines,
        "design_lines": design_lines,
        "filtered_bulk_lines": filtered_bulk_lines,
        "output_lines": output_lines,
        "sensitivity_csv_path": sensitivity_csv_path,
        "sensitivity_csv_assign_name": csv_assign_text,
    }


def filter_sol200_bulk_lines(bulk_lines: List[str]) -> List[str]:
    filtered: List[str] = []
    skipping_continuation = False
    skip_prefixes = ("EIG", "DES", "DCO", "DRE", "DVM", "DVP", "DVC", "DSC")
    for line in bulk_lines:
        stripped = line.lstrip()
        if not stripped:
            filtered.append(line)
            skipping_continuation = False
            continue
        if stripped.startswith("$"):
            filtered.append(line)
            continue
        if skipping_continuation and _is_continuation_line(line):
            continue
        card = _normalize_card_name(line)
        if any(card.startswith(prefix) for prefix in skip_prefixes):
            skipping_continuation = True
            continue
        if card == "PARAM":
            pname = _parse_param_name(line)
            if pname in SKIP_SOL200_PARAM_NAMES:
                skipping_continuation = True
                continue
        skipping_continuation = False
        filtered.append(line)
    return filtered


def convert_to_sol200(
    *,
    input_bdf: str,
    output_bdf: str,
    output_design_bdf: Optional[str] = None,
    parameters: List[Dict[str, Any]],
    responses: List[Dict[str, Any]],
    settings: Optional[Dict[str, Any]] = None,
) -> Dict[str, Any]:
    deck_mode = _resolve_sol200_deck_mode(settings)
    resolved_design_bdf = output_design_bdf
    if deck_mode == "include" and not resolved_design_bdf:
        resolved_design_bdf = str(Path(output_bdf).with_name("design_model.bdf"))
    payload = build_sol200_lines(
        input_bdf=input_bdf,
        parameters=parameters,
        responses=responses,
        settings=settings,
        output_bdf=output_bdf,
        output_design_bdf=resolved_design_bdf,
    )
    Path(output_bdf).parent.mkdir(parents=True, exist_ok=True)
    write_lines(output_bdf, payload["output_lines"])
    if deck_mode == "include" and resolved_design_bdf:
        Path(resolved_design_bdf).parent.mkdir(parents=True, exist_ok=True)
        write_lines(resolved_design_bdf, payload["design_lines"])
        payload["output_design_bdf"] = str(Path(resolved_design_bdf).resolve())
    return payload
