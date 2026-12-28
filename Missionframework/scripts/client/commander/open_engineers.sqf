/*
    File: open_engineers.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Menu "Service Overview" of the engineers. The server sends the data (manage_engineers.sqf -> KPLIB_fnc_serviceReceive)
        on request every 2 s while the menu is open. Every player can look, changes need the rights of a commander.

    Controls: 758110 fob, 758111 engineers, 758112 depot, 758113 resources, 758120 list, 758121 empty
              758130 selected, 758131 prio, 758132 skip, 758133 repair, 758134 refuel, 758135 rearm, 758136 suspend (+ 50 = check box beside the button)
*/


disableSerialization;

KPLIB_svcData = [];
KPLIB_svcDataNew = false;
KPLIB_svcClick = "";

createDialog "liberation_engineers";
waitUntil {dialog};
private _display = findDisplay 75810;
private _list = _display displayCtrl 758120;

private _canEdit = player getVariable ["KPLIB_hasDirectAccess", false];
private _rows = [];                 // data of the shown vehicles, same order as the list
private _selected = objNull;
private _fobIndex = -1;
private _fobCount = -1;
private _nextRequest = 0;

private _fnc_send = {
    ([clientOwner] + _this) remoteExecCall ["KPLIB_fnc_serviceCommand", 2];
};

private _fnc_name = {
    if (_this getVariable ["KPLIB_eliteUgv", false]) exitWith {localize "STR_ELITE_UGV"};
    getText (configFile >> "CfgVehicles" >> (typeOf _this) >> "displayName")
};

// Button with a check box
private _fnc_toggle = {
    params ["_idc", "_key", "_on", "_enabled"];
    private _ctrl = _display displayCtrl _idc;
    private _box = _display displayCtrl (_idc + 50);
    _ctrl ctrlSetText (localize _key);
    if !((cbChecked _box) isEqualTo _on) then {
        // The event handler of the check box must not take this for a click
        isNil {
            KPLIB_svcSetting = true;
            _box cbSetChecked _on;
            KPLIB_svcSetting = false;
        };
    };
    if !((ctrlEnabled _box) isEqualTo _enabled) then {_box ctrlEnable _enabled};
    if !((ctrlEnabled _ctrl) isEqualTo _enabled) then {_ctrl ctrlEnable _enabled};
};

private _fnc_percent = {
    if (_this < 0.005) exitWith {"-"};
    format ["%1 %2", (round (_this * 100)) max 1, "%"]
};

private _fnc_minutes = {
    if (_this < 60) exitWith {"< 1 min"};
    format ["%1 min", ceil (_this / 60)]
};

// Selected vehicle and its buttons
private _fnc_showSelected = {
    private _index = _rows findIf {(_x select 0) isEqualTo _selected};
    if (_index < 0) then {
        ctrlSetText [758130, localize "STR_ENGSVC_NOSEL"];
        [758131, "STR_ENGSVC_PRIO", false, false] call _fnc_toggle;
        [758132, "STR_ENGSVC_SKIP", false, false] call _fnc_toggle;
        [758133, "STR_ENGSVC_REPAIR", false, false] call _fnc_toggle;
        [758134, "STR_ENGSVC_REFUEL", false, false] call _fnc_toggle;
        [758135, "STR_ENGSVC_REARM", false, false] call _fnc_toggle;
    } else {
        (_rows select _index) params ["_veh", "", "", "", "", "", "", "_prio", "_skip", "_works"];
        ctrlSetText [758130, _veh call _fnc_name];
        [758131, "STR_ENGSVC_PRIO", _prio, _canEdit] call _fnc_toggle;
        [758132, "STR_ENGSVC_SKIP", _skip, _canEdit] call _fnc_toggle;
        [758133, "STR_ENGSVC_REPAIR", _works select 0, _canEdit] call _fnc_toggle;
        [758134, "STR_ENGSVC_REFUEL", _works select 1, _canEdit] call _fnc_toggle;
        [758135, "STR_ENGSVC_REARM", _works select 2, _canEdit] call _fnc_toggle;
    };
};

