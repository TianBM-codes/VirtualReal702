"""python excel_to_mysql.py data.xlsx 123 [文件ID]；依赖 openpyxl、pymysql。"""
import json
import math
import sys
from getpass import getpass
from openpyxl import load_workbook

DB = dict(host='127.0.0.1', port=3306, user='用户名', database='数据库名')
ALIASES = dict(zip('阶次 频率 测点编号 x坐标 y坐标 z坐标 阻尼比'.split(),
                   'mode_no frequency nid x y z damping'.split()))
REQUIRED = 'mode_no frequency nid x y z ux uy uz'.split()
IMAG = ['im_ux', 'im_uy', 'im_uz']


def read_excel(path):
    book = load_workbook(path, read_only=True, data_only=True)
    nodes, modes = {}, {}
    try:
        for sheet in book:
            rows = sheet.values
            names = [str(value).strip().lower() for value in next(rows, ())]
            keys = [ALIASES.get(name, name) for name in names]
            if not {'mode_no', 'nid'}.intersection(keys):
                continue
            cols = REQUIRED + (IMAG if set(IMAG).intersection(keys) else [])
            if any(keys.count(key) != 1 for key in cols) or keys.count('damping') > 1:
                raise ValueError(f'{sheet.title} 表头缺列或重复，请检查 {cols}')
            for line, row in enumerate(rows, 2):
                if all(value in (None, '') for value in row):
                    continue
                raw = dict(zip(keys, row))
                location = f'{sheet.title} 第 {line} 行'
                try:
                    data = {key: float(raw[key]) for key in cols}
                    data['damping'] = float(raw.get('damping') or 0)
                except (TypeError, ValueError, KeyError) as exc:
                    raise ValueError(f'{location} 缺值或不是数字') from exc
                if not all(map(math.isfinite, data.values())) or data['frequency'] < 0:
                    raise ValueError(f'{location} 数值无效')
                if any(data[key] <= 0 or not data[key].is_integer() for key in ('nid', 'mode_no')):
                    raise ValueError(f'{location} 测点和阶次必须是正整数')
                nid, mode = int(data['nid']), int(data['mode_no'])
                xyz = tuple(data[axis] for axis in 'xyz')
                params = (data['frequency'], data['damping'])
                previous, shapes = modes.setdefault(mode, (params, {}))
                if nodes.setdefault(nid, xyz) != xyz or previous != params or nid in shapes:
                    raise ValueError(f'{location} 测点重复或坐标、频率、阻尼不一致')
                shapes[nid] = dict(real=[data['u'+axis] for axis in 'xyz'],
                                   imag=[data.get(key, 0.) for key in IMAG])
    finally:
        book.close()
    if not modes:
        raise ValueError('没有可导入的模态数据')
    return nodes, modes


def insert(cur, pid, fid, nodes, modes):
    run = cur.execute
    run('SELECT project_id FROM t_mt_work_condition_project WHERE project_id=%s FOR UPDATE', (pid,))
    if not cur.fetchone():
        raise ValueError('项目不存在')
    run('SELECT 1 FROM t_mt_py_test_node WHERE pid=%s UNION ALL '
        'SELECT 1 FROM t_mt_measuring_point_info WHERE project_id=%s UNION ALL '
        'SELECT 1 FROM t_mt_py_test_modal_frequency WHERE pid=%s LIMIT 1', (pid, pid, pid))
    if cur.fetchone():
        raise ValueError('项目已有测点或试验数据，停止导入')
    for nid, xyz in nodes.items():
        run('INSERT INTO t_mt_py_test_node(nid,pid,fid,ics,ocs,x,y,z,origin_x,origin_y,origin_z) '
            'VALUES(%s,%s,%s,0,0,%s,%s,%s,%s,%s,%s)', (nid, pid, fid, *xyz, *xyz))
        run('INSERT INTO t_mt_measuring_point_info(measuring_point_name,project_id,sensor_type_id,'
            'x_position,y_position,z_position,x_position_ori,y_position_ori,z_position_ori,data_source) '
            'VALUES(%s,%s,21,%s,%s,%s,%s,%s,%s,%s)', (f'WY_PENDING_{nid}', pid, *xyz, *xyz, 'LOCAL'))
        point = cur.lastrowid
        run('UPDATE t_mt_measuring_point_info SET measuring_point_name=%s WHERE id=%s', (f'WY{point}', point))
    complex_data = any(any(shape['imag']) for _, shapes in modes.values() for shape in shapes.values())
    for mode, (params, shapes) in modes.items():
        run('INSERT INTO t_mt_py_test_modal_frequency(mode_no,pid,fid,frequency,damping) '
            'VALUES(%s,%s,%s,%s,%s)', (mode, pid, fid, *params))
        run('INSERT INTO t_mt_py_test_modal_shape(mode_no,pid,modal_shape) VALUES(%s,%s,%s)',
            (mode, pid, json.dumps(shapes)))
        if complex_data:
            cur.executemany('INSERT INTO t_mt_py_test_modal_shape_imag(mode_no,pid,point,re_ux,re_uy,re_uz,'
                            'im_ux,im_uy,im_uz) VALUES(%s,%s,%s,%s,%s,%s,%s,%s,%s)',
                            [(mode, pid, nid, *shape['real'], *shape['imag']) for nid, shape in shapes.items()])
        else:
            cur.executemany('INSERT INTO t_mt_py_test_modal_shape_real(mode_no,pid,point,ux,uy,uz) '
                            'VALUES(%s,%s,%s,%s,%s,%s)',
                            [(mode, pid, nid, *shape['real']) for nid, shape in shapes.items()])
    dims = [max(axis)-min(axis) for axis in zip(*nodes.values())]
    extra = json.dumps(dict(test_data_mode='modal_unv', test_data_source='excel'))
    run("INSERT INTO t_mt_py_project_config(pid,test_model_x,test_model_y,test_model_z,coefficients_json,extra_json) "
        "VALUES(%s,%s,%s,%s,'{}',%s) ON DUPLICATE KEY UPDATE test_model_x=%s,test_model_y=%s,test_model_z=%s,"
        "extra_json=JSON_MERGE_PATCH(COALESCE(extra_json,'{}'),%s)", (pid, *dims, extra, *dims, extra))
    run('UPDATE t_mt_work_condition_project SET test_modal_data_type=%s,test_data_status=1 WHERE project_id=%s',
        ('IMAG' if complex_data else 'REAL', pid))


if __name__ == '__main__':
    import pymysql
    if len(sys.argv) not in (3, 4):
        sys.exit(__doc__)
    project = int(sys.argv[2])
    file_id = int(sys.argv[3]) if len(sys.argv) == 4 else project
    if min(project, file_id) <= 0:
        sys.exit('项目和文件 ID 必须为正整数')
    points, results = read_excel(sys.argv[1])
    print(f'项目 {project}：{len(points)} 个测点，{len(results)} 阶模态')
    conn = pymysql.connect(**DB, password=getpass('MySQL 密码：'), autocommit=False)
    try:
        with conn.cursor() as cursor:
            insert(cursor, project, file_id, points, results)
        conn.commit()
        print('导入完成')
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()
