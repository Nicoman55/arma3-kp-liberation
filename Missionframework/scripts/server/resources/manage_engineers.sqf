/*
    File: manage_engineers.sqf
    Author: Nicoman
    Date: 2026-12-23

    Description:
        Vehicle service by engineers at the FOBs (parameter "AI Service Module").
        * Vehicles of the players which stand still for 5 in-game minutes within 100 m of a FOB are repaired, refuelled and rearmed.
        * Firing or new damage starts the waiting time again, so nobody works on a mortar or tank which is in action.
        * Up to 4 engineers per vehicle: AI at this FOB, on foot, not in the group of a player.
        * Costs: difference between the recycling value of the pristine and of the current vehicle, paid step by step.
        * Work of one engineer: 1 in-game hour for a nearly destroyed light vehicle, 2 hours for heavy vehicles and aircraft.
          Rearming takes up to 25 %, refuelling up to 10 % of this time. A Repair Depot at the FOB doubles the speed.
        * Ammo of mortars, static Titans, artillery and SAMs has a price per round (KPLIB_fnc_getRoundPrice).
        * Small drones have a battery: charging costs 2 supplies instead of fuel.
        * Vehicles more than 3 m above the ground: engineers use the building position closest to the vehicle, the last metres are
          skipped. If he does not find the way up, he walks to the foot of the building and the climb is skipped. Without a building
          position within 10 m there is no service.
        * A step which would lower a resource of the FOB below the CBA option "Resources minimum limit" has to wait.
        * Players control it with the menu "Service Overview" (scripts\client\commander\open_engineers.sqf): priority, exclude a
          vehicle, choose the kinds of work, suspend everything. Commands arrive in KPLIB_fnc_serviceCommand.
        * Other rearm systems: no rearming while the mod Rearm MK6 is at work, and none for static weapons which are loaded by hand
          with ACE (ace_rearm_scriptedLoadout).
        All times are in-game seconds, unless noted otherwise.

        Variables on vehicles (server only): KPLIB_svcPrio (time of the request, 0 = none), KPLIB_svcSkip, KPLIB_svcWorks
        ([repair, refuel, rearm]), KPLIB_svcWait, KPLIB_svcPos, KPLIB_svcWork, KPLIB_svcDebt, KPLIB_svcRearmed, KPLIB_svcAmmoCap,
        KPLIB_svcRoof ([on a roof, building position ATL or []]), KPLIB_svcFails (engineers who did not get there)
*/

scriptName "KPLIB_engineers";

waitUntil {sleep 1; !isNil "save_is_loaded" && {save_is_loaded}};
if !(missionNamespace getVariable ["KPLIB_engineersActive", false]) exitWith {};
["Engineers service is active", "SERVICE"] call KPLIB_fnc_log;
if (isNil "KPLIB_engineersMinimum") then {KPLIB_engineersMinimum = 0};      // CBA option

private _waitTime = 300;
private _vehRange = 100;
private _engRange = GRLIB_fob_range * 1.2;
private _maxTeam = 4;
private _batteryCost = 2;
private _maxFails = 3;

private _teams = [];        // [[vehicle, [engineers]], ...]
private _last = time;
private _allWorks = [true, true, true];

KPLIB_svcRefresh = false;                               // start the next pass at once
if (isNil "KPLIB_svcViewers") then {KPLIB_svcViewers = []};     // owner ids of players with an open menu

// --- Helper functions ---

private _fnc_isEngineer = {
    private _type = toLower (typeOf _this);
    (getNumber (configFile >> "CfgVehicles" >> _type >> "engineer")) > 0 && {(_type find "crew") < 0} && {(_type find "pilot") < 0}
};

private _fnc_isFit = {
    alive _this &&
    {!isPlayer _this} &&
    {isNull objectParent _this} &&
    {!captive _this} &&
    {(lifeState _this) in ["HEALTHY", "INJURED"]} &&
    {!(_this getVariable ["ACE_isUnconscious", false])} &&
    {((units (group _this)) findIf {isPlayer _x}) < 0}
};

