/*
    File: radar_shells.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        EVERY MACHINE (server, headless clients, players). Enemy artillery and naval shells for the radar dome: a shell exists with its real
        path only where it was fired, so this machine tells the server once per second where its shells are (radar_manager.sqf),
        where they will hit and when, like the artillery computer.
        Counts: shells and rockets of vehicles with an artillery computer, shells of ships. No tank shells, no bullets.
        KPLIB_radarMine = [[shell, air friction, gravity, motor burns until (time), point of impact [x, y] or [], time of impact, next calculation], ...]
*/
if (isNil "CBA_fnc_addClassEventHandler") exitWith {};
KPLIB_radarMine = [];

// flies the rest of the way in steps of 0.2 s, the last one again in steps of 0.01 s (flat naval shells). Returns [point of impact [x, y], seconds] or []
KPLIB_radarImpact = {
    params ["_pos", "_vel", "_friction", "_gravity"];
    _pos params ["_x0", "_y0", "_z"];
    _vel params ["_vx", "_vy", "_vz"];
    private _dt = 0.2;
    private _t = 0;
    private _res = [];
    while {_t < 180} do {
        private _drag = _friction * sqrt (_vx * _vx + _vy * _vy + _vz * _vz);
        private _ax = _drag * _vx;
        private _ay = _drag * _vy;
        private _az = _drag * _vz - _gravity;
        private _old = [_x0, _y0, _z, _vx, _vy, _vz, _t];
        _x0 = _x0 + (_vx + _ax * _dt / 2) * _dt;
        _y0 = _y0 + (_vy + _ay * _dt / 2) * _dt;
        _z = _z + (_vz + _az * _dt / 2) * _dt;
        _vx = _vx + _ax * _dt;
        _vy = _vy + _ay * _dt;
        _vz = _vz + _az * _dt;
        _t = _t + _dt;
        private _ground = (getTerrainHeightASL [_x0, _y0]) max 0;
        if (_z <= _ground) then {
            if (_dt < 0.1) then {
                _res = [[round _x0, round _y0], _t];
                _t = 1000;
            } else {
                _x0 = _old select 0; _y0 = _old select 1; _z = _old select 2;
                _vx = _old select 3; _vy = _old select 4; _vz = _old select 5;
                _t = _old select 6;
                _dt = 0.01;
            };
        };
    };
    _res
};

KPLIB_radarFired = {
    params ["_vehicle", "", "", "", "_ammo", "", "_shell"];
    if (!(missionNamespace getVariable ["KPLIB_radarOn", false]) || {isNull _shell} || {!local _shell} || {!local _vehicle}) exitWith {};     // other machines have a copy of the shell as well
    if !([side group ((crew _vehicle) param [0, objNull]), GRLIB_side_friendly] call BIS_fnc_sideIsEnemy) exitWith {};
    private _cfg = configFile >> "CfgAmmo" >> _ammo;
    private _kind = toLower getText (_cfg >> "simulation");
    private _artillery = getNumber (configOf _vehicle >> "artilleryScanner") > 0 && {_kind in ["shotshell", "shotrocket", "shotsubmunitions"]};
    if (!_artillery && {!(_vehicle isKindOf "Ship") || {_kind != "shotshell"}}) exitWith {};
    private _gravity = if (isNumber (_cfg >> "coefGravity")) then {getNumber (_cfg >> "coefGravity")} else {1};
    private _burn = [0, getNumber (_cfg >> "initTime") + getNumber (_cfg >> "thrustTime")] select (_kind == "shotrocket");
    KPLIB_radarMine pushBack [_shell, getNumber (_cfg >> "airFriction"), 9.81 * _gravity, time + _burn, [], 0, 0];
    if (count KPLIB_radarMine > 1) exitWith {};     // is running already
    [{
        params ["", "_handle"];
        KPLIB_radarMine = KPLIB_radarMine select {alive (_x select 0)};
        {
            _x params ["_shell", "_friction", "_gravity", "_burns", "", "", "_next"];
            if (time > _burns && {time >= _next}) then {
                private _hit = [getPosASL _shell, velocity _shell, _friction, _gravity] call KPLIB_radarImpact;
                if !(_hit isEqualTo []) then {
                    _x set [4, _hit select 0];
                    _x set [5, time + (_hit select 1)];
                };
                _x set [6, time + 3];
            };
        } forEach KPLIB_radarMine;
        ["KPLIB_radarShells", [clientOwner, KPLIB_radarMine apply {[getPosASL (_x select 0), velocity (_x select 0), _x select 4, round (((_x select 5) - time) max 0)]}]] call CBA_fnc_serverEvent;
        if (KPLIB_radarMine isEqualTo []) then {[_handle] call CBA_fnc_removePerFrameHandler};
    }, 1] call CBA_fnc_addPerFrameHandler;
};
{[_x, "Fired", {_this call KPLIB_radarFired}] call CBA_fnc_addClassEventHandler} forEach ["LandVehicle", "Ship"];
