/*
    File: cba_settings.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        CBA settings of the mission, category "KP Liberation". Executed by CBA at preInit on every machine
        (Extended_PreInit_EventHandlers in description.ext).
*/

[
    "KPLIB_engineersMinimum",
    "SLIDER",
    [localize "STR_CBA_ENGMINIMUM", localize "STR_CBA_ENGMINIMUM_DESC"],
    "KP Liberation",
    [0, 5000, 0, 0],
    1
] call CBA_fnc_addSetting;
