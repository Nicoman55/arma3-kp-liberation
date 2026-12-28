/*
    File: fn_rearmVehicle.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Fills all turrets and pylons which are local to this machine. Has to be executed on all machines.

    Parameter(s):
        _veh    - Vehicle                                               [OBJECT]
        _config - Use the magazines of the config, defaults to false    [BOOL]

    Returns:
        Function reached the end [BOOL]
*/

params [["_veh", objNull, [objNull]], ["_config", false, [false]]];

if (isNull _veh || {!alive _veh}) exitWith {false};

private _pylons = getAllPylonsInfo _veh;

if (_config && {_pylons isEqualTo []}) then {
    _veh setVehicleAmmoDef 1;
} else {
    _veh setVehicleAmmo 1;
};

{
    private _mag = _x select 3;
    if (!(_mag isEqualTo "") && {_veh turretLocal (_x select 2) || {local _veh}}) then {
        _veh setAmmoOnPylon [_x select 0, getNumber (configFile >> "CfgMagazines" >> _mag >> "count")];
    };
} forEach _pylons;

true
