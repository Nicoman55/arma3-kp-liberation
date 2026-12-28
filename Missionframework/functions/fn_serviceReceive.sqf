/*
    File: fn_serviceReceive.sqf
    Author: Nicoman
    Date: 2026-12-24

    Description:
        Receives the data for the menu "Service Overview" from the server.

    Parameter(s):
        _data   - [suspended, minimum, FOBs, vehicles], see manage_engineers.sqf  [ARRAY]

    Returns:
        Function reached the end [BOOL]
*/

params [["_data", [], [[]]]];

KPLIB_svcData = _data;
KPLIB_svcDataNew = true;

true