// Send an engineer back to where he came from. Cooldown in real seconds
private _fnc_release = {
    params ["_unit", ["_cooldown", 0]];
    if (isNull _unit) exitWith {};
    private _job = _unit getVariable ["KPLIB_svcJob", []];
    if (_job isEqualTo []) exitWith {};
    _unit setVariable ["KPLIB_svcJob", []];
    _unit setVariable ["KPLIB_svcCooldown", time + _cooldown];
    private _origin = [[], _job select 3] select (((units (group _unit)) findIf {isPlayer _x}) < 0);
    [_unit, "stop", _origin, _job call _fnc_wayBack] call KPLIB_fnc_engineerAct;
};

// Roof only: building position from where a working engineer can walk again
private _fnc_wayBack = {
    if ((_this select 0) isEqualTo 1 && {!((_this select 5) isEqualTo [])}) exitWith {_this select 2};
    []
};

// Is the vehicle on a roof, and which building position is close to it: [on a roof, position ATL or []]
private _fnc_roof = {
    private _veh = _this;
    private _asl = getPosASL _veh;
    if (((_asl select 2) - ((getTerrainHeightASL _asl) max 0)) < 3) exitWith {[false, []]};

    private _positions = [];
    {
        private _object = _x select 3;
        if (isNull _object) then {_object = _x select 2};
        if (!isNull _object) then {_positions append (_object buildingPos -1)};
    } forEach (lineIntersectsSurfaces [_asl vectorAdd [0, 0, 1], _asl vectorAdd [0, 0, -3], _veh, objNull, true, 3, "GEOM", "NONE"]);

    private _near = [];
    {
        private _posASL = AGLToASL _x;
        if ((abs ((_posASL select 2) - (_asl select 2))) < 1.5 && {(_posASL distance _asl) < 10}) then {
            _near pushBack [_posASL distance _asl, ASLToATL _posASL];
        };
    } forEach _positions;
    if (_near isEqualTo []) exitWith {[true, []]};
    _near sort true;
    [true, (_near select 0) select 1]
};

// Place beside the vehicle, two on each side: [where to walk (ATL), exact place on a roof (ASL) or []]
private _fnc_spot = {
    params ["_veh", "_slot"];
    (boundingBoxReal _veh) params ["_min", "_max"];
    private _side = ((_max select 0) - (_min select 0)) / 2;
    private _front = (((_max select 1) - (_min select 1)) / 4) min 3;
    if (_veh isKindOf "Air") then {_side = _side min 2.5};      // no walking to the wing tips
    ([[-1, 1], [1, 1], [-1, -1], [1, -1]] select _slot) params ["_sx", "_sy"];
    private _pos = _veh modelToWorld [_sx * (_side + 0.8), _sy * _front, 0];
    (_veh getVariable ["KPLIB_svcRoof", [false, []]]) params ["_onRoof", "_roofPos"];
    if (!_onRoof) exitWith {
        _pos set [2, 0];
        [_pos, []]
    };

    // On a roof there has to be a floor under the place, otherwise stay at the building position
    private _place = ATLToASL _roofPos;
    private _height = (getPosASL _veh) select 2;
    private _check = AGLToASL _pos;
    _check set [2, _height];
    private _floor = lineIntersectsSurfaces [_check vectorAdd [0, 0, 1], _check vectorAdd [0, 0, -1], _veh, objNull, true, 1, "GEOM", "NONE"];
    if (!(_floor isEqualTo []) && {(abs ((((_floor select 0) select 0) select 2) - _height)) < 0.8}) then {_place = (_floor select 0) select 0};
    [_roofPos, _place]
};

private _fnc_storages = {
    (_this nearObjects GRLIB_fob_range) select {(_x getVariable ["KP_liberation_storage_type", -1]) == 0}
};

// Stock of a FOB [supplies, ammo, fuel]
private _fnc_stock = {
    private _stock = [0, 0, 0];
    {
        {
            private _index = [KP_liberation_supply_crate, KP_liberation_ammo_crate, KP_liberation_fuel_crate] find (typeOf _x);
            if (_index > -1) then {
                _stock set [_index, (_stock select _index) + (_x getVariable ["KP_liberation_crate_value", 0])];
            };
        } forEach (attachedObjects _x);
    } forEach (_this call _fnc_storages);
    _stock
};

// Work of one engineer for a completely destroyed vehicle
private _fnc_base = {
    if (((toLower (typeOf _this)) in KPLIB_b_heavy_classes || {_this isKindOf "Tank"} || {_this isKindOf "Air"}) && {(getMass _this) > 500}) exitWith {7200};
    3600
};

