/*
    File: fn_tintFobHouses.sqf
    Author: Nicoman (moved from the NIC fork of 'Tinter Furniture' into the mission, 12/2026)
    Date: 2026-12-10
    License: MIT License - http://www.opensource.org/licenses/MIT

    Description:
        Keeps 'Tinter Furniture' (Workshop version, unmodified) away from FOBs.
        All houses within GRLIB_fob_range of a FOB get the Tinter variable 'tint_house_blacklisted',
        so Tinter never furnishes them. Houses that were already furnished when the FOB was built are
        queued for Tinter's own dress down. Houses of a removed FOB are released again.
        Runs on every machine with interface (Tinter works client side):
        at client start, on every "GRLIB_all_fobs" broadcast, and directly after the machine that
        changes GRLIB_all_fobs broadcasts it. Harmless without Tinter.

    Parameter(s):
        NONE

    Returns:
        NOTHING
*/

if (!hasInterface || {isNil "GRLIB_all_fobs"}) exitWith {};

private _new = [];
{
    _new append ((_x nearObjects ["House_F", GRLIB_fob_range]) select {alive _x});
} forEach GRLIB_all_fobs;
_new = _new arrayIntersect _new;
private _old = missionNamespace getVariable ["KPLIB_tintFobHouses", []];

// FOB removed: Tinter may use these houses again
{_x setVariable ["tint_house_blacklisted", false]} forEach (_old - _new);

// new FOB houses: blacklist, and remove furniture that is already there
private _dressDown = [];
{
    _x setVariable ["tint_house_blacklisted", true];
    if ((_x getVariable ["tint_house_dressed", false]) && {typeOf _x != FOB_typename}) then {
        if (!isNil "tint_activeHouses") then {tint_activeHouses = tint_activeHouses - [_x]};
        if (!isNil "tint_dressDownHouses") then {
            tint_dressDownHouses pushBackUnique _x;
            _dressDown pushBack _x;
        };
    };
} forEach (_new - _old);
if (isMultiplayer && {_dressDown isNotEqualTo []} && {!isNil "CBA_fnc_globalEvent"}) then {
    ["tint_dressDownServer", [_dressDown]] call CBA_fnc_globalEvent;
};

KPLIB_tintFobHouses = _new;
