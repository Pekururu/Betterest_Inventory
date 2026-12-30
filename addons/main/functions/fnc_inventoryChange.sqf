/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_inventoryChange

	Description:
		Handle native Put and Take events and dispatch modified transfers.

	Parameters:
		0: Native inventory event arguments <ARRAY>
		1: Moving into worn storage <BOOLEAN>

	Returns:
		None

	Examples:
		(begin example)
			[_event, true] call betterest_inv_main_fnc_inventoryChange;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

if (!hasInterface) exitWith {};
params [
	["_event", [], [[]]],
	["_take", false, [false]]
];
_event params [
	["_unit", objNull, [objNull]],
	["_container", objNull, [objNull]],
	["_item", "", [""]]
];
private _d = findDisplay 602;
if (_unit isNotEqualTo player || {isNull _d}) exitWith {};
_d setVariable ["binv_nextGround", 0];
_d setVariable ["binv_nextRows", 0];
[] call betterest_inv_main_fnc_keepVisible;
[] call betterest_inv_main_fnc_tfarButtons;
if (binv_stackBusy || {isNil "binv_snapshot"}) exitWith {};
private _all = inputAction "betterest_inv_stack_all" > 0;
if (!_all && {inputAction "betterest_inv_stack_5" <= 0}) exitWith {};
binv_stackBusy = true;
[_item, [_unit, _container] select _take, [_container, _unit] select _take, [5, 1e6] select _all] call betterest_inv_main_fnc_stackMove;
binv_stackBusy = false;