private _fnc_assign = {
    params ["_veh", "_team", "_unit", "_origin"];
    private _taken = _team apply {(_x getVariable ["KPLIB_svcJob", [0, 0, [], [], -1]]) select 4};
    private _slot = ([0, 1, 2, 3] - _taken) param [0, 0];
    ([_veh, _slot] call _fnc_spot) params ["_spot", "_place"];
    // [state (0 = on the way, 1 = working), since (real time), where to walk, origin, slot, exact place on a roof or []]
    _unit setVariable ["KPLIB_svcJob", [0, time, _spot, _origin, _slot, _place]];
    _unit setVariable ["KPLIB_svcOrder", [time, false]];      // [last order, on the way to the foot of the building]
    _team pushBack _unit;
    [_unit, "move", _spot] call KPLIB_fnc_engineerAct;
};

/*
    Next step of work: [type, work, cost, data] or [reason] if it is not possible: "resources" or "leak".
    _budget is the work which can be done right now, so one step per pass is enough even with a fast clock.
*/
private _fnc_nextStep = {
    params ["_veh", "_condition", "_wants", "_stock", "_budget"];
    _condition params ["_health", "_ammo", "_fuel"];
    _wants params ["_wantRepair", "_wantFuel", "_wantAmmo"];

    private _value = [_veh] call KPLIB_fnc_getRecycleValue;
    private _debt = _veh getVariable ["KPLIB_svcDebt", [0, 0, 0]];
    private _base = _veh call _fnc_base;

    // What has to be paid in whole units, [] if this would lower the stock below the limit
    private _fnc_pay = {
        params ["_index", "_cost", "_final"];
        private _sum = (_debt select _index) + _cost;
        private _due = if (_final) then {round _sum} else {floor _sum};
        if (_due > 0 && {((_stock select _index) - _due) < KPLIB_engineersMinimum || {(_stock select _index) < _due}}) exitWith {[]};
        [_index, _due, [_sum - _due, 0] select _final]
    };

    private _step = [];
    private _hits = getAllHitPointsDamage _veh;
    private _tankLeaks = (_veh getHitPointDamage "HitFuel") > 0.3;

    // Repair: lower all damages by the same amount
    if (_wantRepair) then {
        private _names = _hits param [0, []];
        private _values = _hits param [2, []];
        private _delta = 0;
        private _new = [];
        private _newHealth = _health;
        private _next = [];
        private _nextHealth = _health;
        private _go = true;
        while {_go} do {
            _delta = _delta + 0.05;
            _next = _values apply {(_x - _delta) max 0};
            _nextHealth = if (_values isEqualTo []) then {(_health + _delta) min 1} else {[_names, _next] call KPLIB_fnc_calcVehicleHealth};
            _go = _delta < 0.99 && {_nextHealth < 0.9995} && {(_base * (_nextHealth - _health)) <= _budget};
            if (_new isEqualTo [] || {(_base * (_nextHealth - _health)) <= _budget}) then {
                _new = [_next, ((damage _veh) - _delta) max 0];
                _newHealth = _nextHealth;
            };
        };
        private _pay = [0, (_value select 0) * (_newHealth - _health), _newHealth > 0.9995] call _fnc_pay;
        if !(_pay isEqualTo []) then {
            if (_newHealth > 0.9995) then {_new set [1, 0]};
            _step = ["repair", (_base * (_newHealth - _health)) max 10, _pay, _new];
        };
    };

    // Refuel. A leaking tank has to be repaired first
    private _electric = [_veh] call KPLIB_fnc_isElectric;
    if (_electric) then {_tankLeaks = false};
    if (_step isEqualTo [] && {_wantFuel} && {_electric}) then {
        private _pay = [0, _batteryCost, true] call _fnc_pay;
        if !(_pay isEqualTo []) then {
            _step = ["refuel", (_base * 0.1 * (1 - _fuel)) max 30, _pay, 1];
        };
    };
    if (_step isEqualTo [] && {_wantFuel} && {!_electric} && {!_tankLeaks}) then {
        private _amount = (0.05 max (_budget / (_base * 0.1))) min (1 - _fuel);
        private _pay = [2, (_value select 2) * _amount, (_fuel + _amount) > 0.95] call _fnc_pay;
        if !(_pay isEqualTo []) then {
            // The last step fills the tank completely
            _step = ["refuel", (_base * 0.1 * _amount) max 10, _pay, [_fuel + _amount, 1] select ((_fuel + _amount) > 0.95)];
        };
    };

    // Rearm everything at once
    if (_step isEqualTo [] && {_wantAmmo}) then {
        private _pay = [1, [_veh, 1 - _ammo] call KPLIB_fnc_getRearmCost, true] call _fnc_pay;
        if !(_pay isEqualTo []) then {
            _step = ["rearm", (_base * 0.25 * (1 - _ammo)) max 30, _pay, []];
        };
    };

    if (_step isEqualTo []) then {
        _step = [["resources", "leak"] select (_tankLeaks && _wantFuel && !_wantRepair && !_wantAmmo)];
    };
    _step
};

