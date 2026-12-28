/*
    File: fn_getRearmCost.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Ammo resources needed to fill up a vehicle. Heavy weapons by the price per missing round (machine guns and smoke are free
        there), all others by the recycling value.

    Parameter(s):
        _veh        - Vehicle                                            [OBJECT]
        _missing    - Missing part of the ammo 0..1, for vehicles without a price per round [NUMBER]

    Returns:
        Ammo resources [NUMBER]
*/

params [["_veh", objNull, [objNull]], ["_missing", 0, [0]]];

if (_missing <= 0) exitWith {0};

private _price = [_veh] call KPLIB_fnc_getRoundPrice;
if (_price isEqualTo 0) exitWith {(([_veh] call KPLIB_fnc_getRecycleValue) select 1) * _missing};

// Rounds of a magazine, 0 for bullets and smoke launchers
private _fnc_rounds = {
    private _cfg = configFile >> "CfgMagazines" >> _this;
    private _ammo = getText (_cfg >> "ammo");
    if (_ammo isEqualTo "" || {_ammo isKindOf ["BulletCore", configFile >> "CfgAmmo"]} || {_ammo isKindOf ["SmokeLauncherAmmo", configFile >> "CfgAmmo"]}) exitWith {0};
    getNumber (_cfg >> "count")
};

private _rounds = 0;
private _loaded = magazinesAllTurrets _veh;
{
    _x params ["_turret", "", "_mags"];
    private _full = 0;
    {_full = _full + (_x call _fnc_rounds)} forEach _mags;
    private _have = 0;
    {
        if ((_x select 1) isEqualTo _turret && {((_x select 0) call _fnc_rounds) > 0}) then {_have = _have + (_x select 2)};
    } forEach _loaded;
    _rounds = _rounds + ((_full - _have) max 0);
} forEach ([typeOf _veh] call KPLIB_fnc_getTurretMagazines);

_rounds * _price
