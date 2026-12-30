/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_keyDown

	Description:
		Consume handled inventory shortcuts and cancel the foremost active overlay.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Key code <NUMBER>
		2: Shift held <BOOLEAN>
		3: Ctrl held <BOOLEAN>

	Returns:
		Key consumed <BOOLEAN>

	Examples:
		(begin example)
			[findDisplay 602, 1, false, false] call betterest_inv_main_fnc_keyDown;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_d", displayNull, [displayNull]],
	["_key", 0, [0]],
	["_shift", false, [false]],
	["_ctrl", false, [false]]
];
if (isNull _d) exitWith {false};
private _edit = _d displayCtrl 9412;
if (!isNull (_d getVariable ["binv_modal", controlNull])) exitWith {
	if (_key isEqualTo 1) exitWith {[_d] call (_d getVariable ["binv_modalClose", {}]); true};
	if (_key in [28, 156]) exitWith {[_d] call (_d getVariable ["binv_modalConfirm", {}]); true};
	false
};
if (_key in [1, 15] && {!isNil {_d getVariable "binv_overlays"}}) exitWith {
	[_d, "disarm"] call betterest_inv_main_fnc_transfer;
	_key isEqualTo 1
};
if (_ctrl && _key isEqualTo 33) exitWith {ctrlSetFocus _edit; true};
if (_key isEqualTo 1 && {ctrlText _edit isNotEqualTo "" || {focusedCtrl _d isEqualTo _edit}}) exitWith {
	_edit ctrlSetText "";
	ctrlSetFocus (_d displayCtrl 6554);
	true
};
if (focusedCtrl _d isEqualTo _edit) exitWith {
	if (_key in [28, 156]) then {ctrlSetFocus (_d displayCtrl 6554)};
	_key in [28, 156]
};
if (_key in [56, 184]) exitWith {[_d, "arm"] call betterest_inv_main_fnc_transfer; true};
false
