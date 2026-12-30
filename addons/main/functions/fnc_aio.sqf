/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_aio

	Description:
		Update load percentages and empty results in the AIO layout.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_aio;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

// AIO layout only: load percentages and empty search results.
params [["_d", displayNull, [displayNull]]];
if (isNull _d) exitWith {};
{
	_x params ["_label", "_track"];
	private _value = round (100 * progressPosition (_d displayCtrl _track));
	private _ctrl = _d displayCtrl _label;
	if (_value isNotEqualTo (_ctrl getVariable ["binv_percent", -1])) then {
		_ctrl setVariable ["binv_percent", _value];
		_ctrl ctrlSetText format ["%1%2", _value, "%"];
	};
} forEach [[9448, 6307], [9450, 6308], [9456, 6304], [9457, 6305], [9458, 6306]];

private _query = _d getVariable ["binv_query", ""];
{
	(_d displayCtrl (9460 + _forEachIndex)) ctrlShow (_query isNotEqualTo "" && {lbSize (_d displayCtrl _x) isEqualTo 0});
} forEach [633, 638, 619];
