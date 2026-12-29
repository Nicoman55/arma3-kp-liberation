/*
    File: radar_map.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        CLIENT. Draws what the radar domes see on the map (radar_manager.sqf): drones red, cruise missiles orange with their course for
        the next 10 seconds, shells as small dots with a line to the point of impact and the seconds left. Between two pictures everything moves on with its last speed.
        Names and heights only when the map is zoomed in.
*/
if (!hasInterface || {isNil "CBA_fnc_addEventHandler"}) exitWith {};
KPLIB_radarPicture = [];
KPLIB_radarPictureTime = -10;
["KPLIB_radarPicture", {
    params ["_contacts"];
    KPLIB_radarPicture = _contacts;
    KPLIB_radarPictureTime = diag_tickTime;
}] call CBA_fnc_addEventHandler;

waitUntil {sleep 1; !isNull (findDisplay 12 displayCtrl 51)};
(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {
    params ["_map"];
    private _age = diag_tickTime - KPLIB_radarPictureTime;
    if (_age > 4 || {KPLIB_radarPicture isEqualTo []}) exitWith {};
    private _names = ctrlMapScale _map < 0.15;
    {
        _x params ["_kind", "_pos", "_vel", "_height", ["_impact", []], ["_seconds", 0]];
        private _here = [(_pos select 0) + (_vel select 0) * _age, (_pos select 1) + (_vel select 1) * _age, 0];
        switch (_kind) do {
            case 0: {
                _map drawIcon ["\A3\ui_f\data\map\markers\nato\o_uav.paa", [0.9, 0.05, 0.05, 1], _here, 24, 24, 0,
                    ["", format [" %1, %2 m", localize "STR_KPLIB_RADAR_DRONE", _height]] select _names, 1, 0.045, "PuristaMedium", "right"];
            };
            case 1: {
                private _ahead = [(_here select 0) + (_vel select 0) * 10, (_here select 1) + (_vel select 1) * 10, 0];
                _map drawLine [_here, _ahead, [1, 0.4, 0, 1]];
                _map drawIcon ["\A3\ui_f\data\map\markers\military\triangle_CA.paa", [1, 0.4, 0, 1], _here, 20, 20, (_vel select 0) atan2 (_vel select 1),
                    format [" %1", localize "STR_KPLIB_RADAR_CRUISE"], 1, 0.045, "PuristaMedium", "right"];
            };
            default {
                _map drawIcon ["\A3\ui_f\data\map\markers\military\dot_CA.paa", [0.75, 0, 0.5, 1], _here, 14, 14, 0];
                if !(_impact isEqualTo []) then {
                    _map drawLine [_here, _impact, [0.75, 0, 0.5, 0.7]];
                    _map drawIcon ["\A3\ui_f\data\map\markers\military\destroy_CA.paa", [0.75, 0, 0.5, 1], _impact, 18, 18, 0,
                        format [" %1 s", (round (_seconds - _age)) max 0], 1, 0.045, "PuristaMedium", "right"];
                };
            };
        };
    } forEach KPLIB_radarPicture;
}];
