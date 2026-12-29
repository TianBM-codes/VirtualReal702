from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import threading

import pytest

from src.analysis_run_log import analysis_logged, write_analysis_log


def test_runs_keep_separate_logs_and_nested_stages(tmp_path):
    @analysis_logged('sensitivity')
    def inner(*, output_dir):
        write_analysis_log('inner output', 'extract')
        return {}

    @analysis_logged('sensitivity')
    def run(*, output_dir):
        inner(output_dir=output_dir)
        return {}

    first = run(output_dir=tmp_path)
    second = run(output_dir=tmp_path)
    assert first['analysis_log_path'] != second['analysis_log_path']
    assert len(list(tmp_path.glob('logs/*/analysis.log'))) == 2
    content = Path(first['analysis_log_path']).read_text()
    assert 'inner output' in content and '[complete]' in content


def test_failure_is_persisted_before_exception_returns(tmp_path):
    @analysis_logged('bayesian')
    def run(*, output_dir):
        write_analysis_log('iteration 3', 'iteration')
        # Already readable while the operation is still running.
        assert 'iteration 3' in next(tmp_path.glob('logs/*/analysis.log')).read_text()
        raise RuntimeError('solver crashed')

    with pytest.raises(RuntimeError, match='solver crashed'):
        run(output_dir=tmp_path)
    content = next(tmp_path.glob('logs/*/analysis.log')).read_text()
    assert 'Traceback' in content and 'solver crashed' in content
    assert '[complete]' not in content


def test_concurrent_runs_do_not_mix_output(tmp_path):
    barrier = threading.Barrier(2)

    @analysis_logged('sensitivity')
    def run(*, output_dir, marker):
        barrier.wait(timeout=5)
        write_analysis_log(marker)
        return {}

    with ThreadPoolExecutor(2) as pool:
        futures = [pool.submit(run, output_dir=tmp_path, marker=marker)
                   for marker in ('only_first', 'only_second')]
        results = [future.result() for future in futures]
    texts = [Path(result['analysis_log_path']).read_text() for result in results]
    assert 'only_first' in texts[0] and 'only_second' not in texts[0]
    assert 'only_second' in texts[1] and 'only_first' not in texts[1]


def _stage_records(path, status='stage_complete'):
    import json

    records = []
    for line in Path(path).read_text(encoding='utf-8').splitlines():
        marker = f'[{status}] '
        if marker in line:
            records.append(json.loads(line.split(marker, 1)[1]))
    return records


def test_nested_stages_record_duration_and_parent(tmp_path, monkeypatch):
    from itertools import count
    from src import analysis_run_log as logs

    ticks = count()
    monkeypatch.setattr(logs.time, 'perf_counter', lambda: float(next(ticks)))

    @logs.analysis_timed
    def extract(*, iteration):
        write_analysis_log('extracting results')

    @analysis_logged('sensitivity')
    def run(*, output_dir):
        extract(iteration=2)
        return {}

    result = run(output_dir=tmp_path)
    records = {r['operation']: r for r in _stage_records(result['analysis_log_path'])}
    child, parent = records['extract'], records['run']
    assert child['parent_stage_id'] == parent['stage_id']
    assert parent['parent_stage_id'] is None
    assert child['iteration'] == 2
    assert child['elapsed_seconds'] > 0
    assert parent['elapsed_seconds'] >= child['elapsed_seconds']
    assert child['started_at'] and child['finished_at']


def test_project_log_uses_real_workspace_instead_of_output_dir(monkeypatch, tmp_path):
    from services.model_update.analysis import project_path_service

    workspace = tmp_path / 'real-project'
    external_output = tmp_path / 'separate-output'
    monkeypatch.setattr(project_path_service, 'resolve_project_workspace', lambda pid: str(workspace))

    @analysis_logged('sensitivity')
    def run(*, project_id, output_dir):
        return {}

    result = run(project_id=42, output_dir=external_output)
    assert Path(result['analysis_log_path']).is_relative_to(workspace / 'logs' / 'sensitivity')
    assert not external_output.exists()
    assert (workspace / 'logs/summary.log').is_file()


def test_project_summary_tracks_runs_and_links_details(tmp_path):
    @analysis_logged('model_precompute', workspace_arg='workspace')
    def nested(workspace):
        write_analysis_log('详细信息')

    @analysis_logged('model_parse', workspace_arg='workspace')
    def parse(workspace, source_path):
        nested(workspace)
        write_analysis_log('实例=42', 'model_stats')
        if source_path == 'bad.inp':
            raise ValueError('invalid\ninput')
        return source_path != 'failed.inp'

    assert parse(tmp_path, 'ok.inp')
    assert not parse(tmp_path, 'failed.inp')
    with pytest.raises(ValueError):
        parse(tmp_path, 'bad.inp')
    root = tmp_path / 'logs'
    summary = (root / 'summary.log').read_text(encoding='utf-8')
    assert summary.count('[开始]') == 3 and summary.count('[完成]') == 1
    assert summary.count('[失败]') == 2 and summary.count('耗时=') == 3
    assert '实例=42' in summary and 'ValueError: invalid input' in summary
    assert '详细信息' not in summary and 'Traceback' not in summary
    details = list(root.glob('model_parse/*/analysis.log'))
    assert len(details) == 3
    assert all(path.relative_to(root).as_posix() in summary for path in details)


