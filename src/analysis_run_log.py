"""Per-run, context-local persistent diagnostics for analysis workflows."""
from contextvars import ContextVar
from datetime import datetime
from functools import wraps
import inspect
import json
import logging
from pathlib import Path
import time
import traceback
from uuid import uuid4

_active = ContextVar('analysis_run_log', default=None)
_stage = ContextVar('analysis_run_stage', default=None)


def write_analysis_log(message, stage='info'):
    path = _active.get()
    if path is not None:
        with path.open('a', encoding='utf-8') as stream:
            stream.write(f'{datetime.now().astimezone().isoformat()} [{stage}] {message}\n')
            stream.flush()


class _RunHandler(logging.Handler):
    def __init__(self, path):
        super().__init__()
        self.path = path

    def emit(self, record):
        if _active.get() == self.path:
            write_analysis_log(self.format(record), record.levelname)


def _result_failed(result):
    if result is False:
        return True
    if isinstance(result, dict):
        solver = result.get('solver')
        return result.get('ok') is False or (isinstance(solver, dict) and solver.get('ok') is False)
    return isinstance(result, tuple) and bool(result) and type(result[0]) is int and result[0] != 0


def _timed_call(function, args, kwargs, values):
    if _active.get() is None:
        return function(*args, **kwargs)
    stage_id = uuid4().hex[:12]
    parent_id = _stage.get()
    details = {
        key: values[key] for key in (
            'project_id', 'batch_no', 'iteration', 'result_group', 'label', 'source_type',
            'file_path', 'filepath', 'input_inp', 'odb_path', 'source_path', 'workspace', 'cmd', 'command',
        ) if key in values
    }
    record = {'operation': function.__name__, 'stage_id': stage_id,
              'parent_stage_id': parent_id, **details}
    started_at = datetime.now().astimezone().isoformat()
    started = time.perf_counter()
    write_analysis_log(json.dumps({**record, 'started_at': started_at}, ensure_ascii=False, default=str), 'stage_start')
    token = _stage.set(stage_id)
    status = 'stage_complete'
    try:
        result = function(*args, **kwargs)
        if _result_failed(result):
            status = 'stage_failed'
        if isinstance(result, tuple) and result and type(result[0]) is int:
            record['returncode'] = result[0]
        elif isinstance(result, dict) and 'returncode' in result:
            record['returncode'] = result['returncode']
        return result
    except BaseException as exc:
        status = 'stage_failed'
        record.update(error=str(exc), exception_type=type(exc).__name__)
        raise
    finally:
        record.update(started_at=started_at,
                      finished_at=datetime.now().astimezone().isoformat(),
                      elapsed_seconds=round(time.perf_counter() - started, 6))
        try:
            write_analysis_log(json.dumps(record, ensure_ascii=False, default=str), status)
        finally:
            _stage.reset(token)


def analysis_timed(function):
    """Time a coarse workflow stage in the active project log; keep its result unchanged."""
    signature = inspect.signature(function)

    @wraps(function)
    def wrapped(*args, **kwargs):
        if _active.get() is None:
            return function(*args, **kwargs)
        values = signature.bind(*args, **kwargs).arguments
        return _timed_call(function, args, kwargs, values)
    return wrapped


def analysis_logged(kind, *, workspace_arg=None):
    """Create one project run log; nested workflows share it and record their own durations."""
    def decorate(function):
        signature = inspect.signature(function)

        @wraps(function)
        def wrapped(*args, **kwargs):
            values = signature.bind(*args, **kwargs).arguments
            if _active.get() is not None:
                return _timed_call(function, args, kwargs, values)

            project_id = values.get('project_id')
            workspace = values.get(workspace_arg) if workspace_arg else None
            if workspace:
                output = Path(workspace) / 'logs' / kind
            elif project_id is not None:
                from services.model_update.analysis.project_path_service import resolve_project_workspace
                output = Path(resolve_project_workspace(int(project_id))) / 'logs' / kind
            else:
                root = values.get('output_dir') or values.get('workdir')
                output = Path(root or Path.cwd() / 'analysis_logs' / kind) / 'logs'
            run_dir = output.expanduser().resolve() / (
                datetime.now().strftime('%Y%m%d_%H%M%S_%f') + '_' + uuid4().hex[:8])
            run_dir.mkdir(parents=True, exist_ok=False)
            path = run_dir / 'analysis.log'
            token = _active.set(path)
            handler = _RunHandler(path)
            logging.getLogger().addHandler(handler)
            started = time.perf_counter()
            try:
                write_analysis_log(json.dumps({
                    'operation': function.__name__, 'project_id': project_id,
                    'batch_no': values.get('batch_no'), 'log_path': str(path),
                    'output_dir': str(values.get('output_dir') or ''),
                    'input_inp': values.get('input_inp'), 'odb_path': values.get('odb_path'),
                    'step': values.get('step'), 'frame': values.get('frame'),
                    'field_prefix': values.get('field_prefix'),
                }, ensure_ascii=False, default=str), 'start')
                result = _timed_call(function, args, kwargs, values)
                write_analysis_log(f'finished elapsed_seconds={time.perf_counter() - started:.6f}',
                                   'failed' if _result_failed(result) else 'complete')
                if isinstance(result, dict):
                    result['analysis_log_path'] = str(path)
                return result
            except BaseException:
                write_analysis_log(traceback.format_exc(), 'failed')
                raise
            finally:
                logging.getLogger().removeHandler(handler)
                _active.reset(token)
        return wrapped
    return decorate


def analysis_log_directory():
    path = _active.get()
    return path.parent if path is not None else None
