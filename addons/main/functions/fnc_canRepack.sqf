/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_canRepack

	Description:
		Check for enough eligible partial magazines to repack.

	Parameters:
		0: Player unit <OBJECT>
		1: Item class <STRING>

	Returns:
		Eligible <BOOLEAN>

	Examples:
		(begin example)
			[player, "30Rnd_65x39_caseless_mag"] call betterest_inv_main_fnc_canRepack;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_unit", objNull, [objNull]],
	["_item", "", [""]]
];
([_unit, _item] call betterest_inv_main_fnc_repackPlan) isNotEqualTo []
