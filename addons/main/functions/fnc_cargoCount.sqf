/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_cargoCount

	Description:
		Count matching items or magazines with the exact ammunition level.

	Parameters:
		0: Storage container <OBJECT>
		1: Item class <STRING>
		2: Rounds per magazine or -1 for items <NUMBER>

	Returns:
		Matching quantity <NUMBER>

	Examples:
		(begin example)
			[_box, "ItemMap", -1] call betterest_inv_main_fnc_cargoCount;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_box", objNull, [objNull]],
	["_item", "", [""]],
	["_ammo", -1, [0]]
];
if (isNull _box) exitWith {0};
private _key = toLower _item;
if (_ammo < 0) exitWith {{toLower _x isEqualTo _key} count itemCargo _box};
{(_x select 1) isEqualTo _ammo && {toLower (_x select 0) isEqualTo _key}} count magazinesAmmoCargo _box
