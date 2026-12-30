/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_capacity

	Description:
		Count matching cargo and calculate the destination slot limit.

	Parameters:
		0: Source <OBJECT>
		1: Target <OBJECT>
		2: Item class <STRING>
		3: Rounds per magazine or -1 for items <NUMBER>
		4: Destination list index <NUMBER>

	Returns:
		Available count, unit mass and fit <ARRAY>

	Examples:
		(begin example)
			[_crate, backpackContainer player, "ItemMap", -1, 4] call betterest_inv_main_fnc_capacity;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

// Return exact available quantity, unit mass and the number that fits.
params [
	["_source", objNull, [objNull]],
	["_target", objNull, [objNull]],
	["_item", "", [""]],
	["_ammo", -1, [0]],
	["_to", -1, [0]]
];
if (_to < 0 || {_to > 4} || {_to isNotEqualTo floor _to}) exitWith {[0, 0, 0]};
if (isNull _source || {isNull _target} || {_source isEqualTo _target} || {_item isEqualTo ""}) exitWith {[0, 0, 0]};
private _mass = [_item] call betterest_inv_main_fnc_itemMass;
if (_mass < 0) exitWith {[0, 0, 0]};
private _mag = isClass (configFile >> "CfgMagazines" >> _item);
private _cfg = switch (true) do {
	case _mag: {configFile >> "CfgMagazines" >> _item};
	case (isClass (configFile >> "CfgWeapons" >> _item)): {configFile >> "CfgWeapons" >> _item};
	case (isClass (configFile >> "CfgGlasses" >> _item)): {configFile >> "CfgGlasses" >> _item};
	default {configNull};
};
if (isNull _cfg || {isText (_cfg >> "ItemInfo" >> "containerClass")}) exitWith {[0, 0, 0]};
if (_mag && {_ammo < 0}) exitWith {[0, _mass, 0]};
private _available = [_source, _item, _ammo] call betterest_inv_main_fnc_cargoCount;
private _slots = getArray (_cfg >> "allowedSlots");
{if (isArray (_cfg >> _x >> "allowedSlots")) then {_slots = getArray (_cfg >> _x >> "allowedSlots")}} forEach ["ItemInfo", "WeaponSlotsInfo"];
if (_to >= 2 && {_slots isNotEqualTo []} && {!((_slots select 0) isEqualTo 0 || {([801, 701, 901] select (_to - 2)) in _slots})}) exitWith {[_available, _mass, 0]};
private _fit = if (_mass isEqualTo 0) then {
	_available
} else {
	floor (((maxLoad _target - loadAbs _target) max 0) / _mass) min _available
};
if (_fit > 0 && {!(_target canAdd [_item, _fit])}) then {
	private _low = 0;
	while {_low < _fit} do {
		private _mid = ceil ((_low + _fit) / 2);
		if (_target canAdd [_item, _mid]) then {_low = _mid} else {_fit = _mid - 1};
	};
};
[_available, _mass, _fit]
