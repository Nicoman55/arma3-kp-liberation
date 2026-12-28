/*
    File: fn_isElectric.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Small flying drones (AR-2 Darter, AL-6 Pelican and alike) run on a battery instead of fuel.

    Parameter(s):
        _veh - Vehicle [OBJECT]

    Returns:
        Vehicle has a battery [BOOL]
*/

params [["_veh", objNull, [objNull]]];

unitIsUAV _veh && {_veh isKindOf "Air"} && {_veh isKindOf "UAV_01_base_F" || {_veh isKindOf "UAV_06_base_F"} || {(getMass _veh) < 100}}
