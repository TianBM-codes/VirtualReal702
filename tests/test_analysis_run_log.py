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
