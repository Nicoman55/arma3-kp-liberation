/*
    Function: KPLIB_fnc_carrierRadio
    Author: Claude (for Chris), 2026-12-10
    Description: CLIENT. Radio message from the carrier. Parameters:
        _msg  - stringtable key or plain text [STRING]
        _args - values for %1, %2 ... in the text, stringtable keys are translated [ARRAY, defaults to []]
        _near - only players at a FOB or on the carrier [BOOL, defaults to false]
        _title - headline of the hint [STRING, defaults to "USS Freedom"]
*/
if (!hasInterface) exitWith {};
params [["_msg", "", [""]], ["_args", [], [[]]], ["_near", false, [false]], ["_title", "USS Freedom", [""]]];
if (_near && {
    ((missionNamespace getVariable ["GRLIB_all_fobs", []]) findIf {player distance2D _x < 200}) < 0
    && {(allMissionObjects "Land_Carrier_01_base_F") findIf {player distance2D _x < 250} < 0}
}) exitWith {};
private _text = if (isLocalized _msg) then {localize _msg} else {_msg};
if !(_args isEqualTo []) then {_text = format ([_text] + (_args apply {if (_x isEqualType "" && {isLocalized _x}) then {localize _x} else {_x}}))};
[GRLIB_side_friendly, "HQ"] sideChat _text;
hint parseText format ["<t size='1.3' color='#ffa500'>%2</t><br/><br/><t size='1.05'>%1</t>", _text, _title];
