/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_setup

	Description:
		Install input and refresh handlers for one inventory display.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_setup;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

params [["_d", displayNull, [displayNull]]];
if (isNull _d) exitWith {};
{(_d displayCtrl _x) ctrlEnable false} forEach [9414, 9420, 9421, 9422, 9423, 9452, 9453, 9454, 9455];
{(_d displayCtrl _x) ctrlShow false} forEach [9443, 9444, 9445, 9446];

(_d displayCtrl 9451) ctrlAddEventHandler ["ButtonClick", {
	[ctrlParent (_this select 0)] call betterest_inv_main_fnc_settings;
}];

if (_d getVariable ["binv_vanilla", false]) then {
	// These labels sit on top of native slots and tabs in this layout.
	{(_d displayCtrl _x) ctrlEnable false} forEach [9401, 9402, 9403, 9438, 9439, 9440, 9441, 9444, 9445, 9446];
	{
		private _slot = _d displayCtrl _x;
		_slot setVariable ["binv_tab", _forEachIndex];
		_slot ctrlAddEventHandler ["MouseButtonDown", {
			params [
				["_slot", controlNull, [controlNull]],
				["_button", 0, [0]]
			];
			if (_button isEqualTo 0) then {[ctrlParent _slot, _slot getVariable "binv_tab"] call betterest_inv_main_fnc_showLists};
			false
		}];
	} forEach [6331, 6381, 6191];
} else {
	// Clicking a worn container makes Arma hide the other two lists. Bring them back right away.
	{
		private _slot = _d displayCtrl _x;
		{
			_slot ctrlAddEventHandler [_x, {[] call betterest_inv_main_fnc_keepVisible; false}];
		} forEach ["MouseButtonDown", "MouseButtonUp"];
	} forEach [6331, 6381, 6191];
};

if (_d getVariable ["binv_aio", false]) then {
	// Labels must not block the native slots and headers below them.
	{(_d displayCtrl _x) ctrlEnable false} forEach [9401, 9402, 9403, 9438, 9439, 9440, 9456, 9457, 9458, 9460, 9461, 9462];
	{(_d displayCtrl _x) ctrlSetBackgroundColor [BINV_SLOT, BINV_FADE]} forEach [9435, 9436, 9437];
};

(_d displayCtrl 9413) ctrlAddEventHandler ["ButtonClick", {
	private _d = ctrlParent (_this select 0);
	(_d displayCtrl 9412) ctrlSetText "";
	ctrlSetFocus (_d displayCtrl 6554);
}];

[_d] call betterest_inv_main_fnc_bindDrag;

_d displayAddEventHandler ["KeyDown", betterest_inv_main_fnc_keyDown];

_d displayAddEventHandler ["KeyUp", {
	params [
		["_d", displayNull, [displayNull]],
		["_key", 0, [0]]
	];
	if (_key in [56, 184] && {isNil {_d getVariable "binv_pick"}}) then {
		[_d, "disarm"] call betterest_inv_main_fnc_transfer;
	};
	false
}];

_d displayAddEventHandler ["MouseButtonUp", {
	params [
		["_d", displayNull, [displayNull]],
		["_button", 0, [0]]
	];
	if (_button isEqualTo 1 && {!isNil {_d getVariable "binv_overlays"}}) exitWith {
		[_d, "disarm"] call betterest_inv_main_fnc_transfer;
		true
	};
	if (_button isEqualTo 0) then {
		if (!isNil {_d getVariable "binv_pick"}) then {[_d, "drop"] call betterest_inv_main_fnc_transfer};
		_d setVariable ["binv_drag", nil];
	};
	false
}];

_d displayAddEventHandler ["Unload", {
	params [["_d", displayNull, [displayNull]]];
	if (binv_debug) then {
		private _count = _d getVariable ["binv_refreshCount", 0];
		private _ms = 1000 * (_d getVariable ["binv_refreshTime", 0]) / (_count max 1);
		[format ["Closed after %1 refreshes, mean %2 ms, %3 ground scans", _count, _ms toFixed 3, _d getVariable ["binv_scans", 0]], "binv inventory", [false, true, false]] call CBA_fnc_debug;
	};
	missionNamespace setVariable ["binv_stackBusy", false];
	missionNamespace setVariable ["binv_snapshot", nil];
}];

[_d] call betterest_inv_main_fnc_refresh;
[{
	params [
		["_args", [], [[]]],
		["_handle", 0, [0]]
	];
	_args params ["_d"];
	if (isNull _d) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
	[_d] call betterest_inv_main_fnc_refresh;
}, 0.1, [_d]] call CBA_fnc_addPerFrameHandler;

if (!isNil "acre_sys_radio_fnc_isUniqueRadio") then {
	[{
		params [
			["_args", [], [[]]],
			["_handle", 0, [0]]
		];
		_args params ["_d"];
		if (isNull _d) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
		private _scroll = [632, 640, 633, 638, 619] apply {ctrlScrollValues (_d displayCtrl _x)};
		if (_scroll isNotEqualTo (_d getVariable ["binv_acreScroll", []])) then {
			_d setVariable ["binv_acreScroll", _scroll];
			[_d] call betterest_inv_main_fnc_acreButtons;
		};
	}, 0, [_d]] call CBA_fnc_addPerFrameHandler;
};
