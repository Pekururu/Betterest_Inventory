/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_tabs

	Description:
		Update load and search indicators on vanilla layout tabs.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Query <STRING>
		2: Compatible classes <ARRAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602, "", _compat] call betterest_inv_main_fnc_tabs;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

// Vanilla layout only: report loads and matches, including matches in closed containers.
params [
	["_d", displayNull, [displayNull]],
	["_query", "", [""]],
	["_compat", [], [[]]]
];
if (isNull _d) exitWith {};
private _open = _d getVariable ["binv_open", 0];
{
	_x params ["_label", "_track"];
	(_d displayCtrl _label) ctrlSetText format ["%1%2", round (100 * progressPosition (_d displayCtrl _track)), "%"];
} forEach [[9442, [6304, 6305, 6306] select _open], [9448, 6307], [9450, 6308]];

{
	private _list = _d displayCtrl _x;
	private _count = 0;
	if (_query isNotEqualTo "" || {_compat isNotEqualTo []}) then {
		for "_i" from 0 to (lbSize _list - 1) do {
			private _class = toLower (_list lbData _i);
			if (_class isNotEqualTo ""
				&& {_query isEqualTo "" || {(toLower (_list lbText _i) + " " + _class) find _query >= 0}}
				&& {_compat isEqualTo [] || {_class in _compat}}
			) then {_count = _count + 1};
		};
	};
	private _badge = _d displayCtrl (9444 + _forEachIndex);
	_badge ctrlSetText str _count;
	_badge ctrlShow (_count > 0);
} forEach [633, 638, 619];
(_d displayCtrl 9443) ctrlShow (_query isNotEqualTo "" && {lbSize (_d displayCtrl ([633, 638, 619] select _open)) isEqualTo 0});
