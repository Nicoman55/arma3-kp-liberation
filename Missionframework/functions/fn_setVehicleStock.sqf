/*
    File: fn_setVehicleStock.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Restores fuel, ammo and service choices of a vehicle from the save. Has to run where vehicle and turrets are local, before the crew
        is created.

    Parameter(s):
        _veh    - Vehicle                             [OBJECT]
        _state  - State from KPLIB_fnc_getVehicleState  [ARRAY]

    Returns:
        Function reached the end [BOOL]
*/

params [["_veh", objNull, [objNull]], ["_state", [], [[]]]];

if (isNull _veh || {count _state < 5}) exitWith {false};

_state params ["", "", "_fuel", "_mags", "_pylons", ["_skip", false], ["_works", [true, true, true]]];

// Choices from the menu "Service Overview"
if (_skip) then {_veh setVariable ["KPLIB_svcSkip", true]};
if (false in _works) then {_veh setVariable ["KPLIB_svcWorks", _works]};

_veh setFuel _fuel;

private _current = [_veh] call KPLIB_fnc_getVehicleState;
private _currentMags = _current select 3;
private _pylonWeapons = ((_current select 4) + _pylons) apply {toLower (getText (configFile >> "CfgMagazines" >> (_x select 0) >> "pylonWeapon"))};

private _turrets = [];
{_turrets pushBackUnique (_x select 1)} forEach (_currentMags + _mags);
{
    private _turret = _x;
    private _old = _currentMags select {(_x select 1) isEqualTo _turret};
    private _new = _mags select {(_x select 1) isEqualTo _turret};

    if !(_old isEqualTo _new) then {
        {
            _veh removeMagazinesTurret [_x, _turret];
        } forEach ((_old apply {_x select 0}) arrayIntersect (_old apply {_x select 0}));
        {
            if ((_x select 2) > 0) then {_veh addMagazineTurret [_x select 0, _turret, _x select 2]};
        } forEach _new;

        // Weapons only load a magazine by themselves when they are added
        private _weapons = (_veh weaponsTurret _turret) select {!((toLower _x) in _pylonWeapons)};
        {_veh removeWeaponTurret [_x, _turret]} forEach _weapons;
        {_veh addWeaponTurret [_x, _turret]} forEach _weapons;
    };
} forEach _turrets;

{
    _x params ["_mag", "_ammo", "_turret"];
    if !(((_current select 4) param [_forEachIndex, ["", 0, []]]) isEqualTo _x) then {
        if !((((_current select 4) param [_forEachIndex, [""]]) select 0) isEqualTo _mag) then {
            _veh setPylonLoadout [_forEachIndex + 1, _mag, true, _turret];
        };
        if !(_mag isEqualTo "") then {_veh setAmmoOnPylon [_forEachIndex + 1, _ammo]};
    };
} forEach _pylons;

true
