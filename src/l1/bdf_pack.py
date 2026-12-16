#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
bdf_pack.py — Layer 1 extraction for Nastran BDF files.

Usage:
    python src/l1/bdf_pack.py --bdf /path/to/model.bdf --workspace /data/<job_id>/

Output:
    <workspace>/l1/assembly.h5
    <workspace>/l1/geometry/<MODEL_NAME>.h5
    <workspace>/l1/sets/sets.h5          (empty stub — instance sets live in geometry h5)
    <workspace>/manifest.db              (instances + element_type_dist + node/element_sets)
"""

import argparse
import json
import os
import sqlite3
import sys
import time
import re

import h5py
import numpy as np

_HERE = os.path.dirname(os.path.abspath(__file__))
_REPO = os.path.dirname(os.path.dirname(_HERE))
if _REPO not in sys.path:
    sys.path.insert(0, _REPO)

from src.l1.manifest_schema import MANIFEST_SCHEMA


# ─── Element type mappings ────────────────────────────────────────────────────

# Nastran card → (Abaqus etype name, n_corner_nodes, n_faces_per_elem)
# None entries are dispatched by node count via SOLID_BY_NNODE below.
# n_corner_nodes for high-order elements is the corner-node count only;
# mid-nodes beyond that are discarded (L2 only needs corner geometry).
NASTRAN_TO_ABAQUS = {
    # Shells — linear
    'CQUAD4': ('S4R',    4, 1),
    'CQUADR': ('S4R',    4, 1),   # rotational-DOF variant, same geometry
    'CSHEAR': ('S4R',    4, 1),   # shear panel, rendered as quad shell
    'CTRIA3': ('S3',     3, 1),
    'CTRIAR': ('S3',     3, 1),   # rotational-DOF variant
    # Shells — high-order (conn stores corner nodes only)
    'CQUAD8': ('S8R',    4, 1),
    'CTRIA6': ('STRI65', 3, 1),
    # Beams / rods / tubes
    'CBAR':   ('B31',    2, 0),
    'CBEAM':  ('B31',    2, 0),
    'CBEND':  ('B31',    2, 0),
    'CROD':   ('B31',    2, 0),
    'CONROD': ('B31',    2, 0),   # inline material/section, no pid
    'CTUBE':  ('B31',    2, 0),
    # Springs / connectors (2-node; zero-length ones split to SPRING1 points below)
    'CBUSH':  ('SPRING2', 2, 0),
    'CBUSH1D':('SPRING2', 2, 0),
    'CELAS1': ('SPRING2', 2, 0),
    'CELAS2': ('SPRING2', 2, 0),   # inline stiffness, no pid
    # Dampers (2-node; zero-length ones split to DASHPOT1 points below)
    'CDAMP1': ('DASHPOT2', 2, 0),
    'CDAMP2': ('DASHPOT2', 2, 0),   # inline damping, no pid
    # Concentrated masses (1-node; only G1 is stored in conn)
    'CONM1':  ('MASS',   1, 0),
    'CONM2':  ('MASS',   1, 0),
    'CMASS1': ('MASS',   1, 0),
    'CMASS2': ('MASS',   1, 0),   # inline mass, no pid
    # Solids — dispatched by node count via SOLID_BY_NNODE
    'CHEXA':  None,
    'CPENTA': None,
    'CTETRA': None,
}

SOLID_BY_NNODE = {
    # Linear solids
    ('CHEXA',  8):  ('C3D8R', 8, 6),
    ('CPENTA', 6):  ('C3D6',  6, 5),
    ('CTETRA', 4):  ('C3D4',  4, 4),
    # High-order solids (n_corner = corner nodes only; mid-nodes discarded)
    ('CHEXA',  20): ('C3D20', 8, 6),
    ('CPENTA', 15): ('C3D15', 6, 5),
    ('CTETRA', 10): ('C3D10', 4, 4),
}

# Cards with no GRID-point connectivity (scalar points) or degenerate geometry —
# silently skipped; a warning is printed for any other unrecognised card.
_UNSUPPORTED_SKIP = {'CELAS4', 'CMASS4', 'CQUAD6'}

# 2-node spring/damper line type → 1-node point type used for zero-length
# (coincident-node) instances, so they render as a visible point instead of a
# degenerate (invisible) line. See _split_zero_length_springs.
_LINE_TO_POINT = {'SPRING2': 'SPRING1', 'DASHPOT2': 'DASHPOT1'}


def _split_zero_length_springs(etype_groups, node_labels, node_coords, tol=1e-6):
    """Move coincident-node (zero-length) spring/damper elements from their
    2-node line group into a 1-node point group, in place on etype_groups.

    Zero-length springs/CBUSH are extremely common (joints at coincident grids);
    drawn as a line their two endpoints collapse to a point and nothing is
    visible. We keep non-degenerate ones as lines and fall the rest back to
    points (the choice confirmed for the BDF path)."""
    tol2 = tol * tol
    for line_name, point_name in list(_LINE_TO_POINT.items()):
        g = etype_groups.get(line_name)
        if not g or not g['conn_gids']:
            continue
        keep = {'labels': [], 'conn_gids': [], 'pids': []}
        pts  = {'labels': [], 'conn_gids': [], 'pids': []}
        for lbl, gids, pid in zip(g['labels'], g['conn_gids'], g['pids']):
            r0 = int(np.searchsorted(node_labels, gids[0]))
            r1 = int(np.searchsorted(node_labels, gids[1]))
            delta = node_coords[r0] - node_coords[r1]
            if float(delta.dot(delta)) <= tol2:
                pts['labels'].append(lbl)
                pts['conn_gids'].append([gids[0]])   # single node
                pts['pids'].append(pid)
            else:
                keep['labels'].append(lbl)
                keep['conn_gids'].append(gids)
                keep['pids'].append(pid)

        if keep['labels']:
            g['labels'], g['conn_gids'], g['pids'] = (
                keep['labels'], keep['conn_gids'], keep['pids'])
        else:
            del etype_groups[line_name]   # all were zero-length

        if pts['labels']:
            pg = etype_groups.get(point_name)
            if pg is None:
                pg = {'labels': [], 'conn_gids': [], 'pids': [],
                      'n_faces': 0, 'n_corner': 1}
                etype_groups[point_name] = pg
            pg['labels'].extend(pts['labels'])
            pg['conn_gids'].extend(pts['conn_gids'])
            pg['pids'].extend(pts['pids'])
            print('  {} zero-length {} → {} (point)'.format(
                len(pts['labels']), line_name, point_name))

FACE_DEFS = {
    # Linear shells
    'S4R':    [[0, 1, 2, 3]],
    'S3':     [[0, 1, 2]],
    # High-order shells (face uses corner indices 0..n_corner-1)
    'S8R':    [[0, 1, 2, 3]],
    'STRI65': [[0, 1, 2]],
    # Linear solids
    'C3D8R':  [
        [0, 1, 2, 3], [4, 5, 6, 7],
        [0, 1, 5, 4], [1, 2, 6, 5],
        [2, 3, 7, 6], [3, 0, 4, 7],
    ],
    'C3D6':   [
        [0, 1, 2], [3, 4, 5],
        [0, 1, 4, 3], [1, 2, 5, 4], [2, 0, 3, 5],
    ],
    'C3D4':   [
        [0, 1, 2], [0, 1, 3],
        [0, 2, 3], [1, 2, 3],
    ],
    # High-order solids (same face topology as their linear counterparts)
    'C3D20':  [
        [0, 1, 2, 3], [4, 5, 6, 7],
        [0, 1, 5, 4], [1, 2, 6, 5],
        [2, 3, 7, 6], [3, 0, 4, 7],
    ],
    'C3D15':  [
        [0, 1, 2], [3, 4, 5],
        [0, 1, 4, 3], [1, 2, 5, 4], [2, 0, 3, 5],
    ],
    'C3D10':  [
        [0, 1, 2], [0, 1, 3],
        [0, 2, 3], [1, 2, 3],
    ],
    # No-face types
    'B31':    [],
    'SPRING': [],
    'DASHPOT':[],
    'MASS':   [],
}

# ─── Helpers ──────────────────────────────────────────────────────────────────

def parse_args():
    p = argparse.ArgumentParser(description='BDF → HDF5 packer (L1)')
    p.add_argument('--bdf',       required=True, help='Path to .bdf file')
    p.add_argument('--workspace', required=True, help='Workspace directory')
    return p.parse_args()


def mkdirs(path):
    if not os.path.exists(path):
        os.makedirs(path)


def safe(name):
    return name.replace('/', '__').replace('\\', '__').replace(' ', '_')


def _fmt_t(secs):
    if secs >= 60:
        return '{:d}m {:.1f}s'.format(int(secs) // 60, secs % 60)
    return '{:.1f}s'.format(secs)


def str_ds(f, path, strings):
    dt = h5py.special_dtype(vlen=str)
    ds = f.create_dataset(path, shape=(len(strings),), dtype=dt)
    for i, s in enumerate(strings):
        ds[i] = str(s)
    return ds


_FAST_BDF_MIN_BYTES = int(os.getenv("APP_FAST_BDF_MIN_BYTES", str(100 * 1024 * 1024)))
_FAST_BDF_MODE = os.getenv("APP_FAST_BDF", "auto").strip().lower()
_FAST_SUPPORTED_ELEMS = {"CQUAD4", "CTRIA3"}
_FAST_IGNORED_CARDS = {
    "", "$", "SOL", "CEND", "BEGIN", "ENDDATA", "PARAM", "ECHO", "SUBCASE",
    "SUBTITLE", "METHOD", "SPC", "SPC1", "SPCD", "SPCADD", "MPC", "MPCADD",
    "LOAD", "DLOAD", "FORCE", "MOMENT", "GRAV", "EIGRL", "EIGR", "EIGB",
    "VECTOR", "TITLE", "LABEL", "DISP", "STRESS", "STRAIN", "FORCE",
    "OLOAD", "GPFORCE", "GROUNDCHECK", "AUTOSPC", "SET", "SET1", "SET3",
}
_FAST_FALLBACK_GEOM_CARDS = set(NASTRAN_TO_ABAQUS) - _FAST_SUPPORTED_ELEMS
_BDF_FLOAT_EXP_RE = re.compile(r"^([+-]?(?:\d+(?:\.\d*)?|\.\d+))([+-]\d+)$")


def _bdf_card_name(line):
    text = line.split("$", 1)[0].strip()
    if not text:
        return ""
    if "," in text:
        return text.split(",", 1)[0].strip().upper().rstrip("*")
    return text[:8].strip().upper().rstrip("*")


def _bdf_fields(line):
    text = line.split("$", 1)[0].rstrip("\r\n")
    if not text.strip():
        return []
    if "," in text:
        fields = [field.strip() for field in text.split(",")]
    elif "*" in text[:8]:
        # Large-field cards keep the 8-column name, followed by four
        # 16-column values. Columns 73-80 identify the continuation, not data.
        # MAT1's MID/E/G/NU are all on this first line; its continuation holds
        # properties that the L1 elastic_table does not store.
        fields = [text[:8].strip()]
        fields.extend(text[i:i + 16].strip()
                      for i in range(8, min(len(text), 72), 16))
    else:
        fields = [text[i:i + 8].strip() for i in range(0, len(text), 8)]
    while fields and fields[-1] == "":
        fields.pop()
    if fields:
        fields[0] = fields[0].upper().rstrip("*")
    return fields


def _bdf_int(value, default=0):
    text = str(value or "").strip()
    if not text:
        return default
    return int(float(text))


def _bdf_float(value, default=0.0):
    text = str(value or "").strip()
    if not text:
        return default
    text = text.replace("D", "E").replace("d", "E")
    if "E" not in text and "e" not in text:
        m = _BDF_FLOAT_EXP_RE.match(text)
        if m:
            text = m.group(1) + "E" + m.group(2)
    return float(text)


def _fast_inst_name_from_bdf(bdf_path):
    return os.path.splitext(os.path.basename(bdf_path))[0].upper()


def _fast_bdf_is_candidate(bdf_path):
    if _FAST_BDF_MODE in {"0", "false", "off", "no"}:
        return False, "disabled"
    if _FAST_BDF_MODE in {"1", "true", "on", "yes", "force"}:
        return True, "forced"
    try:
        size = os.path.getsize(bdf_path)
    except OSError:
        return False, "stat failed"
    if size < _FAST_BDF_MIN_BYTES:
        return False, "below threshold"
    return True, "large BDF"


def _scan_fast_bdf(path):
    """Stream-read a simple BDF deck into numpy-friendly Python lists.

    This intentionally covers the common large-deck geometry subset first:
    GRID + CQUAD4/CTRIA3 + PSHELL/MAT1. If we see geometry that needs
    pyNastran's full object model, the caller falls back to the legacy path.
    """
    nodes_l, xs, ys, zs = [], [], [], []
    quads_l, quads_p, quads_g = [], [], []
    tris_l, tris_p, tris_g = [], [], []
    pshells = {}
    mat1 = {}
    counts = {}
    all_cp_zero = True
    all_cd_zero = True
    unsupported_geom = {}
    saw_long = False
    saw_include = False
    saw_coord = False

    with open(path, "r", encoding="latin-1", errors="replace") as fh:
        for raw in fh:
            stripped = raw.lstrip()
            if not stripped or stripped.startswith("$"):
                continue
            fields = _bdf_fields(raw)
            if not fields:
                continue
            card = fields[0]
            counts[card] = counts.get(card, 0) + 1

            if "*" in raw[:8] and card in ({"GRID", "PSHELL"} | _FAST_SUPPORTED_ELEMS | _FAST_FALLBACK_GEOM_CARDS):
                saw_long = True
                break
            if card == "INCLUDE":
                saw_include = True
                break
            if card.startswith("CORD1") or card.startswith("CORD2") or card == "GRDSET":
                saw_coord = True
                break
            if card in _FAST_FALLBACK_GEOM_CARDS:
                unsupported_geom[card] = unsupported_geom.get(card, 0) + 1
                break

            try:
                if card == "GRID":
                    if len(fields) < 6:
                        raise ValueError("GRID has fewer than 6 fields")
                    cp = _bdf_int(fields[2], 0) if len(fields) > 2 else 0
                    cd = _bdf_int(fields[6], 0) if len(fields) > 6 else 0
                    if cp != 0:
                        all_cp_zero = False
                    if cd != 0:
                        all_cd_zero = False
                    nodes_l.append(_bdf_int(fields[1]))
                    xs.append(_bdf_float(fields[3]))
                    ys.append(_bdf_float(fields[4]))
                    zs.append(_bdf_float(fields[5]))
                elif card == "CQUAD4":
                    if len(fields) < 7:
                        raise ValueError("CQUAD4 has fewer than 7 fields")
                    quads_l.append(_bdf_int(fields[1]))
                    quads_p.append(_bdf_int(fields[2], -1))
                    quads_g.append([
                        _bdf_int(fields[3]),
                        _bdf_int(fields[4]),
                        _bdf_int(fields[5]),
                        _bdf_int(fields[6]),
                    ])
                elif card == "CTRIA3":
                    if len(fields) < 6:
                        raise ValueError("CTRIA3 has fewer than 6 fields")
                    tris_l.append(_bdf_int(fields[1]))
                    tris_p.append(_bdf_int(fields[2], -1))
                    tris_g.append([
                        _bdf_int(fields[3]),
                        _bdf_int(fields[4]),
                        _bdf_int(fields[5]),
                    ])
                elif card == "PSHELL":
                    if len(fields) >= 2:
                        pid = _bdf_int(fields[1], -1)
                        mid = _bdf_int(fields[2], -1) if len(fields) > 2 else -1
                        thk = _bdf_float(fields[3], 0.0) if len(fields) > 3 else 0.0
                        pshells[pid] = {"type": "SHELL", "mid": mid, "thickness": thk}
                elif card == "MAT1":
                    if len(fields) >= 2:
                        mid = _bdf_int(fields[1], -1)
                        e = _bdf_float(fields[2], 0.0) if len(fields) > 2 else 0.0
                        g = _bdf_float(fields[3], 0.0) if len(fields) > 3 else 0.0
                        nu = _bdf_float(fields[4], 0.0) if len(fields) > 4 else 0.0
                        mat1[mid] = {"e": e, "g": g, "nu": nu}
                elif card not in _FAST_IGNORED_CARDS:
                    # Unknown non-geometry/control cards are harmless for the L1
                    # geometry fast path; keep scanning so simple solver decks work.
                    pass
            except Exception as exc:
                raise RuntimeError("fast BDF parse failed at card {}: {}".format(card, exc))

    if saw_long:
        return None, "long-field BDF card detected"
    if saw_include:
        return None, "INCLUDE card detected"
    if saw_coord:
        return None, "coordinate-system/default GRID card detected"
    if unsupported_geom:
        return None, "unsupported geometry card(s): {}".format(unsupported_geom)
    if not all_cp_zero:
        return None, "GRID CP != 0 detected"
    if not nodes_l:
        return None, "no GRID cards found"
    if not quads_l and not tris_l:
        return None, "no supported shell elements found"

    node_labels = np.asarray(nodes_l, dtype=np.int32)
    node_coords = np.column_stack((
        np.asarray(xs, dtype=np.float64),
        np.asarray(ys, dtype=np.float64),
        np.asarray(zs, dtype=np.float64),
    ))
    order = np.argsort(node_labels, kind="stable")
    node_labels = node_labels[order]
    node_coords = node_coords[order]

    groups = {}
    if quads_l:
        groups["S4R"] = {
            "labels": np.asarray(quads_l, dtype=np.int32),
            "pids": np.asarray(quads_p, dtype=np.int32),
            "conn_gids": np.asarray(quads_g, dtype=np.int32),
            "n_faces": 1,
            "n_corner": 4,
        }
    if tris_l:
        groups["S3"] = {
            "labels": np.asarray(tris_l, dtype=np.int32),
            "pids": np.asarray(tris_p, dtype=np.int32),
            "conn_gids": np.asarray(tris_g, dtype=np.int32),
            "n_faces": 1,
            "n_corner": 3,
        }

    return {
        "node_labels": node_labels,
        "node_coords": node_coords,
        "groups": groups,
        "pshells": pshells,
        "mat1": mat1,
        "counts": counts,
        "all_cd_zero": all_cd_zero,
    }, None


def init_manifest(workspace):
    db_path = os.path.join(workspace, 'manifest.db')
    conn = sqlite3.connect(db_path)
    conn.execute('PRAGMA journal_mode=WAL')
    conn.executescript(MANIFEST_SCHEMA)
    conn.commit()
    return conn


# ─── Shell section refinement (mirrors l1_pack.py) ───────────────────────────

_SHELL_PREFIXES = ('S3', 'S4', 'S6', 'S8', 'SC', 'STRI', 'M3D')


def _is_shell_etype(name):
    up = name.upper()
    return any(up.startswith(p) for p in _SHELL_PREFIXES)


def _refine_shell_sections(h5_path, angle_thresh_deg=20.0):
    cos_thresh = np.cos(np.radians(angle_thresh_deg))
    with h5py.File(h5_path, 'a') as f:
        if 'elements' not in f or 'nodes/coords' not in f:
            return
        coords = f['nodes/coords'][:]
        shell_etypes = [
            e for e in sorted(f['elements'].keys())
            if _is_shell_etype(e)
            and 'conn' in f['elements/{}'.format(e)]
            and 'section_id' in f['elements/{}'.format(e)]
        ]
        if not shell_etypes:
            return

        max_sid = -1
        for etype_safe in f['elements']:
            grp = f['elements/{}'.format(etype_safe)]
            if 'section_id' in grp:
                arr = grp['section_id'][:]
                valid = arr[arr >= 0]
                if len(valid):
                    max_sid = max(max_sid, int(valid.max()))
        next_id = max_sid + 1

        etype_meta = []
        offset = 0
        for etype_safe in shell_etypes:
            grp   = f['elements/{}'.format(etype_safe)]
            conn  = grp['conn'][:]
            sid   = grp['section_id'][:]
            N, nc = conn.shape
            etype_meta.append({'name': etype_safe, 'conn': conn, 'section_id': sid,
                                'n_corner': nc, 'offset': offset, 'N': N})
            offset += N
        total = offset

        all_sid = np.concatenate([d['section_id'] for d in etype_meta])

        normals_parts = []
        for d in etype_meta:
            conn  = d['conn']
            e0 = coords[conn[:, 0]]
            e1 = coords[conn[:, 1]]
            e2 = coords[conn[:, 2]]
            raw_n = np.cross(e1 - e0, e2 - e0).astype(np.float64)
            nrm = np.linalg.norm(raw_n, axis=1, keepdims=True)
            nrm = np.where(nrm < 1e-12, 1.0, nrm)
            normals_parts.append(raw_n / nrm)
        normals = np.concatenate(normals_parts, axis=0)

        edge_to_elems = {}
        elem_edges    = [None] * total
        for d in etype_meta:
            conn   = d['conn']
            nc     = d['n_corner']
            off    = d['offset']
            N      = d['N']
            rolled = np.roll(conn, -1, axis=1)
            e_min  = np.minimum(conn, rolled).tolist()
            e_max  = np.maximum(conn, rolled).tolist()
            for ei in range(N):
                gi    = ei + off
                edges = [(e_min[ei][j], e_max[ei][j]) for j in range(nc)]
                elem_edges[gi] = edges
                for edge in edges:
                    if edge not in edge_to_elems:
                        edge_to_elems[edge] = []
                    edge_to_elems[edge].append(gi)

        new_sid = np.full(total, -1, dtype=np.int32)
        visited = np.zeros(total, dtype=bool)
        for start in range(total):
            if visited[start]:
                continue
            base_sid = int(all_sid[start])
            comp_id  = next_id
            next_id += 1
            stack = [start]
            visited[start] = True
            new_sid[start] = comp_id
            while stack:
                cur = stack.pop()
                for edge in elem_edges[cur]:
                    for nb in edge_to_elems.get(edge, []):
                        if visited[nb]:
                            continue
                        if int(all_sid[nb]) != base_sid:
                            continue
                        if float(np.dot(normals[cur], normals[nb])) >= cos_thresh:
                            visited[nb] = True
                            new_sid[nb] = comp_id
                            stack.append(nb)

        for d in etype_meta:
            grp = f['elements/{}'.format(d['name'])]
            del grp['section_id']
            grp.create_dataset('section_id',
                               data=new_sid[d['offset']:d['offset'] + d['N']])

        n_before = int(np.unique(all_sid[all_sid >= 0]).size)
        n_after  = int(np.unique(new_sid[new_sid >= 0]).size)
        print('    [shells combined {}] section refine: {} → {} domains'.format(
            '+'.join(shell_etypes), n_before, n_after))


# ─── pyNastran xref helpers ───────────────────────────────────────────────────

def _unwrap_mid(mid_attr):
    """
    xref=True 时 prop.mid 可能是 MAT* 对象而非整数；统一转成 str。
    例：prop.mid → MAT1(mid=3) → '3'
    """
    if mid_attr is None:
        return ''
    if hasattr(mid_attr, 'mid'):
        return str(mid_attr.mid)
    try:
        return str(int(mid_attr))
    except (TypeError, ValueError):
        return str(mid_attr)


def _first_val(v, default=0.0):
    """Handle scalar / ndarray / None safely."""
    if v is None:
        return default
    if hasattr(v, '__len__'):
        return float(v[0]) if len(v) > 0 else default
    try:
        return float(v)
    except (TypeError, ValueError):
        return default


def _section_meta(prop):
    """(section_type, thickness_or_None, material_name) for a pyNastran property.
    Thickness is only meaningful for shells/shear panels; None otherwise."""
    ptype = prop.type
    if ptype == 'PSHELL':
        # pyNastran uses mid1 for PSHELL, not mid
        mid_raw = getattr(prop, 'mid1', None) or getattr(prop, 'mid', None)
        return 'SHELL', _first_val(getattr(prop, 't', None)), _unwrap_mid(mid_raw)
    if ptype in ('PCOMP', 'PCOMPG'):
        # Layered composite — total thickness + first-ply material
        total_t = 0.0
        if hasattr(prop, 'TotalThickness'):
            try:
                total_t = float(prop.TotalThickness())
            except Exception:
                pass
        elif hasattr(prop, 'thicknesses'):
            try:
                total_t = float(sum(prop.thicknesses))
            except Exception:
                pass
        mids = getattr(prop, 'mids', None)
        return 'SHELL', total_t, _unwrap_mid(mids[0] if mids and len(mids) > 0 else None)
    if ptype == 'PSHEAR':
        mid_raw = getattr(prop, 'mid1', None) or getattr(prop, 'mid', None)
        return 'SHEAR', _first_val(getattr(prop, 't', None)), _unwrap_mid(mid_raw)
    if ptype == 'PSOLID':
        mid_raw = getattr(prop, 'mid', None)
        if hasattr(mid_raw, 'mid'):
            mid_raw = mid_raw.mid
        return 'SOLID', None, _unwrap_mid(mid_raw)
    if ptype in ('PBAR', 'PBEAM', 'PBEND', 'PROD', 'PTUBE', 'PBARL', 'PBEAML'):
        return 'BEAM', None, _unwrap_mid(getattr(prop, 'mid', None))
    if ptype in ('PBUSH', 'PBUSH1D', 'PELAS'):
        return 'SPRING', None, ''
    if ptype == 'PDAMP':
        return 'DAMPER', None, ''
    if ptype == 'PMASS':
        return 'MASS', None, ''
    return ptype, None, ''


def _combo_label(sec_type, thk_key, pid):
    """section_assignment legend label for a (type, thickness) group, e.g.
    'SHELL_799 (h=3.5)' / 'SOLID_1'. Used as the HDF5 'sections/<key>' group
    name, which L3 surfaces verbatim (via _clean_section_name). Must not contain
    '/' and must not look like '<digits>__...' — the leading type name
    guarantees both. `pid` is the group's representative (smallest) property id."""
    label = '{}_{}'.format(sec_type, pid)
    if thk_key is not None:
        label += ' (h={:g})'.format(thk_key)
    return label


