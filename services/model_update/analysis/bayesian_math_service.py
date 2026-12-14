"""Numerical updates and parameter-file editing used by the Bayesian workflow.

The orchestration service re-exports these functions for existing callers.
"""
import os
import re
import shutil
from pathlib import Path
from typing import Any, Dict, Optional, Sequence

import numpy as np

from src.inp import parse_inp
from src.l3.core.errors import ValidationError
from . import solver_service as _solver

_PARAMETER_ASSIGNMENT_RE = re.compile(r"^\s*([^=\s,]+)\s*=\s*(.+?)\s*$")
_INCLUDE_INPUT_RE = re.compile(r"^\s*\*INCLUDE\s*,\s*INPUT\s*=\s*(.+?)\s*$", re.IGNORECASE)


def _format_scalar(value: float) -> str:
    return format(float(value), ".12g")


def read_row_from_m_n(file_path: str, m: int, n: int) -> np.ndarray:
    if int(m) < 1 or int(n) < 1:
        raise ValidationError("m and n must be >= 1", {"m": m, "n": n})

    path = _solver._abs_file(file_path, "file_path")
    with path.open("r", encoding="utf-8", errors="ignore") as handle:
        lines = handle.readlines()

    if int(m) > len(lines):
        raise ValidationError(
            "row index exceeds file length",
            {"file_path": str(path), "row": int(m), "line_count": len(lines)},
        )

    parts = lines[int(m) - 1].strip().split()
    if int(n) > len(parts):
        raise ValidationError(
            "column index exceeds row length",
            {"file_path": str(path), "row": int(m), "column": int(n), "column_count": len(parts)},
        )

    try:
        values = [float(token) for token in parts[int(n) - 1:]]
    except ValueError as exc:
        raise ValidationError(
            "failed to parse numeric values from the selected text row",
            {"file_path": str(path), "row": int(m), "column": int(n)},
        ) from exc
    return np.asarray(values, dtype=np.float64).reshape(-1, 1)


def _read_text_matrix(file_path: str, row_start: int, row_count: int, col_start: int = 1) -> np.ndarray:
    if int(row_count) <= 0:
        raise ValidationError("row_count must be > 0", {"row_count": row_count})
    rows = []
    expected_cols = None
    for offset in range(int(row_count)):
        row = read_row_from_m_n(file_path, int(row_start) + offset, int(col_start)).reshape(-1)
        if expected_cols is None:
            expected_cols = len(row)
        elif len(row) != expected_cols:
            raise ValidationError(
                "text matrix rows have inconsistent column counts",
                {
                    "file_path": os.path.abspath(file_path),
                    "row_start": int(row_start),
                    "row_count": int(row_count),
                    "expected_cols": expected_cols,
                    "actual_cols": len(row),
                    "row": int(row_start) + offset,
                },
            )
        rows.append(row)
    return np.vstack(rows)


def _read_text_row_vector(file_path: str, row: int, col_start: int = 1) -> np.ndarray:
    return read_row_from_m_n(file_path, int(row), int(col_start)).reshape(-1)


def _parameter_values_from_inp(input_inp: str, parameter_names: Sequence[str]) -> np.ndarray:
    model = parse_inp(input_inp)
    values = []
    missing = []
    for name in parameter_names:
        definition = getattr(model, "parameters", {}).get(str(name))
        scalar_value = getattr(definition, "scalar_value", None) if definition is not None else None
        if scalar_value is None:
            missing.append(str(name))
        else:
            values.append(float(scalar_value))
    if missing:
        raise ValidationError(
            "some parameter values could not be resolved from the inp file",
            {"input_inp": os.path.abspath(input_inp), "missing_parameters": missing[:20]},
        )
    return np.asarray(values, dtype=np.float64)


def _expand_scatter_vector(scatter: Any, expected_size: int, *, label: str) -> np.ndarray:
    values = np.asarray(scatter, dtype=np.float64).reshape(-1)
    if values.size == 1 and int(expected_size) > 1:
        values = np.full(int(expected_size), float(values[0]), dtype=np.float64)
    if values.size != int(expected_size):
        raise ValidationError(
            f"{label} size mismatch",
            {"expected": int(expected_size), "actual": int(values.size)},
        )
    if np.any(values <= 0):
        raise ValidationError(
            f"{label} must be > 0",
            {"label": label, "values": values.tolist()},
        )
    return values


