waitUntil {!isNil "save_is_loaded"};
waitUntil {save_is_loaded};

huron = objNull;

// Detect possible huron from loaded save data
private _savedHuron = vehicles select {(toLower (typeOf _x)) isEqualTo (toLower huron_typename)};
if !(_savedHuron isEqualTo []) then {
    huron = _savedHuron select 0;
};

while {true} do {
    // Spawn new huron if not loaded or destroyed
    if !(alive huron) then {
        // Spawn point: carrier deck, or the FOB nearest to the carrier once it has departed
        private _spawnPos = getPosATL huronspawn;
        private _spawnDir = getDir huronspawn;
        if (missionNamespace getVariable ["KPLIB_carrierDeparted", false]) then {
            waitUntil {sleep 5; !(GRLIB_all_fobs isEqualTo [])};
            private _fob = [getPosATL huronspawn] call KPLIB_fnc_getNearestFob;
            _spawnPos = _fob findEmptyPosition [25, 150, huron_typename];
            if (_spawnPos isEqualTo []) then {_spawnPos = _fob getPos [40, random 360]};
            _spawnPos set [2, 0];
            _spawnDir = random 360;
        };
        huron = huron_typename createVehicle [_spawnPos select 0, _spawnPos select 1, (_spawnPos select 2) + 0.2];
        huron enableSimulationGlobal false;
        huron allowdamage false;
        huron setDir _spawnDir;
        huron setPosATL _spawnPos;
        huron setDamage 0;
        sleep 0.5;
        huron enableSimulationGlobal true;
        // Stay invulnerable until settled on the deck, the touchdown damaged engine and tank
        [{
            params ["_veh"];
            if (!alive _veh) exitWith {};
            _veh setDamage 0;
            [_veh, true] remoteExecCall ["allowDamage", _veh];
        }, [huron], 10] call CBA_fnc_waitAndExecute;
        [huron] call KPLIB_fnc_addObjectInit;
    };
    [huron] call KPLIB_fnc_clearCargo;
    huron setVariable ["ace_medical_isMedicalVehicle", true, true];
    publicVariable "huron";

    // Wait until huron is destroyed to respawn it
    waitUntil {sleep 5; !alive huron};
    stats_spartan_respawns = stats_spartan_respawns + 1;
    sleep 10;

    // Delete wreck, if near startbase
    if (huron distance startbase < 500) then {
        deletevehicle huron;
    };
};
