/*
    File: fn_rearmAnswer.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Receives the answer of the server for KPLIB_fnc_rearmRequest.

    Parameter(s):
        _answer - Name of the variable  [STRING]
        _rounds - Paid rounds           [NUMBER]

    Returns:
        Function reached the end [BOOL]
*/

params [["_answer", "", [""]], ["_rounds", 0, [0]]];

missionNamespace setVariable [_answer, _rounds];

true