def build_normalized_residual(
        r_model: Any,
        r_target: Any,
        *,
        eps: float = 1e-12,
) -> np.ndarray:
    # y_i = (r_model_i - r_target_i) / |r_model_i|; the update applies -G_n @ y.
    r_model_arr = np.asarray(r_model, dtype=np.float64).reshape(-1)
    r_target_arr = np.asarray(r_target, dtype=np.float64).reshape(-1)
    if r_model_arr.shape != r_target_arr.shape:
        raise ValidationError(
            "r_model and r_target size mismatch",
            {"r_model_size": int(r_model_arr.size), "r_target_size": int(r_target_arr.size)},
        )
    return (
            (r_model_arr - r_target_arr).reshape(-1, 1)
            / np.maximum(np.abs(r_model_arr).reshape(-1, 1), float(eps))
    )


def _build_normalized_gain_matrix(
        S_norm: Any,
        p_scatter: Any,
        r_scatter: Any,
        *,
        damping: float = 1e-8,
        eps: float = 1e-12,
) -> dict:
    S_norm_arr = np.asarray(S_norm, dtype=np.float64)
    if S_norm_arr.ndim != 2:
        raise ValidationError("S_norm must be a 2D matrix", {"shape": list(S_norm_arr.shape)})

    n_resp, n_param = S_norm_arr.shape
    p_scatter_arr = _expand_scatter_vector(p_scatter, n_param, label="parameter scatter")
    r_scatter_arr = _expand_scatter_vector(r_scatter, n_resp, label="response scatter")

    # Prior and response weights are defined in normalized space.
    Cp_n = 2.0 * np.diag(1.0 / np.maximum(p_scatter_arr, float(eps)) ** 2)
    Cr_n = np.diag(1.0 / np.maximum(r_scatter_arr, float(eps)) ** 2)
    Cp_n_eff = Cp_n + float(damping) * np.eye(n_param)

    Cp_n_inv = np.linalg.inv(Cp_n_eff)
    Cr_n_inv = np.linalg.inv(Cr_n)
    innovation_cov = Cr_n_inv + S_norm_arr @ Cp_n_inv @ S_norm_arr.T
    G_n = Cp_n_inv @ S_norm_arr.T @ np.linalg.inv(innovation_cov)

    return {
        "Cp_n": Cp_n,
        "Cr_n": Cr_n,
        "Cp_n_eff": Cp_n_eff,
        "Cp_n_inv": Cp_n_inv,
        "Cr_n_inv": Cr_n_inv,
        "innovation_cov": innovation_cov,
        "G_n": G_n,
        "p_scatter": p_scatter_arr,
        "r_scatter": r_scatter_arr,
    }


def bayesian_update_normalized(
        p_current,
        r_model,
        r_target,
        S_norm,
        p_scatter,
        r_scatter,
        damping: float = 1e-8,
        step_scale: float = 1.0,
        lower_bound=None,
        upper_bound=None,
        p_ref=None,
) -> dict:
    p_current = np.asarray(p_current, dtype=float).reshape(-1)
    r_model = np.asarray(r_model, dtype=float).reshape(-1)
    r_target = np.asarray(r_target, dtype=float).reshape(-1)
    S_norm = np.asarray(S_norm, dtype=float)

    if S_norm.ndim != 2:
        raise ValidationError("S_norm must be a 2D matrix", {"shape": list(S_norm.shape)})
    if S_norm.shape != (len(r_model), len(p_current)):
        raise ValidationError(
            "S_norm shape does not match response and parameter counts",
            {"shape": list(S_norm.shape), "response_count": len(r_model), "parameter_count": len(p_current)},
        )

    eps = 1e-12
    delta_r = r_model - r_target

    if p_ref is None:
        p_ref = p_current.copy()
    p_ref = np.asarray(p_ref, dtype=float).reshape(-1)
    p_ref = np.maximum(np.abs(p_ref), eps)

    Dp = np.diag(p_ref)
    # S_norm already contains the p/r scale. Convert x back to dp with Dp once.
    y = build_normalized_residual(r_model=r_model, r_target=r_target, eps=eps)
    gain_payload = _build_normalized_gain_matrix(
        S_norm=S_norm,
        p_scatter=p_scatter,
        r_scatter=r_scatter,
        damping=damping,
        eps=eps,
    )
    G_n = gain_payload["G_n"]

    x = float(step_scale) * (G_n @ (-y))
    dp = Dp @ x
    p_new = p_current + dp.reshape(-1)

    if lower_bound is not None:
        p_new = np.maximum(p_new, np.asarray(lower_bound, dtype=float).reshape(-1))
    if upper_bound is not None:
        p_new = np.minimum(p_new, np.asarray(upper_bound, dtype=float).reshape(-1))

    return {
        "delta_r": delta_r.reshape(-1, 1),
        "y": y,
        "x": x,
        "dp": dp,
        "p_new": p_new,
        "G_n": G_n,
        "Cp_n": gain_payload["Cp_n"],
        "Cr_n": gain_payload["Cr_n"],
        "Cp_n_eff": gain_payload["Cp_n_eff"],
        "innovation_cov": gain_payload["innovation_cov"],
        "normalized_parameter_scatter": gain_payload["p_scatter"],
        "normalized_response_scatter": gain_payload["r_scatter"],
    }