private _fnc_showData = {
    KPLIB_svcData params ["_suspended", "_minimum", "_fobs", "_vehicles"];

    // FOB list, nearest FOB at first. Only filled again if the number of FOBs changes, so an open list stays open
    if !((count _fobs) isEqualTo _fobCount) then {
        _fobCount = count _fobs;
        lbClear 758110;
        {
            lbAdd [758110, format ["FOB %1", military_alphabet select _forEachIndex]];
        } forEach _fobs;
        private _nearest = [] call KPLIB_fnc_getNearestFob;
        _fobIndex = (_fobs findIf {(_x select 0) isEqualTo _nearest}) max 0;
        lbSetCurSel [758110, _fobIndex];
    };

    [758136, "STR_ENGSVC_SUSPEND", _suspended, _canEdit] call _fnc_toggle;

    if (_fobs isEqualTo []) exitWith {_rows = []; lnbClear _list; call _fnc_showSelected};

    (_fobs select _fobIndex) params ["", "_idle", "_busy", "_depot", "_stock"];
    private _available = _stock apply {(floor (_x - _minimum)) max 0};

    (_display displayCtrl 758111) ctrlSetStructuredText parseText format [localize "STR_ENGSVC_ENGINEERS_VAL", _idle, _busy, _idle + _busy];
    (_display displayCtrl 758112) ctrlSetStructuredText parseText localize (["STR_ENGSVC_DEPOT_NO", "STR_ENGSVC_DEPOT_YES"] select _depot);
    (_display displayCtrl 758113) ctrlSetStructuredText parseText format [localize "STR_ENGSVC_RES_VAL", _available select 0, _available select 1, _available select 2, round _minimum];

    _rows = _vehicles select {!isNull (_x select 0) && {(_x select 1) isEqualTo _fobIndex}};

    // Change the texts only, so the list does not jump
    while {((lnbSize _list) select 0) > (count _rows)} do {_list lnbDeleteRow (((lnbSize _list) select 0) - 1)};
    while {((lnbSize _list) select 0) < (count _rows)} do {_list lnbAddRow ["", "", "", "", "", "", "", ""]};

    {
        private _row = _forEachIndex;
        _x params ["_veh", "", "_status", "_missing", "_cost", "_team", "_time", "_prio", "", "", "_wait"];

        private _statusText = switch (_status) do {
            case "waiting": {format [localize "STR_ENGSVC_ST_WAITING", format ["%1:%2%3", floor (_wait / 60), ["", "0"] select ((_wait % 60) < 10), floor (_wait % 60)]]};
            default {localize ("STR_ENGSVC_ST_" + (toUpper _status))};
        };
        private _timeText = _time call _fnc_minutes;
        if (_team isEqualTo 0) then {_timeText = "~ " + _timeText};
        if (_status in ["excluded", "worksoff"]) then {_timeText = "-"};

        {
            _list lnbSetText [[_row, _forEachIndex], _x];
        } forEach [
            _veh call _fnc_name,
            _statusText,
            (_missing select 0) call _fnc_percent,
            (_missing select 1) call _fnc_percent,
            (_missing select 2) call _fnc_percent,
            format ["%1 / %2 / %3", _cost select 0, _cost select 1, _cost select 2],
            [str _team, "-"] select (_team isEqualTo 0),
            _timeText
        ];

        private _color = [1, 1, 1, 1];
        if (_prio) then {_color = [1, 0.5, 0, 1]};
        if (_status in ["excluded", "suspended", "worksoff"]) then {_color = [0.6, 0.6, 0.6, 1]};
        private _statusColor = _color;
        if (_status in ["onway", "working"]) then {_statusColor = [0.4, 1, 0.4, 1]};
        if (_status in ["noengineers", "resources", "leak", "attack", "unreachable"]) then {_statusColor = [1, 0.35, 0.35, 1]};
        private _tooExpensive = ([0, 1, 2] findIf {(_cost select _x) > 0 && {(_cost select _x) > (_available select _x)}}) > -1;

        for "_column" from 0 to 7 do {
            _list lnbSetColor [[_row, _column], _color];
        };
        _list lnbSetColor [[_row, 1], _statusColor];
        if (_tooExpensive) then {_list lnbSetColor [[_row, 5], [1, 0.35, 0.35, 1]]};
    } forEach _rows;

    // Keep the vehicle selected, also if it moved in the list
    private _index = _rows findIf {(_x select 0) isEqualTo _selected};
    if (_index < 0) then {_selected = objNull};
    if !((lnbCurSelRow _list) isEqualTo _index) then {_list lnbSetCurSelRow _index};

    private _empty = _display displayCtrl 758121;
    _empty ctrlSetStructuredText parseText (["", format ["<t align='center'>%1</t>", localize "STR_ENGSVC_EMPTY"]] select (_rows isEqualTo []));
    _empty ctrlShow (_rows isEqualTo []);

    call _fnc_showSelected;
};

