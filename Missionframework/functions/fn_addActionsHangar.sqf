/*
    File: fn_addActionsHangar.sqf
    Function: KPLIB_fnc_addActionsHangar
    Author: Claude (for Chris), 2026-12-26

    Description:
        CLIENT. Actions for the two big sliding doors of the airport hangar. The building has them, but Arma gives no action for them.

    Parameter(s):
        _hangar - Hangar [OBJECT]
*/
if (!hasInterface) exitWith {};
params [["_hangar", objNull, [objNull]]];
if (isNull _hangar) exitWith {};
{
    _x params ["_key", "_phase", "_condition"];
    _hangar addAction [
        format ["<t color='#FFFF00'>%1</t>", localize _key],
        {
            params ["_hangar", "", "", "_phase"];
            {_hangar animateSource [_x, _phase]} forEach ["Door_2_sound_source", "Door_3_sound_source"];
        },
        _phase, 5, false, true, "", _condition, 40
    ];
} forEach [
    ["STR_KPLIB_HANGAR_CLOSE", 0, "alive _target && {(_target animationSourcePhase 'Door_2_sound_source') > 0.95}"],
    ["STR_KPLIB_HANGAR_OPEN", 1, "alive _target && {(_target animationSourcePhase 'Door_2_sound_source') < 0.05}"]
];
