/*
    File: fn_carrierSailAway.sqf
    Function: KPLIB_fnc_carrierSailAway
    Author: Claude (for Chris), 2026-12-10

    Description:
        CLIENT (JIP). Local copy of the carrier that accelerates, turns away from the island and
        sails off. Path is precomputed (1 s steps) and interpolated every frame, so every client
        shows the same position for the same server time. Removes itself at the end.

    Parameter(s):
        _parts    - [[class, posWorld, dir], ...]
        _center   - carrier posWorld
        _bowDir   - heading of the bow at start
        _awayDir  - heading away from the island
        _t0       - server time of the start
        _duration - seconds until the copy is deleted
*/
if (!hasInterface) exitWith {};
params ["_parts", "_center", "_bowDir", "_awayDir", "_t0", "_duration"];

private _now = [time, serverTime] select isMultiplayer;
if (_now > _t0 + _duration) exitWith {};

// Hide the real carrier locally until the server deletes it
private _real = (allMissionObjects "Land_Carrier_01_base_F") param [0, objNull];
if (!isNull _real) then {{(_x select 0) hideObject true} forEach (_real getVariable ["bis_carrierParts", []])};

// Path table [x, y, heading] per second
private _turn = ((_awayDir - _bowDir + 540) mod 360) - 180;     // shortest turn, -180..180
private _rate = 0.4;                                             // deg/s
private _h = _bowDir;
private _target = _bowDir + _turn;
private _px = _center select 0;
private _py = _center select 1;
private _path = [[_px, _py, _h]];
for "_t" from 1 to _duration do {
    private _v = (0.08 * _t) min 15;                             // 15 m/s ~ 29 kn
    if (_v > 2) then {
        private _rest = _target - _h;
        _h = _h + ((abs _rest) min _rate) * ([1, -1] select (_rest < 0));    // SQF has no 'sign' command
    };
    _px = _px + (sin _h) * _v;
    _py = _py + (cos _h) * _v;
    _path pushBack [_px, _py, _h];
};

// Local copies, part offsets in bow coordinates
private _objs = [];
{
    _x params ["_class", "_pos", "_dir"];
    private _rel = _pos vectorDiff _center;
    private _lx = (_rel select 0) * (cos _bowDir) - (_rel select 1) * (sin _bowDir);   // to the right of the bow
    private _ly = (_rel select 0) * (sin _bowDir) + (_rel select 1) * (cos _bowDir);   // along the bow
    private _o = createSimpleObject [_class, _pos, true];
    _o setDir _dir;
    _o setPosWorld _pos;
    _objs pushBack [_o, _lx, _ly, _rel select 2, _dir - _bowDir];
} forEach _parts;

KPLIB_carrierSailData = [_objs, _path, _t0, _duration, _center select 2];

if (!isNil "KPLIB_carrierSailEH") then {removeMissionEventHandler ["EachFrame", KPLIB_carrierSailEH]};
KPLIB_carrierSailEH = addMissionEventHandler ["EachFrame", {
    KPLIB_carrierSailData params ["_objs", "_path", "_t0", "_duration", "_z"];
    private _t = ([time, serverTime] select isMultiplayer) - _t0;
    if (_t > _duration) exitWith {
        {deleteVehicle (_x select 0)} forEach _objs;
        removeMissionEventHandler ["EachFrame", _thisEventHandler];
        KPLIB_carrierSailEH = nil;
        KPLIB_carrierSailData = nil;
    };
    if (_t < 0) exitWith {};
    private _i = floor _t;
    private _f = _t - _i;
    private _a = _path select _i;
    private _b = _path select ((_i + 1) min (count _path - 1));
    private _cx = (_a select 0) + ((_b select 0) - (_a select 0)) * _f;
    private _cy = (_a select 1) + ((_b select 1) - (_a select 1)) * _f;
    private _h = (_a select 2) + ((_b select 2) - (_a select 2)) * _f;
    private _s = sin _h;
    private _c = cos _h;
    {
        _x params ["_o", "_lx", "_ly", "_lz", "_dOff"];
        _o setDir (_h + _dOff);
        _o setPosWorld [_cx + _lx * _c + _ly * _s, _cy - _lx * _s + _ly * _c, _z + _lz];
    } forEach _objs;
}];
