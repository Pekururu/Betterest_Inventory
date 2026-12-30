/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_rounds

	Description:
		Resolve an unambiguous ammunition count for a list row.

	Parameters:
		0: List <CONTROL>
		1: Row <NUMBER>
		2: External cargo <ARRAY>

	Returns:
		Rounds or -1 if ambiguous <NUMBER>

	Examples:
		(begin example)
			[_list, 1, _cargo] call betterest_inv_main_fnc_rounds;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

// Native lbData groups full and partial magazines under one class.
// If only one fill level exists in cargo, use it directly.
// Otherwise require an unambiguous X/Y tooltip token matching cargo.
params [
	["_list", controlNull, [controlNull]],
	["_row", 0, [0]],
	["_cargo", [], [[]]]
];
private _classRaw = _list lbData _row;
private _class = toLower _classRaw;
private _cap = getNumber (configFile >> "CfgMagazines" >> _classRaw >> "count");
if (_cap < 1) exitWith {-1};
private _counts = (_cargo select {toLower (_x select 0) isEqualTo _class}) apply {_x select 1};
private _unique = _counts arrayIntersect _counts;
if (count _unique isEqualTo 1) exitWith {_unique select 0};
if (_unique isEqualTo []) exitWith {-1};
private _tokens = (_list lbTooltip _row) splitString (" <>:;()[]" + toString [9, 10, 13]);
private _matches = _unique select {format ["%1/%2", _x, _cap] in _tokens};
if (count _matches isEqualTo 1) exitWith {_matches select 0};
-1
