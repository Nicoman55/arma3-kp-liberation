/*
    File: fn_getTurretMagazines.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Number of magazines per turret as defined in the vehicle config (full stock), without pylons. Cached per class.

    Parameter(s):
        _class - Vehicle class [STRING]

    Returns:
        [[turret path, number of magazines, magazine classes], ...] [ARRAY]
*/

params [["_class", "", [""]]];

private _cacheName = "KPLIB_turretMags_" + _class;
private _cached = missionNamespace getVariable _cacheName;
if (!isNil "_cached") exitWith {_cached};

private _result = [];
private _fnc_scan = {
    params ["_cfg", "_path"];

    private _mags = (getArray (_cfg >> "magazines")) select {getNumber (configFile >> "CfgMagazines" >> _x >> "count") > 0};
    private _count = count _mags;
    if (_count > 0) then {
        _result pushBack [[_path, [-1]] select (_path isEqualTo []), _count, _mags];
    };
    {
        [_x, _path + [_forEachIndex]] call _fnc_scan;
    } forEach (configProperties [_cfg >> "Turrets", "isClass _x", true]);
};
[configFile >> "CfgVehicles" >> _class, []] call _fnc_scan;

missionNamespace setVariable [_cacheName, _result];

_result
