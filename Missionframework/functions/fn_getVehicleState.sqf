/*
    File: fn_getVehicleState.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Collects damage, fuel and ammo of a vehicle for the save.

    Parameter(s):
        _veh - Vehicle [OBJECT]

    Returns:
        [damage, hit point damages, fuel, turret magazines [[class, turret, ammo], ...], pylons [[class, ammo, turret], ...],
         excluded from service, kinds of service] [ARRAY]
*/

params [["_veh", objNull, [objNull]]];

private _fnc_round = {(round (_this * 1000)) / 1000};

private _hits = getAllHitPointsDamage _veh;
private _values = if (_hits isEqualTo []) then {[]} else {(_hits select 2) apply {_x call _fnc_round}};
private _pylons = (getAllPylonsInfo _veh) apply {[_x select 3, _x select 4, _x select 2]};
private _pylonMags = _pylons apply {_x select 0};
private _turrets = ([typeOf _veh] call KPLIB_fnc_getTurretMagazines) apply {_x select 0};     // leaves out weapons of passengers
private _mags = (magazinesAllTurrets _veh) select {
    private _turret = _x select 1;
    !((_x select 0) in _pylonMags) && {(_turrets findIf {_x isEqualTo _turret}) > -1}
};
_mags = _mags apply {[_x select 0, _x select 1, _x select 2]};

[(damage _veh) call _fnc_round, _values, (fuel _veh) call _fnc_round, _mags, _pylons,
    _veh getVariable ["KPLIB_svcSkip", false], _veh getVariable ["KPLIB_svcWorks", [true, true, true]]]
