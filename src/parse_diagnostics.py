"""Project-local model statistics without loading mesh or result arrays."""
from contextlib import closing
from pathlib import Path
import sqlite3

from src.analysis_run_log import analysis_log_directory, write_analysis_log


def log_inp_definitions(model):
    scopes = list(model.parts.values())
    if model.assembly is not None:
        scopes.append(model.assembly)
    write_analysis_log(
        f'INP 原始定义：零件={len(model.parts)} 材料={len(model.materials)} '
        f'截面属性赋值={sum(len(scope.sections) for scope in scopes)} '
        f'节点集={sum(len(scope.nsets) for scope in scopes)} '
        f'单元集={sum(len(scope.elsets) for scope in scopes)} '
        f'表面={sum(len(scope.surfaces) for scope in scopes)} 分析步={len(model.steps)}',
        'model_stats')


def _log_geometry_properties(workspace, paths):
    import h5py

    materials = set()
    sections = set()
    for path in paths:
        with h5py.File(workspace / path, 'r') as geometry:
            materials.update(geometry.get('materials', {}).keys())
            if 'section_names' in geometry:
                sections.update(geometry['section_names'].asstr()[:])
    write_analysis_log(f'几何元数据（按名称去重）：材料={len(materials)} 截面/属性={len(sections)}',
                       'model_stats')


def log_model_stats(workspace, source_type, filename):
    root = Path(workspace)
    manifest = root / 'manifest.db'
    if analysis_log_directory() is None or not manifest.is_file():
        return
    try:
        with closing(sqlite3.connect(manifest.resolve().as_uri() + '?mode=ro', uri=True)) as conn:
            instances, parts, nodes, elements = conn.execute(
                'SELECT COUNT(*), COUNT(DISTINCT part_name), SUM(node_count), SUM(elem_count) FROM instances'
            ).fetchone()
            write_analysis_log(
                f'{source_type} {filename} 按实例汇总：实例={instances} 零件={parts} '
                f'节点={nodes or 0} 单元={elements or 0}', 'model_stats')
            columns = {row[1] for row in conn.execute('PRAGMA table_info(element_sets)')}
            internal = 'SUM(is_internal = 1)' if 'is_internal' in columns else 'NULL'
            total, hidden, members, largest = conn.execute(
                f'SELECT COUNT(*), {internal}, SUM(elem_count), MAX(elem_count) FROM element_sets'
            ).fetchone()
            split = '内外部标记不可用' if 'is_internal' not in columns else (
                f'内部={hidden or 0} 非内部={total - (hidden or 0)}')
            node_sets = conn.execute('SELECT COUNT(*) FROM node_sets').fetchone()[0]
            write_analysis_log(
                f'按实例入库：节点集={node_sets} 单元集={total} {split} '
                f'累计单元成员数（含重复）={members or 0} 最大集合成员数={largest or 0}', 'model_stats')
            if source_type != 'INP':
                paths = [row[0] for row in conn.execute(
                    'SELECT DISTINCT geom_path FROM instances WHERE geom_path IS NOT NULL')]
                _log_geometry_properties(root, paths)
    except Exception as exc:
        write_analysis_log(f'模型统计未完成：{exc}', 'diagnostic_warning')