def test_failed_stage_keeps_elapsed_time_and_resets_context(tmp_path):
    from src import analysis_run_log as logs

    @analysis_logged('sensitivity')
    def run(*, output_dir):
        raise ValueError('bad model')

    with pytest.raises(ValueError, match='bad model'):
        run(output_dir=tmp_path)
    path = next(tmp_path.glob('logs/*/analysis.log'))
    failed = _stage_records(path, 'stage_failed')[0]
    assert failed['elapsed_seconds'] >= 0
    assert failed['exception_type'] == 'ValueError'
    assert failed['error'] == 'bad model'
    assert logs.analysis_log_directory() is None
    assert logs._stage.get() is None


def test_runner_saves_parse_and_subprocess_timings_in_workspace(monkeypatch, tmp_path):
    from types import SimpleNamespace
    from src import job_runner

    monkeypatch.setattr(job_runner, '_log_job', lambda *a, **k: None)
    monkeypatch.setattr(job_runner.subprocess, 'Popen', lambda *a, **k: SimpleNamespace(
        stdout=iter(['parse completed\n']), wait=lambda: None, returncode=0,
    ))

    def parse(project_id, source_path, workspace):
        rc, _ = job_runner._run_streaming(['fake-parser', source_path], project_id, 'inp_pack')
        return rc == 0

    monkeypatch.setattr(job_runner, '_run_geom_project', parse)
    assert job_runner._run_project('42', 'model.inp', 'inp', str(tmp_path)) is True
    path = next(tmp_path.glob('logs/model_parse/*/analysis.log'))
    records = _stage_records(path)
    command = next(r for r in records if r['operation'] == '_run_streaming')
    assert command['label'] == 'inp_pack'
    assert command['returncode'] == 0
    assert command['cmd'] == ['fake-parser', 'model.inp']
    assert command['elapsed_seconds'] >= 0


@pytest.mark.parametrize('returncode', [0, 3])
def test_solver_keeps_stdout_stderr_and_timing(tmp_path, returncode):
    import sys
    from services.model_update.analysis.solver_service import _run_local_solver

    @analysis_logged('solver')
    def solve(*, output_dir):
        return _run_local_solver(
            command=[sys.executable, '-c', f'import sys; print("solver output"); sys.exit({returncode})'],
            workdir=output_dir, artifact_stem='model', artifact_suffixes=('.odb',),
        )

    result = solve(output_dir=tmp_path)
    assert result['returncode'] == returncode
    assert Path(result['stdout_log_path']).parent == Path(result['analysis_log_path']).parent
    assert 'solver output' in Path(result['stdout_log_path']).read_text()
    status = 'stage_failed' if returncode else 'stage_complete'
    records = _stage_records(result['analysis_log_path'], status)
    assert any(r['operation'] == '_run_local_solver' and r['elapsed_seconds'] >= 0 for r in records)


def test_false_result_is_logged_as_failure(tmp_path):
    @analysis_logged('model_parse', workspace_arg='workspace')
    def parse(*, workspace):
        return False

    assert parse(workspace=tmp_path) is False
    path = next(tmp_path.glob('logs/model_parse/*/analysis.log'))
    assert len(_stage_records(path, 'stage_failed')) == 1
    assert '[complete]' not in path.read_text()


def test_caught_exception_traceback_is_preserved(tmp_path):
    import logging

    @analysis_logged('model_parse')
    def parse(*, output_dir):
        try:
            raise RuntimeError('parser failed internally')
        except RuntimeError:
            logging.getLogger(__name__).exception('Parsing failed')
        return False

    parse(output_dir=tmp_path)
    text = next(tmp_path.glob('logs/*/analysis.log')).read_text()
    assert 'Traceback' in text and 'parser failed internally' in text


@pytest.mark.parametrize('embedded', [False, True])
def test_failed_odb_job_not_logged_as_success(tmp_path, monkeypatch, embedded):
    from src import job_runner
    from src.l3.infra.runner_thread import EmbeddedRunner

    runner = EmbeddedRunner('', str(tmp_path)) if embedded else job_runner
    monkeypatch.setattr(runner, '_run_l1', lambda *args: True)
    monkeypatch.setattr(runner, '_run_l2', lambda *args: False)
    assert not runner._run_job('42', 'model.odb', str(tmp_path))
    summary = (tmp_path / 'logs/summary.log').read_text(encoding='utf-8')
    assert '[失败]' in summary and '[完成]' not in summary


