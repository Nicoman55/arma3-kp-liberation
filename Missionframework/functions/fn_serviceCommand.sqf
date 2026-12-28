/*
    File: fn_serviceCommand.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Server side of the menu "Service Overview": applies a command and requests new data for the menu.

    Parameter(s):
        _owner  - Owner id of the player with the menu                                      [NUMBER]
        _cmd    - "view", "prio", "skip", "works" or "suspend"                              [STRING]
        _veh    - Vehicle for "prio", "skip" and "works"                                    [OBJECT]
        _arg    - On / off, for "works" [index of repair, refuel, rearm; on / off]          [BOOL|ARRAY]

    Returns:
        Function reached the end [BOOL]
*/

params [["_owner", 2, [0]], ["_cmd", "view", [""]], ["_veh", objNull, [objNull]], ["_arg", false, [false, []]]];

if (!isServer) exitWith {false};

if (_cmd isEqualTo "suspend") then {
    KPLIB_svcSuspended = _arg;
    [format ["All service suspended: %1", _arg], "SERVICE"] call KPLIB_fnc_log;
};

if (!isNull _veh) then {
    switch (_cmd) do {
        case "prio": {
            _veh setVariable ["KPLIB_svcPrio", [0, time max 1] select _arg];
            if (_arg) then {
                _veh setVariable ["KPLIB_svcSkip", false];
                _veh setVariable ["KPLIB_svcFails", 0];     // try again to get there
            };
        };
        case "skip": {
            _veh setVariable ["KPLIB_svcSkip", _arg];
            if (_arg) then {_veh setVariable ["KPLIB_svcPrio", 0]};
        };
        case "works": {
            _arg params ["_index", "_on"];
            private _works = +(_veh getVariable ["KPLIB_svcWorks", [true, true, true]]);
            _works set [_index, _on];
            _veh setVariable ["KPLIB_svcWorks", _works];
        };
    };
};

if (isNil "KPLIB_svcViewers") then {KPLIB_svcViewers = []};
KPLIB_svcViewers pushBackUnique _owner;
KPLIB_svcRefresh = true;

true
