player allowDamage false;
(vehicle player) allowDamage false;
GRLIB_endgame = 1;
if (!hasInterface) exitWith {}; // server and headless client have no screen for the credits

// lost (last_stand_manager.sqf)
if (_this param [41, false]) then {
    closeDialog 0;
    playMusic "BackgroundTrack03_F_EPC";
    [format ["<t size='2.2' color='#c00000' font='PuristaBold'>%1</t><br/><br/><t size='1.1'>%2</t>", localize "STR_DEFEAT_TITLE", localize "STR_DEFEAT_TEXT"], -1, 0.3, 12, 2] spawn BIS_fnc_dynamicText;
};
sleep 20;

_this call compileFinal preprocessFileLineNumbers "scripts\client\ui\end_screen.sqf";
