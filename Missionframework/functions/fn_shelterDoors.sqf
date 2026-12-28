/*
    File: fn_shelterDoors.sqf
    Function: KPLIB_fnc_shelterDoors
    Author: Claude (for Chris), 2026-12-26

    Description:
        Doors of the vehicle shelters (KPLIB_shelters: industrial shed, airport hangar). Closed doors hide vehicles from the drones of the
        enemy fleet, so they are part of the save game.

    Parameter(s):
        _building - Shelter [OBJECT]
        _doors    - Position of every door, 0 = closed, 1 = open [ARRAY]. Without it the doors are only read

    Returns:
        Position of every door, [] for all other buildings [ARRAY]
*/
params [["_building", objNull, [objNull]], ["_doors", [], [[]]]];
if ((KPLIB_shelters findIf {(_x select 0) isEqualTo (typeOf _building)}) < 0) exitWith {[]};
{_building animateSource [format ["Door_%1_sound_source", _forEachIndex + 1], _x, true]} forEach _doors;
private _result = [];
for "_i" from 1 to getNumber (configOf _building >> "numberOfDoors") do {
    _result pushBack ([0, 1] select ((_building animationSourcePhase format ["Door_%1_sound_source", _i]) > 0.1));
};
_result
