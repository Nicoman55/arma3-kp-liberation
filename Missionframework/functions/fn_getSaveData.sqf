/*
    File: fn_getSaveData.sqf
    Author: KP Liberation Dev Team - https://github.com/KillahPotatoes
    Date: 2020-03-29
    Last Update: 2020-08-25
    License: MIT License - http://www.opensource.org/licenses/MIT

    Description:
        Gather current session data for saving.

    Parameter(s):
        NONE

    Returns:
        Save data [ARRAY]
*/

private _objectsToSave = [];
private _resourceStorages = [];
private _aiGroups = [];

private _allObjects = [];
private _allStorages = [];
private _allMines = [];
private _allCrates = [];
private _crew = [];
private _cargo = [];

private _savedCrew = [];    // Units which are saved as crew of a vehicle

// Fetch all objects near each FOB
private ["_fobPos", "_fobObjects", "_fobMines"];
{
    _fobPos = _x;
    _fobObjects = (_fobPos nearObjects (GRLIB_fob_range * 1.2)) select {
        ((toLower (typeof _x)) in KPLIB_classnamesToSave) &&        // Exclude classnames which are not in the presets
        {alive _x} &&                                               // Exclude dead or broken objects
        {getObjectType _x >= 8} &&                                  // Exclude preplaced terrain objects
        {speed _x < 5} &&                                           // Exclude moving objects (like civilians driving through)
        {isNull attachedTo _x} &&                                   // Exclude attachTo'd objects
        {((getpos _x) select 2) < 10} &&                            // Exclude hovering helicopters and the like
        {!(_x getVariable ["KP_liberation_edenObject", false])} &&  // Exclude all objects placed via editor in mission.sqm
        {!(_x getVariable ["KP_liberation_preplaced", false])} &&   // Exclude preplaced (e.g. little birds from carrier)
        {!((toLower (typeOf _x)) in KPLIB_crates)}                  // Exclude storage crates (those are handled separately)
    };

    _allObjects = _allObjects + (_fobObjects select {!((toLower (typeOf _x)) in KPLIB_storageBuildings)});
    _allStorages = _allStorages + (_fobObjects select {(_x getVariable ["KP_liberation_storage_type",-1]) == 0});

    // Save all mines around FOB
    _fobMines = allMines inAreaArray [_fobPos, GRLIB_fob_range * 1.2, GRLIB_fob_range * 1.2];
    _allMines append (_fobMines apply {[
        getPosWorld _x,
        [vectorDirVisual _x, vectorUpVisual _x],
        typeOf _x,
        _x mineDetectedBy GRLIB_side_friendly
    ]});
} forEach GRLIB_all_fobs;

// Parameter "LastStand": FOB boxes, FOB trucks and respawn trucks are a way back into the game, so they are saved wherever they are parked
if (KPLIB_lastStand isEqualTo 1 && {!(GRLIB_all_fobs isEqualTo []) || {missionNamespace getVariable ["KPLIB_carrierDeparted", false]}}) then {
    {
        _allObjects pushBackUnique _x;
    } forEach (((entities FOB_box_typename) + (entities FOB_truck_typename) + (entities Respawn_truck_typename)) select {
        alive _x && {speed _x < 5} && {isNull attachedTo _x} && {((getPos _x) select 2) < 10}
        && {!(_x getVariable ["KP_liberation_edenObject", false])} && {!(_x getVariable ["KP_liberation_preplaced", false])}
        && {(missionNamespace getVariable ["KPLIB_carrierDeparted", false]) || {_x distance2D startbase > 300}}
    });
};

