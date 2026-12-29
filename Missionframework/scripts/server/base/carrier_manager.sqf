/*
    File: carrier_manager.sqf
    Author: Claude (for Chris), 2026-12-10

    Description:
        Optional departure of the start carrier (USS Freedom), lobby parameter "CarrierDeparture".
        - Counts in-game days since campaign start (start date stored in the save).
        - 24 in-game hours before the departure day a radio warning is sent. The warning is only
          given once at least one FOB exists; otherwise it waits for the first FOB.
        - Until then a reminder with countdown every in-game hour, to players at a FOB or on the carrier.
          The last two (1 hour, 30 minutes) go to everybody.
        - On departure: every unit on deck is moved to the FOB nearest to the carrier, every other
          object on deck is deleted, the carrier sails away (client-side visual) and is removed.
        - State is saved: KPLIB_carrier = [state, startDate, departureDay, departureHour, parameter the day belongs to]
          state 0 = present, 1 = warned, 2 = departed.
        - After departure: if there is no FOB and no FOB box/truck left, a new FOB box is placed on a
          quiet spot of the island so the campaign can't get stuck.
*/

waitUntil {!isNil "save_is_loaded" && {save_is_loaded}};

if (isNil "KPLIB_carrier" || {!(KPLIB_carrier isEqualType [])} || {count KPLIB_carrier < 4}) then {
    KPLIB_carrier = [0, date, -1, -1];
};

// For the player menu: in-game time since the start of the campaign
KPLIB_campaignStart = KPLIB_carrier select 1;
publicVariable "KPLIB_campaignStart";

KPLIB_fnc_carrierHours = {
    params ["_start"];
    (((date select 0) - (_start select 0)) + (dateToNumber date) - (dateToNumber _start)) * 8760
};

private _publish = {
    KPLIB_carrierDeparted = (KPLIB_carrier select 0) isEqualTo 2;
    publicVariable "KPLIB_carrierDeparted";
};

// Departure day. Parameter: 0 = off, 3-21 = fixed day, 99 = random, 100 = by difficulty (Chris, 26.12.2026)
// Worked out once when the parameter is switched on or changed: [4] = parameter the day belongs to
private _param = missionNamespace getVariable ["KPLIB_carrierDeparture", 0];
private _level = ((missionNamespace getVariable ["KPLIB_difficultyLevel", 5]) max 0) min 7;
if (count KPLIB_carrier < 5) then {
    private _day = KPLIB_carrier select 2;
    KPLIB_carrier set [4, [-1, _param] select (_param > 0 && {_day >= 3} && {_param isEqualTo 99 || {_param isEqualTo _day}})];
};
if ((KPLIB_carrier select 0) < 2) then {
    if (_param isEqualTo 0) then {
        KPLIB_carrier set [0, 0];
        KPLIB_carrier set [2, -1];
        KPLIB_carrier set [3, -1];
        KPLIB_carrier set [4, 0];
    } else {
        if !((KPLIB_carrier select 4) isEqualTo _param) then {
            private _base = [21, 18, 15, 12, 9, 7, 5, 3] select _level;
            private _day = switch (_param) do {
                case 100: {_base * (0.8 + random 0.4)};
                case 99: {_base * 0.8 + random ((21 max (_base * 1.2)) - _base * 0.8)};    // never earlier than the difficulty allows
                default {_param};
            };
            // switched on in a running campaign: counts from now, half of the normal time, at least 3 days
            private _now = [KPLIB_carrier select 1] call KPLIB_fnc_carrierHours;
            if (_now > 24 || {!(blufor_sectors isEqualTo [])}) then {_day = _now / 24 + ((_day / 2) max 3)};
            KPLIB_carrier set [0, 0];
            KPLIB_carrier set [2, _day];
            KPLIB_carrier set [3, -1];
            KPLIB_carrier set [4, _param];
        };
    };
};
[format ["Carrier: param %1, state %2, start %3, day %4, depart at hour %5, elapsed hours %6",
    _param, KPLIB_carrier select 0, KPLIB_carrier select 1, KPLIB_carrier select 2, KPLIB_carrier select 3,
    round ([KPLIB_carrier select 1] call KPLIB_fnc_carrierHours)], "CARRIER"] call KPLIB_fnc_log;

call _publish;

// Already departed in an earlier session: remove carrier and deck objects without animation
if ((KPLIB_carrier select 0) isEqualTo 2) then {
    [false] call KPLIB_fnc_carrierDepart;
};

