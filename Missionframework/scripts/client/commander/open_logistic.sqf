/*
    Logistic Overview (AI supply convoys) - dialog handling

    2026-12-21 Nicoman: input and dropdown interaction fixes

    - Numeric edit controls are not disabled during periodic refresh.
    - Dropdown selection changes do not restart the main loop.
    - Controls are enabled according to convoy state.
    - Two-second status refresh retained.
      2026-12-22: paused while a place list or amount field is in use; controls are only
      enabled / shown when their state changes, so lists stay open and typing is not interrupted.
    - Place and amount fields are only refilled when convoy/orders change.
    - Order validation with explanatory error messages.
    - Amounts are whole positive numbers.

    Server side (remote calls, manage_logistics.sqf, save data) unchanged.
*/

private _dialog = createDialog "liberation_logistic";
private _logi_count = -1;
private _listselect = -1;
private _selectedGroup = [];
private _lastFormKey = [];
private _detailControls = [
    75805,75806,75807,75808,75809,758010,758011,758012,758013,758014,
    758015,758016,758017,758018,758019,758020,758021,758022,758023,
    758024,758025,758026,758027,758028,758029,758030,758031,758032,
    758040,758041,758042,758043,758044,758045,758046,758080,758081
];
private _inputControls = [758024,758025,758026,758027,758029,758030,758031,758032];
private _nearfob = [] call KPLIB_fnc_getNearestFob;
private _logi_destinations = [];

{
    _logi_destinations pushBack [
        format ["FOB %1", military_alphabet select _forEachIndex],
        _x select 0,
        _x select 1,
        _x select 2,
        _x select 3
    ];
} forEach KP_liberation_fob_resources;

{
    _logi_destinations pushBack [
        _x select 0,
        markerPos (_x select 1),
        _x select 9,
        _x select 10,
        _x select 11
    ];
} forEach KP_liberation_production;

_logi_destinations sort true;

// Name of a place from its position
private _fnc_placeName = {
    params ["_pos"];
    private _name = "";
    {
        if ((_pos distance2D (_x select 1)) < 10) exitWith {
            _name = _x select 0;
        };
    } forEach _logi_destinations;
    _name
};

// One line of the convoy list
private _fnc_listText = {
    params ["_group"];
    private _state = switch (_group select 7) do {
        case 0: {
            localize ([
                "STR_LOGI2_SHORT_IDLE",
                "STR_LOGI2_SHORT_NOTRUCK"
            ] select ((_group select 1) <= 0))
        };
        case 1;
        case 3: {
            localize "STR_LOGI2_SHORT_LOAD"
        };
        case 2;
        case 4: {
            localize "STR_LOGI2_SHORT_DRIVE"
        };
        default {
            localize "STR_LOGI2_SHORT_ABORT"
        };
    };
    format [
        localize "STR_LOGI2_LISTENTRY",
        _group select 0,
        _group select 1,
        _state
    ]
};

// Whole, positive number from an edit box
private _fnc_amount = {
    params ["_idc"];
    (floor (parseNumber (ctrlText _idc))) max 0
};

// Route line of the selected convoy: distance, driving time, capacity
private _fnc_routeInfo = {
    if (_selectedGroup isEqualTo []) exitWith {};
    _selectedGroup params ["", "_trucks", "_posA", "_posB"];
    private _routeA = _posA;
    private _routeB = _posB;
    if (
        _routeA isEqualTo [0,0,0] &&
        {lbCurSel 758024 != -1}
    ) then {

        _routeA = (
            _logi_destinations select (lbCurSel 758024)
        ) select 1;
    };
    if (
        _routeB isEqualTo [0,0,0] &&
        {lbCurSel 758029 != -1}
    ) then {

        _routeB = (
            _logi_destinations select (lbCurSel 758029)
        ) select 1;
    };
    private _info = "";
    if (_trucks <= 0) then {

        _info = localize "STR_LOGI2_ROUTE_NOTRUCK";

    } else {

        if (
            _routeA isEqualTo [0,0,0] ||
            {_routeB isEqualTo [0,0,0]}
        ) then {

            _info = format [
                localize "STR_LOGI2_ROUTE_NONE",
                _trucks * 300
            ];

        } else {

            private _dist = _routeA distance2D _routeB;

            _info = format [
                localize "STR_LOGI2_ROUTE",
                (_dist / 1000) toFixed 1,
                ceil (_dist / 400),
                _trucks * 300,
                _trucks
            ];
        };
    };
    (
        _display displayCtrl 758046
    ) ctrlSetStructuredText parseText _info;
};

