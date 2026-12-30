/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_sourceTabs

	Description:
		Fit ground and container names to the native tabs.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Sources <ARRAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602, _sources] call betterest_inv_main_fnc_sourceTabs;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

#include "\x\betterest_inv\addons\main\palette.hpp"

params [
	["_d", displayNull, [displayNull]],
	["_sources", [], [[]]]
];
if (isNull _d || {count _sources < 2}) exitWith {};
{
	private _tab = _d displayCtrl _x;
	// The engine recolors the tabs itself, and a focused one is drawn above our label.
	_tab ctrlSetTextColor [0, 0, 0, 0];
	_tab ctrlSetBackgroundColor [0, 0, 0, 0];
	if (focusedCtrl _d isEqualTo _tab && {inputMouse 0 isEqualTo 0}) then {ctrlSetFocus (_d displayCtrl 6554)};
	private _label = _d displayCtrl (9420 + _forEachIndex);
	private _text = ctrlText _tab;
	if (_text isEqualTo "") then {
		if (_forEachIndex isEqualTo 0) then {
			_text = "Ground";
		} else {
			private _cargo = _sources select 1;
			if (isNull _cargo) then {
				_text = "Container";
			} else {
				_text = if (_cargo isKindOf "CAManBase") then {
					name _cargo
				} else {
					getText (configOf _cargo >> "displayName")
				};
				if (_text isEqualTo "") then {_text = "Container"};
			};
		};
	};
	// Cache the original name because the visible label may end in an ellipsis.
	if (_text isNotEqualTo "" && {(_label getVariable ["binv_fullName", ""]) isNotEqualTo _text}) then {
		_label setVariable ["binv_fullName", _text];
		_label ctrlSetText _text;
		_label ctrlSetTooltip _text;
		private _maxW = (ctrlPosition _label select 2) - 0.004;
		if (ctrlTextWidth _label > _maxW) then {
			private _cut = count _text;
			while {_cut > 1 && {ctrlTextWidth _label > _maxW}} do {
				_cut = _cut - 1;
				_label ctrlSetText ((_text select [0, _cut]) + "...");
			};
		};
	};
	private _active = ctrlShown (_d displayCtrl ([632, 640] select _forEachIndex));
	_label ctrlShow (ctrlShown _tab);
	// Solid at any transparency, because it covers the native tab text.
	_label ctrlSetBackgroundColor (if (_active) then {[BINV_SLOT, 1]} else {[BINV_PANEL, 1]});
	(_d displayCtrl (9422 + _forEachIndex)) ctrlShow _active;
} forEach [6321, 6401];
