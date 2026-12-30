/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_closeModal

	Description:
		Remove the active dialog and clear its preview.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_closeModal;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [["_d", displayNull, [displayNull]]];
if (isNull _d) exitWith {};
{ctrlDelete _x} forEach (_d getVariable ["binv_modalCtrls", []]);
_d setVariable ["binv_modal", nil];
_d setVariable ["binv_modalCtrls", nil];
_d setVariable ["binv_modalArgs", nil];
_d setVariable ["binv_modalBusy", nil];
_d setVariable ["binv_request", nil];
_d setVariable ["binv_settingsCtrls", nil];
_d setVariable ["binv_custom", nil];
_d setVariable ["binv_settingsRole", nil];
_d setVariable ["binv_settingsDraw", nil];
_d setVariable ["binv_pending", nil];
_d setVariable ["binv_modalUpdate", nil];
_d setVariable ["binv_modalConfirm", nil];
private _bar = _d getVariable ["binv_bar", controlNull];
if (!isNull _bar) then {_bar ctrlShow false};
_d setVariable ["binv_nextRows", 0];
[] call betterest_inv_main_fnc_keepVisible;
[_d] call betterest_inv_main_fnc_acreButtons;
