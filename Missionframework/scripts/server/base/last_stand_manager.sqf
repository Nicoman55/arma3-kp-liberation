/*
    File: last_stand_manager.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        SERVER. Parameter "LastStand": the campaign can be lost once the carrier is gone.
        A way back into the game is a FOB, a FOB box or truck or a respawn truck, wherever it stands (it is saved everywhere, fn_getSaveData.sqf).
        Without any way back:
        - the last player on the island is dead, or has left with the button of the menu: defeat, the save is deleted
        - survivors, civil reputation above 0 and at least one own sector: after one in-game hour a rumour, a FOB container somewhere around
          one of these sectors. It is no way back before somebody has found it
        - survivors lost by a crash or a restart of the server: one last chance, a FOB container at one of our sectors. Once until there is a FOB again
        Parameter off: carrier_manager.sqf gives a free container as before.
        KPLIB_lsState = [last chance used, rumour told, hour of the loss], saved with KPLIB_fobReported at index 28 of the save data
*/
KPLIB_noWayBack = false;
publicVariable "KPLIB_noWayBack";
if (KPLIB_lastStand isEqualTo 0) exitWith {};
waitUntil {sleep 1; !isNil "save_is_loaded" && {save_is_loaded} && {!isNil "KPLIB_fnc_carrierHours"} && {!isNil "KPLIB_carrier"} && {count KPLIB_carrier > 4}};

KPLIB_lsState = +(KPLIB_lastStandSaved param [0, [false, false, -1], [[]]]);
if !(count KPLIB_lsState isEqualTo 3) then {KPLIB_lsState = [false, false, -1]};
KPLIB_lsRumourBox = objNull;
KPLIB_lsLeaving = [];       // UIDs of the players who have confirmed that they leave for good

// boxes, trucks and mobile respawns
KPLIB_lsVehicles = {
    private _list = ((entities FOB_box_typename) + (entities FOB_truck_typename)) select {alive _x && {!(_x getVariable ["KPLIB_rumour", false])}};
    if (KP_liberation_mobilerespawn) then {_list append ([] call KPLIB_fnc_getMobileRespawns)};
    _list
};
// all players: [UID, on the island and alive, unit]. Who waits for the deployment is not on the island
KPLIB_lsPlayers = {
    (allPlayers select {!(_x isKindOf "HeadlessClient_F")}) apply {[getPlayerUID _x, alive _x && {_x distance2D (markerPos GRLIB_respawn_marker) > 200}, _x]}
};
KPLIB_lsBox = {
    params ["_sector", "_max"];
    private _pos = (markerPos _sector) findEmptyPosition [15, _max, FOB_box_typename];
    if (_pos isEqualTo []) exitWith {objNull};
    private _box = ([FOB_box_typename, FOB_truck_typename] select KP_liberation_fob_vehicle) createVehicle _pos;
    [_box, true] call KPLIB_fnc_clearCargo;
    [_box] call KPLIB_fnc_addObjectInit;
    _box
};
KPLIB_lsRumourEnd = {
    deleteMarker "KPLIB_rumour_zone";
    deleteMarker "KPLIB_rumour_text";
    if (!isNull KPLIB_lsRumourBox) then {KPLIB_lsRumourBox setVariable ["KPLIB_rumour", false, true]};
    KPLIB_lsRumourBox = objNull;
};
KPLIB_lsLog = {[_this, "LASTSTAND"] call KPLIB_fnc_log};

["KPLIB_lsLeave", {
    params ["_uid", "_leaves", "_host"];
    KPLIB_lsLeaving = KPLIB_lsLeaving - [_uid];
    if (!_leaves || {!KPLIB_noWayBack}) exitWith {};
    KPLIB_lsLeaving pushBack _uid;
    // the host takes the whole game with him, there is no time to wait
    if (_host) then {
        "the host leaves without a way back, save deleted" call KPLIB_lsLog;
        KPLIB_saveClosed = true;
        profileNamespace setVariable [GRLIB_save_key, nil];
        saveProfileNamespace;
        [true] spawn check_victory_conditions;
    };
}] call CBA_fnc_addEventHandler;

