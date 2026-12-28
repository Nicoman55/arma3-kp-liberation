/*
    File: fn_tintBlock.sqf
    Author: Nicoman
    Date: 2026-12-21
    License: MIT License - http://www.opensource.org/licenses/MIT

    Description:
        Keeps 'Tinter Furniture' (Workshop version, unmodified) away from one building.
        Used for the live build previews (local objects the player moves around: Tinter took them for houses
        and furnished them, the furniture stayed hanging in the air at the first position) and for buildings
        placed at a FOB (FOBs stay free of furniture, see KPLIB_fnc_tintFobHouses).
        Sets Tinter's variable 'tint_house_blacklisted' and removes furniture Tinter may already have placed
        on this machine. Call it right after creating the object and again before deleting a preview.
        Harmless without Tinter and for objects that are not houses.

    Parameter(s):
        _object - building [OBJECT, defaults to objNull]

    Returns:
        NOTHING
*/

params [["_object", objNull, [objNull]]];

if (isNull _object || {!(_object isKindOf "House_F")}) exitWith {};

_object setVariable ["tint_house_blacklisted", true];

// furniture already placed by Tinter on this machine: remove it (Tinter's own dress down does the same)
private _furniture = _object getVariable ["tint_house_objects", []];
if (_furniture isNotEqualTo []) then {
    {deleteVehicle _x} forEach _furniture;
    _object setVariable ["tint_house_objects", nil];
    _object setVariable ["tint_house_dressed", false];
};

// out of Tinter's work lists
if (!isNil "tint_activeHouses") then {tint_activeHouses = tint_activeHouses - [_object]};
if (!isNil "tint_dressUpHouses") then {tint_dressUpHouses = tint_dressUpHouses - [_object]};
