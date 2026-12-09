from types import SimpleNamespace

import numpy as np
import pytest
from pyNastran.bdf.bdf import BDF

from services.model_update.solver_prep.nastran_sol200 import _build_parameter_relation_lines
from services.model_update.solver_prep.spring_parameters import apply_spring_value, localize_spring_parameters
from services.model_update.importers.bdf_service import _build_bdf_property_set_capabilities
from services.model_update.analysis.nastran_sol200_service import (
    _map_selected_parameter_to_sol200, _resolve_phase1_input_and_parameters,
)
from services.model_update.analysis.bayesian_service import _update_bdf_parameter_values
from src.l3.core.errors import ValidationError


def spring_model():
    model = BDF(debug=False)
    for nid in range(1, 5):
        model.add_grid(nid, [float(nid), 0., 0.])
    model.add_pelas(10, 100.)
    model.add_celas1(1, 10, [1, 2], c1=1, c2=1)
    model.add_celas1(2, 10, [2, 3], c1=1, c2=1)
    model.add_celas2(3, 50., [3, 4], c1=1, c2=1)
    model.add_spoint([101, 102])
    model.add_celas3(4, 10, [101, 102])
    model.add_celas4(5, 25., [101, 102])
    model.add_pbush(20, [1., 2., 3., 4., 5., 0.], [0.] * 6, [0.] * 6)
    model.add_cbush(6, 20, [1, 2], x=[0., 1., 0.], g0=None, cid=0)
    model.add_cbush(7, 20, [3, 4], x=[0., 1., 0.], g0=None, cid=0)
    return model


@pytest.mark.parametrize('kind,card,target_id', [('K', 'PELAS', 10), ('K', 'CELAS2', 3), ('K', 'CELAS4', 5)] +
                         [(f'K{i}', 'PBUSH', 20) for i in range(1, 7)])
def test_catalog_relation_and_writeback(tmp_path, kind, card, target_id):
    model = spring_model()
    rows = _build_bdf_property_set_capabilities(SimpleNamespace(bdf=model))
    capability = next(row for row in rows if row['quantity_code'] == kind and row['section_type'] == card)
    parameter, reason = _map_selected_parameter_to_sol200({
        **capability, 'parameter_name': 'STIFF', 'lower': 0., 'upper': 300.,
    })
    assert reason is None
    lines = _build_parameter_relation_lines(1, parameter)
    assert lines[0].startswith('DVCREL1' if card.startswith('CELAS') else 'DVPREL1')
    # Parse generated cards with the real BDF reader, including continuation fields.
    deck = tmp_path / 'relation.bdf'
    deck.write_text('SOL 200\nCEND\nBEGIN BULK\nDESVAR,1,STIFF,1.,0.,300.\n' + '\n'.join(lines) + '\nENDDATA\n')
    parsed = BDF(debug=False)
    parsed.read_bdf(str(deck), xref=False)
    relations = parsed.dvcrels if card.startswith('CELAS') else parsed.dvprels
    assert relations[1].coeffs == [1.]
    source = tmp_path / 'source.bdf'
    output = tmp_path / 'updated.bdf'
    model.write_bdf(str(source))
    _update_bdf_parameter_values(input_bdf=str(source), output_bdf=str(output),
                                 parameter_columns=[parameter], updated_parameter_values=np.array([123.]))
    result = BDF(debug=False)
    result.read_bdf(str(output), xref=False)
    target = result.elements[target_id] if card.startswith('CELAS') else result.properties[target_id]
    assert (target.Ki[int(kind[1:]) - 1] if card == 'PBUSH' else target.k) == 123.
    if card == 'PBUSH':
        assert result.properties[10].k == 100.


def test_localization_preserves_other_elements_and_axes(tmp_path):
    source = tmp_path / 'model.bdf'
    spring_model().write_bdf(str(source))
    rows = [dict(name='SPR1', type='K1', target_type='PBUSH', property_id=20, element_id=6, initial=10.),
            dict(name='SPR2', type='K2', target_type='PBUSH', property_id=20, element_id=6, initial=20.),
            dict(name='SPR3', type='K', target_type='PELAS', property_id=10, element_id=1, initial=200.)]
    path, parameters, info = _resolve_phase1_input_and_parameters(
        input_bdf=str(source), output_bdf=str(tmp_path / 'sol200.bdf'), parameters=rows, parameter_preset=None)
    model = BDF(debug=False)
    model.read_bdf(path, xref=False)
    assert parameters[0]['property_id'] == parameters[1]['property_id'] != 20
    for row in parameters:
        apply_spring_value(model, row, row['initial'])
    assert model.properties[20].Ki[:2] == [1., 2.]
    assert model.properties[parameters[0]['property_id']].Ki[:3] == [10., 20., 3.]
    assert model.elements[7].pid == 20
    assert model.properties[10].k == 100.
    assert model.elements[2].pid == 10


@pytest.mark.parametrize('value', [-1., float('nan'), float('inf')])
def test_invalid_stiffness_is_rejected(value):
    with pytest.raises(ValidationError):
        apply_spring_value(spring_model(), dict(type='K', property_id=10), value)


def test_zero_stiffness_remains_zero():
    model = spring_model()
    apply_spring_value(model, dict(type='K6', property_id=20), 0.)
    assert model.properties[20].Ki[5] == 0.


def test_spring_metadata_survives_config_reload(monkeypatch):
    from services.model_update.analysis import nastran_sol200_service as service
    monkeypatch.setattr(service, 'list_sol200_parameter_config_entries', lambda project_id: {
        'parameters': [dict(parameter_name='INLINE', parameter_type='K', element_id=5,
                            initial=25., extra_json={'target_type': 'CELAS4'})]})
    row = service._load_project_sol200_parameters(1)[0]
    assert row['target_type'] == 'CELAS4'
    assert _build_parameter_relation_lines(1, row)[0].startswith('DVCREL1')


def test_previous_inline_design_relations_are_removed():
    from services.model_update.solver_prep.nastran_sol200 import filter_sol200_bulk_lines
    lines = ['DVCREL1,1,CELAS2,3,K', '+,1,1.', '               1      1.', 'CELAS2,3,100.,1,1,2,1']
    assert filter_sol200_bulk_lines(lines) == [lines[-1]]


def test_bayesian_spring_floor_preserves_zero_and_field_names():
    from services.model_update.analysis.bayesian_modal_service import _apply_physical_parameter_value_floor
    from services.model_update.analysis.sensitivity_service import _sensitivity_parameter_field_name
    rows = [dict(type='K'), dict(type='K6')]
    assert _apply_physical_parameter_value_floor(rows, [-10., 0.]).tolist() == [0., 0.]
    assert _sensitivity_parameter_field_name(dict(type='K6', parameter_name='mount_rotation')) == 'K6'
