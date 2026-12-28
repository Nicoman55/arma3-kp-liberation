/*
    File: fleet_manager.sqf
    Author: Claude (for Chris), 2026-12-25 / 26

    Description:
        SERVER. The enemy fleet (mods NIC HAFM Fleet, NIC HAFM Fleet Patch, HAFM) in the campaign.
        There is a fleet if the parameter "CarrierDeparture" is on and the mods are loaded (KPLIB_fleetEnabled).
        KPLIB_fleet = [state]: 0 = not here yet, 1 = at sea, 2 = completely destroyed.
        KPLIB_fleetArrival = in-game hours since campaign start when it arrives, -1 = not known yet. Set by carrier_manager.sqf
        12 hours after the carrier has left, or by check_victory_conditions.sqf: all sectors taken before the fleet is here and
        parameter "VictoryFleet" on -> last battle, 30 real minutes later.
        NIC_FLEET_stats = [shells fired, cruise missiles fired, drones lost, ships sunk, ships in total], counted by the mods.
        All of it is saved (index 27 of the save data), the ships too (class, place, damage, missiles, drones).
*/
KPLIB_fleetEnabled = {
    (missionNamespace getVariable ["KPLIB_carrierDeparture", 0]) > 0
    && {isClass (configFile >> "CfgPatches" >> "NIC_Fleet")} && {isClass (configFile >> "CfgPatches" >> "HAFM_Navy_Config")}
};
KPLIB_fleetShips = [];      // ships of the save game, until they are placed
waitUntil {!isNil "save_is_loaded" && {save_is_loaded}};

private _saved = missionNamespace getVariable ["KPLIB_fleetSaved", []];
_saved params [["_state", 0, [0]], ["_stats", [0, 0, 0, 0, 0], [[]]], ["_arrival", -1, [0]], ["_ships", [], [[]]]];
if (count _stats < 5) then {_stats = [0, 0, 0, 0, 0]};
if (_state isEqualTo 1 && {_ships isEqualTo []}) then {_state = 0};
if (isNil "KPLIB_fleetArrival") then {KPLIB_fleetArrival = _arrival};
KPLIB_fleetShips = _ships;
KPLIB_fleet = [_state];
NIC_FLEET_stats = +_stats;
private _level = ((missionNamespace getVariable ["KPLIB_difficultyLevel", 5]) max 0) min 7;
[format ["Fleet: enabled %1, level %2, state %3, arrival at hour %4, %5 ships saved, stats %6", [] call KPLIB_fleetEnabled, _level, _state, _arrival, count _ships, _stats], "FLEET"] call KPLIB_fnc_log;

if (isNil "CBA_fnc_addEventHandler") exitWith {};
["NIC_FLEET_shipJoined", {
    if !((KPLIB_fleet select 0) isEqualTo 1) then {["Fleet: at sea", "FLEET"] call KPLIB_fnc_log};
    KPLIB_fleet set [0, 1];
}] call CBA_fnc_addEventHandler;
["NIC_FLEET_gone", {
    // taken away, not sunk: it must not block the victory
    // and the next fleet comes 12 hours later
    if ((KPLIB_fleet select 0) isEqualTo 1) then {
        KPLIB_fleet set [0, 0];
        if (!isNil "KPLIB_carrier" && {!isNil "KPLIB_fnc_carrierHours"}) then {KPLIB_fleetArrival = ([KPLIB_carrier select 1] call KPLIB_fnc_carrierHours) + 12};
    };
    [] spawn check_victory_conditions;
}] call CBA_fnc_addEventHandler;
["NIC_FLEET_destroyed", {
    KPLIB_fleet set [0, 2];
    [format ["Fleet: completely destroyed, stats %1", NIC_FLEET_stats], "FLEET"] call KPLIB_fnc_log;
    [] spawn {
        [] call KPLIB_fnc_doSave;
        [] spawn check_victory_conditions;
    };
}] call CBA_fnc_addEventHandler;

if !([] call KPLIB_fleetEnabled) exitWith {};

// The fleet is as good as the difficulty of the mission. Its test helpers are off, players must not see the ships on the map
waitUntil {sleep 1; !isNil "KPLIB_fnc_carrierHours" && {!isNil "KPLIB_carrier"} && {count KPLIB_carrier > 4}};
{
    _x params ["_setting", "_value"];
    [_setting, _value, 1, "server", false] call CBA_settings_fnc_set;
} forEach [
    // debug mode off switches all test helpers off. To look into a running campaign: addon options, NIC HAFM Fleet, Debug mode
    ["NIC_HAFM_gunDifficulty", _level], ["NIC_HAFM_debug", false]
];

// Ships of the save game
if (_state isEqualTo 1) then {
    KPLIB_fleet set [0, 1];
    private _load = [_ships] spawn NIC_FLEET_fnc_loadFleet;
    waitUntil {sleep 1; scriptDone _load};
};
KPLIB_fleetShips = [];

// By difficulty: few small gunboats on the easy levels, a whole strike group at the top
private _classes = [
    ["HAFM_GunBoat_OPF"],
    ["HAFM_GunBoat_OPF", "HAFM_GunBoat_OPF"],
    ["HAFM_GunBoat_OPF", "HAFM_GunBoat_OPF", "HAFM_GunBoat_OPF"],
    ["HAFM_BUYAN", "HAFM_GunBoat_OPF"],
    ["HAFM_Admiral", "HAFM_BUYAN"],
    ["HAFM_052D", "HAFM_Admiral", "HAFM_BUYAN"],
    ["HAFM_052D", "HAFM_Admiral", "HAFM_BUYAN", "HAFM_052C"],
    ["HAFM_052D", "HAFM_Admiral", "HAFM_BUYAN", "HAFM_052C", "HAFM_052D"]
] select _level;
_classes = _classes select {isClass (configFile >> "CfgVehicles" >> _x)};

while {true} do {
    sleep 15;
    if ((KPLIB_fleet select 0) isEqualTo 0 && {GRLIB_endgame != 1}) then {
        private _hours = [KPLIB_carrier select 1] call KPLIB_fnc_carrierHours;

        // The carrier has already left in an earlier version of the mission: announce the fleet now
        if (KPLIB_fleetArrival < 0 && {(KPLIB_carrier select 0) isEqualTo 2}) then {
            KPLIB_fleetArrival = _hours + 36;
            ["STR_KPLIB_FLEET_LATE", [], false, "HQ"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
            ["Fleet: carrier has left long ago, arrival in 36 hours", "FLEET"] call KPLIB_fnc_log;
        };

        if (KPLIB_fleetArrival >= 0 && {_hours >= KPLIB_fleetArrival}) then {
            [format ["Fleet: arrives, %1", _classes], "FLEET"] call KPLIB_fnc_log;
            ["STR_KPLIB_FLEET_ARRIVED", [], false, "HQ"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
            // with tanker and guards, 32 to 38 km off the coast (NIC HAFM Fleet 0.10). All of them have to be sunk for the victory
            private _guards = [_level] call (missionNamespace getVariable ["NIC_SERVICE_fnc_guards", {[]}]);
            private _script = [_classes, _guards] spawn NIC_FLEET_fnc_addFleet;
            private _limit = diag_tickTime + 900;
            waitUntil {sleep 2; scriptDone _script || {diag_tickTime > _limit}};
            if ((KPLIB_fleet select 0) isEqualTo 0) then {
                KPLIB_fleetArrival = _hours + 1;
                ["Fleet: no place found, next try in an hour", "FLEET"] call KPLIB_fnc_log;
            };
            [] call KPLIB_fnc_doSave;
        };
    };
};
