"""试验模态 Excel：逐测点长表，或坐标表与按激励方向分组的振型宽表。"""
import math
import re
from contextlib import contextmanager
from pathlib import Path

from src.l3.core.errors import ValidationError


# 模板变化时，在这里补充列名，或调整 _read_rows 输出的行布局。
ALIASES = {
    "mode_no": ("阶次", "模态阶次", "modal_number"),
    "frequency": ("频率", "频率(hz)", "frequency_hz"),
    "damping": ("阻尼比", "阻尼"),
    "nid": ("测点编号", "节点编号", "测点号", "节点号", "node_id"),
    **{axis: (f"{axis}坐标",) for axis in "xyz"},
    **{f"u{axis}": (f"re_u{axis}", f"u{axis}实部") for axis in "xyz"},
    **{f"im_u{axis}": (f"u{axis}虚部",) for axis in "xyz"},
}
REQUIRED = ("mode_no", "frequency", "nid", "x", "y", "z", "ux", "uy", "uz")
IMAG = ("im_ux", "im_uy", "im_uz")


@contextmanager
def _read_sheets(path):
    if Path(path).suffix.lower() == ".xls":
        import xlrd
        book = xlrd.open_workbook(path, on_demand=True)
        try:
            yield {sheet.name: map(sheet.row_values, range(sheet.nrows)) for sheet in book.sheets()}
        finally:
            book.release_resources()
    else:
        from openpyxl import load_workbook
        book = load_workbook(path, read_only=True, data_only=True)
        try:
            yield {sheet.title: sheet.values for sheet in book.worksheets}
        finally:
            book.close()


def _columns(header):
    names = {name: key for key, aliases in ALIASES.items() for name in (key, *aliases)}
    columns = {}
    for index, value in enumerate(header):
        key = names.get(str(value).strip().lower())
        if key:
            if key in columns:
                raise ValidationError(f"Excel 表头重复列 {key}")
            columns[key] = index
    missing = [key for key in REQUIRED if key not in columns]
    if missing:
        raise ValidationError(f"Excel 缺少必填列 {', '.join(missing)}")
    if any(key in columns for key in IMAG) and not all(key in columns for key in IMAG):
        raise ValidationError("复振型需同时提供 im_ux、im_uy、im_uz")
    return columns


def _number(value, key, line):
    try:
        number = float(value)
    except (TypeError, ValueError, OverflowError):
        number = math.nan
    if isinstance(value, bool) or not math.isfinite(number):
        raise ValidationError(f"Excel 第 {line} 行 {key} 需要有效数字")
    if key in ("mode_no", "nid"):
        if not number.is_integer() or number <= 0:
            raise ValidationError(f"Excel 第 {line} 行 {key} 需要正整数")
        return int(number)
    if key == "frequency" and number < 0:
        raise ValidationError(f"Excel 第 {line} 行频率不能为负数")
    return number


def _parse_rows(rows, *, nodes=None, modes=None):
    columns = _columns(next(rows, ()))
    is_real = "im_ux" not in columns
    nodes = {} if nodes is None else nodes
    modes = {} if modes is None else modes
    for line, row in enumerate(rows, 2):
        if all(value is None or value == "" for value in row):
            continue
        data = {}
        for key, index in columns.items():
            value = row[index] if index < len(row) else None
            if key == "damping" and value in (None, ""):
                continue
            data[key] = _number(value, key, line)

        nid, mode_no = data["nid"], data["mode_no"]
        node = {"nid": nid, "ics": 0, "ocs": 0, **{k: data[k] for k in "xyz"}}
        if nodes.setdefault(nid, node) != node:
            raise ValidationError(f"Excel 第 {line} 行测点 {nid} 坐标不一致")

        frequency, damping = data["frequency"], data.get("damping", 0.0)
        mode = modes.setdefault(mode_no, {
            "modal_number": mode_no, "analysis_type": 2 if is_real else 3,
            "frequency": frequency, "damping": damping, "displacements": {},
        })
        if (mode["frequency"], mode["damping"]) != (frequency, damping):
            raise ValidationError(f"Excel 第 {line} 行第 {mode_no} 阶频率或阻尼比不一致")
        if nid in mode["displacements"]:
            raise ValidationError(f"Excel 第 {line} 行第 {mode_no} 阶测点 {nid} 重复")
        mode["displacements"][nid] = {
            "real": tuple(data[k] for k in ("ux", "uy", "uz")),
            "imag": (0., 0., 0.) if is_real else tuple(data[k] for k in IMAG),
        }

    if not modes:
        raise ValidationError("Excel 没有模态数据")
    return list(nodes.values()), [], list(modes.values()), {"is_static": False, "is_real": is_real}


def _component(value, phase, kind, location):
    angle = phase % 360
    if kind == 'real':
        if angle not in (0, 180) or (value and (value < 0) != (angle == 180)):
            raise ValidationError(f'{location} Real 为带符号实部，符号与相位不一致或不是实模态')
        return value, 0.0
    if value < 0:
        raise ValidationError(f'{location} 幅值不能为负')
    if angle in (0, 180):
        return (value if angle == 0 else -value), 0.0
    radians = math.radians(angle)
    return (0.0 if angle in (90, 270) else value * math.cos(radians)), value * math.sin(radians)


