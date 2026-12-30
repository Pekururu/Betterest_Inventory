/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_armTransfer

	Description:
		Capture Alt drags over visible native lists.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Boxes <ARRAY>
		2: Control identifiers <ARRAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602, _boxes, _ids] call betterest_inv_main_fnc_armTransfer;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

#include "\x\betterest_inv\addons\main\palette.hpp"

params [
	["_d", displayNull, [displayNull]],
	["_boxes", [], [[]]],
	["_ids", [], [[]]]
];
if (isNull _d || {count _boxes isNotEqualTo count _ids}) exitWith {};
private _overlays = _d getVariable ["binv_overlays", []];
if (_overlays isNotEqualTo [] || {!isNil {_d getVariable "binv_drag"}} || {!isNull (_d getVariable ["binv_modal", controlNull])}) exitWith {};
[_d, true] call betterest_inv_main_fnc_acreButtons;
// Alt mode places invisible hit-catchers over the native lists so visuals stay 100% identical.
{
	private _list = _d displayCtrl _x;
	if !(ctrlShown _list) then {continue};
	private _obj = _boxes select _forEachIndex;
	private _catcher = _d ctrlCreate ["BinvScrim", -1];
	_catcher ctrlSetPosition ctrlPosition _list;
	_catcher ctrlCommit 0;
	_catcher setVariable ["binv_from", [_forEachIndex, _obj, _list]];
	_catcher ctrlAddEventHandler ["MouseButtonDown", {
		params [
			["_c", controlNull, [controlNull]],
			["_button", 0, [0]],
			"",
			["_my", 0, [0]]
		];
		private _d = ctrlParent _c;
		if (_button isEqualTo 1) exitWith {[_d, "disarm"] call betterest_inv_main_fnc_transfer; true};
		if (_button isEqualTo 0) exitWith {
			(_c getVariable "binv_from") params ["_from", "_obj", "_list"];
			if (isNull _list) exitWith {true};
			(ctrlPosition _list) params ["_lx", "_ly", "_lw", "_lh"];
			private _dy = safeZoneH / 1080;
			private _grid = ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25);
			private _rowH = (1.6 * _grid) min (39 * _dy);
			private _contentH = (lbSize _list) * _rowH;
			private _offset = if (_contentH > _lh) then {((ctrlScrollValues _list) param [0, 0]) * (_contentH - _lh)} else {0};
			private _row = floor ((_my - _ly + _offset) / _rowH);
			if (_row >= 0 && {_row < lbSize _list}) then {
				private _class = _list lbData _row;
				private _ammo = -1;
				if (!isNull _obj && {isClass (configFile >> "CfgMagazines" >> _class)}) then {
					_ammo = [_list, _row, magazinesAmmoCargo _obj] call betterest_inv_main_fnc_rounds;
				};
				_d setVariable ["binv_pick", [_from, _obj, _class, _ammo]];
				private _hl = _d getVariable ["binv_pickHl", controlNull];
				if (isNull _hl) then {
					_hl = _d ctrlCreate ["RscText", -1];
					_hl ctrlSetBackgroundColor [BINV_ACCENT, 0.22];
					_hl ctrlEnable false;
					_d setVariable ["binv_pickHl", _hl];
				};
				private _yTop = (_ly + _row * _rowH - _offset) max _ly;
				private _yBot = (_ly + (_row + 1) * _rowH - _offset) min (_ly + _lh);
				_hl ctrlSetPosition [_lx, _yTop, _lw, (_yBot - _yTop) max 0];
				_hl ctrlCommit 0;
				_hl ctrlShow true;
			};
			true
		};
		false
	}];
	_catcher ctrlAddEventHandler ["MouseButtonUp", {
		params [
			["_c", controlNull, [controlNull]],
			["_button", 0, [0]]
		];
		private _d = ctrlParent _c;
		if (_button isEqualTo 0 && {!isNil {_d getVariable "binv_pick"}}) exitWith {
			[_d, "drop"] call betterest_inv_main_fnc_transfer;
			true
		};
		false
	}];
	_overlays pushBack _catcher;
} forEach _ids;
_d setVariable ["binv_overlays", _overlays];
(_d displayCtrl 9415) ctrlSetText "Drag a stack to choose quantity";
