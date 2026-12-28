/*
    File: fn_engineerAct.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Orders for an engineer of the vehicle service. Forwards itself to the owner of the unit.

    Parameter(s):
        _unit   - Engineer                                                                  [OBJECT]
        _mode   - "move", "work" or "stop"                                                [STRING]
        _arg    - move: position / work: vehicle / stop: position to return to or []        [ARRAY|OBJECT]
        _place  - work: exact place (ASL) on a roof / stop: place on the roof (ATL) from where the unit finds its way down  [ARRAY]

    Returns:
        Function reached the end [BOOL]
*/

params [["_unit", objNull, [objNull]], ["_mode", "", [""]], ["_arg", [], [[], objNull]], ["_place", [], [[]]]];

if (isNull _unit) exitWith {false};
if (!local _unit) exitWith {_this remoteExecCall ["KPLIB_fnc_engineerAct", _unit]; true};

switch (_mode) do {
    case "move": {
        _unit doMove _arg;
    };

    case "work": {
        doStop _unit;
        _unit setVariable ["KPLIB_svcAnim", "inbasemoves_repairvehicleknl"];
        if ((_unit getVariable ["KPLIB_svcEh", -1]) < 0) then {
            // Repeat the animation for as long as the engineer works
            _unit setVariable ["KPLIB_svcEh", _unit addEventHandler ["AnimDone", {
                params ["_unit", "_anim"];
                private _work = _unit getVariable ["KPLIB_svcAnim", ""];
                if (!(_work isEqualTo "") && {(toLower _anim) isEqualTo _work} && {alive _unit} && {!(_unit getVariable ["ACE_isUnconscious", false])}) then {
                    _unit switchMove _work;
                    _unit playMoveNow _work;
                };
            }]];
        };
        [_unit, _arg, _place] spawn {
            params ["_unit", "_veh", "_place"];
            _unit action ["SwitchWeapon", _unit, _unit, 100];
            sleep 2;
            private _work = _unit getVariable ["KPLIB_svcAnim", ""];
            if (_work isEqualTo "" || {!alive _unit} || {_unit getVariable ["ACE_isUnconscious", false]}) exitWith {};
            {_unit disableAI _x} forEach ["MOVE", "ANIM"];
            if !(_place isEqualTo []) then {_unit setPosASL _place};        // last few metres, there are no paths beside a drone
            _unit setDir (_unit getDir _veh);
            _unit switchMove _work;
            _unit playMoveNow _work;
        };
    };

    case "stop": {
        private _working = !((_unit getVariable ["KPLIB_svcAnim", ""]) isEqualTo "");
        _unit setVariable ["KPLIB_svcAnim", ""];
        _unit removeEventHandler ["AnimDone", _unit getVariable ["KPLIB_svcEh", -1]];
        _unit setVariable ["KPLIB_svcEh", -1];
        {_unit enableAI _x} forEach ["MOVE", "ANIM"];
        if (alive _unit && {!(_unit getVariable ["ACE_isUnconscious", false])}) then {
            if (_working && {isNull objectParent _unit}) then {
                _unit switchMove "";
                _unit selectWeapon (primaryWeapon _unit);
                if !(_place isEqualTo []) then {_unit setPosATL _place};
            };
            if (_arg isEqualType [] && {!(_arg isEqualTo [])}) then {
                _unit doMove _arg;
            } else {
                _unit doFollow (leader _unit);
            };
        };
    };
};

true