// Save all fetched objects
private ["_savedPos", "_savedVecDir", "_savedVecUp", "_class", "_crew", "_cargo"];
{
    // Position data
    _savedPos = getPosWorld _x;
    _savedVecDir = vectorDirVisual _x;
    _savedVecUp = vectorUpVisual _x;
    _class = typeOf _x;
	_crew = [];
	_cargo = [];

    // Determine if vehicle is crewed
	if (({!isPlayer _x} count (crew _x) ) > 0 && !(unitIsUAV _x)) then {		
			{
				if (alive _x && {!isPlayer _x} && {!(_x isEqualTo player)}) then {_crew pushBack [typeOf _x, assignedVehicleRole _x]};
			} forEach (crew _x);
        };
	// Build inventory array, if cargo in not to be cleared
	if (!KP_liberation_clear_cargo) then {
		_cargo = [getItemCargo _x, getMagazineCargo _x, getWeaponCargo _x, getBackpackCargo _x];
    };

    // Only save player side, seized or captured objects
    if (
        (!(_class in civilian_vehicles) || {_x getVariable ["KPLIB_seized", false]}) &&
        (!((toLower _class) in KPLIB_o_allVeh_classes) || {_x getVariable ["KPLIB_captured", false]})
    ) then {
		// Damage, fuel and ammo, only with the parameter "AI Service Module"
		private _state = [];
		if ((missionNamespace getVariable ["KPLIB_engineersActive", false]) && {_x isKindOf "LandVehicle" || {_x isKindOf "Air"} || {_x isKindOf "Ship"}}) then {
			_state = [_x] call KPLIB_fnc_getVehicleState;
		};
		_objectsToSave pushBack [_class, _savedpos, _savedvecdir, _savedvecup, _crew, _cargo, _x getVariable ["KPLIB_eliteUgv", false], _state, [_x] call KPLIB_fnc_shelterDoors];
		if !(_crew isEqualTo []) then {_savedCrew append (crew _x)};
    };
} forEach _allObjects;

// Save all AI groups near a FOB. After the vehicles, as their saved crew must not be saved a second time as infantry
private ["_leader", "_leaderOnFoot", "_grpUnits", "_grpPos"];
{
    _leader = leader _x;
    _leaderOnFoot = isNull objectParent _leader;

    // Get only living AI units of the group by excluding possible POWs currently in the player group.
    // If the leader is in a vehicle, only the units on foot are taken
    _grpUnits = (units _x) select {
        (alive _x) &&
        {!isPlayer _x} &&
        {!(_x isEqualTo player)} &&
        {!(_x in _savedCrew)} &&
        {!((typeOf _x) in KPLIB_o_inf_classes)} &&
        {!((typeOf _x) in militia_squad)} &&
        {isNull objectParent _x || {_leaderOnFoot && {!unitIsUAV (objectParent _x)}}}
    };

    if !(_grpUnits isEqualTo []) then {
        _grpPos = getPosATL ([_grpUnits select 0, _leader] select _leaderOnFoot);
        if ((GRLIB_all_fobs findIf {(_x distance2D _grpPos) < (GRLIB_fob_range * 1.2)}) > -1) then {
            _aiGroups pushBack [_grpPos, _grpUnits apply {typeOf _x}];
        };
    };
} forEach (allGroups select {side _x == GRLIB_side_friendly});

// Save all storages and resources
private ["_supplyValue", "_ammoValue", "_fuelValue"];
{
    // Position data
    _savedPos = getPosWorld _x;
    _savedVecDir = vectorDirVisual _x;
    _savedVecUp = vectorUpVisual _x;
    _class = typeOf _x;

    // Resource variables
    _supplyValue = 0;
    _ammoValue = 0;
    _fuelValue = 0;

    // Sum all stored resources of current storage
    {
        switch ((typeOf _x)) do {
            case KP_liberation_supply_crate: {_supplyValue = _supplyValue + (_x getVariable ["KP_liberation_crate_value",0]);};
            case KP_liberation_ammo_crate: {_ammoValue = _ammoValue + (_x getVariable ["KP_liberation_crate_value",0]);};
            case KP_liberation_fuel_crate: {_fuelValue = _fuelValue + (_x getVariable ["KP_liberation_crate_value",0]);};
            default {[format ["Invalid object (%1) at storage area", (typeOf _x)], "ERROR"] call KPLIB_fnc_log;};
        };
    } forEach (attachedObjects _x);

    // Add to saving with corresponding resource values
    _resourceStorages pushBack [_class, _savedPos, _savedVecDir, _savedVecUp, _supplyValue, _ammoValue, _fuelValue];
} forEach _allStorages;

