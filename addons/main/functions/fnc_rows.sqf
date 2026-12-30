/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_rows

	Description:
		Update inventory row labels, filters and highlights.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Query <STRING>
		2: Compatible classes <ARRAY>
		3: Containers <ARRAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602, "", _compat, _containers] call betterest_inv_main_fnc_rows;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

params [
	["_d", displayNull, [displayNull]],
	["_query", "", [""]],
	["_compat", [], [[]]],
	["_containers", [], [[]]]
];
if (isNull _d || {count _containers isNotEqualTo 5}) exitWith {};
private _dx = (safeZoneW min (safeZoneH * 4 / 3)) / 1920;
private _dy = safeZoneH / 1080;
private _grid = ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25);
private _measure = _d getVariable ["binv_measure", controlNull];
if (isNull _measure) then {
	_measure = _d ctrlCreate ["BinvLabel", -1];
	_measure ctrlSetPosition [0, 0, 1, 0.05];
	_measure ctrlSetFontHeight ((0.78 * _grid) min (17 * _dy));
	_measure ctrlEnable false;
	_measure ctrlShow false;
	_measure ctrlCommit 0;
	_d setVariable ["binv_measure", _measure];
};
{
	private _list = _d displayCtrl _x;
	if !(ctrlShown _list) then {continue};
	private _obj = _containers select _forEachIndex;
	private _cargo = [];
	private _read = false;
	private _saved = _list getVariable ["binv_hl", createHashMap];
	private _maxTextW = ((ctrlPosition _list) select 2) - 42 * _dx;
	for "_i" from (lbSize _list - 1) to 0 step -1 do {
		if (isNull _list || {!isNil {_d getVariable "binv_drag"}}) exitWith {};
		private _class = _list lbData _i;
		private _name = _list lbText _i;
		if (_query isNotEqualTo "" && {(toLower (_name + " " + _class)) find _query < 0}) then {
			_list lbDelete _i;
			continue
		};
		if (_class isEqualTo "") then {continue};
		private _key = _list lbValue _i;
		private _highlight = (toLower _class) in _compat;
		if (_highlight) then {
			if !(_key in _saved) then {
				_saved set [_key, _list lbColor _i];
				_list lbSetColor [_i, [BINV_ACCENT, 1]];
			};
		} else {
			if (_key in _saved) then {
				_list lbSetColor [_i, _saved get _key];
				_saved deleteAt _key;
			};
		};
		if (!isNull _obj && {_name find "  [" < 0} && {isClass (configFile >> "CfgMagazines" >> _class)}) then {
			if (!_read) then {_cargo = magazinesAmmoCargo _obj; _read = true};
			private _n = [_list, _i, _cargo] call betterest_inv_main_fnc_rounds;
			private _cap = getNumber (configFile >> "CfgMagazines" >> _class >> "count");
			if (_n >= 0 && {_n < _cap}) then {
				private _suffix = format ["  [%1/%2]", _n, _cap];
				private _label = _name + _suffix;
				_measure ctrlSetText _label;
				if (ctrlTextWidth _measure > _maxTextW) then {
					private _cut = count _name;
					while {_cut > 1 && {ctrlTextWidth _measure > _maxTextW}} do {
						_cut = _cut - 1;
						_label = (_name select [0, _cut]) + "..." + _suffix;
						_measure ctrlSetText _label;
					};
				};
				_list lbSetText [_i, _label];
			};
		};
	};
	_list setVariable ["binv_hl", _saved];
} forEach [632, 640, 633, 638, 619];
if (_d getVariable ["binv_vanilla", false]) then {[_d, _query, _compat] call betterest_inv_main_fnc_tabs};
