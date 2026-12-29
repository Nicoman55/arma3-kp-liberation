/*
    File: fleet_param_check.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        CLIENT. Tells the players shortly after the start if the parameters of the block "Enemy fleet" contradict each other:
        victory over the fleet or last stand without the main switch, or the main switch without the mods. Changes nothing.
        KPLIB_fleetParamCheck returns [stringtable key, values] or [] = everything fits
*/
KPLIB_fleetParamCheck = {
    params ["_fleet", "_victory", "_lastStand", "_mods", "_departed"];
    if (_fleet > 0) exitWith {
        [["STR_KPLIB_CHECK_NOMODS", []], []] select _mods
    };
    private _useless = [];
    if (_victory isEqualTo 1) then {_useless pushBack localize "STR_PARAMS_VICTORYFLEET"};
    // the last stand goes on if the carrier has already left in this campaign
    if (_lastStand isEqualTo 1 && {!_departed}) then {_useless pushBack localize "STR_PARAMS_LASTSTAND"};
    if (_useless isEqualTo []) exitWith {[]};
    ["STR_KPLIB_CHECK_NOFLEET", [_useless joinString " + ", localize "STR_PARAMS_CARRIERDEPARTURE"]]
};
if (!hasInterface) exitWith {};

waitUntil {sleep 1; !isNil "KPLIB_carrierDeparted" && {!isNil "introDone"} && {introDone} && {alive player} && {player distance2D (markerPos GRLIB_respawn_marker) > 200}};
sleep 15;
private _result = [
    KPLIB_carrierDeparture, KPLIB_victoryFleet, KPLIB_lastStand,
    isClass (configFile >> "CfgPatches" >> "NIC_Fleet") && {isClass (configFile >> "CfgPatches" >> "HAFM_Navy_Config")},
    KPLIB_carrierDeparted
] call KPLIB_fleetParamCheck;
if !(_result isEqualTo []) then {[_result select 0, _result select 1, false, "HQ"] call KPLIB_fnc_carrierRadio};
