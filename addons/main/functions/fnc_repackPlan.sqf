/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_repackPlan

	Description:
		Collect eligible local partial magazines unless ACE handles repacking.

	Parameters:
		0: Player unit <OBJECT>
		1: Item class <STRING>

	Returns:
		Container and round count pairs <ARRAY>

	Examples:
		(begin example)
			[player, "30Rnd_65x39_caseless_mag"] call betterest_inv_main_fnc_repackPlan;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_unit", objNull, [objNull]],
	["_item", "", [""]]
];
if (isNull _unit || {_unit isNotEqualTo player} || {!alive _unit} || {!local _unit} || {_item isEqualTo ""}) exitWith {[]};

if (isClass (configFile >> "CfgPatches" >> "ace_magazinerepack")) exitWith {[]};
private _cfg = configFile >> "CfgMagazines" >> _item;
private _cap = getNumber (_cfg >> "count");
if (_cap <= 1 || {getNumber (_cfg >> "ACE_isBelt") isEqualTo 1}) exitWith {[]};

private _itemLower = toLower _item;
private _plan = [];
{
	private _box = _x;
	if (!isNull _box && {local _box} && {!lockedInventory _box}) then {
		{
			_x params ["_cls", "_ammo"];
			if (toLower _cls isEqualTo _itemLower && {_ammo > 0} && {_ammo < _cap}) then {
				_plan pushBack [_box, _ammo];
			};
		} forEach magazinesAmmoCargo _box;
	};
} forEach [uniformContainer _unit, vestContainer _unit, backpackContainer _unit];

if (count _plan < 2) exitWith {[]};
_plan