# ─── Main packing logic ───────────────────────────────────────────────────────

def _pack_model(model, inst_name, workspace, source_bdf_path=None):
    """Write L1 HDF5 + manifest.db for a pre-loaded pyNastran model (BDF or OP2Geom).

    source_bdf_path: absolute path to the originating .bdf/.dat/.nas file, recorded
    into manifest.db (l1_meta) so op2_pack can later re-read it to rotate nodal
    displacements from their CD output frames back to global — without depending on
    the caller (job_runner) to re-resolve and pass the path. None for OP2Geom.
    """
    part_name = inst_name
    inst_safe = safe(inst_name)

    # ── Nodes ─────────────────────────────────────────────────────────────────
    print('  Extracting nodes ...')
    t0 = time.time()
    # pyNastran ≥1.3: get_xyz_in_coord returns ndarray ordered by sorted nids
    node_labels = np.array(sorted(model.nodes.keys()), dtype=np.int32)
    node_coords = model.get_xyz_in_coord(cid=0).astype(np.float64)
    N_nodes = len(node_labels)
    print('    {} nodes ({})'.format(N_nodes, _fmt_t(time.time() - t0)))

    # ── Classify and group elements ───────────────────────────────────────────
    print('  Classifying elements ...')
    t0 = time.time()
    # abaqus_etype → {labels, conn_gids, pids, n_faces, n_corner}
    etype_groups = {}
    skipped_counts = {}
    nonspatial_elements = []
    node_label_set = set(node_labels.tolist())  # for GRID-point validation

    for eid, elem in model.elements.items():
        card = elem.type

        if card in {'CELAS3', 'CELAS4'}:
            nonspatial_elements.append({
                'element_id': int(eid), 'element_type': card,
                'scalar_points': [int(n) for n in elem.node_ids if n],
                'property_id': int(elem.pid) if card == 'CELAS3' else None,
                'stiffness': float(elem.K()),
            })
            continue

        if card in _UNSUPPORTED_SKIP:
            skipped_counts[card] = skipped_counts.get(card, 0) + 1
            continue

        entry = NASTRAN_TO_ABAQUS.get(card)
        if entry is None:
            if card in ('CHEXA', 'CPENTA', 'CTETRA'):
                nids_all = list(elem.node_ids)
                nnode = len(nids_all)
                mapped = SOLID_BY_NNODE.get((card, nnode))
                if mapped is None:
                    skipped_counts['{}_{}'.format(card, nnode)] = (
                        skipped_counts.get('{}_{}'.format(card, nnode), 0) + 1)
                    continue
                abaqus_name, n_corner, n_faces = mapped
            else:
                skipped_counts[card] = skipped_counts.get(card, 0) + 1
                continue
        else:
            abaqus_name, n_corner, n_faces = entry

        # Extract up to n_corner GRID node IDs.
        # For MASS elements (n_corner=1) use only the first valid GRID node.
        # For elements with inline properties (CONROD, CELAS2, CDAMP2, CONM*, CMASS2)
        # node_ids may contain None or 0 for absent second nodes — filter those out.
        try:
            raw_nids = [n for n in elem.node_ids if n and n > 0 and n in node_label_set]
        except Exception:
            skipped_counts[card + '_node_err'] = skipped_counts.get(card + '_node_err', 0) + 1
            continue

        nids = raw_nids[:n_corner]
        if len(nids) < n_corner:
            # Grounded spring/damper: a 2-node SPRING2/DASHPOT2 whose other end is
            # grounded (only 1 valid GRID). Render it at its single GRID as a point
            # instead of dropping it. Anything else with too few GRIDs is skipped.
            if abaqus_name in _LINE_TO_POINT and len(raw_nids) >= 1:
                abaqus_name = _LINE_TO_POINT[abaqus_name]   # SPRING2→SPRING1, DASHPOT2→DASHPOT1
                n_corner, n_faces = 1, 0
                nids = raw_nids[:1]
            else:
                # Not enough valid GRID nodes (e.g. scalar-point ref, malformed)
                skipped_counts[card + '_no_grid'] = skipped_counts.get(card + '_no_grid', 0) + 1
                continue

        pid = getattr(elem, 'pid', -1)
        try:
            pid = int(pid) if pid is not None else -1
        except (TypeError, ValueError):
            pid = -1
        if pid == 0:
            pid = -1

        if abaqus_name not in etype_groups:
            etype_groups[abaqus_name] = {
                'labels': [], 'conn_gids': [], 'pids': [],
                'n_faces': n_faces, 'n_corner': n_corner,
            }
        g = etype_groups[abaqus_name]
        g['labels'].append(eid)
        g['conn_gids'].append(nids)
        g['pids'].append(pid)

    # Split zero-length (coincident-node) springs/dampers into point groups so
    # they stay visible instead of collapsing to an invisible degenerate line.
    _split_zero_length_springs(etype_groups, node_labels, node_coords)
    if nonspatial_elements:
        print('  INFO: {} scalar spring(s) have no spatial coordinates; retained in nonspatial_elements.json, not rendered as GRID geometry.'.format(len(nonspatial_elements)))
        with open(os.path.join(workspace, 'nonspatial_elements.json'), 'w', encoding='utf-8') as handle:
            json.dump({'reason': 'SPOINT has no spatial coordinates', 'elements': nonspatial_elements}, handle, ensure_ascii=False, indent=2)

    for card, cnt in sorted(skipped_counts.items()):
        print('  WARNING: skipped {} {} element(s)'.format(cnt, card))
    print('  {} etype group(s). ({})'.format(len(etype_groups), _fmt_t(time.time() - t0)))

    # ── 4. Global PID → section_id mapping ───────────────────────────────────
    all_pids = sorted(set(
        p for g in etype_groups.values() for p in g['pids']
    ) - {-1})
    pid_to_sid = {pid: i for i, pid in enumerate(all_pids)}
    section_names = [str(p) for p in all_pids]

    # Precompute per-sid material name and section type (used by each etype group)
    sid_to_mat = {}
    sid_to_sty = {}
    # section_assignment grouping: collapse all PIDs sharing the same
    # (section_type, thickness) into ONE legend group. Real Nastran decks may
    # define 1000+ PSHELLs that differ only by material — grouping per-PID would
    # explode the legend, so we group by the engineering section instead.
    pid_to_combo = {}          # pid -> (section_type, thickness_key)
    combo_info   = {}          # combo_key -> {type, thk, label, eset}
    for pid in all_pids:
        sid  = pid_to_sid[pid]
        prop = model.properties.get(pid)
        if prop is None:
            continue
        sec_type, sec_thk, sec_mat = _section_meta(prop)
        sid_to_mat[sid] = sec_mat
        sid_to_sty[sid] = sec_type
        thk_key = (round(float(sec_thk), 6)
                   if sec_thk is not None and np.isfinite(sec_thk) else None)
        combo_key = (sec_type, thk_key)
        pid_to_combo[pid] = combo_key
        # all_pids is sorted ascending, so setdefault records the SMALLEST pid
        # of the combo as its representative (used in the SHELL_{pid} label).
        combo_info.setdefault(combo_key,
                              {'type': sec_type, 'thk': thk_key, 'pid': pid})

    # Assign human-readable labels + one merged element-set name per combo.
    # Ordered by (type, thickness) so the SEC{n} eset indices are deterministic.
    for i, ck in enumerate(sorted(
            combo_info, key=lambda c: (c[0], c[1] if c[1] is not None else -1.0))):
        info = combo_info[ck]
        info['label'] = _combo_label(info['type'], info['thk'], info['pid'])
        info['eset']  = 'SEC{}_ELEMS'.format(i)

    # ── 5. Setup output directories ───────────────────────────────────────────
    l1_dir   = os.path.join(workspace, 'l1')
    geom_dir = os.path.join(l1_dir, 'geometry')
    sets_dir = os.path.join(l1_dir, 'sets')
    mkdirs(geom_dir)
    mkdirs(sets_dir)

    h5_rel = os.path.join('l1', 'geometry', inst_safe + '.h5')
    h5_abs = os.path.join(workspace, h5_rel)

    # ── 6. Write geometry HDF5 ────────────────────────────────────────────────
    print('  Writing geometry/{}.h5 ...'.format(inst_safe))
    t0 = time.time()

    bbox_min_v = node_coords.min(axis=0).tolist()
    bbox_max_v = node_coords.max(axis=0).tolist()
    total_elem_count = sum(len(g['labels']) for g in etype_groups.values())

    etd_rows = []   # (inst, etype, count, has_midnodes, n_corner, n_faces)
    pairs_nr = []   # for node_to_elements CSR — node row indices
    pairs_el = []   # for node_to_elements CSR — element labels
    combo_to_labels = {}  # combo_key → [element labels] — backs merged SEC*_ELEMS

    with h5py.File(h5_abs, 'w') as f:
        # Nodes
        f.create_dataset('nodes/labels', data=node_labels)
        f.create_dataset('nodes/coords', data=node_coords)

        # Global section_names list (shared index across all etypes)
        if section_names:
            str_ds(f, 'section_names', section_names)

        # Elements
        for abaqus_name, g in etype_groups.items():
            labels_arr = np.array(g['labels'],   dtype=np.int32)
            conn_gids  = np.array(g['conn_gids'], dtype=np.int32)  # [M, n_corner]
            n_corner   = conn_gids.shape[1]
            n_faces_et = g['n_faces']

            # Convert node GIDs → 0-based row indices into sorted node_labels
            conn_rows = np.searchsorted(node_labels, conn_gids).astype(np.int32)

            # section_id from global PID mapping
            sec_ids = np.array([pid_to_sid.get(p, -1) for p in g['pids']], dtype=np.int32)

            # face_* arrays (needed by L2 surface extraction)
            face_def = FACE_DEFS.get(abaqus_name, [])
            fei_list, fseq_list, fnc_list = [], [], []
            for ei, row in enumerate(conn_rows):
                for fi, face_local in enumerate(face_def):
                    fei_list.append(ei)
                    fseq_list.append(fi)
                    fnc_list.append([int(row[k]) for k in face_local])

            grp = f.require_group('elements/{}'.format(abaqus_name))
            grp.create_dataset('labels',     data=labels_arr)
            grp.create_dataset('conn',       data=conn_rows)
            grp.create_dataset('section_id', data=sec_ids)

            if fei_list:
                # Pad to uniform width (some element types e.g. C3D6 mix tri/quad faces)
                max_fn = max(len(r) for r in fnc_list)
                fnc_padded = np.full((len(fnc_list), max_fn), -1, dtype=np.int32)
                for _i, _r in enumerate(fnc_list):
                    fnc_padded[_i, :len(_r)] = _r
                grp.create_dataset('face_elem_idx',
                                   data=np.array(fei_list, dtype=np.int32))
                grp.create_dataset('face_seq',
                                   data=np.array(fseq_list, dtype=np.int32))
                grp.create_dataset('face_node_conn', data=fnc_padded)
            # Zero-face element types (line/point/spring/mass: B31, MASS, SPRING…)
            # write NO face datasets — consistent with abaqus_dump / inp exporter
            # so L2 collect_faces skips them via the "face_node_conn not in grp"
            # check. (Writing an empty 1-D face_node_conn would crash collect_faces
            # at `Mf, w = fnc.shape`.)

            # Per-element color-code datasets (mirrors l1_pack.py)
            mat_arr = np.array(
                [sid_to_mat.get(int(s), '').encode('ascii')[:63] for s in sec_ids],
                dtype='S64')
            sec_arr = np.array(
                [sid_to_sty.get(int(s), '').encode('ascii')[:15] for s in sec_ids],
                dtype='S16')
            grp.create_dataset('material_name', data=mat_arr)
            grp.create_dataset('section_type',  data=sec_arr)

            # Accumulate node_to_elements pairs
            for j in range(len(labels_arr)):
                for nr in conn_rows[j]:
                    if int(nr) >= 0:
                        pairs_nr.append(int(nr))
                        pairs_el.append(int(labels_arr[j]))

            # Accumulate element labels per (type, thickness) combo → backs the
            # merged SEC*_ELEMS sets below.
            for lbl, pid in zip(g['labels'], g['pids']):
                ck = pid_to_combo.get(pid)
                if ck is not None:
                    combo_to_labels.setdefault(ck, []).append(int(lbl))

            etd_rows.append((inst_name, abaqus_name, len(labels_arr), 0, n_corner, n_faces_et))
            print('    {}: {} elem(s)'.format(abaqus_name, len(labels_arr)))

        # Sections — one group per (type, thickness) combo. The group key is the
        # human-readable label (e.g. "SHELL_1 (h=3.5)") which L3 surfaces as the
        # section_assignment legend entry; its element_set attr points at the
        # merged SEC*_ELEMS set written above. Combos with no elements are
        # skipped so the legend never shows empty entries.
        for ck in sorted(combo_info,
                         key=lambda c: (c[0], c[1] if c[1] is not None else -1.0)):
            if ck not in combo_to_labels:
                continue
            info = combo_info[ck]
            sg = f.require_group('sections/{}'.format(info['label']))
            sg.attrs['element_set']   = info['eset']
            sg.attrs['type']          = info['type']
            sg.attrs['thickness']     = (info['thk'] if info['thk'] is not None
                                         else float('nan'))
            sg.attrs['material_name'] = ''   # merged group spans many materials

        # Materials
        for mid, mat in model.materials.items():
            mg = f.require_group('materials/{}'.format(mid))
            if mat.type == 'MAT1':
                mg.attrs['type'] = 'ISOTROPIC'
                mg.create_dataset(
                    'elastic_table',
                    data=np.array([[_first_val(mat.e), _first_val(mat.nu)]],
                                  dtype=np.float64))
            elif mat.type == 'MAT8':
                mg.attrs['type'] = 'ORTHOTROPIC'
                mg.create_dataset(
                    'elastic_table',
                    data=np.array([[_first_val(mat.e11), _first_val(mat.e22),
                                    _first_val(mat.nu12), _first_val(mat.g12),
                                    _first_val(getattr(mat, 'g1z', None)),
                                    _first_val(getattr(mat, 'g2z', None))]],
                                  dtype=np.float64))
            elif mat.type == 'MAT9':
                mg.attrs['type'] = 'ANISO3D'
            else:
                mg.attrs['type'] = str(mat.type)

        # Instance sets — SET1 (node sets)
        isets_node_counts = {}
        for sid, s in model.sets.items():
            if getattr(s, 'type', '') == 'SET1' or not hasattr(s, 'type'):
                set_safe = safe('SET1_{}'.format(sid))
                ids_arr = np.array(sorted(s.ids), dtype=np.int32)
                f.create_dataset('instance_sets/node_sets/{}'.format(set_safe), data=ids_arr)
                isets_node_counts[set_safe] = len(ids_arr)

        # Instance sets — SET3 (element sets, stored in bdf.set3s in some pyNastran versions)
        isets_elem_counts = {}
        for sid, s in getattr(model, 'set3s', {}).items():
            set_safe = safe('SET3_{}'.format(sid))
            ids_arr = np.array(sorted(s.ids), dtype=np.int32)
            f.create_dataset('instance_sets/element_sets/{}'.format(set_safe), data=ids_arr)
            isets_elem_counts[set_safe] = len(ids_arr)

        # Merged element sets SEC*_ELEMS — one per (type, thickness) combo, the
        # union of every element whose PID falls in that combo. These are what
        # sections/<label> reference via their 'element_set' attr, so L3's
        # section_assignment scheme can resolve section → element labels.
        # Deliberately NOT added to isets_elem_counts: they stay H5-only and are
        # not registered in manifest.db, to avoid cluttering the assembly tree.
        # (They still surface in the elset color scheme, which enumerates
        # instance_sets/element_sets directly — harmless and consistent with
        # coloring by section_assignment.)
        for ck, lbls in combo_to_labels.items():
            key = 'instance_sets/element_sets/{}'.format(combo_info[ck]['eset'])
            if key in f:
                continue
            ids_arr = np.array(sorted(set(lbls)), dtype=np.int32)
            f.create_dataset(key, data=ids_arr)

        # node_to_elements CSR (used by L3 pick/probe query)
        if pairs_nr:
            pairs_nr_arr = np.array(pairs_nr, dtype=np.int32)
            pairs_el_arr = np.array(pairs_el, dtype=np.int32)
            order        = np.argsort(pairs_nr_arr, kind='stable')
            pairs_nr_arr = pairs_nr_arr[order]
            pairs_el_arr = pairs_el_arr[order]
            offsets = np.zeros(N_nodes + 1, dtype=np.int32)
            np.add.at(offsets[1:], pairs_nr_arr, 1)
            np.cumsum(offsets, out=offsets)
            csr = f.require_group('node_to_elements')
            csr.create_dataset('offsets',         data=offsets,      compression='gzip')
            csr.create_dataset('elem_label_data', data=pairs_el_arr, compression='gzip')
        else:
            csr = f.require_group('node_to_elements')
            csr.create_dataset('offsets',         data=np.zeros(N_nodes + 1, dtype=np.int32))
            csr.create_dataset('elem_label_data', data=np.array([], dtype=np.int32))

    print('    done. ({})'.format(_fmt_t(time.time() - t0)))

    # Geometric shell domains are derived once in L2 from the shared edge
    # topology. L1 keeps the faithful property/section assignment IDs.

    # ── 7. Write assembly.h5 ──────────────────────────────────────────────────
    print('  Writing assembly.h5 ...')
    asm_path = os.path.join(l1_dir, 'assembly.h5')
    with h5py.File(asm_path, 'w') as f:
        grp = f.require_group('instances/{}'.format(inst_name))
        grp.create_dataset('transform', data=np.eye(4, dtype=np.float64))
        grp.create_dataset('part_name', data=part_name.encode('utf-8'))

    # ── 8. Write sets/sets.h5 (stub — Nastran has no assembly sets) ───────────
    sets_path = os.path.join(sets_dir, 'sets.h5')
    with h5py.File(sets_path, 'w') as _f:
        pass

    # ── 9. Write manifest.db ──────────────────────────────────────────────────
    print('  Writing manifest.db ...')
    db_conn = init_manifest(workspace)

    db_conn.execute(
        "INSERT OR REPLACE INTO instances VALUES (?,?,?,?,?,?,?,?)",
        (inst_name, part_name, h5_rel, None,
         N_nodes, total_elem_count,
         json.dumps(bbox_min_v), json.dumps(bbox_max_v)),
    )

    for row in etd_rows:
        db_conn.execute(
            "INSERT OR REPLACE INTO element_type_dist VALUES (?,?,?,?,?,?)",
            row,
        )

    for sname, cnt in isets_node_counts.items():
        db_conn.execute(
            "INSERT OR REPLACE INTO node_sets VALUES (?,?,?,?,?)",
            (sname, inst_name, inst_name,
             h5_rel + ':instance_sets/node_sets/' + sname, cnt),
        )

    for sname, cnt in isets_elem_counts.items():
        db_conn.execute(
            "INSERT OR REPLACE INTO element_sets "
            "(set_name, set_scope, instance_name, h5_path, elem_count) "
            "VALUES (?,?,?,?,?)",
            (sname, inst_name, inst_name,
             h5_rel + ':instance_sets/element_sets/' + sname, cnt),
        )

    # Record the source BDF path so op2_pack can re-read coordinate systems / CD
    # assignments for the nodal-displacement → global transform.
    if source_bdf_path:
        db_conn.execute(
            "INSERT OR REPLACE INTO l1_meta (key, value) VALUES ('source_bdf_path', ?)",
            (os.path.abspath(source_bdf_path),),
        )

    db_conn.commit()
    db_conn.close()


