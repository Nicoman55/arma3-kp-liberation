/*
    File: fn_getRecycleValue.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Recycling value of a vehicle or building in pristine state.

    Parameter(s):
        _veh - Vehicle or building [OBJECT]

    Returns:
        [supplies, ammo, fuel] [ARRAY]
*/

params [["_veh", objNull, [objNull]]];

private _type = typeOf _veh;
private _entries = [];
if !((toLower _type) in KPLIB_o_allVeh_classes) then {
    _entries = (light_vehicles + heavy_vehicles + air_vehicles + static_vehicles + support_vehicles + buildings) select {_type == (_x select 0)};
};

// Captured vehicles and everything without a price (e.g. seized civilian vehicles)
if (_entries isEqualTo []) exitWith {
    if (_veh isKindOf "Air") exitWith {[250, 200, 150]};
    if (_veh isKindOf "Tank") exitWith {[150, 120, 100]};
    if (_veh isKindOf "Car") exitWith {[60, 25, 40]};
    [0, 0, 0]
};

// Elite UGV shares its classname with the normal one, so pick the entry with the matching price
private _elite = _veh getVariable ["KPLIB_eliteUgv", false];
private _entry = _entries select ((_entries findIf {("elite" isEqualTo (_x param [4, ""])) isEqualTo _elite}) max 0);

[
    (_entry select 1) * GRLIB_recycling_percentage,
    (_entry select 2) * GRLIB_recycling_percentage,
    (_entry select 3) * GRLIB_recycling_percentage
]
