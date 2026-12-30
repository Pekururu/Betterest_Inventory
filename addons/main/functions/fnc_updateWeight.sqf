/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_updateWeight

	Description:
		Show carried weight and projected load for the current drag.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Ground, cargo and worn containers <ARRAY>

	Returns:
		None

	Examples:
		(begin example)
			[_d, _boxes] call betterest_inv_main_fnc_updateWeight;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

params [
	["_d", displayNull, [displayNull]],
	["_boxes", [], [[]]]
];
if (isNull _d || {count _boxes isNotEqualTo 5}) exitWith {};
private _who = if (isStreamFriendlyUIEnabled) then {""} else {name player};
private _name = _d displayCtrl 9410;
if (ctrlText _name isNotEqualTo _who) then {_name ctrlSetText _who};
private _mass = loadAbs player;
if (isClass (configFile >> "CfgPatches" >> "ace_movement")) then {
	{_mass = _mass + (_x getVariable ["ace_movement_vLoad", 0])} forEach ([player] + (_boxes select [2, 3]));
};
_d setVariable ["binv_mass", _mass];
private _delta = [_d, "preview", _boxes] call betterest_inv_main_fnc_transfer;
// Weight warning: 0 none, 1 heavy, 2 overloaded. The native bar reads slightly above load, so follow the bar.
private _bar = _d displayCtrl 6308;
private _level = 0;
if (betterest_inv_weightWarning) then {
	private _load = ((progressPosition _bar) max (load player)) + (_mass - loadAbs player + _delta) / (maxLoad player max 1);
	_level = if (_load >= betterest_inv_weightOverloaded) then {2} else {parseNumber (_load >= betterest_inv_weightHeavy)};
};
private _weight = _d displayCtrl 9411;
private _readout = ((["", "Heavy    ", "Overloaded    "] select _level) + (["", ">  "] select (_delta isNotEqualTo 0)) + ([_mass + _delta] call betterest_inv_main_fnc_weightText));
if (ctrlText _weight isNotEqualTo _readout) then {_weight ctrlSetText _readout};
_weight ctrlSetTextColor ([[BINV_TEXT, 1], [BINV_HEAVY, 1], [BINV_OVERLOADED, 1]] select _level);
_bar ctrlSetTextColor ([[BINV_ACCENT, 1], [BINV_HEAVY, 1], [BINV_OVERLOADED, 1]] select _level);