// --- Main loop ---

while {GRLIB_endgame == 0} do {
    private _next = diag_tickTime + 5;
    waitUntil {sleep 0.25; diag_tickTime >= _next || {KPLIB_svcRefresh}};
    KPLIB_svcRefresh = false;

    private _now = time;
    private _elapsed = (_now - _last) * timeMultiplier;
    _last = _now;

    // [position, has Repair Depot, stock]
    private _fobs = GRLIB_all_fobs apply {
        private _depot = ((_x nearObjects GRLIB_fob_range) findIf {(typeOf _x) == KP_liberation_recycle_building}) > -1;
        [_x, _depot, _x call _fnc_stock]
    };

    // [sort key: priority, waiting time, index / vehicle, fob index, condition, works wanted, status]
    private _list = [];
    private _vehicles = vehicles select {
        alive _x &&
        {_x isKindOf "LandVehicle" || {_x isKindOf "Air"} || {_x isKindOf "Ship"}} &&
        {
            (toLower (typeOf _x)) in KPLIB_b_allVeh_classes ||
            {(typeOf _x) == huron_typename} ||
            {_x getVariable ["KPLIB_captured", false]} ||
            {_x getVariable ["KPLIB_seized", false]}
        }
    };

    // Vehicles which stand still at a FOB and need service
    {
        private _veh = _x;
        private _fob = [getPosATL _veh] call KPLIB_fnc_getNearestFob;
        private _fobNow = _fobs findIf {(_x select 0) isEqualTo _fob};
        private _pos = getPosWorld _veh;
        private _resting = _fobNow > -1 &&
            {(_veh distance2D _fob) < _vehRange} &&
            {simulationEnabled _veh} &&                         // not the preview of the build menu
            {(abs (speed _veh)) < 1} &&
            {isNull (attachedTo _veh)} &&
            {isNull (ropeAttachedTo _veh)} &&
            {isTouchingGround _veh || {((getPos _veh) select 2) < 1.5}} &&
            {(_pos distance (_veh getVariable ["KPLIB_svcPos", _pos])) < 3};

        if (_resting) then {
            if (isNil {_veh getVariable "KPLIB_svcPos"}) then {_veh setVariable ["KPLIB_svcPos", _pos]};
            private _wait = (_veh getVariable ["KPLIB_svcWait", 0]) + _elapsed;
            _veh setVariable ["KPLIB_svcWait", _wait];

            if (isNil {_veh getVariable "KPLIB_svcRoof"}) then {_veh setVariable ["KPLIB_svcRoof", _veh call _fnc_roof]};

            private _condition = [_veh] call KPLIB_fnc_getVehicleCondition;

            // In action (fired or hit since the last pass): the waiting time starts again
            private _state = [_condition select 0, _condition select 1];
            private _before = _veh getVariable ["KPLIB_svcState", _state];
            if ((_state select 0) < ((_before select 0) - 0.0005) || {(_state select 1) < ((_before select 1) - 0.00005)}) then {
                _wait = 0;
                _veh setVariable ["KPLIB_svcWait", 0];
            };
            _veh setVariable ["KPLIB_svcState", _state];

            // Somebody else takes care of the ammo
            if (
                _veh getVariable ["ace_rearm_scriptedLoadout", false] ||
                {!isNull (_veh getVariable ["NIC_rearm_MK6_in_progress", objNull])}
            ) then {_condition set [1, -1]};

            // Result of the last rearming: some vehicles can not be filled completely, do not try (and pay) again and again
            private _ammo = _condition select 1;
            (_veh getVariable ["KPLIB_svcRearmed", [0, 0]]) params ["_rearmed", "_rearmTime"];
            if (_rearmed > 0) then {
                if ((_now - _rearmTime) > 3) then {
                    if (_ammo < 0.99 && {_rearmed isEqualTo 1}) then {
                        [_veh, true] remoteExecCall ["KPLIB_fnc_rearmVehicle", 0];
                        _veh setVariable ["KPLIB_svcRearmed", [2, _now]];
                    } else {
                        _veh setVariable ["KPLIB_svcRearmed", [0, 0]];
                        _veh setVariable ["KPLIB_svcAmmoCap", _ammo];
                    };
                };
                _condition set [1, 1];
            } else {
                if (_ammo > -1) then {
                    private _cap = _veh getVariable ["KPLIB_svcAmmoCap", 1];
                    _condition set [1, [1, (_ammo / (_cap max 0.001)) min 1] select (_cap > 0)];
                };
            };

            private _needs = [
                (_condition select 0) < 0.995,
                (_condition select 2) < ([0.98, 0.95] select ([_veh] call KPLIB_fnc_isElectric)),
                (_condition select 1) > -1 && {(_condition select 1) < 0.99}
            ];
            if (true in _needs) then {
                private _works = _veh getVariable ["KPLIB_svcWorks", _allWorks];
                private _wants = [(_needs select 0) && (_works select 0), (_needs select 1) && (_works select 1), (_needs select 2) && (_works select 2)];
                private _prio = _veh getVariable ["KPLIB_svcPrio", 0];

                private _status = "queue";
                if (_wait < _waitTime && {_prio isEqualTo 0}) then {_status = "waiting"};
                (_veh getVariable "KPLIB_svcRoof") params ["_onRoof", "_roofPos"];
                if ((_onRoof && {_roofPos isEqualTo []}) || {(_veh getVariable ["KPLIB_svcFails", 0]) >= _maxFails}) then {_status = "unreachable"};
                if ((KPLIB_sectorsUnderAttack findIf {_x isEqualTo _fob}) > -1) then {_status = "attack"};
                if !(true in _wants) then {
                    _status = "worksoff";
                    _veh setVariable ["KPLIB_svcPrio", 0];
                };
                if (_veh getVariable ["KPLIB_svcSkip", false]) then {_status = "excluded"};
                if (KPLIB_svcSuspended) then {_status = "suspended"};

                _list pushBack [
                    [-_prio, -_wait, _forEachIndex],
                    _veh,
                    _fobNow,
                    _condition,
                    _wants,
                    _status
                ];
            } else {
                _veh setVariable ["KPLIB_svcPrio", 0];
                if (_veh getVariable ["KPLIB_svcStarted", false]) then {
                    _veh setVariable ["KPLIB_svcStarted", false];
                    [format ["Finished: %1", typeOf _veh], "SERVICE"] call KPLIB_fnc_log;
                };
            };
        } else {
            _veh setVariable ["KPLIB_svcPos", nil];
            _veh setVariable ["KPLIB_svcRoof", nil];
            _veh setVariable ["KPLIB_svcState", nil];
            _veh setVariable ["KPLIB_svcFails", 0];
            _veh setVariable ["KPLIB_svcWait", 0];
            _veh setVariable ["KPLIB_svcWork", 0];
            _veh setVariable ["KPLIB_svcPrio", 0];
            _veh setVariable ["KPLIB_svcStarted", false];
        };
    } forEach _vehicles;

    // Priority first (last request on top), then the longest waiting
    private _order = _list apply {_x select 0};
    _order sort true;
    _list = _order apply {
        private _key = _x;
        _list select (_list findIf {(_x select 0) isEqualTo _key})
    };
    private _open = _list select {(_x select 5) isEqualTo "queue"};

    // Free the engineers of vehicles which are finished, moved, lost, excluded or under attack
    {
        _x params ["_veh", "_team"];
        if (isNull _veh || {(_open findIf {(_x select 1) isEqualTo _veh}) < 0}) then {
            {[_x] call _fnc_release} forEach _team;
        };
    } forEach _teams;
    private _oldTeams = _teams select {
        private _veh = _x select 0;
        !isNull _veh && {(_open findIf {(_x select 1) isEqualTo _veh}) > -1}
    };
    _teams = [];            // [[vehicle, [engineers], fob index], ...], same order as _open

    // Work
    {
        private _entry = _x;
        _entry params ["", "_veh", "_fobIndex", "_condition", "_wants"];
        (_fobs select _fobIndex) params ["_fob", "_depot", "_stock"];
        private _index = _oldTeams findIf {(_x select 0) isEqualTo _veh};
        private _team = if (_index > -1) then {(_oldTeams select _index) select 1} else {[]};

        // Who is still able to work, who has arrived
        private _working = 0;
        private _newTeam = [];
        {
            private _unit = _x;
            private _job = _unit getVariable ["KPLIB_svcJob", []];
            if (!(_job isEqualTo []) && {_unit call _fnc_isFit}) then {
                _job params ["_state", "_since", "_spot", "", "", "_place"];
                private _onRoof = !(_place isEqualTo []);
                private _keep = true;
                if (_state isEqualTo 0) then {
                    private _reach = (((boundingBoxReal _veh) select 1) select 1) + 2.5;
                    (_unit getVariable ["KPLIB_svcOrder", [0, false]]) params ["_ordered", "_toFoot"];
                    private _stands = (speed _unit) < 1 && {(_now - _ordered) > 20};
                    private _arrived = if (_onRoof) then {
                        ((getPosATL _unit) distance _spot) < 2 ||
                        {_toFoot && {_stands} && {(_unit distance2D _veh) < 25}}
                    } else {
                        (_unit distance2D _spot) < 2 || {(_now - _since) > 20 && {(_unit distance2D _veh) < _reach}}
                    };
                    if (_arrived) then {
                        if (_toFoot) then {_job set [2, getPosATL _unit]};      // from here he can walk again later
                        _job set [0, 1];
                        _job set [1, _now];
                        _veh setVariable ["KPLIB_svcFails", 0];
                        [_unit, "work", _veh, _place] call KPLIB_fnc_engineerAct;
                    } else {
                        if ((_now - _since) > ([120, 240] select _onRoof)) then {
                            _keep = false;
                            _veh setVariable ["KPLIB_svcFails", (_veh getVariable ["KPLIB_svcFails", 0]) + 1];
                            [_unit, 300] call _fnc_release;     // can not get there, let another one try
                        } else {
                            // Not more often, a new order makes him search for the way from the beginning
                            if (_stands) then {
                                if (_onRoof && {!_toFoot}) then {
                                    // Does not find the way up: walk to the foot of the building, the climb is skipped
                                    private _foot = getPosATL _veh;
                                    _foot set [2, 0];
                                    private _free = _foot findEmptyPosition [0, 25, typeOf _unit];
                                    if !(_free isEqualTo []) then {_foot = _free};
                                    _foot set [2, 0];
                                    _spot = _foot;
                                    _job set [1, _now];
                                    _job set [2, _spot];
                                    _toFoot = true;
                                    [format ["No way up to %1, the engineer walks to the foot of the building", typeOf _veh], "SERVICE"] call KPLIB_fnc_log;
                                };
                                _unit setVariable ["KPLIB_svcOrder", [_now, _toFoot]];
                                [_unit, "move", _spot] call KPLIB_fnc_engineerAct;
                            };
                        };
                    };
                } else {
                    _working = _working + 1;
                    // Animation got lost, e.g. after a change of the owner
                    if ((_now - _since) > 15 && {!((toLower (animationState _unit)) isEqualTo "inbasemoves_repairvehicleknl")}) then {
                        _job set [1, _now];
                        [_unit, "work", _veh, _place] call KPLIB_fnc_engineerAct;
                    };
                };
                if (_keep) then {_newTeam pushBack _unit};
            } else {
                [_unit] call _fnc_release;
            };
        } forEach (_team select {!isNull _x});

        private _work = (_veh getVariable ["KPLIB_svcWork", 0]) + _elapsed * _working * ([1, 2] select _depot);
        private _step = [_veh, _condition, _wants, _stock, _work] call _fnc_nextStep;

        if ((count _step) < 2) then {
            _veh setVariable ["KPLIB_svcWork", 0];
            {[_x] call _fnc_release} forEach _newTeam;
            _entry set [5, _step select 0];
        } else {
            _step params ["_type", "_needed", "_pay", "_data"];

            if (_working > 0 && {!(_veh getVariable ["KPLIB_svcStarted", false])}) then {
                _veh setVariable ["KPLIB_svcStarted", true];
                [format ["Started: %1", typeOf _veh], "SERVICE"] call KPLIB_fnc_log;
            };

            // Give a vehicle on another machine time to report the last step
            private _ready = local _veh || {(_now - (_veh getVariable ["KPLIB_svcStepTime", 0])) > 1.5};
            if (_working > 0 && {_work >= _needed} && {_ready}) then {
                _work = _work - _needed;
                _veh setVariable ["KPLIB_svcStepTime", _now];
                _pay params ["_index", "_due", "_rest"];
                if (KPLIB_service_debug > 0) then {[format ["%1: %2, condition %3, paid %4 of type %5", typeOf _veh, _type, _condition, _due, _index], "SERVICE"] call KPLIB_fnc_log};
                private _debt = +(_veh getVariable ["KPLIB_svcDebt", [0, 0, 0]]);
                _debt set [_index, _rest];
                _veh setVariable ["KPLIB_svcDebt", _debt];
                if (_due > 0) then {
                    private _price = [0, 0, 0];
                    _price set [_index, _due];
                    _stock set [_index, (_stock select _index) - _due];
                    // "House": counts as spent resources, but not as a built vehicle
                    [_price select 0, _price select 1, _price select 2, "House", 0, _fob call _fnc_storages] call build_remote_call;
                };
                switch (_type) do {
                    case "repair": {[_veh, _data select 1, _data select 0] call KPLIB_fnc_setVehicleDamage};
                    case "refuel": {[_veh, _data] remoteExecCall ["setFuel", _veh]};
                    case "rearm": {
                        [_veh] remoteExecCall ["KPLIB_fnc_rearmVehicle", 0];
                        _veh setVariable ["KPLIB_svcRearmed", [1, _now]];
                    };
                };
            };
            _veh setVariable ["KPLIB_svcWork", _work];
            _teams pushBack [_veh, _newTeam, _fobIndex];
        };
    } forEach _open;

    private _viewers = +KPLIB_svcViewers;
    KPLIB_svcViewers = [];

    // All engineers of the FOBs, busy ones included
    private _engineers = [];
    if !(_teams isEqualTo [] && {_viewers isEqualTo []}) then {
        _engineers = allUnits select {
            (side (group _x)) isEqualTo GRLIB_side_friendly &&
            {_x call _fnc_isEngineer} &&
            {_x call _fnc_isFit}
        };
    };

    // Assign engineers
    if !(_teams isEqualTo []) then {
        private _idle = _engineers select {
            (_x getVariable ["KPLIB_svcJob", []]) isEqualTo [] &&
            {(_x getVariable ["KPLIB_svcCooldown", 0]) <= _now}
        };
        // Takes the idle engineer closest to the vehicle out of the list
        private _fnc_nearestIdle = {
            params ["_veh", "_fob"];
            private _near = (_idle select {(_x distance2D _fob) < _engRange}) apply {[_x distance2D _veh, _idle find _x]};
            if (_near isEqualTo []) exitWith {objNull};
            _near sort true;
            _idle deleteAt ((_near select 0) select 1)
        };

        // Vehicles with priority get a full team, if necessary from vehicles further down in the list
        {
            _x params ["_veh", "_team", "_fobIndex"];
            private _place = _forEachIndex;
            private _fob = (_fobs select _fobIndex) select 0;
            private _go = (_veh getVariable ["KPLIB_svcPrio", 0]) > 0;
            while {_go && {(count _team) < _maxTeam}} do {
                private _unit = [_veh, _fob] call _fnc_nearestIdle;
                if (!isNull _unit) then {
                    [_veh, _team, _unit, getPosATL _unit] call _fnc_assign;
                } else {
                    private _from = -1;
                    {
                        if (_forEachIndex > _place && {(_x select 2) isEqualTo _fobIndex} && {!((_x select 1) isEqualTo [])}) then {_from = _forEachIndex};
                    } forEach _teams;
                    if (_from < 0) then {
                        _go = false;
                    } else {
                        private _otherTeam = (_teams select _from) select 1;
                        _unit = _otherTeam deleteAt ((count _otherTeam) - 1);
                        private _job = _unit getVariable ["KPLIB_svcJob", [0, 0, [], getPosATL _unit, 0, []]];
                        private _origin = _job select 3;
                        [_unit, "stop", [], _job call _fnc_wayBack] call KPLIB_fnc_engineerAct;
                        [_veh, _team, _unit, _origin] call _fnc_assign;
                    };
                };
            };
        } forEach _teams;

        // The others: one per vehicle first, then up to the maximum
        for "_round" from 1 to _maxTeam do {
            {
                _x params ["_veh", "_team", "_fobIndex"];
                if ((count _team) < _round) then {
                    private _unit = [_veh, (_fobs select _fobIndex) select 0] call _fnc_nearestIdle;
                    if (!isNull _unit) then {[_veh, _team, _unit, getPosATL _unit] call _fnc_assign};
                };
            } forEach _teams;
        };
    };

    // Data for the open menus
    if !(_viewers isEqualTo []) then {
        private _fobData = _fobs apply {
            _x params ["_fob", "_depot", "_stock"];
            private _here = _engineers select {(_x distance2D _fob) < _engRange};
            private _busy = _here select {!((_x getVariable ["KPLIB_svcJob", []]) isEqualTo [])};
            [_fob, (count _here) - (count _busy), count _busy, _depot, _stock]
        };

        private _vehData = _list apply {
            _x params ["", "_veh", "_fobIndex", "_condition", "_wants", "_status"];
            _condition params ["_health", "_ammo", "_fuel"];
            (_fobData select _fobIndex) params ["", "_idleHere", "_busyHere", "_depot"];

            private _index = _teams findIf {(_x select 0) isEqualTo _veh};
            private _team = if (_index > -1) then {(_teams select _index) select 1} else {[]};
            private _working = {((_x getVariable ["KPLIB_svcJob", [0]]) select 0) isEqualTo 1} count _team;
            if (_status isEqualTo "queue") then {
                if (_team isEqualTo []) then {
                    if ((_idleHere + _busyHere) isEqualTo 0) then {_status = "noengineers"};
                } else {
                    _status = ["onway", "working"] select (_working > 0);
                };
            };

            // Remaining time in real seconds with the current team, or with the engineers who would be available
            private _missingAmmo = [0, 1 - _ammo] select (_ammo > -1);
            private _work = 0;
            if (_wants select 0) then {_work = _work + (1 - _health)};
            if (_wants select 1) then {_work = _work + 0.1 * (1 - _fuel)};
            if (_wants select 2) then {_work = _work + 0.25 * _missingAmmo};
            _work = ((_work * (_veh call _fnc_base)) - (_veh getVariable ["KPLIB_svcWork", 0])) max 0;
            private _workers = if (_team isEqualTo []) then {(_idleHere min _maxTeam) max 1} else {count _team};
            private _time = _work / (_workers * ([1, 2] select _depot) * (timeMultiplier max 0.1));

            private _value = [_veh] call KPLIB_fnc_getRecycleValue;
            private _cost = [
                [0, (_value select 0) * (1 - _health)] select (_wants select 0),
                [0, [_veh, _missingAmmo] call KPLIB_fnc_getRearmCost] select (_wants select 2),
                [0, (_value select 2) * (1 - _fuel)] select (_wants select 1)
            ];

            if ((_wants select 1) && {[_veh] call KPLIB_fnc_isElectric}) then {
                _cost set [0, (_cost select 0) + _batteryCost];
                _cost set [2, 0];
            };

            [
                _veh,
                _fobIndex,
                _status,
                [1 - _health, _missingAmmo, 1 - _fuel],
                _cost apply {round _x},
                count _team,
                _time,
                (_veh getVariable ["KPLIB_svcPrio", 0]) > 0,
                _veh getVariable ["KPLIB_svcSkip", false],
                _veh getVariable ["KPLIB_svcWorks", _allWorks],
                ((_waitTime - (_veh getVariable ["KPLIB_svcWait", 0])) max 0) / (timeMultiplier max 0.1)
            ]
        };

        private _data = [KPLIB_svcSuspended, KPLIB_engineersMinimum, _fobData, _vehData];
        {[_data] remoteExecCall ["KPLIB_fnc_serviceReceive", _x]} forEach _viewers;
    };
};

{
    {[_x] call _fnc_release} forEach (_x select 1);
} forEach _teams;
