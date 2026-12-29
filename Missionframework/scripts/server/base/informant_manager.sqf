/*
    File: informant_manager.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        SERVER. Informants tell the players about the enemy fleet, the more the civilians like them (KP_liberation_civ_rep):
        above 10: once, soon after the fleet has arrived: it has drones, "eyes in the sky"
        above 30: rough direction of the tanker, about 18 in-game hours after it has stopped at a new position
        above 50: direction and rough distance from the coast, about 6 hours after it has stopped
        above 70: a report every morning around 9 am as well
        10 or less: nothing at all.
        Nothing gets lost while nobody is playing: the informants wait for a player.
        KPLIB_informant = [hour since when the tanker lies there (-1 = under way), hours until the direction is known,
        hours until the distance is known, direction told, distance told, date of the last morning report, eyes told]
        Saved as 5th value of the fleet entry (index 27 of the save data).
*/
if !([] call (missionNamespace getVariable ["KPLIB_fleetEnabled", {false}])) exitWith {};
waitUntil {sleep 1; !isNil "KPLIB_fnc_carrierHours" && {!isNil "KPLIB_carrier"} && {!isNil "KPLIB_fleet"} && {!isNil "KP_liberation_civ_rep"}};

private _new = [-1, 18, 6, false, false, [], false];
private _saved = (missionNamespace getVariable ["KPLIB_fleetSaved", []]) param [4, [], [[]]];
KPLIB_informant = if (count _saved isEqualTo count _new) then {+_saved} else {+_new};

// somebody there who can hear it
KPLIB_informantListener = {(allPlayers findIf {alive _x && {!(_x isKindOf "HeadlessClient_F")}}) >= 0};

KPLIB_informantTell = {
    params ["_key", ["_args", []]];
    [_key, _args, false, "Informant"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
    [format ["%1 %2, civil reputation %3", _key, _args, KP_liberation_civ_rep], "INFORMANT"] call KPLIB_fnc_log;
};

// [stringtable key of the direction seen from the middle of the island, from km, to km]
KPLIB_informantWhere = {
    params ["_tanker"];
    private _pos = (getPosWorld _tanker) select [0, 2];
    private _middle = [worldSize / 2, worldSize / 2];
    private _dist = (_middle distance2D _pos) - worldSize / 2;
    if (!isNil "NIC_PATROL_grid" && {!isNil "NIC_PATROL_fnc_coastDist"}) then {_dist = [_pos, 1000] call NIC_PATROL_fnc_coastDist};
    private _from = 5 * floor ((_dist max 0) / 5000);
    [format ["STR_KPLIB_INFORMANT_DIR%1", (round ((_middle getDir _pos) / 45)) % 8], _from, _from + 5]
};

private _reportTime = 8.75 + random 0.5;
while {GRLIB_endgame != 1 && {(KPLIB_fleet select 0) < 2}} do {
    sleep 20;
    if ((KPLIB_fleet select 0) isEqualTo 1 && {!(missionNamespace getVariable ["NIC_FLEET_arriving", false])}) then {
        private _hours = [KPLIB_carrier select 1] call KPLIB_fnc_carrierHours;
        private _rating = KP_liberation_civ_rep;
        private _tanker = missionNamespace getVariable ["NIC_FLEET_tanker", objNull];
        private _afloat = alive _tanker;

        // has the tanker stopped at a new position, or is it under way?
        private _lies = _afloat && {(_tanker getVariable ["NIC_PATROL_pause", 0]) > 0};
        if (_lies && {(KPLIB_informant select 0) < 0}) then {
            KPLIB_informant set [0, _hours];
            KPLIB_informant set [1, 16 + random 4];
            KPLIB_informant set [2, 5 + random 2];
            KPLIB_informant set [3, false];
            KPLIB_informant set [4, false];
            [format ["the tanker has stopped at %1", (getPosWorld _tanker) apply {round _x}], "INFORMANT"] call KPLIB_fnc_log;
        };
        if (!_lies) then {KPLIB_informant set [0, -1]};

        if (_rating > 10 && {[] call KPLIB_informantListener}) then {
            KPLIB_informant params ["_since", "_needDir", "_needDist", "_toldDir", "_toldDist", "_lastReport", "_toldEyes"];
            private _time = [-1, _hours - _since] select _lies;
            private _knowsDir = _rating > 30 && {_time >= _needDir};
            private _knowsDist = _rating > 50 && {_time >= _needDist};

            if (!_toldEyes && {_hours >= KPLIB_fleetArrival + 1}) exitWith {
                KPLIB_informant set [6, true];
                ["STR_KPLIB_INFORMANT_EYES"] call KPLIB_informantTell;
            };

            private _today = date select [0, 3];
            if (_rating > 70 && {daytime >= _reportTime} && {daytime < 12} && {!(_lastReport isEqualTo _today)}) exitWith {
                KPLIB_informant set [5, _today];
                _reportTime = 8.75 + random 0.5;
                private _ships = {alive _x} count (missionNamespace getVariable ["NIC_FLEET_ships", []]);
                switch (true) do {
                    case (!_afloat): {["STR_KPLIB_INFORMANT_DAILY_SUNK", [_ships]] call KPLIB_informantTell};
                    case (_knowsDist): {
                        KPLIB_informant set [3, true];
                        KPLIB_informant set [4, true];
                        ["STR_KPLIB_INFORMANT_DAILY_POS", [_ships] + ([_tanker] call KPLIB_informantWhere)] call KPLIB_informantTell;
                    };
                    default {["STR_KPLIB_INFORMANT_DAILY_MOVED", [_ships]] call KPLIB_informantTell};
                };
            };

            if (_knowsDist && {!_toldDist}) exitWith {
                KPLIB_informant set [3, true];
                KPLIB_informant set [4, true];
                ["STR_KPLIB_INFORMANT_DISTANCE", [_tanker] call KPLIB_informantWhere] call KPLIB_informantTell;
            };
            if (_knowsDir && {!_toldDir}) then {
                KPLIB_informant set [3, true];
                ["STR_KPLIB_INFORMANT_DIRECTION", ([_tanker] call KPLIB_informantWhere) select [0, 1]] call KPLIB_informantTell;
            };
        };
    };
};