// Enable / show a control only if its state really changes.
// Every ctrlEnable / ctrlShow on a combo or edit box, even with the same value, closes the open list and ends the input.
private _enableState = createHashMap;
private _showState = createHashMap;

private _fnc_enable = {
    params ["_idc", "_on"];
    if ((_enableState getOrDefault [_idc, 0]) isEqualTo _on) exitWith {};
    _enableState set [_idc, _on];
    ctrlEnable [_idc, _on];
};

private _fnc_show = {
    params ["_idc", "_on"];
    if ((_showState getOrDefault [_idc, 0]) isEqualTo _on) exitWith {};
    _showState set [_idc, _on];
    ctrlShow [_idc, _on];
};

// Initialize action variables
addLogiGroup = 0;
deleteLogiGroup = 0;
buyLogiTruck = 0;
sellLogiTruck = 0;
saveConvoySettings = 0;
convoyStandby = 0;
logiError = 0;

private _tempvariable = nil;
disableSerialization;
waitUntil {dialog};
private _display = findDisplay 75802;
private _mapdisplay = _display displayCtrl 758098;
ctrlMapAnimClear _mapdisplay;

(_display displayCtrl 758051) ctrlSetStructuredText parseText (
    localize "STR_LOGI2_HELP"
);

(_display displayCtrl 758047) ctrlSetStructuredText parseText (
    localize "STR_LOGI2_EMPTY"
);

KPLIB_logiHelpToggled = false;

// Help page open at start while there is no convoy
private _helpAtStart = KP_liberation_logistics isEqualTo [];
{
    (_display displayCtrl _x) ctrlShow _helpAtStart;
} forEach [758050, 758051];
_mapdisplay ctrlShow !_helpAtStart;


// ============================================================================
// Main dialog loop
// ============================================================================

