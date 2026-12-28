/*
    File: fn_eliteGunner.sqf
    Author: Nicoman
    Date: 2026-12-22

    Description:
        Maxes the gunner skills of an 'Elite UGV Enhanced' (vehicle variable KPLIB_eliteUgv, set when built and
        when loaded from the save). Does nothing for any other vehicle.
        setSkill needs a local unit, so the call is forwarded to the owner of the gunner. Its effect is global.

    Parameter(s):
        _veh - Vehicle [OBJECT, defaults to objNull]

    Returns:
        Skills set or forwarded [BOOL]
*/

params [["_veh", objNull, [objNull]]];

if (isNull _veh || {!(_veh getVariable ["KPLIB_eliteUgv", false])}) exitWith {false};

private _gunner = gunner _veh;
if (isNull _gunner || {isPlayer _gunner}) exitWith {false};

if (local _gunner) then {
    {
        _gunner setSkill [_x, 1];
    } forEach ["general", "aimingAccuracy", "aimingSpeed", "spotDistance", "spotTime"];
} else {
    [_veh] remoteExecCall ["KPLIB_fnc_eliteGunner", _gunner];
};

true
