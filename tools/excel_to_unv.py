"""使用项目 Python 环境和数据库配置，无需启动 Web 服务。

python tools/excel_to_unv.py data.xlsx
python tools/excel_to_unv.py data.xlsx --project-id 123 --file-id 456 --apply
python tools/excel_to_unv.py data.xlsx --project-id 123 --apply --db-only

每行一个阶次和测点：mode_no,frequency,nid,x,y,z,ux,uy,uz。
可选 damping（阻尼比）、im_ux,im_uy,im_uz。复模态频率按阻尼频率 Hz 处理。
"""

import argparse
import math
from pathlib import Path
import shutil
import sys
from tempfile import TemporaryDirectory

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from services.model_update.importers.excel_modal_parser import parse_excel_modal_file


def modal_dataset(mode):
    import numpy as np

    shapes = mode['displacements']
    values = np.array([shape['real'] for shape in shapes.values()])
    dataset = {
        'type': 55, 'analysis_type': mode['analysis_type'], 'data_ch': 3,
        'spec_data_type': 8, 'load_case': 1, 'mode_n': mode['modal_number'],
        'node_nums': list(shapes),
    }
    frequency, damping = mode['frequency'], mode['damping']
    if mode['analysis_type'] == 3:
        if not 0 <= damping < 1:
            raise ValueError('复模态导出要求阻尼比在 [0, 1) 内')
        omega = math.tau * frequency
        decay = -omega * damping / math.sqrt(1 - damping**2)
        if not math.isfinite(decay):
            raise ValueError('复模态特征值超出范围')
        dataset['eig'] = complex(decay, omega)
        values = values + 1j * np.array([shape['imag'] for shape in shapes.values()])
    else:
        dataset.update(freq=frequency, modal_damp_vis=damping)
    dataset['r1'], dataset['r2'], dataset['r3'] = values.T
    return dataset


def write_unv(output, nodes, modes):
    import pyuff

    if output.exists():
        raise FileExistsError(f'文件已存在，请用 -o 指定其他文件：{output}')
    if any(node['nid'] >= 10**9 for node in nodes) or any(mode['modal_number'] >= 10**9 for mode in modes):
        raise ValueError('节点编号和阶次最多支持 9 位，以保留 UNV 字段分隔空格')
    geometry = {
        'type': 2411, 'node_nums': [node['nid'] for node in nodes],
        'def_cs': [node['ics'] for node in nodes],
        'disp_cs': [node['ocs'] for node in nodes], 'color': [1] * len(nodes),
        **{axis: [node[axis] for node in nodes] for axis in 'xyz'},
    }
    with TemporaryDirectory() as scratch:
        temporary = Path(scratch) / 'modal.unv'
        writer = pyuff.UFF(str(temporary))
        writer.write_sets(geometry)
        for mode in modes:
            writer.write_sets(modal_dataset(mode))
        with temporary.open('rb') as source, output.open('xb') as destination:
            shutil.copyfileobj(source, destination)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('excel', type=Path)
    parser.add_argument('-o', '--output', type=Path, help='默认生成同名 .unv，不覆盖已有文件')
    parser.add_argument('--project-id', type=int)
    parser.add_argument('--file-id', type=int, help='默认使用项目 ID')
    parser.add_argument('--apply', action='store_true', help='直接从 Excel 写入数据库')
    parser.add_argument('--db-only', action='store_true', help='只入库，不生成 UNV')
    parser.add_argument('--replace', action='store_true', help='入库前清空该项目原有 UNV 和测点数据')
    args = parser.parse_args()
    if not args.excel.is_file() or args.excel.suffix.lower() not in ('.xlsx', '.xls'):
        parser.error('请指定已有的 .xlsx 或 .xls 文件')
    if args.apply and (not args.project_id or args.project_id < 1):
        parser.error('--apply 需要正整数 --project-id')
    if not args.apply and (args.replace or args.db_only or args.project_id is not None or args.file_id is not None):
        parser.error('数据库参数需配合 --apply 使用')
    if args.file_id is not None and args.file_id < 1:
        parser.error('--file-id 必须为正整数')
    if args.db_only and args.output:
        parser.error('--db-only 不能指定输出文件')
    output = args.output or args.excel.with_suffix('.unv')
    if output.suffix.lower() != '.unv':
        parser.error('输出文件扩展名必须为 .unv')

    if not args.db_only:
        nodes, _, modes, _ = parse_excel_modal_file(args.excel)
        write_unv(output, nodes, modes)
        print(f'已生成 {output}，{len(nodes)} 个测点，{len(modes)} 阶模态')

    if args.apply:
        from services.model_update.importers.unv_service import import_unv_data

        result = import_unv_data(str(args.excel), args.project_id, args.file_id,
                                 clear_before_insert=args.replace)
        print(f"项目 {args.project_id} 已入库：{result['test_node_count']} 个测点，"
              f"{result['test_mode_count']} 阶模态")


if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        sys.exit(f'执行失败：{exc}')
