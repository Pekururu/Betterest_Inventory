/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_showLists

	Description:
		Show the worn lists selected by the current layout.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Active worn list <NUMBER>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602, -1] call betterest_inv_main_fnc_showLists;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

// Betterest shows every carried container. Vanilla shows one, chosen with the container tabs.
params [
	["_d", displayNull, [displayNull]],
	["_open", -1, [0]]
];
if (isNull _d) exitWith {};
private _lists = [633, 638, 619];
if !(_d getVariable ["binv_vanilla", false]) exitWith {
	{
		private _list = _d displayCtrl _x;
		if !(ctrlShown _list) then {_list ctrlShow true};
	} forEach _lists;
};

private _boxes = [uniformContainer player, vestContainer player, backpackContainer player];
private _was = _d getVariable ["binv_open", -1];
if (_open < 0) then {_open = _was};
// The first call adopts the container opened by the engine.
if (_open < 0) then {_open = _lists findIf {ctrlShown (_d displayCtrl _x)}};
if (_open < 0 || {isNull (_boxes select _open)}) then {_open = (_boxes findIf {!isNull _x}) max 0};

{
	private _active = _forEachIndex isEqualTo _open;
	private _list = _d displayCtrl _x;
	if (ctrlShown _list isNotEqualTo _active) then {_list ctrlShow _active};
	(_d displayCtrl (9404 + _forEachIndex)) ctrlShow _active;
	// A drag tints the tabs of closed containers until the button is released.
	private _panel = _d displayCtrl (9435 + _forEachIndex);
	if !(_panel getVariable ["binv_tinted", false]) then {
		_panel ctrlSetBackgroundColor (if (_active) then {[BINV_SLOT, BINV_FADE]} else {[BINV_PANEL, BINV_FADE]});
	};
	(_d displayCtrl (9438 + _forEachIndex)) ctrlSetTextColor (if (_active) then {[BINV_TEXT, 1]} else {[BINV_SECONDARY, 1]});
} forEach _lists;

if (_open isNotEqualTo _was) then {
	_d setVariable ["binv_open", _open];
	_d setVariable ["binv_nextRows", 0];
	private _line = _d displayCtrl 9441;
	(ctrlPosition _line) params ["", "_y", "_w", "_h"];
	_line ctrlSetPosition [(ctrlPosition (_d displayCtrl (9435 + _open))) select 0, _y, _w, _h];
	_line ctrlCommit 0;
};
