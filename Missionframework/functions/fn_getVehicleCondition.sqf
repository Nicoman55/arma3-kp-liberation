/*
    File: fn_getVehicleCondition.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Condition, ammo stock and fuel of a vehicle.

    Parameter(s):
        _veh - Vehicle [OBJECT]

    Returns:
        [condition 0..1, ammo 0..1 (-1 = no weapons), fuel 0..1] [ARRAY]
*/

params [["_veh", objNull, [objNull]]];

private _hits = getAllHitPointsDamage _veh;
private _health = if (_hits isEqualTo []) then {1 - damage _veh} else {[_hits select 0, _hits select 2] call KPLIB_fnc_calcVehicleHealth};

private _full = 0;
private _current = 0;

// Pylons
private _pylonMags = [];
{
    private _mag = _x select 3;
    if !(_mag isEqualTo "") then {
        _pylonMags pushBackUnique _mag;
        _full = _full + 1;
        _current = _current + (((_x select 4) / ((getNumber (configFile >> "CfgMagazines" >> _mag >> "count")) max 1)) min 1);
    };
} forEach (getAllPylonsInfo _veh);

// Turrets: used up magazines disappear, so compare with the stock from the config
private _mags = (magazinesAllTurrets _veh) select {!((_x select 0) in _pylonMags)};
{
    _x params ["_turret", "_count"];
    private _have = 0;
    {
        if ((_x select 1) isEqualTo _turret) then {
            _have = _have + (((_x select 2) / ((getNumber (configFile >> "CfgMagazines" >> (_x select 0) >> "count")) max 1)) min 1);
        };
    } forEach _mags;
    _full = _full + _count;
    _current = _current + (_have min _count);
} forEach ([typeOf _veh] call KPLIB_fnc_getTurretMagazines);

private _ammo = if (_full > 0) then {_current / _full} else {-1};

[_health, _ammo, fuel _veh]
