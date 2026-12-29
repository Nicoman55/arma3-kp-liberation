/*
    File: sector_search_manager.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        SERVER. If the assault on a sector takes too long, the ships of the enemy fleet send drones to look for the attackers
        (NIC_DRONE_fnc_search of the mod NIC HAFM Fleet: ships within 12 km, 1 km around the sector, 2 in-game hours per drone).
        By difficulty: 6 in-game hours and only the big cities at level 0, one hour and every sector at level 7.
        The time counts as long as the sector is active. The same sector is searched again after 6 hours at the earliest.
*/
if !([] call (missionNamespace getVariable ["KPLIB_fleetEnabled", {false}])) exitWith {};
if (isNil "NIC_DRONE_fnc_search") exitWith {["mod NIC HAFM Fleet is too old, no sector search", "SEARCH"] call KPLIB_fnc_log};
waitUntil {sleep 1; !isNil "KPLIB_fnc_carrierHours" && {!isNil "KPLIB_carrier"} && {!isNil "KPLIB_fleet"} && {!isNil "blufor_sectors"} && {!isNil "active_sectors"}};

// [level] -> [in-game hours, sectors which are searched]
KPLIB_searchRules = {
    params ["_level"];
    private _sectors = +sectors_bigtown;
    if (_level >= 2) then {_sectors append sectors_military};
    if (_level >= 4) then {_sectors append sectors_factory};
    if (_level >= 5) then {_sectors append sectors_capture};
    if (_level >= 7) then {_sectors append sectors_tower};
    [6 - 5 * _level / 7, _sectors]
};
([((missionNamespace getVariable ["KPLIB_difficultyLevel", 5]) max 0) min 7] call KPLIB_searchRules) params ["_limit", "_allowed"];
[format ["after %1 in-game hours, %2 of %3 sectors", _limit toFixed 1, count _allowed, count sectors_allSectors], "SEARCH"] call KPLIB_fnc_log;

private _begin = createHashMap;     // sector -> hour since when it is active
private _again = createHashMap;     // sector -> not again before this hour
while {GRLIB_endgame != 1 && {(KPLIB_fleet select 0) < 2}} do {
    sleep 20;
    private _hours = [KPLIB_carrier select 1] call KPLIB_fnc_carrierHours;
    private _fought = active_sectors select {!(_x in blufor_sectors)};
    {if !(_x in _fought) then {_begin deleteAt _x}} forEach (keys _begin);
    {
        private _since = _begin getOrDefault [_x, -1];
        if (_since < 0) then {
            _begin set [_x, _hours];
        } else {
            if ((KPLIB_fleet select 0) isEqualTo 1 && {_x in _allowed} && {_hours - _since >= _limit} && {_hours >= (_again getOrDefault [_x, -1])}) then {
                private _sent = [markerPos _x, 1000, 2] call NIC_DRONE_fnc_search;
                // no ship near enough: maybe later
                if (_sent > 0) then {
                    _again set [_x, _hours + 6];
                    [format ["%1 (%2): %3 drones after %4 hours", markerText _x, _x, _sent, (_hours - _since) toFixed 1], "SEARCH"] call KPLIB_fnc_log;
                };
            };
        };
    } forEach _fought;
};
