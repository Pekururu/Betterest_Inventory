/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_snapshot

	Description:
		Record worn container identities and contents before a native move.

	Parameters:
		None

	Returns:
		Containers, loads and magazine cargo <ARRAY>

	Examples:
		(begin example)
			[] call betterest_inv_main_fnc_snapshot;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

private _worn = [uniformContainer player, vestContainer player, backpackContainer player];
[_worn, _worn apply {loadAbs _x}, _worn apply {magazinesAmmoCargo _x}]
