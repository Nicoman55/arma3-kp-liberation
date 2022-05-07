/*
    File: fn_getUnitsCount.sqf
    Author: KP Liberation Dev Team - https://github.com/KillahPotatoes
    Date: 2019-12-03
    Last Update: 2022-04-22
    License: MIT License - http://www.opensource.org/licenses/MIT

    Description:
        Gets the amount of units of given side inside given radius of given position.

    Parameter(s):
        _pos 				[POSITION, defaults to 0, 0, 0]
        _radius				[NUMBER, defaults to 100]
        _side				[SIDE, defaults to GRLIB_side_friendly]
		_countUnarmedUAVS	[BOOL, crews of unarmed UAVs are counted, defaults to true]
    Returns:
        Amount of units [NUMBER]
*/

params [
    ["_pos", [0, 0, 0], [[]], [2, 3]],
    ["_radius", 100, [0]],
    ["_side", GRLIB_side_friendly, [sideEmpty]],
	["_countUnarmedUAVS", true, [true]]
];

private _amount = _side countSide ((_pos nearEntities ["Man", _radius]) select {!(captive _x) && ((getpos _x) select 2 < 500)});
if (_countUnarmedUAVS) exitWith {
	{
		_amount = _amount + (_side countSide (crew _x));
	} forEach ((_pos nearEntities [["Car", "Tank", "Air", "Boat_F"], _radius]) select {((getpos _x) select 2 < 500) && count (crew _x) > 0});
	_amount
};

{
    _amount = _amount + (_side countSide (crew _x));
} forEach ((_pos nearEntities [["Car", "Tank", "Air", "Boat_F"], _radius]) select {((getpos _x) select 2 < 500) && count (crew _x) > 0 && count ([typeOf _x] arrayIntersect KP_unarmed_UAVS) < 1});

_amount
