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
            write_analysis_log(record.getMessage(), record.levelname)


def analysis_logged(kind):
    """Keep nested operations in one run; isolate concurrent runs with ContextVar."""
    def decorate(function):
        signature = inspect.signature(function)

        @wraps(function)
        def wrapped(*args, **kwargs):
            if _active.get() is not None:
                write_analysis_log(function.__name__, 'stage')
                return function(*args, **kwargs)
            bound = signature.bind(*args, **kwargs)
            values = bound.arguments
            output = values.get('output_dir')
            if not output:
                from services.model_update.analysis.project_path_service import resolve_project_cal_subdir
                project_id = values.get('project_id')
                output = (resolve_project_cal_subdir(int(project_id), kind)
                          if project_id is not None else Path.cwd() / 'analysis_logs' / kind)
            run_dir = Path(output).expanduser().resolve() / 'logs' / (
                datetime.now().strftime('%Y%m%d_%H%M%S_%f') + '_' + uuid4().hex[:8])
            run_dir.mkdir(parents=True, exist_ok=False)
            path = run_dir / 'analysis.log'
            token = _active.set(path)
            handler = _RunHandler(path)
            logging.getLogger().addHandler(handler)
            started = time.monotonic()
            try:
                write_analysis_log(json.dumps({
                    'operation': function.__name__, 'project_id': values.get('project_id'),
                    'batch_no': values.get('batch_no'), 'output_dir': str(output),
                    'input_inp': values.get('input_inp'), 'odb_path': values.get('odb_path'),
                    'step': values.get('step'), 'frame': values.get('frame'),
                    'field_prefix': values.get('field_prefix'),
                }, ensure_ascii=False, default=str), 'start')
                result = function(*args, **kwargs)
                write_analysis_log(f'completed elapsed_seconds={time.monotonic() - started:.3f}', 'complete')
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
