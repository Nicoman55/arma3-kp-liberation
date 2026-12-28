/*
    File: fn_carrierDepart.sqf
    Function: KPLIB_fnc_carrierDepart
    Author: Claude (for Chris), 2026-12-10

    Description:
        SERVER. Clears the carrier deck and removes the carrier.
        Units on deck are moved to the FOB nearest to the carrier, all other deck objects are deleted.
        With _animate the clients get a local copy of the carrier that sails away.

    Parameter(s):
        _animate - Show the sail-away animation [BOOL, defaults to true]
*/
if (!isServer) exitWith {};
params [["_animate", true, [true]]];

private _carrier = (allMissionObjects "Land_Carrier_01_base_F") param [0, objNull];
if (isNull _carrier) exitWith {["Carrier: no carrier found", "CARRIER"] call KPLIB_fnc_log;};

// Parts are created by BIS_fnc_Carrier01Init on the server
private _timeout = diag_tickTime + 30;
waitUntil {sleep 0.5; !((_carrier getVariable ["bis_carrierParts", []]) isEqualTo []) || {diag_tickTime > _timeout}};
private _parts = (_carrier getVariable ["bis_carrierParts", []]) apply {_x select 0};

// Deck area in carrier coordinates (same box BIS uses for the catapult trigger)
private _bbox = boundingBoxReal _carrier;
private _a = _bbox select 0;
private _c = _bbox select 1;
private _center = (_a vectorAdd _c) vectorMultiply 0.5;
private _halfW = abs ((_c select 0) - (_a select 0)) / 2 + 5;
private _halfL = abs ((_c select 1) - (_a select 1)) / 2 + 5;
private _centerW = _carrier modelToWorldWorld _center;
private _fwd = vectorDir _carrier;
private _right = _fwd vectorCrossProduct (vectorUp _carrier);
private _onDeck = {
    private _rel = (getPosASL _this) vectorDiff _centerW;
    ((getPosASL _this) select 2) > 8
    && {abs (_rel vectorDotProduct _right) <= _halfW}
    && {abs (_rel vectorDotProduct _fwd) <= _halfL}
};

// Units on deck -> nearest FOB
private _fob = [getPosWorld _carrier] call KPLIB_fnc_getNearestFob;
private _objects = nearestObjects [_centerW, [], (_halfL max _halfW) + 30, true];
private _men = [];
{
    if (_x isKindOf "CAManBase") then {_men pushBackUnique _x};
    {_men pushBackUnique _x} forEach (crew _x);
} forEach (_objects select {_x call _onDeck});

{
    if (alive _x && {!(_fob isEqualTo [])}) then {
        private _dest = _fob getPos [8 + random 25, random 360];
        _dest = _dest findEmptyPosition [0, 30, "CAManBase"];
        if (_dest isEqualTo []) then {_dest = _fob getPos [10, random 360]};
        _dest set [2, 0];
        [_x, _dest] remoteExecCall ["KPLIB_fnc_carrierRelocate", _x];
    } else {
        if (!alive _x) then {deleteVehicle _x};
    };
} forEach _men;

sleep 1;

// Everything else on deck goes
private _keep = _parts + [_carrier];
{
    if (
        !(_x in _keep)
        && {!(_x isKindOf "CAManBase") || {!alive _x}}
        && {!(_x isKindOf "Logic")}
        && {!(typeOf _x in ["Land_ClutterCutter_small_F", "EmptyDetector"])}
        && {_x call _onDeck}
    ) then {
        deleteVehicle _x;
    };
} forEach (nearestObjects [_centerW, [], (_halfL max _halfW) + 30, true]);

// Sail away: clients build a local copy, the real carrier is removed underneath
if (_animate) then {
    private _bowSign = 1;
    private _island = (_parts select {typeOf _x == "Land_Carrier_01_island_01_F"}) param [0, objNull];
    if (!isNull _island) then {
        // US carriers have the island on starboard. Island left of vectorDir -> bow is -vectorDir.
        if ((((getPosWorld _island) vectorDiff (getPosWorld _carrier)) vectorDotProduct _right) < 0) then {_bowSign = -1};
    };
    private _bowDir = ((getDir _carrier) + ([0, 180] select (_bowSign < 0))) mod 360;
    private _awayDir = [worldSize / 2, worldSize / 2, 0] getDir _carrier;
    private _data = (_parts select {!(typeOf _x in ["DynamicAirport_01_F"])}) apply {
        [typeOf _x, getPosWorld _x, getDir _x]
    };
    private _t0 = ([time, serverTime] select isMultiplayer) + 4;
    [_data, getPosWorld _carrier, _bowDir, _awayDir, _t0, 1800] remoteExec ["KPLIB_fnc_carrierSailAway", 0, "KPLIB_carrierSail"];
    [] spawn {
        sleep 1810;
        remoteExec ["", "KPLIB_carrierSail"];      // clear JIP entry
    };
    sleep 3;
};

{deleteVehicle _x} forEach _parts;
deleteVehicle _carrier;
