/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_underCursor

	Description:
		Find the visible list under the pointer.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Control identifiers <ARRAY>

	Returns:
		List index or -1 <NUMBER>

	Examples:
		(begin example)
			[findDisplay 602, _ids] call betterest_inv_main_fnc_underCursor;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_d", displayNull, [displayNull]],
	["_ids", [], [[]]]
];
getMousePosition params ["_mx","_my"];
_ids findIf {
	private _c = _d displayCtrl _x;
	(ctrlPosition _c) params ["_x0","_y0","_w","_h"];
	ctrlShown _c && {_mx >= _x0 && _mx < _x0 + _w && _my >= _y0 && _my < _y0 + _h}
}
