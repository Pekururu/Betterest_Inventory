/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_updateSearch

	Description:
		Debounce search input and restore native rows when the query broadens.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Ground, cargo and worn containers <ARRAY>
		2: Drag or dialog active <BOOLEAN>

	Returns:
		None

	Examples:
		(begin example)
			[_d, _boxes, _moving] call betterest_inv_main_fnc_updateSearch;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_d", displayNull, [displayNull]],
	["_boxes", [], [[]]],
	["_moving", false, [false]]
];
if (isNull _d || {count _boxes isNotEqualTo 5}) exitWith {};
private _edit = _d displayCtrl 9412;
private _text = toLower ctrlText _edit;
(_d displayCtrl 9414) ctrlShow (_text isEqualTo "" && {(focusedCtrl _d) isNotEqualTo _edit});
(_d displayCtrl 9413) ctrlShow (_text isNotEqualTo "");
private _query = _d getVariable ["binv_query", ""];
if (!_moving && {!(_d getVariable ["binv_restoringRows", false])}) then {
	if (_text isNotEqualTo (_d getVariable ["binv_input", ""])) then {
		_d setVariable ["binv_input", _text];
		_d setVariable ["binv_due", diag_tickTime + 0.12];
	};
	if (_text isNotEqualTo _query && {diag_tickTime >= (_d getVariable ["binv_due", 0])}) then {
		// A shorter query must restore rows previously hidden by lbDelete.
		if (_query isNotEqualTo "" && {_text find _query < 0}) then {
			private _filter = _d displayCtrl 6554;
			private _was = lbCurSel _filter;
			if (_was >= 0 && {lbSize _filter > 1}) then {
				_filter lbSetCurSel (parseNumber (_was isEqualTo 0));
				// Let Arma rebuild the list before restoring its filter. CBA refreshes cannot sleep.
				_d setVariable ["binv_restoringRows", true];
				[{
					params [
						["_d", displayNull, [displayNull]],
						"", "",
						["_due", 0, [0]]
					];
					isNull _d || {diag_tickTime >= _due}
				}, {
					params [
						["_d", displayNull, [displayNull]],
						["_filter", controlNull, [controlNull]],
						["_was", 0, [0]]
					];
					if (isNull _d) exitWith {};
					if (!isNull _filter) then {_filter lbSetCurSel _was};
					_d setVariable ["binv_restoringRows", nil];
					_d setVariable ["binv_nextRows", 0];
				}, [_d, _filter, _was, diag_tickTime + 0.04]] call CBA_fnc_waitUntilAndExecute;
			};
		};
		if (isNull _d) exitWith {};
		_query = _text;
		_d setVariable ["binv_query", _query];
		_d setVariable ["binv_nextRows", 0];
	};
	if (!(_d getVariable ["binv_restoringRows", false]) && {!isNull _d} && {diag_tickTime >= (_d getVariable ["binv_nextRows", 0])}) then {
		[_d, _query, _d getVariable ["binv_compat", []], _boxes] call betterest_inv_main_fnc_rows;
		_d setVariable ["binv_nextRows", diag_tickTime + 0.32];
	};
};
