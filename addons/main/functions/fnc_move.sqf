/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_move

	Description:
		Recheck local capacity and commit an exact quantity.

	Parameters:
		0: Source <OBJECT>
		1: Target <OBJECT>
		2: Item class <STRING>
		3: Rounds per magazine or -1 for items <NUMBER>
		4: Destination list index <NUMBER>
		5: Quantity <NUMBER>
		6: Expected capacity result <ARRAY>

	Returns:
		Transfer committed <BOOLEAN>

	Examples:
		(begin example)
			[_crate, backpackContainer player, "ItemMap", -1, 4, 1, _expected] call betterest_inv_main_fnc_move;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_source", objNull, [objNull]],
	["_target", objNull, [objNull]],
	["_item", "", [""]],
	["_ammo", -1, [0]],
	["_to", -1, [0]],
	["_qty", 0, [0]],
	["_expected", [], [[]]]
];
if (_qty < 1 || {_qty isNotEqualTo floor _qty} || {!alive player}) exitWith {false};
if (isMultiplayer && {!(local _source && local _target)}) exitWith {false};
private _limits = [_source, _target, _item, _ammo, _to] call betterest_inv_main_fnc_capacity;
if (_limits isNotEqualTo _expected || {_qty > (_limits select 2)}) exitWith {
	if (binv_debug) then {
		[format ["Cancelled %1 x %2. Expected %3, found %4", _qty, _item, _expected, _limits], "binv move", [false, true, false]] call CBA_fnc_debug;
	};
	false
};
private _fnc_adjust = {
	params [
		["_box", objNull, [objNull]],
		["_n", 0, [0]]
	];
	if (isNull _box) exitWith {};
	if (_ammo >= 0) then {
		_box addMagazineAmmoCargo [_item, _n, _ammo];
	} else {
		_box addItemCargoGlobal [_item, _n];
	};
};
private _before = [_target, _item, _ammo] call betterest_inv_main_fnc_cargoCount;
[_source, -_qty] call _fnc_adjust;
private _removed = (_expected select 0) - ([_source, _item, _ammo] call betterest_inv_main_fnc_cargoCount);
if (_removed isNotEqualTo _qty) exitWith {
	if (binv_debug) then {
		[format ["%1 requested %2, removed %3", _item, _qty, _removed], "binv move", [false, true, false]] call CBA_fnc_debug;
	};
	if (_removed > 0 && {!isNull _source}) then {[_source, _removed] call _fnc_adjust};
	false
};
[_target, _qty] call _fnc_adjust;
private _added = ([_target, _item, _ammo] call betterest_inv_main_fnc_cargoCount) - _before;
if (_added < _qty && {!isNull _source}) then {[_source, _qty - (_added max 0)] call _fnc_adjust};
if (binv_debug) then {
	[format ["%1 (%2 rounds) requested %3, removed %4, added %5", _item, _ammo, _qty, _removed, _added], "binv move", [false, true, false]] call CBA_fnc_debug;
};
_added isEqualTo _qty
