"""Verify spring SOL200 sensitivities and written-back SOL103 frequencies.

Run from the repository root with --nastran pointing to MSC Nastran.
All generated solver artifacts stay under --output (default: temp/...).
"""
import argparse
import csv
import json
import math
from pathlib import Path
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from pyNastran.bdf.bdf import BDF
from pyNastran.op2.op2 import OP2
from services.model_update.solver_prep.nastran_sol200 import convert_to_sol200
from services.model_update.solver_prep.nastran_sol103 import convert_to_sol103
from services.model_update.analysis.bayesian_service import _update_bdf_parameter_values
from services.model_update.importers.op2_service import _parse_formatted_sensitivity_csv


def run_solver(executable, deck):
    with deck.with_suffix('.launcher.log').open('w') as log:
        subprocess.run([executable, deck.name, 'scr=yes', 'batch=no'], cwd=str(deck.parent),
                       stdout=log, stderr=subprocess.STDOUT, timeout=60, check=True)
    report = deck.with_suffix('.f06').read_text(errors='replace')
    if 'USER FATAL MESSAGE' in report or 'SYSTEM FATAL MESSAGE' in report:
        raise RuntimeError(f'Solver failed: {deck.with_suffix(".f06")}')


def verify(executable, directory, card, component=1):
    directory.mkdir(parents=True, exist_ok=True)
    model = BDF(debug=False)
    model.add_grid(1, [0., 0., 0.])
    # Coincident CBUSH grids avoid rigid-arm translation/rotation coupling.
    model.add_grid(2, [0., 0., 0.] if card == 'PBUSH' else [1., 0., 0.])
    model.add_spc1(1, '123456', [1])
    scalar = card in {'CELAS3', 'CELAS4'}
    model.add_spc1(1, '123456' if scalar else ''.join(str(i) for i in range(1, 7) if i != component), [2])
    if scalar:
        model.add_spoint([101, 102])
        model.add_spc1(1, '0', [101])
        model.add_cmass4(10, 2., [102, None])
    else:
        model.add_conm2(10, 2, 2., I=[2., 0., 2., 0., 0., 2.])
    if card == 'CELAS1':
        model.add_pelas(1, 100.)
        model.add_celas1(1, 1, [1, 2], c1=1, c2=1)
    elif card == 'CELAS3':
        model.add_pelas(1, 100.)
        model.add_celas3(1, 1, [101, 102])
    elif card == 'CELAS2':
        model.add_celas2(1, 100., [1, 2], c1=1, c2=1)
    elif card == 'CELAS4':
        model.add_celas4(1, 100., [101, 102])
    else:
        model.add_pbush(1, [100.] * 6, [0.] * 6, [0.] * 6)
        model.add_cbush(1, 1, [1, 2], x=[0., 1., 0.], g0=None, cid=0)
    model.add_eigrl(1, nd=1)
    source = directory / 'source.bdf'
    model.write_bdf(str(source))
    source.write_text('SOL 103\nCEND\nBEGIN BULK\n' + source.read_text() + '\nENDDATA\n')
    inline = card in {'CELAS2', 'CELAS4'}
    row = dict(name='STIFF', type=f'K{component}' if card == 'PBUSH' else 'K',
               target_type='PELAS' if card in {'CELAS1', 'CELAS3'} else card,
               initial=100., lower=10., upper=500.)
    row['element_id' if inline else 'property_id'] = 1
    deck = directory / 'sensitivity.bdf'
    convert_to_sol200(input_bdf=str(source), output_bdf=str(deck), parameters=[row],
                     responses=[dict(name='FREQ1', type='FREQ', mode_number=1)],
                     settings={'sol200.sensitivity_csv': True})
    # This isolated fixture supplies its own SPC case control.
    deck.write_text(deck.read_text().replace('  ANALYSIS = MODES', '  SPC = 1\n  ANALYSIS = MODES'))
    run_solver(executable, deck)
    sensitivity = _parse_formatted_sensitivity_csv(
        str(directory / 'sens.csv'), parameter_names=['STIFF'], response_names=['FREQ1'],
        response_rows=[dict(response_name='FREQ1', mode_number=1)])
    frequency = next(float(parts[7]) for parts in csv.reader((directory / 'sens.csv').read_text().splitlines())
                     if len(parts) > 7 and parts[0].strip() == '1')
    expected = math.sqrt(100. / 2.) / (2 * math.pi)
    derivative = float(sensitivity['matrix'][0, 0])
    assert math.isclose(frequency, expected, rel_tol=1e-4), (frequency, expected)
    assert math.isclose(derivative, expected / 200., rel_tol=1e-4), derivative
    updated = directory / 'updated.bdf'
    _update_bdf_parameter_values(input_bdf=str(source), output_bdf=str(updated),
                                 parameter_columns=[row], updated_parameter_values=[400.])
    modes = directory / 'updated_modes.bdf'
    convert_to_sol103(str(updated), str(modes), {})
    modes.write_text(modes.read_text().replace('BEGIN BULK', 'SPC = 1\nBEGIN BULK'))
    run_solver(executable, modes)
    result = OP2(debug=False)
    result.read_op2(str(modes.with_suffix('.op2')))
    after = float(next(iter(result.eigenvectors.values())).mode_cycles[0])
    assert math.isclose(after, 2 * expected, rel_tol=1e-5), after
    return dict(card=card, component=component, frequency=frequency, sensitivity=derivative,
                updated_frequency=after, expected_updated_frequency=2 * expected)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--nastran', required=True)
    parser.add_argument('--output', default='temp/linear_modal_spring_verification')
    args = parser.parse_args()
    root = Path(args.output).resolve()
    results = []
    cases = [(card, 1) for card in ('CELAS1', 'CELAS2', 'CELAS3', 'CELAS4')]
    cases += [('PBUSH', component) for component in range(1, 7)]
    for card, component in cases:
        row = verify(args.nastran, root / f'{card}_{component}', card, component)
        results.append(row)
        print(json.dumps(row), flush=True)
    (root / 'summary.json').write_text(json.dumps(results, indent=2), encoding='utf-8')


if __name__ == '__main__':
    main()
