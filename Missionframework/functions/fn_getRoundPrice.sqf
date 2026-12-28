/*
    File: fn_getRoundPrice.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Price list: ammo resource per missile, rocket or shell of heavy weapons. 0 = no fixed price, the recycling value counts.

    Parameter(s):
        _veh - Vehicle or static weapon [OBJECT]

    Returns:
        Price per round [NUMBER]
*/

params [["_veh", objNull, [objNull]]];

private _prices = [
    [["SAM_System_01_base_F", "SAM_System_02_base_F", "SAM_System_03_base_F", "SAM_System_04_base_F"], 5],  // surface to air missiles
    [["MBT_01_mlrs_base_F", "Truck_02_MRL_base_F"], 3],                                                     // Sandstorm, Zamak MRL
    [["StaticMortar", "AT_01_base_F", "AA_01_base_F"], 1],                                                  // mortars, static Titan AT / AA
    [["MBT_01_arty_base_F", "MBT_02_arty_base_F"], 2]                                                       // Scorcher, Sochor
];
private _index = _prices findIf {((_x select 0) findIf {_veh isKindOf _x}) > -1};
if (_index > -1) exitWith {(_prices select _index) select 1};

// Every other gun with an artillery computer, e.g. M119
[0, 2] select ((getNumber (configOf _veh >> "artilleryScanner")) isEqualTo 1)