// Save crates at blufor sectors which spawn crates on activation
{
    _allCrates append (
        ((nearestObjects [markerPos _x, KPLIB_crates, GRLIB_capture_size]) select {isNull attachedTo _x}) apply {
            [typeOf _x, _x getVariable ["KP_liberation_crate_value", 0], getPosATL _x]
        }
    );
} forEach (blufor_sectors select {_x in sectors_factory || _x in sectors_capture});

// Pack all stats in one array
private _stats = [
    stats_ammo_produced,
    stats_ammo_spent,
    stats_blufor_soldiers_killed,
    stats_blufor_soldiers_recruited,
    stats_blufor_teamkills,
    stats_blufor_vehicles_built,
    stats_blufor_vehicles_killed,
    stats_civilian_buildings_destroyed,
    stats_civilian_vehicles_killed,
    stats_civilian_vehicles_killed_by_players,
    stats_civilian_vehicles_seized,
    stats_civilians_healed,
    stats_civilians_killed,
    stats_civilians_killed_by_players,
    stats_fobs_built,
    stats_fobs_lost,
    stats_fuel_produced,
    stats_fuel_spent,
    stats_hostile_battlegroups,
    stats_ieds_detonated,
    stats_opfor_killed_by_players,
    stats_opfor_soldiers_killed,
    stats_opfor_vehicles_killed,
    stats_opfor_vehicles_killed_by_players,
    stats_player_deaths,
    stats_playtime,
    stats_prisoners_captured,
    stats_readiness_earned,
    stats_reinforcements_called,
    stats_resistance_killed,
    stats_resistance_teamkills,
    stats_resistance_teamkills_by_players,
    stats_secondary_objectives,
    stats_sectors_liberated,
    stats_sectors_lost,
    stats_spartan_respawns,
    stats_supplies_produced,
    stats_supplies_spent,
    stats_vehicles_recycled
];

// Pack the weights in one array
private _weights = [
    infantry_weight,
    armor_weight,
    air_weight
];

// Ships of the enemy fleet. Still the old data while they are being placed after loading
private _fleetShips = missionNamespace getVariable ["KPLIB_fleetShips", []];
if (_fleetShips isEqualTo [] && {!isNil "NIC_FLEET_fnc_saveFleet"} && {!isNil "NIC_FLEET_ships"}) then {_fleetShips = [] call NIC_FLEET_fnc_saveFleet};

// Pack the save data in the save array
[
    kp_liberation_version,
    date,
    _objectsToSave,
    _resourceStorages,
    _stats,
    _weights,
    _aiGroups,
    blufor_sectors,
    combat_readiness,
    GRLIB_all_fobs,
    GRLIB_permissions,
    GRLIB_vehicle_to_military_base_links,
    KP_liberation_civ_rep,
    KP_liberation_clearances,
    KP_liberation_guerilla_strength,
    KP_liberation_logistics,
    KP_liberation_production,
    KP_liberation_production_markers,
    resources_intel,
    _allMines,
    _allCrates,
    KPLIB_sectorTowers,
    KPLIB_AA_used_positions,
    KPLIB_AA_opfor_turret_types,
    [],     // was used by the old, removed AI service; keeps the order of older saves
    KPLIB_carrier,
    missionNamespace getVariable ["KPLIB_svcSuspended", false],
    [
        (missionNamespace getVariable ["KPLIB_fleet", [0]]) select 0,
        missionNamespace getVariable ["NIC_FLEET_stats", [0, 0, 0, 0, 0]],
        missionNamespace getVariable ["KPLIB_fleetArrival", -1],
        _fleetShips,
        missionNamespace getVariable ["KPLIB_informant", (missionNamespace getVariable ["KPLIB_fleetSaved", []]) param [4, []]]
    ],
    [
        missionNamespace getVariable ["KPLIB_lsState", (missionNamespace getVariable ["KPLIB_lastStandSaved", []]) param [0, []]],
        missionNamespace getVariable ["KPLIB_fobReported", []]
    ]
] // return