def _fast_section_meta(pid, pshells):
    info = pshells.get(int(pid))
    if info is None:
        return "SHELL", None, ""
    mid = info.get("mid", -1)
    thk = info.get("thickness", None)
    return info.get("type", "SHELL"), thk, ("" if mid in (None, -1) else str(mid))


def _write_fast_bdf_pack(parsed, inst_name, workspace, source_bdf_path=None):
    part_name = inst_name
    inst_safe = safe(inst_name)
    node_labels = parsed["node_labels"]
    node_coords = parsed["node_coords"]
    etype_groups = parsed["groups"]
    pshells = parsed["pshells"]
    mat1 = parsed["mat1"]
    N_nodes = len(node_labels)
    print("  Fast path: {} nodes, {} etype group(s)".format(N_nodes, len(etype_groups)))

    all_pids = sorted(set(
        int(p)
        for g in etype_groups.values()
        for p in np.asarray(g["pids"], dtype=np.int32).tolist()
        if int(p) != -1
    ))
    pid_to_sid = {pid: i for i, pid in enumerate(all_pids)}
    section_names = [str(p) for p in all_pids]
    sid_to_mat, sid_to_sty = {}, {}
    pid_to_combo, combo_info = {}, {}
    for pid in all_pids:
        sid = pid_to_sid[pid]
        sec_type, sec_thk, sec_mat = _fast_section_meta(pid, pshells)
        sid_to_mat[sid] = sec_mat
        sid_to_sty[sid] = sec_type
        thk_key = (round(float(sec_thk), 6)
                   if sec_thk is not None and np.isfinite(sec_thk) else None)
        combo_key = (sec_type, thk_key)
        pid_to_combo[pid] = combo_key
        combo_info.setdefault(combo_key,
                              {"type": sec_type, "thk": thk_key, "pid": pid})

    for i, ck in enumerate(sorted(
            combo_info, key=lambda c: (c[0], c[1] if c[1] is not None else -1.0))):
        info = combo_info[ck]
        info["label"] = _combo_label(info["type"], info["thk"], info["pid"])
        info["eset"] = "SEC{}_ELEMS".format(i)

    l1_dir = os.path.join(workspace, "l1")
    geom_dir = os.path.join(l1_dir, "geometry")
    sets_dir = os.path.join(l1_dir, "sets")
    mkdirs(geom_dir)
    mkdirs(sets_dir)
    h5_rel = os.path.join("l1", "geometry", inst_safe + ".h5")
    h5_abs = os.path.join(workspace, h5_rel)

    print("  Writing geometry/{}.h5 ...".format(inst_safe))
    t0 = time.time()
    bbox_min_v = node_coords.min(axis=0).tolist()
    bbox_max_v = node_coords.max(axis=0).tolist()
    total_elem_count = sum(len(g["labels"]) for g in etype_groups.values())
    etd_rows = []
    combo_to_labels = {}
    node_to_elem_parts = []

    with h5py.File(h5_abs, "w") as f:
        f.create_dataset("nodes/labels", data=node_labels)
        f.create_dataset("nodes/coords", data=node_coords)
        if section_names:
            str_ds(f, "section_names", section_names)

        for abaqus_name, g in etype_groups.items():
            labels_arr = np.asarray(g["labels"], dtype=np.int32)
            conn_gids = np.asarray(g["conn_gids"], dtype=np.int32)
            pids_arr = np.asarray(g["pids"], dtype=np.int32)
            n_corner = int(g["n_corner"])
            n_faces_et = int(g["n_faces"])
            conn_rows = np.searchsorted(node_labels, conn_gids).astype(np.int32)
            valid = (
                (conn_rows >= 0)
                & (conn_rows < len(node_labels))
                & (node_labels[np.clip(conn_rows, 0, len(node_labels) - 1)] == conn_gids)
            )
            valid_elem = np.all(valid, axis=1)
            if not np.all(valid_elem):
                dropped = int(np.count_nonzero(~valid_elem))
                print("  WARNING: dropped {} {} element(s) with missing GRID".format(
                    dropped, abaqus_name))
                labels_arr = labels_arr[valid_elem]
                conn_rows = conn_rows[valid_elem]
                pids_arr = pids_arr[valid_elem]

            sec_ids = np.array([pid_to_sid.get(int(p), -1) for p in pids_arr],
                               dtype=np.int32)
            face_def = FACE_DEFS.get(abaqus_name, [])
            fei_list, fseq_list, fnc_list = [], [], []
            for ei, row in enumerate(conn_rows):
                for fi, face_local in enumerate(face_def):
                    fei_list.append(ei)
                    fseq_list.append(fi)
                    fnc_list.append([int(row[k]) for k in face_local])

            grp = f.require_group("elements/{}".format(abaqus_name))
            grp.create_dataset("labels", data=labels_arr)
            grp.create_dataset("conn", data=conn_rows)
            grp.create_dataset("section_id", data=sec_ids)
            if fei_list:
                max_fn = max(len(r) for r in fnc_list)
                fnc_padded = np.full((len(fnc_list), max_fn), -1, dtype=np.int32)
                for _i, _r in enumerate(fnc_list):
                    fnc_padded[_i, :len(_r)] = _r
                grp.create_dataset("face_elem_idx",
                                   data=np.asarray(fei_list, dtype=np.int32))
                grp.create_dataset("face_seq",
                                   data=np.asarray(fseq_list, dtype=np.int32))
                grp.create_dataset("face_node_conn", data=fnc_padded)

            mat_arr = np.array(
                [sid_to_mat.get(int(s), "").encode("ascii")[:63] for s in sec_ids],
                dtype="S64")
            sec_arr = np.array(
                [sid_to_sty.get(int(s), "").encode("ascii")[:15] for s in sec_ids],
                dtype="S16")
            grp.create_dataset("material_name", data=mat_arr)
            grp.create_dataset("section_type", data=sec_arr)

            if len(labels_arr):
                node_to_elem_parts.append((
                    conn_rows.reshape(-1).astype(np.int32, copy=False),
                    np.repeat(labels_arr, conn_rows.shape[1]).astype(np.int32, copy=False),
                ))
            for lbl, pid in zip(labels_arr.tolist(), pids_arr.tolist()):
                ck = pid_to_combo.get(int(pid))
                if ck is not None:
                    combo_to_labels.setdefault(ck, []).append(int(lbl))
            etd_rows.append((inst_name, abaqus_name, len(labels_arr), 0,
                             n_corner, n_faces_et))
            print("    {}: {} elem(s)".format(abaqus_name, len(labels_arr)))

        for ck in sorted(combo_info,
                         key=lambda c: (c[0], c[1] if c[1] is not None else -1.0)):
            if ck not in combo_to_labels:
                continue
            info = combo_info[ck]
            sg = f.require_group("sections/{}".format(info["label"]))
            sg.attrs["element_set"] = info["eset"]
            sg.attrs["type"] = info["type"]
            sg.attrs["thickness"] = (info["thk"] if info["thk"] is not None
                                     else float("nan"))
            sg.attrs["material_name"] = ""
            f.create_dataset("instance_sets/element_sets/{}".format(info["eset"]),
                             data=np.asarray(sorted(set(combo_to_labels[ck])),
                                             dtype=np.int32))

        for mid, mat in mat1.items():
            mg = f.require_group("materials/{}".format(mid))
            mg.attrs["type"] = "ISOTROPIC"
            mg.create_dataset("elastic_table",
                              data=np.asarray([[mat.get("e", 0.0),
                                                mat.get("nu", 0.0)]],
                                              dtype=np.float64))

        csr = f.require_group("node_to_elements")
        if node_to_elem_parts:
            pairs_nr_arr = np.concatenate([p[0] for p in node_to_elem_parts])
            pairs_el_arr = np.concatenate([p[1] for p in node_to_elem_parts])
            order = np.argsort(pairs_nr_arr, kind="stable")
            pairs_nr_arr = pairs_nr_arr[order]
            pairs_el_arr = pairs_el_arr[order]
            offsets = np.zeros(N_nodes + 1, dtype=np.int32)
            np.add.at(offsets[1:], pairs_nr_arr, 1)
            np.cumsum(offsets, out=offsets)
            csr.create_dataset("offsets", data=offsets, compression="gzip")
            csr.create_dataset("elem_label_data", data=pairs_el_arr, compression="gzip")
        else:
            csr.create_dataset("offsets", data=np.zeros(N_nodes + 1, dtype=np.int32))
            csr.create_dataset("elem_label_data", data=np.array([], dtype=np.int32))

    print("    done. ({})".format(_fmt_t(time.time() - t0)))
    # Geometric shell domains are derived once in L2 from the shared edge
    # topology. L1 keeps the faithful property/section assignment IDs.

    print("  Writing assembly.h5 ...")
    asm_path = os.path.join(l1_dir, "assembly.h5")
    with h5py.File(asm_path, "w") as f:
        grp = f.require_group("instances/{}".format(inst_name))
        grp.create_dataset("transform", data=np.eye(4, dtype=np.float64))
        grp.create_dataset("part_name", data=part_name.encode("utf-8"))
    with h5py.File(os.path.join(sets_dir, "sets.h5"), "w") as _f:
        pass

    print("  Writing manifest.db ...")
    db_conn = init_manifest(workspace)
    db_conn.execute(
        "INSERT OR REPLACE INTO instances VALUES (?,?,?,?,?,?,?,?)",
        (inst_name, part_name, h5_rel, None,
         N_nodes, total_elem_count,
         json.dumps(bbox_min_v), json.dumps(bbox_max_v)),
    )
    for row in etd_rows:
        db_conn.execute(
            "INSERT OR REPLACE INTO element_type_dist VALUES (?,?,?,?,?,?)",
            row,
        )
    if source_bdf_path:
        db_conn.execute(
            "INSERT OR REPLACE INTO l1_meta (key, value) VALUES ('source_bdf_path', ?)",
            (os.path.abspath(source_bdf_path),),
        )
        db_conn.execute(
            "INSERT OR REPLACE INTO l1_meta (key, value) VALUES ('bdf_fast_path', '1')",
        )
        db_conn.execute(
            "INSERT OR REPLACE INTO l1_meta (key, value) VALUES ('bdf_all_cd_zero', ?)",
            ("1" if parsed.get("all_cd_zero", False) else "0",),
        )
    db_conn.commit()
    db_conn.close()


