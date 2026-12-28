/*
    File: AA_turret_manager.sqf
    Author: Nicoman (v2: Claude for Chris, 2026-12-10)

    Description:
        Places enemy AA sites (SAMs, SAM + radar pairs) at opfor spawn points behind the front line.
        Number grows with difficulty and combat readiness, destroyed sites slow down the next placement.

    v2 fixes:
        * Sites from the save are rebuilt here (moved from save_manager.sqf), now with data link setup,
          and skipped when FOBs or liberated sectors have moved within 1 km of them.
        * Removing dead sites while iterating the same array skipped the next entry -> rebuilt arrays.
        * Readiness scaling: round (readiness / 30) gave 0 AA for readiness 1-14 but full AA at 0.
          Now smooth: base * (readiness / 30), at least half of base.
        * "No AA on easiest difficulty" never applied (easiest = 0.5, check was == 0).
        * Crews joined via [vehicle] joinSilent -> now (crew vehicle) joinSilent.
        * Data link (report/receive targets, own position) and radar forced on for every AA vehicle,
          combat mode RED. The S-750 Rhea has no radar of its own and only fires with its R-750 Cronus
          data link partner; the Mk21 Centurion has its own radar, the Mk49 Spartan uses IR (3.5 km).
        * Remains of a broken SAM/radar pair are removed quietly instead of being blown up.
*/

waitUntil {!isNil "save_is_loaded"};
waitUntil {!isNil "GRLIB_vehicle_to_military_base_links"};
waitUntil {!isNil "blufor_sectors"};
waitUntil {save_is_loaded};

if (GRLIB_difficulty_modifier < 0.75) exitWith {};                                          // no AA turrets on easiest difficulty level
if (isNil "opfor_AA_Turrets") exitWith {};                                                  // no AA turrets defined in the played preset
if (isNil "KPLIB_AA_used_positions") then {KPLIB_AA_used_positions = []};
if (isNil "KPLIB_AA_opfor_turret_types") then {KPLIB_AA_opfor_turret_types = []};
KPLIB_AA_opfor_turrets = [];                                                                // objects are never saved

// Spawn one AA site (single vehicle or array of vehicles sharing one group)
private _spawnSite = {
    params ["_marker", "_type"];
    private _types = [[_type], _type] select (_type isEqualType []);
    private _grp = createGroup [GRLIB_side_enemy, true];
    private _vehs = [];
    {
        private _veh = [markerPos _marker, _x] call KPLIB_fnc_spawnVehicle;
        if (!isNull _veh) then {
            (crew _veh) joinSilent _grp;
            _veh setVehicleRadar 1;
            _veh setVehicleReportRemoteTargets true;
            _veh setVehicleReceiveRemoteTargets true;
            _veh setVehicleReportOwnPosition true;
            _vehs pushBack _veh;
        };
    } forEach _types;
    _grp setBehaviour "AWARE";
    _grp setCombatMode "RED";
    if (_type isEqualType []) then {_vehs} else {_vehs param [0, objNull]}
};

// Site is lost when any of its vehicles is destroyed or has no living crew left
private _siteLost = {
    private _vehs = [[_this], _this] select (_this isEqualType []);
    (_vehs isEqualTo []) || {(_vehs findIf {!alive _x || {({alive _x} count crew _x) isEqualTo 0}}) > -1}
};

private _removeSite = {
    private _vehs = [[_this], _this] select (_this isEqualType []);
    {
        if (alive _x) then {
            {deleteVehicle _x} forEach (crew _x);
            deleteVehicle _x;
        };
    } forEach _vehs;
};

// Inconsistent save data -> fresh start
if !(count KPLIB_AA_used_positions isEqualTo count KPLIB_AA_opfor_turret_types) then {
    KPLIB_AA_used_positions = [];
    KPLIB_AA_opfor_turret_types = [];
};

