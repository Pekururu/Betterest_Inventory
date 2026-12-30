/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_weightText

	Description:
		Format Arma mass in the configured unit.

	Parameters:
		0: Mass <NUMBER>

	Returns:
		Formatted weight <STRING>

	Examples:
		(begin example)
			[1] call betterest_inv_main_fnc_weightText;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

// Arma mass (tenths of a pound) as text in the player's unit.
params [["_mass", 0, [0]]];
if (betterest_inv_pounds) then {
	format ["%1 lb", (_mass / 10) toFixed 2]
} else {
	format ["%1 kg", (_mass / 22.046) toFixed 2]
}