def update_parameter_section_values(
        input_inp: str,
        parameter_values: Dict[str, float],
        *,
        output_inp: Optional[str] = None,
) -> dict:
    def _update_parameter_file(file_path: Path, visited: set[Path], seen: set[str]) -> None:
        resolved_path = file_path.expanduser().resolve()
        if resolved_path in visited or not resolved_path.exists():
            return
        visited.add(resolved_path)

        lines = resolved_path.read_text(encoding="utf-8", errors="ignore").splitlines()
        updated_lines: List[str] = []
        inside_parameter_block = False

        for line in lines:
            stripped = line.strip()
            upper = stripped.upper()
            if upper.startswith("*PARAMETER"):
                inside_parameter_block = True
                updated_lines.append(line)
                continue
            if inside_parameter_block and stripped.startswith("*"):
                inside_parameter_block = False

            if inside_parameter_block and stripped and not stripped.startswith("**"):
                parts = [part.strip() for part in line.split(",") if part.strip()]
                replaced_parts = []
                changed = False
                for part in parts:
                    match = _PARAMETER_ASSIGNMENT_RE.match(part)
                    if not match:
                        replaced_parts.append(part)
                        continue
                    name = str(match.group(1)).strip()
                    if name in parameter_values:
                        replaced_parts.append(f"{name}={_format_scalar(parameter_values[name])}")
                        seen.add(name)
                        changed = True
                    else:
                        replaced_parts.append(f"{name}={match.group(2).strip()}")
                updated_lines.append(",".join(replaced_parts) if changed else line)
                continue

            updated_lines.append(line)

            include_match = _INCLUDE_INPUT_RE.match(stripped)
            if include_match:
                include_ref = str(include_match.group(1) or "").strip().strip('"').strip("'")
                if include_ref:
                    include_path = Path(include_ref)
                    if not include_path.is_absolute():
                        include_path = (resolved_path.parent / include_path).resolve()
                    _update_parameter_file(include_path, visited, seen)

        resolved_path.write_text("\n".join(updated_lines) + "\n", encoding="utf-8")

    input_path = _solver._abs_file(input_inp, "input_inp")
    output_path = Path(output_inp).expanduser().resolve() if output_inp else input_path
    output_path.parent.mkdir(parents=True, exist_ok=True)
    if input_path != output_path:
        shutil.copyfile(str(input_path), str(output_path))

    seen = set()
    _update_parameter_file(output_path, set(), seen)
    missing = sorted(str(name) for name in parameter_values.keys() if str(name) not in seen)
    if missing:
        raise ValidationError(
            "some parameters were not found under any *PARAMETER block",
            {"missing_parameters": missing[:20], "input_inp": str(output_path)},
        )
    return {
        "input_inp": str(input_path),
        "output_inp": str(output_path),
        "updated_parameters": {str(key): float(value) for key, value in parameter_values.items()},
    }