def test_embedded_odb_logs_separate_default_and_appended_results(tmp_path, monkeypatch):
    import sqlite3
    import h5py
    from src.l1.manifest_schema import MANIFEST_SCHEMA
    from src.l3.infra.runner_thread import EmbeddedRunner

    with h5py.File(tmp_path / 'mesh.h5', 'w') as geometry:
        geometry.create_group('materials/Steel')
        geometry.create_dataset('section_names', data=[b'Shell'])
    with sqlite3.connect(tmp_path / 'manifest.db') as conn:
        conn.executescript(MANIFEST_SCHEMA)
        conn.executescript('''
            INSERT INTO instances(instance_name, part_name, geom_path, node_count, elem_count)
                VALUES ('A','P','mesh.h5',4,1);
            INSERT INTO steps(result_group, step_name) VALUES (NULL,'Load'), ('extra','Load');
            INSERT INTO frames(result_group, step_name, frame_idx)
                VALUES (NULL,'Load',0), ('extra','Load',0), ('extra','Load',1);
            INSERT INTO result_files(result_group, step_name, field_name)
                VALUES (NULL,'Load','U'), ('extra','Load','U'), ('extra','Load','S');
        ''')
    runner = EmbeddedRunner('', str(tmp_path))
    monkeypatch.setattr(runner, '_run_streaming', lambda *args: (0, ''))
    monkeypatch.setattr(runner, '_run_project_l2_staged', lambda *args, **kwargs: True)
    monkeypatch.setattr(runner, '_adopt_odb_default_results', lambda *args: None)
    monkeypatch.setattr(runner, '_update_project_geom_status', lambda *args: None)
    monkeypatch.setattr(runner, '_update_result_group_status', lambda *args: None)
    monkeypatch.setattr(runner, '_verify_consistency', lambda *args: (True, ''))
    assert runner._run_project('42', 'model.odb', 'odb', str(tmp_path))
    assert runner._run_result_group('42', 'extra', 'more.odb', '{}', str(tmp_path))
    summary = (tmp_path / 'logs/summary.log').read_text(encoding='utf-8')
    assert '材料=1 截面名称=1' in summary
    assert '结果组=默认 分析步=1 帧=1 字段=1' in summary
    assert '结果组=extra 分析步=1 帧=2 字段=2' in summary
    assert 'model_parse/' in summary and 'result_parse/' in summary


def test_project_inp_counts_definitions_and_instance_memberships(tmp_path, monkeypatch):
    from src import job_runner

    source = tmp_path / 'model.inp'
    source.write_text('''*Part, name=P
*Node
1,0,0,0
2,1,0,0
3,0,1,0
4,0,0,1
*Element, type=C3D4
1,1,2,3,4
*Elset, elset=Hidden, internal
1
*Elset, elset=Visible
1
*Solid Section, elset=Hidden, material=Steel
1.,
*End Part
*Assembly, name=A
*Instance, name=A1, part=P
*End Instance
*Instance, name=A2, part=P
*End Instance
*End Assembly
*Material, name=Steel
*Elastic
210000.,0.3
''', encoding='utf-8')
    monkeypatch.setattr(job_runner, '_log_job', lambda *args, **kwargs: None)
    parse = analysis_logged('model_parse', workspace_arg='workspace')(job_runner._run_l1_inp)
    assert parse('42', str(source), str(tmp_path))
    path = next(tmp_path.glob('logs/model_parse/*/analysis.log'))
    text = path.read_text(encoding='utf-8')
    assert '材料=1 截面属性赋值=1' in text
    assert '实例=2 零件=1 节点=8 单元=2' in text
    assert '单元集=4 内部=2 非内部=2' in text
    assert '累计单元成员数（含重复）=4' in text
    operations = {record['operation'] for record in _stage_records(path)}
    assert {'parse_inp', 'export_l1'} <= operations


def test_solver_timeout_records_elapsed_time_and_output_paths(monkeypatch, tmp_path):
    import subprocess
    from services.model_update.analysis import solver_service

    def timeout(command, **kwargs):
        raise subprocess.TimeoutExpired(command, 1)

    monkeypatch.setattr(solver_service.subprocess, 'run', timeout)

    @analysis_logged('solver')
    def solve(*, output_dir):
        return solver_service._run_local_solver(
            command=['test-solver'], workdir=output_dir,
            artifact_stem='model', artifact_suffixes=('.odb',), timeout_sec=1,
        )

    with pytest.raises(solver_service.ValidationError, match='超时'):
        solve(output_dir=tmp_path)
    path = next(tmp_path.glob('logs/*/analysis.log'))
    records = _stage_records(path, 'stage_failed')
    record = next(r for r in records if r['operation'] == '_run_local_solver')
    assert record['elapsed_seconds'] >= 0
    assert record['exception_type'] == 'ValidationError'
    text = path.read_text(encoding='utf-8')
    assert 'stdout_log' in text and 'stderr_log' in text
