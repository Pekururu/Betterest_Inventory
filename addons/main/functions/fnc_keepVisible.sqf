/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_keepVisible

	Description:
		Restore worn lists during native inventory redraws.

	Parameters:
		None

	Returns:
		None

	Examples:
		(begin example)
			[] call betterest_inv_main_fnc_keepVisible;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

private _d = findDisplay 602;
if (isNull _d) exitWith {};
[_d] call betterest_inv_main_fnc_showLists;
private _active = _d getVariable ["binv_showUntil", 0];
_d setVariable ["binv_showUntil", diag_tickTime + 1];
if (_active > 0) exitWith {};

[{
	params [
		["_args", [], [[]]],
		["_handle", 0, [0]]
	];
	_args params ["_d"];
	if (isNull _d || {diag_tickTime >= (_d getVariable ["binv_showUntil", 0])}) exitWith {
		if (!isNull _d) then {_d setVariable ["binv_showUntil", nil]};
		[_handle] call CBA_fnc_removePerFrameHandler;
	};
	[_d] call betterest_inv_main_fnc_showLists;
}, 0.02, [_d]] call CBA_fnc_addPerFrameHandler;