def _read_block(rows, start, nodes, direction):
    label = f'{direction} 表第 {start + 1} 列'
    header = rows[0]
    phase_header = re.fullmatch(r'(.+?)\s*Hz\s+Phase', str(header[start+1]).strip(), re.I)
    value_header = re.fullmatch(r'Mode\s+\d+\s+(Real|Magnitude|Amplitude)', str(header[start+2]).strip(), re.I)
    if not phase_header or not value_header:
        raise ValidationError(f'{label} 需要频率 Hz Phase 和 Mode 1 Real 或 Magnitude 表头')
    frequency = _number(phase_header[1], 'frequency', 1)
    shapes = {}
    seen = set()
    for line, row in enumerate(rows[1:], 2):
        cells = row[start:start+3]
        if all(value in (None, '') for value in cells):
            continue
        location = f'{label} 第 {line} 行'
        dof = re.fullmatch(r'(\d+)\s*:\s*([+-]?)\s*([XYZ])', str(cells[0]).strip(), re.I)
        if not dof or len(cells) != 3:
            raise ValidationError(f'{location} 自由度格式应为 1:+X')
        nid, axis = int(dof[1]), 'XYZ'.index(dof[3].upper())
        if nid not in nodes or (nid, axis) in seen:
            raise ValidationError(f'{location} 测点没有坐标或自由度重复：{cells[0]}')
        seen.add((nid, axis))
        phase = _number(cells[1], f'{label} 相位', line)
        value = _number(cells[2], f'{label} 振型', line)
        real, imag = _component(value, phase, value_header[1].lower(), location)
        sign = -1 if dof[2] == '-' else 1
        shape = shapes.setdefault(nid, {'real': [0.] * 3, 'imag': [0.] * 3})
        shape['real'][axis], shape['imag'][axis] = sign * real, sign * imag
    if not shapes or len(seen) != 3 * len(shapes):
        raise ValidationError(f'{label} 每个响应测点必须包含 X、Y、Z 三个分量')
    complex_mode = any(any(shape['imag']) for shape in shapes.values())
    return {'frequency': frequency, 'damping': 0.,
            'analysis_type': 3 if complex_mode else 2, 'displacements': shapes}


def _parse_direction_sheets(sheets, coordinate_name):
    rows = sheets[coordinate_name]
    names = {name: key for key in ('nid', 'x', 'y', 'z') for name in (key, *ALIASES[key])}
    header = [names.get(str(value).strip().lower()) for value in next(rows, ())]
    if any(header.count(key) != 1 for key in ('nid', 'x', 'y', 'z')):
        raise ValidationError('坐标表必须包含测点编号、X、Y、Z')
    nodes, blocks = {}, []
    for line, row in enumerate(rows, 2):
        if all(value in (None, '') for value in row):
            continue
        node = {key: _number(row[index] if index < len(row) else None, key, line)
                for index, key in enumerate(header) if key}
        if node['nid'] in nodes:
            raise ValidationError(f'坐标表第 {line} 行测点重复')
        nodes[node['nid']] = dict(node, ics=0, ocs=0)
    for title, source in sheets.items():
        direction = title.strip().upper()
        if title == coordinate_name or direction == '内部':
            continue
        rows = list(source)
        if not rows or not any(value not in (None, '') for row in rows for value in row):
            continue
        starts = [index for index, value in enumerate(rows[0])
                  if re.fullmatch(r'Response\s+DOF', str(value).strip(), re.I)]
        if not starts and direction not in ('Y', 'Z', 'NZ', 'X'):
            continue
        if not starts or starts[-1] + 2 >= len(rows[0]):
            raise ValidationError(f'{title} 表缺少完整的 Response DOF 数据组')
        for start in starts:
            blocks.append((_read_block(rows, start, nodes, direction), direction))
    if not blocks:
        raise ValidationError('Excel 没有找到 Response DOF 振型数据')
    blocks.sort(key=lambda block: block[0]['frequency'])
    modes, directions = [], {}
    for number, (mode, direction) in enumerate(blocks, 1):
        mode['modal_number'] = number
        modes.append(mode)
        directions[str(number)] = direction
    return list(nodes.values()), [], modes, {'is_static': False, 'mode_directions': directions,
                                            'is_real': all(mode['analysis_type'] == 2 for mode in modes)}


def parse_excel_modal_file(file_path):
    try:
        with _read_sheets(file_path) as sheets:
            nodes, modes = {}, {}
            coordinate_name = next((name for name in sheets if name.strip() == '坐标'), None)
            if coordinate_name and any(name.strip().upper() in ('Y', 'Z', 'NZ', 'X') for name in sheets):
                return _parse_direction_sheets(sheets, coordinate_name)
            for sheet_rows in sheets.values():
                rows = list(sheet_rows)
                if not rows or not any(value not in (None, "") for value in rows[0]):
                    continue
                try:
                    sheet_nodes, _, sheet_modes, _ = _parse_rows(iter(rows), nodes={}, modes={})
                except ValidationError as exc:
                    if "缺少必填列" in str(exc):
                        continue
                    raise
                for node in sheet_nodes:
                    if node["nid"] in nodes and nodes[node["nid"]] != node:
                        raise ValidationError(f"Excel 测点 {node['nid']} 坐标不一致")
                    nodes[node["nid"]] = node
                for mode in sheet_modes:
                    if mode["modal_number"] in modes:
                        raise ValidationError(f"Excel 第 {mode['modal_number']} 阶重复")
                    modes[mode["modal_number"]] = mode
            if not modes:
                raise ValidationError("Excel 没有可识别的模态数据工作表")
            is_real = all(all(v == 0 for d in m["displacements"].values() for v in d["imag"]) for m in modes.values())
            return list(nodes.values()), [], list(modes.values()), {"is_static": False, "is_real": is_real}
    except (ValidationError, ImportError):
        raise
    except Exception as exc:
        raise ValidationError("无法读取 Excel，请检查文件格式") from exc


