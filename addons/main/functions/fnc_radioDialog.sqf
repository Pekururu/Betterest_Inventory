/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_radioDialog

	Description:
		Open a TFAR radio once the inventory has closed.

	Parameters:
		0: Long range <BOOLEAN>

	Returns:
		None

	Examples:
		(begin example)
			[false] call betterest_inv_main_fnc_radioDialog;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [["_longRange", false, [false]]];
if (!_longRange && {isNil "TFAR_RadioSettingsNamespace"}) exitWith {};
(findDisplay 602) closeDisplay 2;
[{isNull findDisplay 602}, {
	params [["_longRange", false, [false]]];
	if (_longRange) then {
		if (!isNil "TFAR_fnc_haveLRRadio" && {call TFAR_fnc_haveLRRadio}) then {
			TF_lr_dialog_radio = call TFAR_fnc_activeLrRadio;
			call TFAR_fnc_onLrDialogOpen;
		};
	} else {
		if (!isNil "TFAR_fnc_haveSWRadio" && {call TFAR_fnc_haveSWRadio}) then {
			TF_sw_dialog_radio = call TFAR_fnc_activeSwRadio;
			call TFAR_fnc_onSwDialogOpen;
		};
	};
}, [_longRange], 3] call CBA_fnc_waitUntilAndExecute;
