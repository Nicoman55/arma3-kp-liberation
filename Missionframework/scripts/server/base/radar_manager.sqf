/*
    File: radar_manager.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        SERVER. The radar dome of a FOB (KP_liberation_air_vehicle_building) sees enemy drones, cruise missiles and artillery
        shells within 16 km, in every direction, mountains do not block it. As long as one dome stands,
        - all players get the picture once per second for the map (CBA event KPLIB_radarPicture, scripts\client\markers\radar_map.sqf)
        - drones and cruise missiles go to the data link of our side (Mammoth and everything else which receives remote targets).
          Shells can not: Arma's radars know no shells. Vehicles of our side with a radar are switched to receive the data link.
        Cruise missiles come from the mod NIC HAFM Fleet Patch (NIC_HAFM_cruiseFlying), their radar target from the mod Mammoth
        (HTNK_fnc_cruiseTarget, asks for KPLIB_radarOn), shells from scripts\shared\radar_shells.sqf of the machine that fires.
        KPLIB_radarContacts = [[kind, position [x, y], speed [x, y] in m/s, height above ground], ...], kind 0 = drone, 1 = cruise missile, 2 = shell
        Shells also have [..., point of impact [x, y] or [] = not known yet, seconds until then]
*/
if (isNil "CBA_fnc_targetEvent") exitWith {};
waitUntil {sleep 1; !isNil "save_is_loaded" && {save_is_loaded} && {!isNil "GRLIB_all_fobs"} && {!isNil "KP_liberation_air_vehicle_building"}};

KPLIB_radarRange = 16000;
KPLIB_radarOn = false;
KPLIB_radarDomes = [];
KPLIB_radarTypes = createHashMap;       // class name -> has a radar
KPLIB_radarContacts = [];
KPLIB_radarShells = createHashMap;      // number of the machine -> [time, [[position ASL, velocity], ...]]
["KPLIB_radarShells", {
    params ["_machine", "_list"];
    KPLIB_radarShells set [_machine, [time, _list]];
}] call CBA_fnc_addEventHandler;

private _nextDomes = 0;
private _nextLink = 0;
private _nextDrones = 0;
private _drones = [];
private _hadContacts = false;

while {true} do {
    sleep 1;

    // the domes: near the FOBs, like the check for the air vehicles
    if (time >= _nextDomes) then {
        _nextDomes = time + 10;
        private _found = [];
        {
            {_found pushBackUnique _x} forEach (nearestObjects [_x, [KP_liberation_air_vehicle_building], GRLIB_fob_range * 1.2]);
        } forEach GRLIB_all_fobs;
        KPLIB_radarDomes = _found select {typeOf _x == KP_liberation_air_vehicle_building};

        // Sentinel, jets and attack helicopters have a radar, but do not listen to the data link by themselves
        if (KPLIB_radarOn) then {
            {
                private _type = typeOf _x;
                private _radar = KPLIB_radarTypes get _type;
                if (isNil "_radar") then {
                    _radar = isClass (configOf _x >> "Components" >> "SensorsManagerComponent" >> "Components" >> "ActiveRadarSensorComponent");
                    KPLIB_radarTypes set [_type, _radar];
                };
                if (_radar && {alive _x} && {side group ((crew _x) param [0, objNull]) isEqualTo GRLIB_side_friendly} && {!((_x getVariable ["KPLIB_radarLink", -1]) isEqualTo (owner _x))}) then {
                    _x setVariable ["KPLIB_radarLink", owner _x];
                    [_x, true] remoteExec ["setVehicleReceiveRemoteTargets", _x];
                };
            } forEach vehicles;
        };
    };
    KPLIB_radarDomes = KPLIB_radarDomes select {alive _x};
    private _on = !(KPLIB_radarDomes isEqualTo []);
    if !(_on isEqualTo KPLIB_radarOn) then {
        KPLIB_radarOn = _on;
        publicVariable "KPLIB_radarOn";
        [["off, no dome left", "on"] select _on, "RADAR"] call KPLIB_fnc_log;
    };

    private _contacts = [];
    if (_on) then {
        private _places = KPLIB_radarDomes apply {getPosWorld _x};
        private _inRange = {
            params ["_pos"];
            (_places findIf {_x distance2D _pos < KPLIB_radarRange}) >= 0
        };
        private _add = {
            params ["_kind", "_pos", "_vel"];
            _contacts pushBack [_kind, [round (_pos select 0), round (_pos select 1)], [round (_vel select 0), round (_vel select 1)], round ((_pos select 2) - ((getTerrainHeightASL _pos) max 0))];
        };
        private _link = [];

        if (time >= _nextDrones) then {
            _nextDrones = time + 5;
            _drones = vehicles select {_x isKindOf "Air" && {unitIsUAV _x} && {alive _x} && {[side group ((crew _x) param [0, objNull]), GRLIB_side_friendly] call BIS_fnc_sideIsEnemy}};
        };
        {
            if (alive _x && {!isTouchingGround _x} && {[_x] call _inRange}) then {
                [0, getPosASL _x, velocity _x] call _add;
                _link pushBack _x;
            };
        } forEach _drones;

        {
            _x params ["_missile", "_side"];
            if (alive _missile && {[_side, GRLIB_side_friendly] call BIS_fnc_sideIsEnemy} && {[_missile] call _inRange}) then {
                [1, getPosASL _missile, velocity _missile] call _add;
                private _target = _missile getVariable ["HTNK_cruiseTarget", objNull];
                if (!isNull _target) then {_link pushBack _target};
            };
        } forEach (missionNamespace getVariable ["NIC_HAFM_cruiseFlying", []]);

        {
            _y params ["_time", "_list"];
            if (time - _time < 2.5) then {
                {
                    if ([_x select 0] call _inRange) then {
                        [2, _x select 0, _x select 1] call _add;
                        (_contacts select (count _contacts - 1)) append [_x param [2, []], _x param [3, 0]];
                    };
                } forEach _list;
            };
        } forEach KPLIB_radarShells;

        if (time >= _nextLink) then {
            _nextLink = time + 2;
            {GRLIB_side_friendly reportRemoteTarget [_x, 5]} forEach _link;
        };
    };
    KPLIB_radarContacts = _contacts;

    // one last empty picture clears the map
    private _has = !(_contacts isEqualTo []);
    if (_has || _hadContacts) then {
        private _players = allPlayers select {!(_x isKindOf "HeadlessClient_F")};
        if !(_players isEqualTo []) then {["KPLIB_radarPicture", [_contacts], _players] call CBA_fnc_targetEvent};
    };
    _hadContacts = _has;
};