def _try_fast_pack(bdf_path, workspace, inst_name):
    candidate, reason = _fast_bdf_is_candidate(bdf_path)
    if not candidate:
        print("  Fast BDF path: skipped ({})".format(reason))
        return False
    print("  Fast BDF path: scanning ({}) ...".format(reason))
    t0 = time.time()
    parsed, fallback_reason = _scan_fast_bdf(bdf_path)
    if parsed is None:
        if _FAST_BDF_MODE == "force":
            raise RuntimeError("fast BDF path forced but unavailable: {}".format(fallback_reason))
        print("  Fast BDF path: fallback to pyNastran ({})".format(fallback_reason))
        return False
    print("  Fast BDF scan done. ({})".format(_fmt_t(time.time() - t0)))
    _write_fast_bdf_pack(parsed, inst_name, workspace, source_bdf_path=bdf_path)
    return True



def pack(bdf_path, workspace):
    from src.l1.bdf_read import read_bdf_safe
    t_total = time.time()
    bdf_basename = os.path.basename(bdf_path)
    inst_name = os.path.splitext(bdf_basename)[0].upper()
    print('BDF pack: {} → instance \'{}\''.format(bdf_basename, inst_name))
    if _try_fast_pack(bdf_path, workspace, inst_name):
        print('BDF pack complete. ({} total)'.format(_fmt_t(time.time() - t_total)))
        return
    print('  Reading BDF ...')
    t0 = time.time()
    model = read_bdf_safe(bdf_path, xref=True)
    print('  Read done. ({})'.format(_fmt_t(time.time() - t0)))
    _pack_model(model, inst_name, workspace, source_bdf_path=bdf_path)
    print('BDF pack complete. ({} total)'.format(_fmt_t(time.time() - t_total)))


def main():
    args      = parse_args()
    bdf_path  = os.path.abspath(args.bdf)
    workspace = os.path.abspath(args.workspace)
    if not os.path.exists(bdf_path):
        print('ERROR: BDF file not found: {}'.format(bdf_path), file=sys.stderr)
        sys.exit(1)
    mkdirs(workspace)
    pack(bdf_path, workspace)


if __name__ == '__main__':
    main()
