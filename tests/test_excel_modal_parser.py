import pytest

from services.model_update.importers.excel_modal_parser import _parse_direction_sheets
from src.l3.core.errors import ValidationError


def sheets():
    return {
        '内部': iter([['备注']]),
        '坐标': iter([['测点编号', 'X', 'Y', 'Z'], [7, 1, 2, 3]]),
        'Y': [
            ['Response DOF', '7.018 Hz Phase', 'Mode 1 Real', None, None,
             'Response DOF', '8.752 Hz Phase', 'Mode 1 Magnitude'],
            ['7:+Z', 180, -3, None, None, '7:+X', 90, 1],
            ['7:+Y', 0, 2, None, None, '7:+Y', 180, 2],
            ['7:+X', 180, -1, None, None, '7:+Z', -90, 3],
        ],
        'NZ': [['Response DOF', '7.018 Hz Phase', 'Mode 1 Real'],
               ['7:+X', 0, 1], ['7:+Y', 0, 2], ['7:+Z', 0, 3]],
    }


def test_direction_blocks_preserve_sign_and_distinct_excitations():
    nodes, _, modes, info = _parse_direction_sheets(sheets(), '坐标')
    assert nodes[0]['nid'] == 7
    assert [mode['frequency'] for mode in modes] == [7.018, 7.018, 8.752]
    assert modes[0]['displacements'][7]['real'] == [-1, 2, -3]
    assert modes[2]['displacements'][7] == {'real': [0, -2, 0], 'imag': [1, 0, -3]}
    assert info['is_real'] is False
    assert info['mode_directions'] == {'1': 'Y', '2': 'NZ', '3': 'Y'}


@pytest.mark.parametrize('bad_row', [['7:+Y', 0, 1], ['8:+Z', 0, 1], ['7:+Z', 90, 1],
                                     ['7:+Z', 180, 1], [None, None, None]])
def test_invalid_direction_data_fails_before_import(bad_row):
    data = sheets()
    data['NZ'][-1] = bad_row
    with pytest.raises(ValidationError):
        _parse_direction_sheets(data, '坐标')
