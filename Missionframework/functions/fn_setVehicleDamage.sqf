/*
    File: fn_setVehicleDamage.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Sets overall damage and all hit point damages of a vehicle, without effects. Forwards itself to the owner.

    Parameter(s):
        _veh    - Vehicle                           [OBJECT]
        _damage - Overall damage                    [NUMBER]
        _values - Damage of each hit point by index [ARRAY]

    Returns:
        Function reached the end [BOOL]
*/

params [["_veh", objNull, [objNull]], ["_damage", 0, [0]], ["_values", [], [[]]]];

if (isNull _veh || {!alive _veh}) exitWith {false};
if (!local _veh) exitWith {_this remoteExecCall ["KPLIB_fnc_setVehicleDamage", _veh]; true};

// Also resets all hit points
_veh setDamage [_damage min 0.88, false];

if ((_values findIf {_x > 0}) > -1) then {
    private _names = (getAllHitPointsDamage _veh) param [0, []];
    if ((count _names) isEqualTo (count _values)) then {
        {
            // A hull close to 1 would blow up the vehicle
            private _value = [_x, _x min 0.88] select ((toLower (_names select _forEachIndex)) isEqualTo "hithull");
            _veh setHitIndex [_forEachIndex, _value, false];
        } forEach _values;
    };
};

true