(_display displayCtrl 758121) ctrlSetStructuredText parseText format ["<t align='center'>%1</t>", localize "STR_ENGSVC_LOADING"];
[758136, "STR_ENGSVC_SUSPEND", false, false] call _fnc_toggle;
call _fnc_showSelected;
if (!_canEdit) then {
    {
        (_display displayCtrl _x) ctrlSetTooltip (localize "STR_ENGSVC_NORIGHTS");
    } forEach [758131, 758132, 758133, 758134, 758135, 758136];
};

while {dialog && {alive player}} do {
    if (diag_tickTime >= _nextRequest) then {
        _nextRequest = diag_tickTime + 2;
        ["view"] call _fnc_send;
    };

    if !(KPLIB_svcData isEqualTo []) then {
        // Another FOB
        private _fobNow = lbCurSel 758110;
        if (_fobNow > -1 && {!(_fobNow isEqualTo _fobIndex)}) then {
            _fobIndex = _fobNow;
            _selected = objNull;
            call _fnc_showData;
        };

        // Another vehicle
        private _row = lnbCurSelRow _list;
        if (_row > -1 && {_row < (count _rows)}) then {
            private _veh = (_rows select _row) select 0;
            if !(_veh isEqualTo _selected) then {
                _selected = _veh;
                call _fnc_showSelected;
            };
        };

        // Buttons
        if (!(KPLIB_svcClick isEqualTo "") && {_canEdit}) then {
            private _index = _rows findIf {(_x select 0) isEqualTo _selected};
            if (KPLIB_svcClick isEqualTo "suspend") then {
                ["suspend", objNull, !(KPLIB_svcData select 0)] call _fnc_send;
            } else {
                if (_index > -1) then {
                    (_rows select _index) params ["_veh", "", "", "", "", "", "", "_prio", "_skip", "_works"];
                    switch (KPLIB_svcClick) do {
                        case "prio": {["prio", _veh, !_prio] call _fnc_send};
                        case "skip": {["skip", _veh, !_skip] call _fnc_send};
                        case "repair": {["works", _veh, [0, !(_works select 0)]] call _fnc_send};
                        case "refuel": {["works", _veh, [1, !(_works select 1)]] call _fnc_send};
                        case "rearm": {["works", _veh, [2, !(_works select 2)]] call _fnc_send};
                    };
                };
            };
            _nextRequest = diag_tickTime + 2;
        };
    };
    KPLIB_svcClick = "";

    // After the player's input, because the list is rebuilt with the last selected vehicle
    if (KPLIB_svcDataNew) then {
        KPLIB_svcDataNew = false;
        call _fnc_showData;
    };

    sleep 0.05;
};