while {dialog && (alive player)} do {
    private _canEdit = false;
    "spawn_marker" setMarkerPosLocal markers_reset;

    // Do not disable all controls here.
    // Repeatedly disabling edit and combo controls interrupts interaction.

    private _action = (
        addLogiGroup +
        deleteLogiGroup +
        buyLogiTruck +
        sellLogiTruck +
        saveConvoySettings +
        convoyStandby
    ) > 0;

    // Create convoy
    if (addLogiGroup == 1) then {
        addLogiGroup = 0;
        private _count = count KP_liberation_logistics;
        [_selectedGroup] remoteExec ["add_logiGroup_remote_call", 2];
        waitUntil {
            sleep 0.5;
            _count != (count KP_liberation_logistics)
        };
        lbSetCurSel [75802, -1];
        _listselect = -2;
    };

    // Delete convoy
    if (deleteLogiGroup == 1) then {
        deleteLogiGroup = 0;
        private _count = count KP_liberation_logistics;
        [_selectedGroup] remoteExec ["del_logiGroup_remote_call", 2];
        lbSetCurSel [75802, -1];
        waitUntil {
            sleep 0.5;
            _count != (count KP_liberation_logistics)
        };
    };

    // Buy truck
    if (buyLogiTruck == 1) then {
        buyLogiTruck = 0;
        _tempvariable = _selectedGroup select 1;
        [
            _listselect,
            _nearfob,
            clientOwner,
            KP_liberation_supplies,
            KP_liberation_ammo,
            KP_liberation_fuel
        ] remoteExec ["add_logiTruck_remote_call", 2];
        waitUntil {
            sleep 0.5;
            (
                _tempvariable != (
                    (KP_liberation_logistics select _listselect) select 1
                )
            ) || (logiError == 1)
        };
    };

    // Sell truck
    if (sellLogiTruck == 1) then {
        sellLogiTruck = 0;
        _tempvariable = _selectedGroup select 1;
        [
            _listselect,
            _nearfob,
            clientOwner
        ] remoteExec ["del_logiTruck_remote_call", 2];
        waitUntil {
            sleep 0.5;
            (
                _tempvariable != (
                    (KP_liberation_logistics select _listselect) select 1
                )
            ) || (logiError == 1)
        };
    };

    // Save convoy settings
    if (saveConvoySettings == 1) then {
        saveConvoySettings = 0;
        private _selA = lbCurSel 758024;
        private _selB = lbCurSel 758029;
        private _resA = [
            758025,758026,758027
        ] apply {
            [_x] call _fnc_amount
        };
        private _resB = [
            758030,758031,758032
        ] apply {
            [_x] call _fnc_amount
        };
        private _names = [
            localize "STR_LOGI2_SUPPLIES",
            localize "STR_LOGI2_AMMO",
            localize "STR_LOGI2_FUEL"
        ];
        private _error = "";
        if ((_selectedGroup select 1) <= 0) then {
            _error = localize "STR_LOGI2_ERR_NOTRUCK";
        };
        if (_error == "" && {_selA == -1 || _selB == -1}) then {
            _error = localize "STR_LOGI2_ERR_CHOOSE";
        };
        if (_error == "" && {_selA == _selB}) then {
            _error = localize "STR_LOGI2_ERR_PLACES";
        };
        if (_error == "" && {
            _resA isEqualTo [0,0,0] &&
            _resB isEqualTo [0,0,0]
        }) then {
            _error = localize "STR_LOGI2_ERR_NOTHING";
        };
        if (_error == "") then {
            {
                if (
                    (_resA select _x) > 0 &&
                    {(_resB select _x) > 0}
                ) exitWith {
                    _error = format [
                        localize "STR_LOGI2_ERR_BOTHWAYS",
                        _names select _x
                    ];
                };
            } forEach [0,1,2];
        };
        if (_error == "") then {
            private _posA = (_logi_destinations select _selA) select 1;
            private _posB = (_logi_destinations select _selB) select 1;
            {
                if (
                    _forEachIndex != _listselect
                    &&
                    {((_x select 2) isEqualTo _posA) || {
                        (_x select 2) isEqualTo _posB
                    }}
                    &&
                    {((_x select 3) isEqualTo _posA) || {
                        (_x select 3) isEqualTo _posB
                    }}
                ) exitWith {
                    _error = format [
                        localize "STR_LOGI2_ERR_ROUTE",
                        _x select 0
                    ];
                };
            } forEach KP_liberation_logistics;
        };
        if (_error != "") then {
            hint parseText format [
                "<t size='1.1' color='#ff8000'>%1</t><br/><br/>%2",
                localize "STR_LOGI2_ERR_TITLE",
                _error
            ];
        } else {
            [
                _listselect,
                ((_logi_destinations select _selA) select 1),
                _resA,
                ((_logi_destinations select _selB) select 1),
                _resB,
                clientOwner
            ] remoteExec ["save_logi_remote_call", 2];
            waitUntil {
                sleep 0.5;

                (
                    !(
                        _selectedGroup isEqualTo (
                            KP_liberation_logistics select _listselect
                        )
                    )
                ) || (logiError == 1)
            };
        };
    };

    // Abort convoy / standby
    if (convoyStandby == 1) then {
        convoyStandby = 0;
        [
            _listselect,
            clientOwner
        ] remoteExec ["abort_logi_remote_call", 2];
        waitUntil {
            sleep 0.5;

            (
                !(
                    _selectedGroup isEqualTo (
                        KP_liberation_logistics select _listselect
                    )
                )
            ) || (logiError == 1)
        };
    };

    logiError = 0;
    _tempvariable = nil;

    [75803, true] call _fnc_enable;

    // Convoy list: rebuild when count changes, otherwise update text
    if (_logi_count != (count KP_liberation_logistics)) then {

        private _new = (
            _logi_count < (count KP_liberation_logistics)
            &&
            {_logi_count >= 0}
        );
        _logi_count = count KP_liberation_logistics;
        lbClear 75802;
        {
            lbAdd [
                75802,
                [_x] call _fnc_listText
            ];
        } forEach KP_liberation_logistics;
        if (_new) then {
            lbSetCurSel [75802, _logi_count - 1];
        };
    } else {
        {
            private _text = [_x] call _fnc_listText;
            if ((lbText [75802, _forEachIndex]) != _text) then {
                lbSetText [75802, _forEachIndex, _text];
            };
        } forEach KP_liberation_logistics;
    };
    if (
        (_logi_count > 0) &&
        {lbCurSel 75802 == -1}
    ) then {
        lbSetCurSel [75802, 0];
    };
    _listselect = lbCurSel 75802;
    [758047, _logi_count == 0] call _fnc_show;

    // Selected convoy details
    if (
        (_listselect != -1) &&
        (_logi_count > 0)
    ) then {
        {
            [_x, true] call _fnc_show;
        } forEach (_detailControls - [758024, 758029]);     // the two place lists are handled below
        _selectedGroup = +(
            KP_liberation_logistics select _listselect
        );
        _selectedGroup params [
            "_name",
            "_trucks",
            "_posA",
            "_posB",
            "_resA",
            "_resB",
            "_loaded",
            "_state",
            "_timeLeft",
            "_flag"
        ];
        private _nameA = [_posA] call _fnc_placeName;
        private _nameB = [_posB] call _fnc_placeName;

        // Control availability
        // (everything is off while the help page covers the controls)
        private _noHelp = !(ctrlShown (_display displayCtrl 758051));
        _canEdit = (
            _noHelp &&
            {_state == 0} &&
            {_trucks > 0}
        );
        private _canBuy = _noHelp && {_state == 0};
        [758021, _canBuy] call _fnc_enable;
        [758022, _canEdit] call _fnc_enable;
        {
            [_x, _canEdit] call _fnc_enable;
        } forEach [
            758024,
            758025,
            758026,
            758027,
            758029,
            758030,
            758031,
            758032,
            758080
        ];
        [758081, _noHelp && {_state != 0}] call _fnc_enable;
        [75804, _canBuy && {_trucks <= 0}] call _fnc_enable;

        // Convoy name
        ctrlSetText [
            75805,
            format [
                localize "STR_LOGI2_CONVOY_NAME",
                _name
            ]
        ];

        // Convoy status
        private _statusText = "";
        private _next = "-";
        switch (_state) do {
            case 0: {
                _statusText = localize ([
                    "STR_LOGI2_ST_IDLE",
                    "STR_LOGI2_ST_NOTRUCK"
                ] select (_trucks <= 0));
            };
            case 1: {
                _statusText = format [
                    localize "STR_LOGI2_ST_LOAD",
                    _nameA
                ];
                _next = format ["B: %1", _nameB];
                "spawn_marker" setMarkerPosLocal _posA;
                _mapdisplay ctrlMapAnimAdd [
                    0.5,
                    0.2,
                    _posA
                ];
                ctrlMapAnimCommit _mapdisplay;
            };
            case 2: {
                _statusText = format [
                    localize "STR_LOGI2_ST_DRIVE",
                    _nameB
                ];
                _next = format ["B: %1", _nameB];
            };
            case 3: {
                _statusText = format [
                    localize "STR_LOGI2_ST_LOAD",
                    _nameB
                ];
                _next = format ["A: %1", _nameA];
                "spawn_marker" setMarkerPosLocal _posB;
                _mapdisplay ctrlMapAnimAdd [
                    0.5,
                    0.2,
                    _posB
                ];
                ctrlMapAnimCommit _mapdisplay;
            };
            case 4: {
                _statusText = format [
                    localize "STR_LOGI2_ST_DRIVE",
                    _nameA
                ];
                _next = format ["A: %1", _nameA];
            };
            case 5: {
                _statusText = format [
                    localize "STR_LOGI2_ST_ABORT",
                    _nameA
                ];
                _next = format ["A: %1", _nameA];
            };
            case 6: {
                _statusText = format [
                    localize "STR_LOGI2_ST_ABORT",
                    _nameB
                ];
                _next = format ["B: %1", _nameB];
            };
        };

        ctrlSetText [75807, _statusText];
        (_display displayCtrl 75807) ctrlSetTooltip _statusText;
        ctrlSetText [758011, _next];

        // Remaining time / errors
        (_display displayCtrl 75809) ctrlSetTextColor [
            1,1,1,1
        ];
        (_display displayCtrl 75809) ctrlSetTooltip (
            localize "STR_LOGI2_TT_TIME"
        );

        if (_timeLeft != -1) then {
            switch (_flag) do {
                case 2: {
                    (_display displayCtrl 75809) ctrlSetTextColor [
                        0.9,0,0,1
                    ];
                    ctrlSetText [
                        75809,
                        localize "STR_LOGISTIC_NOSPACE"
                    ];
                    (_display displayCtrl 75809) ctrlSetTooltip (
                        localize "STR_LOGI2_TT_NOSPACE"
                    );
                };
                case 3: {
                    (_display displayCtrl 75809) ctrlSetTextColor [
                        0.9,0,0,1
                    ];
                    ctrlSetText [
                        75809,
                        localize "STR_LOGISTIC_NORESSOURCES"
                    ];
                    (_display displayCtrl 75809) ctrlSetTooltip (
                        localize "STR_LOGI2_TT_NORES"
                    );
                };
                default {

                    ctrlSetText [
                        75809,
                        format [
                            localize "STR_PRODUCTION_MINUTES",
                            _timeLeft
                        ]
                    ];
                };
            };
        } else {
            ctrlSetText [75809, "-"];
        };

        // Truck and cargo information
        ctrlSetText [758014, str _trucks];
        ctrlSetText [758016, str (_loaded select 0)];
        ctrlSetText [758018, str (_loaded select 1)];
        ctrlSetText [758020, str (_loaded select 2)];

        // Place and amount fields:
        // only refill when convoy or orders change, or after an action
        private _formKey = [
            _listselect,
            _posA,
            _posB,
            _resA,
            _resB,
            _state
        ];

        if (
            _action ||
            {_formKey isNotEqualTo _lastFormKey}
        ) then {
            _lastFormKey = _formKey;
            lbClear 758024;
            lbClear 758029;
            {
                private _entry = format [
                    localize "STR_LOGI2_PLACEENTRY",
                    _x select 0,
                    _x select 2,
                    _x select 3,
                    _x select 4
                ];
                lbAdd [758024, _entry];
                lbAdd [758029, _entry];
            } forEach _logi_destinations;


            // Route A amounts
            ctrlSetText [758025, str (_resA select 0)];
            ctrlSetText [758026, str (_resA select 1)];
            ctrlSetText [758027, str (_resA select 2)];

            // Route B amounts
            ctrlSetText [758030, str (_resB select 0)];
            ctrlSetText [758031, str (_resB select 1)];
            ctrlSetText [758032, str (_resB select 2)];

            // Amount tooltips
            private _left = _state != 0;
            {
                (_display displayCtrl _x) ctrlSetTooltip (
                    localize (
                        [
                            "STR_LOGI2_TT_AMOUNT_A",
                            "STR_LOGI2_TT_AMOUNT_LEFT"
                        ] select _left
                    )
                );
            } forEach [
                758025,
                758026,
                758027
            ];
            {
                (_display displayCtrl _x) ctrlSetTooltip (
                    localize (
                        [
                            "STR_LOGI2_TT_AMOUNT_B",
                            "STR_LOGI2_TT_AMOUNT_LEFT"
                        ] select _left
                    )
                );
            } forEach [
                758030,
                758031,
                758032
            ];
        };

        // Fixed place names / dropdown visibility
        if !(_posA isEqualTo [0,0,0]) then {

            [758024, false] call _fnc_show;
            [758033, true] call _fnc_show;
            ctrlSetText [758033, _nameA];
        } else {
            [758024, true] call _fnc_show;
            [758033, false] call _fnc_show;
        };
        if !(_posB isEqualTo [0,0,0]) then {

            [758029, false] call _fnc_show;
            [758034, true] call _fnc_show;
            ctrlSetText [758034, _nameB];
        } else {
            [758029, true] call _fnc_show;
            [758034, false] call _fnc_show;
        };

        // Route information: distance, driving time, capacity
        call _fnc_routeInfo;
    } else {
        {
            [_x, false] call _fnc_show;
        } forEach (_detailControls + [758033, 758034]);
        _selectedGroup = [];
        _lastFormKey = [];
    };

    // Wait for an action, another convoy, new server data or the periodic refresh.
    // No periodic refresh while a place list is open or an amount is being typed (control has the focus).
    private _refresh = diag_tickTime + 2;
    private _selNow = _listselect;
    private _routeSel = [lbCurSel 758024, lbCurSel 758029];
    waitUntil {

        // Place chosen: only the route line has to follow
        private _routeNow = [lbCurSel 758024, lbCurSel 758029];
        if (_routeNow isNotEqualTo _routeSel) then {
            _routeSel = _routeNow;
            call _fnc_routeInfo;
        };
        !dialog
        ||
        !(alive player)
        ||
        (lbCurSel 75802) != _selNow
        ||
        (count KP_liberation_logistics) != _logi_count
        ||
        {_selectedGroup isNotEqualTo [] && {(KP_liberation_logistics select _selNow) isNotEqualTo _selectedGroup}}
        ||
        addLogiGroup != 0
        ||
        deleteLogiGroup != 0
        ||
        buyLogiTruck != 0
        ||
        sellLogiTruck != 0
        ||
        saveConvoySettings != 0
        ||
        convoyStandby != 0
        ||
        KPLIB_logiHelpToggled
        ||
        {diag_tickTime > _refresh && {!(_canEdit && {(ctrlIDC (focusedCtrl _display)) in _inputControls})}}
    };
    KPLIB_logiHelpToggled = false;
};

// Cleanup
"spawn_marker" setMarkerPosLocal markers_reset;