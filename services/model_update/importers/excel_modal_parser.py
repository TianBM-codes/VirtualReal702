"""试验模态 Excel 适配层。首张表每行对应一个 (阶次, 测点)，频率单位为 Hz。"""
import math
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
            yield [iter(sheet.row_values(i) for i in range(sheet.nrows)) for sheet in
                   (book.sheet_by_index(i) for i in range(book.nsheets))]
        finally:
            book.release_resources()
    else:
        from openpyxl import load_workbook
        book = load_workbook(path, read_only=True, data_only=True)
        try:
            yield [sheet.values for sheet in book.worksheets]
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


def parse_excel_modal_file(file_path):
    try:
        with _read_sheets(file_path) as sheets:
            nodes, modes = {}, {}
            for sheet_rows in sheets:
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


