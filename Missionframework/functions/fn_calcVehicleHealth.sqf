/*
    File: fn_calcVehicleHealth.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Condition of a vehicle from its hit point damages, 1 = pristine, 0 = as good as destroyed.
        Engine and hull count most (as in the recycling of KP Liberation), all other parts by their average damage.

    Parameter(s):
        _names  - Hit point names    [ARRAY]
        _values - Hit point damages  [ARRAY]

    Returns:
        Condition 0..1 [NUMBER]
*/

params [["_names", [], [[]]], ["_values", [], [[]]]];

if (_values isEqualTo []) exitWith {1};

private _engine = 0;
private _hull = 0;
private _sum = 0;
{
    private _name = toLower _x;
    private _value = _values select _forEachIndex;
    if (_name isEqualTo "hitengine") then {_engine = _engine max _value};
    if (_name isEqualTo "hithull") then {_hull = _hull max _value};
    _sum = _sum + _value;
} forEach _names;

((1 - _engine) * (1 - _hull) * (1 - _sum / (count _values))) max 0 min 1