private _lost = 0;              // seconds without a way back
private _empty = 0;             // seconds without a survivor
private _before = [];           // UIDs of the survivors
private _crashed = true;        // after loading nobody is on the island: that is nobody's fault
private _seen = false;           // somebody was on the island since the start of the server
"active" call KPLIB_lsLog;
while {GRLIB_endgame == 0} do {
    sleep 3;
    if ((KPLIB_carrier select 0) isEqualTo 2) then {
        private _vehicles = [] call KPLIB_lsVehicles;
        private _players = [] call KPLIB_lsPlayers;
        private _survivors = _players select {_x select 1};
        private _uids = _survivors apply {_x select 0};

        if !(GRLIB_all_fobs isEqualTo [] && {_vehicles isEqualTo []}) then {
            _lost = 0;
            _empty = 0;
            // who dies while there is still a way back is simply dead. Nobody connected or nobody deployed yet: no defeat behind their backs
            _seen = _seen || {!(_uids isEqualTo [])};
            _crashed = !_seen || {_players isEqualTo []};
            if (KPLIB_noWayBack) then {
                KPLIB_noWayBack = false;
                publicVariable "KPLIB_noWayBack";
                "there is a way back again" call KPLIB_lsLog;
            };
            if !(GRLIB_all_fobs isEqualTo []) then {
                if !(isNull KPLIB_lsRumourBox) then {[] call KPLIB_lsRumourEnd};
                KPLIB_lsState = [false, false, -1];
            };
        } else {
            _lost = _lost + 3;
            // 15 seconds, because a box is gone for a moment while the FOB is being built
            if (_lost >= 15) then {
                private _hours = [KPLIB_carrier select 1] call KPLIB_fnc_carrierHours;
                if (!KPLIB_noWayBack) then {
                    KPLIB_noWayBack = true;
                    publicVariable "KPLIB_noWayBack";
                    if ((KPLIB_lsState select 2) < 0) then {
                        KPLIB_lsState set [2, _hours];
                        ["STR_KPLIB_LS_BEGIN", [], false, "HQ"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
                    };
                    format ["no way back, %1 survivors", count _uids] call KPLIB_lsLog;
                    [] call KPLIB_fnc_doSave;
                };

                // somebody has gone: on purpose or by a crash?
                private _here = _players apply {_x select 0};
                {
                    if (!(_x in _here) && {!(_x in KPLIB_lsLeaving)}) then {
                        _crashed = true;
                        "a survivor has lost the connection" call KPLIB_lsLog;
                    };
                } forEach _before;

                if !(_uids isEqualTo []) then {
                    _empty = 0;
                    if (!_seen) then {_seen = true; _crashed = false};      // somebody is on the island, from now on it counts
                    KPLIB_lsState params ["", "_told", "_since"];
                    if (!_told && {_hours - _since >= 1} && {KP_liberation_civ_rep > 0} && {!(blufor_sectors isEqualTo [])}) then {
                        private _sector = selectRandom blufor_sectors;
                        private _box = [_sector, 300] call KPLIB_lsBox;
                        if (!isNull _box) then {
                            KPLIB_lsState set [1, true];
                            KPLIB_lsRumourBox = _box;
                            _box setVariable ["KPLIB_rumour", true, true];
                            private _middle = _box getPos [random 380, random 360];
                            createMarker ["KPLIB_rumour_zone", _middle];
                            "KPLIB_rumour_zone" setMarkerShape "ELLIPSE";
                            "KPLIB_rumour_zone" setMarkerSize [500, 500];
                            "KPLIB_rumour_zone" setMarkerBrush "FDiagonal";
                            "KPLIB_rumour_zone" setMarkerColor "ColorYellow";
                            createMarker ["KPLIB_rumour_text", _middle];
                            "KPLIB_rumour_text" setMarkerType "hd_unknown";
                            "KPLIB_rumour_text" setMarkerColor "ColorYellow";
                            ["STR_KPLIB_LS_RUMOUR", [markerText _sector], false, "Informant"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
                            format ["rumour: container at %1, %2", mapGridPosition _box, markerText _sector] call KPLIB_lsLog;
                        };
                    };
                    if (!isNull KPLIB_lsRumourBox && {alive KPLIB_lsRumourBox} && {(_survivors findIf {((_x select 2) distance KPLIB_lsRumourBox) < 25}) >= 0}) then {
                        [] call KPLIB_lsRumourEnd;
                        ["STR_KPLIB_LS_FOUND", [], false, "HQ"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
                        "the container has been found" call KPLIB_lsLog;
                    };
                } else {
                    _empty = _empty + 3;
                    if (_empty >= 15) then {
                        if (_crashed && {!(KPLIB_lsState select 0)}) then {
                            if !(_players isEqualTo []) then {
                                private _places = [blufor_sectors, sectors_allSectors] select (blufor_sectors isEqualTo []);
                                private _box = [selectRandom _places, 300] call KPLIB_lsBox;
                                if (!isNull _box) then {
                                    KPLIB_lsState set [0, true];
                                    _crashed = false;
                                    _seen = true;
                                    ["STR_KPLIB_LS_CHANCE", [mapGridPosition _box], false, "HQ"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
                                    format ["last chance: container at %1", mapGridPosition _box] call KPLIB_lsLog;
                                };
                            };
                        } else {
                            // after a second crash wait until somebody comes back, he should see the end
                            if (!_crashed || {!(_players isEqualTo [])}) then {
                                "defeat" call KPLIB_lsLog;
                                [true] spawn check_victory_conditions;
                                sleep 10;
                            };
                        };
                    };
                };
            };
        };
        _before = _uids;
    };
};
