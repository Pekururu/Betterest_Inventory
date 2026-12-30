/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_confirmQuantity

	Description:
		Validate and commit the quantity selected in the dialog.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_confirmQuantity;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [["_d", displayNull, [displayNull]]];
if (isNull _d || {isNil {_d getVariable "binv_modalArgs"}} || {_d getVariable ["binv_modalBusy", false]}) exitWith {};
if !([_d] call (_d getVariable "binv_modalUpdate")) exitWith {};
(_d getVariable "binv_modalArgs") params ["_disp", "_pick", "_to", "_args", "_limits"];
_d setVariable ["binv_modalBusy", true];
private _boxes = (_disp getVariable ["binv_sources", [objNull, objNull]]) + [uniformContainer player, vestContainer player, backpackContainer player];
private _n = (_disp getVariable "binv_request") select 2;
private _valid = !isNull _disp && {_disp isEqualTo findDisplay 602} && {(_boxes select (_pick select 0)) isEqualTo (_args select 0)} && {(_boxes select _to) isEqualTo (_args select 1)};
{
	if (_x < 2) then {
		private _box = _boxes select _x;
		if (isNull _box || {player distance _box > 8 && {vehicle player isNotEqualTo _box}} || {locked _box in [2, 3] && {vehicle player isNotEqualTo _box}}) then {_valid = false};
	};
} forEach [_pick select 0, _to];
if (!_valid || {!((_args + [_n, _limits]) call betterest_inv_main_fnc_move)}) then {
	hintSilent "Transfer stopped. Check container contents and space.";
};
_d setVariable ["binv_nextGround", 0];
[_d] call (_d getVariable "binv_modalClose");
