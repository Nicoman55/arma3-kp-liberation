/*
    File: fn_rearmPay.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Server side of KPLIB_fnc_rearmRequest: takes the ammo out of the storages of the FOB.

    Parameter(s):
        _owner      - Owner id of the asking machine            [NUMBER]
        _answer     - Name of the variable for the answer       [STRING]
        _veh        - Vehicle or static weapon                  [OBJECT]
        _rounds     - Wanted rounds                             [NUMBER]
        _useLimit   - Respect "Resources minimum limit"         [BOOL]

    Returns:
        Function reached the end [BOOL]
*/

params ["_owner", "_answer", "_veh", "_rounds", "_useLimit"];

if (!isServer) exitWith {false};

private _price = [_veh] call KPLIB_fnc_getRoundPrice;
private _fob = [getPosATL _veh] call KPLIB_fnc_getNearestFob;

if (_price > 0 && {!(_fob isEqualTo [])} && {(_veh distance2D _fob) < (GRLIB_fob_range * 1.2)}) then {
    private _storages = (_fob nearObjects GRLIB_fob_range) select {(_x getVariable ["KP_liberation_storage_type", -1]) == 0};
    private _stock = 0;
    {
        {
            if ((typeOf _x) == KP_liberation_ammo_crate) then {_stock = _stock + (_x getVariable ["KP_liberation_crate_value", 0])};
        } forEach (attachedObjects _x);
    } forEach _storages;
    if (_useLimit) then {_stock = _stock - (missionNamespace getVariable ["KPLIB_engineersMinimum", 0])};

    _rounds = (_rounds min (floor (_stock / _price))) max 0;
    if (_rounds > 0) then {
        // "House": counts as spent resources, but not as a built vehicle
        [0, _rounds * _price, 0, "House", 0, _storages] call build_remote_call;
    };
};

[_answer, _rounds] remoteExecCall ["KPLIB_fnc_rearmAnswer", _owner];

true
