/*
    File: last_stand_menu.sqf
    Author: Claude (for Chris), 2026-12-29

    Description:
        CLIENT. Parameter "LastStand": whoever leaves the island without any way back is told so before. While KPLIB_noWayBack is true and the player
        is on the island, the abort button of the Esc menu is replaced by an own one which asks first. "Yes" tells the server
        (last_stand_manager.sqf) and gives the real button back.
*/
if (!hasInterface || {KPLIB_lastStand isEqualTo 0}) exitWith {};
KPLIB_lsConfirmed = false;
while {true} do {
    waitUntil {
        uiSleep 0.3;
        !isNull (findDisplay 49) && {missionNamespace getVariable ["KPLIB_noWayBack", false]} && {GRLIB_endgame == 0}
        && {alive player} && {player distance2D (markerPos GRLIB_respawn_marker) > 200}
    };
    private _display = findDisplay 49;
    private _button = _display displayCtrl 104;
    if (!isNull _button) then {
        private _own = _display ctrlCreate ["RscButtonMenu", 9104];
        _own ctrlSetPosition (ctrlPosition _button);
        _own ctrlSetText (ctrlText _button);
        _own ctrlCommit 0;
        _button ctrlShow false;
        _button ctrlEnable false;
        _own ctrlAddEventHandler ["ButtonClick", {
            [ctrlParent (_this select 0)] spawn {
                params ["_display"];
                private _yes = [localize "STR_KPLIB_LS_LEAVE_TEXT", localize "STR_KPLIB_LS_LEAVE_TITLE", localize "STR_KPLIB_LS_LEAVE_YES", localize "STR_KPLIB_LS_LEAVE_NO", _display] call BIS_fnc_guiMessage;
                if (!_yes || {isNull _display}) exitWith {};
                KPLIB_lsConfirmed = true;
                ["KPLIB_lsLeave", [getPlayerUID player, true, isServer]] call CBA_fnc_serverEvent;
                uiSleep 1;
                if (isNull _display) exitWith {};
                ctrlDelete (_display displayCtrl 9104);
                private _button = _display displayCtrl 104;
                _button ctrlShow true;
                _button ctrlEnable true;
                ctrlActivate _button;
            };
        }];
    };
    waitUntil {uiSleep 0.3; isNull _display};
    // still here after a few seconds: he has changed his mind
    if (KPLIB_lsConfirmed) then {
        uiSleep 5;
        KPLIB_lsConfirmed = false;
        ["KPLIB_lsLeave", [getPlayerUID player, false, false]] call CBA_fnc_serverEvent;
    };
};
