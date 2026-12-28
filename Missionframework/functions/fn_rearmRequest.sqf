/*
    File: fn_rearmRequest.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Interface for other rearm systems (mods Rearm MK6 and Rearm FSU): buys rounds from the FOB. Has to be spawned, because it
        waits for the server. Free if there is no FOB nearby or the parameter "AI Service Module" is disabled.

    Parameter(s):
        _veh        - Vehicle or static weapon                                              [OBJECT]
        _rounds     - Wanted rounds                                                         [NUMBER]
        _useLimit   - Respect the CBA option "Resources minimum limit", defaults to false    [BOOL]

    Returns:
        Rounds which were paid [NUMBER]
*/

params [["_veh", objNull, [objNull]], ["_rounds", 0, [0]], ["_useLimit", false, [false]]];

if (isNull _veh || {_rounds <= 0}) exitWith {0};
if !(missionNamespace getVariable ["KPLIB_engineersActive", false]) exitWith {_rounds};

KPLIB_rearmCount = (missionNamespace getVariable ["KPLIB_rearmCount", 0]) + 1;
private _answer = format ["KPLIB_rearmAnswer_%1", KPLIB_rearmCount];
[clientOwner, _answer, _veh, _rounds, _useLimit] remoteExecCall ["KPLIB_fnc_rearmPay", 2];

private _timeout = diag_tickTime + 10;
waitUntil {sleep 0.1; !isNil _answer || {diag_tickTime > _timeout}};
private _result = missionNamespace getVariable [_answer, 0];
missionNamespace setVariable [_answer, nil];

_result
