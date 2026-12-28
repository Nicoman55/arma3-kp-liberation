/*
    Function: KPLIB_fnc_carrierRelocate
    Author: Claude (for Chris), 2026-12-10
    Description: Runs where the unit is local. Moves a unit off the departing carrier.
    Parameter(s): _unit [OBJECT], _pos [POSITION ATL]
*/
params ["_unit", "_pos"];
if (!local _unit || {!alive _unit}) exitWith {};
if (vehicle _unit != _unit) then {moveOut _unit};
_unit setPosATL _pos;
