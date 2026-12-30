/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_tfarButtons

	Description:
		Enable available TFAR radio controls.

	Parameters:
		None

	Returns:
		None

	Examples:
		(begin example)
			[] call betterest_inv_main_fnc_tfarButtons;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

private _display = findDisplay 602;
if (isNull _display || {isNil "TFAR_fnc_haveSWRadio"} || {isNil "TFAR_fnc_haveLRRadio"}) exitWith {};

(_display displayCtrl 9431) ctrlEnable (!isNil "TFAR_RadioSettingsNamespace" && {call TFAR_fnc_haveSWRadio});
(_display displayCtrl 9433) ctrlEnable (call TFAR_fnc_haveLRRadio);