// Countdown
if ((KPLIB_carrier select 0) < 2 && {_param > 0}) then {
    private _reminded = 24;
    while {(KPLIB_carrier select 0) < 2} do {
        sleep 30;
        private _hours = [KPLIB_carrier select 1] call KPLIB_fnc_carrierHours;
        private _day = KPLIB_carrier select 2;

        // The players hold 70 % of the sectors: the fleet does not wait any longer
        private _early = (count blufor_sectors) >= 0.7 * (count sectors_allSectors) && {[] call KPLIB_fleetEnabled};

        // Warning 24 h before the departure day, only once a FOB exists
        if ((KPLIB_carrier select 0) isEqualTo 0 && {_early || {_hours >= (_day * 24 - 24)}} && {!(GRLIB_all_fobs isEqualTo [])}) then {
            KPLIB_carrier set [0, 1];
            KPLIB_carrier set [3, [(_day * 24) max (_hours + 24), _hours + 24] select _early];
            ["STR_KPLIB_CARRIER_WARNING"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
            [format ["Carrier: warning sent, departure at elapsed hour %1", KPLIB_carrier select 3], "CARRIER"] call KPLIB_fnc_log;
        };

        // Countdown: a reminder whenever a new hour begins, the last one 30 minutes before
        if ((KPLIB_carrier select 0) isEqualTo 1) then {
            private _left = (KPLIB_carrier select 3) - _hours;
            private _step = [ceil _left, 0.5] select (_left <= 0.5);
            if (_left > 0 && {_step < _reminded}) then {
                _reminded = _step;
                switch (_step) do {
                    case 0.5: {["STR_KPLIB_CARRIER_REMIND_30MIN"] remoteExec ["KPLIB_fnc_carrierRadio", 0];};
                    case 1: {["STR_KPLIB_CARRIER_REMIND_1"] remoteExec ["KPLIB_fnc_carrierRadio", 0];};
                    default {["STR_KPLIB_CARRIER_REMIND", [_step], true] remoteExec ["KPLIB_fnc_carrierRadio", 0];};
                };
                [format ["Carrier: reminder, %1 h left", _step], "CARRIER"] call KPLIB_fnc_log;
            };
        };

        // Departure (postponed while no FOB exists)
        if ((KPLIB_carrier select 0) isEqualTo 1 && {_hours >= (KPLIB_carrier select 3)} && {!(GRLIB_all_fobs isEqualTo [])}) then {
            ["STR_KPLIB_CARRIER_DEPART"] remoteExec ["KPLIB_fnc_carrierRadio", 0];
            sleep 5;
            [true] call KPLIB_fnc_carrierDepart;
            KPLIB_carrier set [0, 2];
            call _publish;
            // The enemy fleet arrives 12 hours later (fleet_manager.sqf)
            if ((missionNamespace getVariable ["KPLIB_fleetArrival", -1]) < 0) then {KPLIB_fleetArrival = _hours + 12};
            ["Carrier: departed", "CARRIER"] call KPLIB_fnc_log;
            [] call KPLIB_fnc_doSave;
        };
    };
};

// After departure: make sure players always have a way back into the game
// With the parameter "LastStand" there is no free box, see last_stand_manager.sqf
if ((KPLIB_carrier select 0) isEqualTo 2 && {KPLIB_lastStand isEqualTo 0}) then {
    while {true} do {
        sleep 30;
        if (GRLIB_all_fobs isEqualTo []) then {
            private _boxes = ((entities FOB_box_typename) + (entities FOB_truck_typename)) select {alive _x};
            if (_boxes isEqualTo []) then {
                private _y = "";
                private _places = sectors_opfor select {
                    _y = _x;
                    (sectors_allSectors findIf {((markerPos _x) distance2d (markerPos _y)) < 800}) isEqualTo -1
                };
                if (_places isEqualTo []) then {_places = blufor_sectors};
                if (_places isEqualTo []) then {_places = sectors_allSectors};
                private _pos = (markerPos (selectRandom _places)) findEmptyPosition [5, 150, FOB_box_typename];
                if !(_pos isEqualTo []) then {
                    private _box = ([FOB_box_typename, FOB_truck_typename] select KP_liberation_fob_vehicle) createVehicle _pos;
                    [_box, true] call KPLIB_fnc_clearCargo;
                    [_box] call KPLIB_fnc_addObjectInit;
                    [format ["%1 %2", localize "STR_KPLIB_CARRIER_LZ_DROP", mapGridPosition _pos]] remoteExec ["KPLIB_fnc_carrierRadio", 0];
                    [format ["Carrier: no FOB left, emergency FOB box at %1", mapGridPosition _pos], "CARRIER"] call KPLIB_fnc_log;
                };
            };
        };
    };
};
