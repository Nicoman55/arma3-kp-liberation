/*
    File: fob_report_manager.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        SERVER. A drone of the enemy fleet which watches a FOB for about 3 minutes reports it, and the ship calls a battlegroup to attack it.
        Ships alone can not take a FOB, enemy soldiers have to hold it. By difficulty at most one attack per FOB every 48, 36, 24, 18 and 12
        in-game hours at level 3 to 7, never below.
        KPLIB_fobReported = [[position of the FOB, not again before this hour], ...], saved at index 28 of the save data.
*/
KPLIB_fobReported = [];
if !([] call (missionNamespace getVariable ["KPLIB_fleetEnabled", {false}])) exitWith {};
waitUntil {sleep 1; !isNil "save_is_loaded" && {save_is_loaded} && {!isNil "KPLIB_fnc_carrierHours"} && {!isNil "KPLIB_carrier"} && {!isNil "KPLIB_fleet"}};
KPLIB_fobReported = +(KPLIB_lastStandSaved param [1, [], [[]]]);
private _pause = [-1, -1, -1, 48, 36, 24, 18, 12] select (((missionNamespace getVariable ["KPLIB_difficultyLevel", 5]) max 0) min 7);
if (_pause < 0) exitWith {};

KPLIB_reportPlayers = {(allPlayers findIf {alive _x && {!(_x isKindOf "HeadlessClient_F")}}) >= 0};
private _watched = createHashMap;       // FOB -> seconds
while {GRLIB_endgame == 0 && {(KPLIB_fleet select 0) < 2}} do {
    sleep 10;
    if ((KPLIB_fleet select 0) isEqualTo 1) then {
        private _drones = [];
        {_drones append ((_x getVariable ["NIC_DRONE_list", []]) select {alive _x && {(_x getVariable ["NIC_DRONE_state", ""]) != "return"}})} forEach (missionNamespace getVariable ["NIC_FLEET_ships", []]);
        KPLIB_fobReported = KPLIB_fobReported select {(_x select 0) in GRLIB_all_fobs};
        {
            private _fob = _x;
            private _key = str _fob;
            private _sees = (_drones findIf {_x distance2D _fob < 1200}) >= 0;
            private _time = ((_watched getOrDefault [_key, 0]) + ([-10, 10] select _sees)) max 0;
            _watched set [_key, _time min 300];
            if (_time >= 180 && {!(_fob in KPLIB_sectorsUnderAttack)} && {[] call KPLIB_reportPlayers}) then {
                private _hours = [KPLIB_carrier select 1] call KPLIB_fnc_carrierHours;
                private _i = KPLIB_fobReported findIf {(_x select 0) isEqualTo _fob};
                if ((_i < 0 || {_hours >= ((KPLIB_fobReported select _i) select 1)}) && {([] call KPLIB_fnc_getOpforCap) < GRLIB_battlegroup_cap}) then {
                    private _infantry = random 100 < 45;
                    private _from = [[2000, 1000] select _infantry, 6000, false, _fob] call KPLIB_fnc_getOpforSpawnPoint;
                    private _wait = _pause;
                    if (_from isEqualTo "" || {(markerPos _from) distance2D _fob > 8000}) then {
                        _wait = 1;      // no enemy ground forces near enough
                    } else {
                        [_from, _infantry, _fob] spawn spawn_battlegroup;
                        ["STR_KPLIB_FLEET_FOBREPORT", [[_fob] call KPLIB_fnc_getFobName], false, "HQ"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
                        [format ["FOB at %1 reported, battlegroup from %2, %3 m away, infantry only %4", mapGridPosition _fob, _from, round ((markerPos _from) distance2D _fob), _infantry], "FOBREPORT"] call KPLIB_fnc_log;
                    };
                    if (_i < 0) then {KPLIB_fobReported pushBack [_fob, _hours + _wait]} else {(KPLIB_fobReported select _i) set [1, _hours + _wait]};
                    _watched set [_key, 0];
                };
            };
        } forEach +GRLIB_all_fobs;
    };
};