// Rebuild sites from the save, unless the front line has moved onto them
private _savedPos = +KPLIB_AA_used_positions;
private _savedTypes = +KPLIB_AA_opfor_turret_types;
KPLIB_AA_used_positions = [];
KPLIB_AA_opfor_turret_types = [];
{
    private _marker = _x;
    private _type = _savedTypes select _forEachIndex;
    private _tooClose = (GRLIB_all_fobs findIf {(_x distance2D markerPos _marker) < 1000}) > -1
        || {(blufor_sectors findIf {(markerPos _x distance2D markerPos _marker) < 1000}) > -1};
    if (_marker in sectors_opfor && {!_tooClose} && {(opfor_AA_Turrets findIf {_x isEqualTo _type}) > -1}) then {
        private _site = [_marker, _type] call _spawnSite;
        if !(_site call _siteLost) then {
            KPLIB_AA_used_positions pushBack _marker;
            KPLIB_AA_opfor_turret_types pushBack _type;
            KPLIB_AA_opfor_turrets pushBack _site;
        } else {
            _site call _removeSite;
        };
    };
} forEach _savedPos;
[format ["AA sites restored from save: %1 of %2", count KPLIB_AA_opfor_turrets, count _savedPos], "AA"] call KPLIB_fnc_log;

private _killed = 0;
while {GRLIB_endgame == 0} do {
    private _sleeptime = (1800 + (random 1800)) / (([] call KPLIB_fnc_getOpforFactor) * GRLIB_csat_aggressivity);
    if (combat_readiness >= 80) then {_sleeptime = _sleeptime * 0.75};
    if (combat_readiness >= 90) then {_sleeptime = _sleeptime * 0.75};
    if (combat_readiness >= 95) then {_sleeptime = _sleeptime * 0.75};
    sleep _sleeptime;

    // Drop lost sites (rebuild the three parallel arrays instead of deleting while iterating)
    private _keepSites = [];
    private _keepPos = [];
    private _keepTypes = [];
    {
        if (_x call _siteLost) then {
            _x call _removeSite;
            _killed = _killed + 1;
        } else {
            _keepSites pushBack _x;
            _keepPos pushBack (KPLIB_AA_used_positions select _forEachIndex);
            _keepTypes pushBack (KPLIB_AA_opfor_turret_types select _forEachIndex);
        };
    } forEach KPLIB_AA_opfor_turrets;
    KPLIB_AA_opfor_turrets = _keepSites;
    KPLIB_AA_used_positions = _keepPos;
    KPLIB_AA_opfor_turret_types = _keepTypes;

    // Destroyed sites slow down the next placement
    if (_killed > 0) then {
        sleep (_sleeptime * _killed);
        _killed = 0;
    };

    // Maximum number of sites
    private _base = (round (GRLIB_difficulty_modifier * 2)) min 12;
    private _maxAA = round (_base * ((combat_readiness / 30) max 0.5));
    _maxAA = (_maxAA min 20) min (count sectors_allSectors - count blufor_sectors);

    if (count KPLIB_AA_opfor_turrets < _maxAA) then {
        private _marker = [] call KPLIB_fnc_getOpforAASpawnPoint;
        if (_marker isEqualTo "") exitWith {["No position for a new AA site", "AA"] call KPLIB_fnc_log;};

        // The lower the difficulty, the less likely a heavy (SAM + radar) site
        private _type = selectRandom opfor_AA_Turrets;
        if (GRLIB_difficulty_modifier < 4 && {_type isEqualType []}) then {
            for "_i" from 1 to (round (2 - GRLIB_difficulty_modifier) max 0) do {
                if (_type isEqualType []) then {_type = selectRandom opfor_AA_Turrets};
            };
        };

        private _site = [_marker, _type] call _spawnSite;
        if (_site call _siteLost) exitWith {
            _site call _removeSite;
            [format ["AA site %1 at %2 could not be spawned", _type, _marker], "AA"] call KPLIB_fnc_log;
        };
        KPLIB_AA_used_positions pushBack _marker;
        KPLIB_AA_opfor_turret_types pushBack _type;
        KPLIB_AA_opfor_turrets pushBack _site;
        [format ["AA site %1 placed at %2 (%3 of max %4)", _type, _marker, count KPLIB_AA_opfor_turrets, _maxAA], "AA"] call KPLIB_fnc_log;
    };
};
