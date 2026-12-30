/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_refresh

	Description:
		Refresh visible inventory controls and cached search results.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_refresh;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [["_d", displayNull, [displayNull]]];
if (isNull _d) exitWith {};
private _started = if (binv_debug) then {diag_tickTime} else {0};
private _groundRows = lbSize (_d displayCtrl 632);
if (_groundRows isNotEqualTo (_d getVariable ["binv_groundRows", -1])) then {
	_d setVariable ["binv_groundRows", _groundRows];
	_d setVariable ["binv_nextGround", 0];
};
private _sources = _d getVariable ["binv_sources", [objNull, objNull]];
if (isNull (_sources select 0) && {diag_tickTime >= (_d getVariable ["binv_nextGround", 0])}) then {
	_d setVariable ["binv_nextGround", diag_tickTime + 1];
	private _cargo = _sources select 1;
	if (binv_debug) then {_d setVariable ["binv_scans", (_d getVariable ["binv_scans", 0]) + 1]};
	private _near = (nearestObjects [player, ["GroundWeaponHolder", "WeaponHolder", "WeaponHolderSimulated"], 5]) select {_x isNotEqualTo _cargo};
	if (_near isNotEqualTo []) then {
		_sources = [_near select 0, _cargo];
		_d setVariable ["binv_sources", _sources];
		_d setVariable ["binv_nextGround", 0];
	};
};
private _boxes = _sources + [uniformContainer player, vestContainer player, backpackContainer player];
private _aio = _d getVariable ["binv_aio", false];
[_d] call betterest_inv_main_fnc_showLists;
if (_aio) then {[_d] call betterest_inv_main_fnc_aio};
// Alt catchers belong to the lists that were open when Alt was pressed. Rebuild them after a tab change.
if (isNil {_d getVariable "binv_pick"} && {(_d getVariable ["binv_overlays", []]) findIf {!ctrlShown ((_x getVariable "binv_from") select 2)} >= 0}) then {
	[_d, "disarm"] call betterest_inv_main_fnc_transfer;
	[_d, "arm"] call betterest_inv_main_fnc_transfer;
};

// CBA focuses the menu on open. Its panel can outlive focus and still need cleanup.
private _focus = focusedCtrl _d;
if ((!isNull _focus && {ctrlClassName _focus == "cba_ui_ItemContextMenu"})
	|| {!isNull (_d getVariable ["binv_menuPanel", controlNull])}) then {
	[_d] call betterest_inv_main_fnc_itemMenu;
};

[_d, _sources] call betterest_inv_main_fnc_sourceTabs;

private _moving = ((_d getVariable ["binv_drag", []]) isNotEqualTo [])
	|| {!isNil {_d getVariable "binv_overlays"}}
	|| {!isNull (_d getVariable ["binv_modal", controlNull])};
[_d, _moving] call betterest_inv_main_fnc_updateEquipment;
[_d, _boxes, _moving] call betterest_inv_main_fnc_updateSearch;
[_d, _boxes] call betterest_inv_main_fnc_updateWeight;
[_d] call betterest_inv_main_fnc_acreButtons;

if (binv_debug && {!isNull _d}) then {
	_d setVariable ["binv_refreshCount", (_d getVariable ["binv_refreshCount", 0]) + 1];
	_d setVariable ["binv_refreshTime", (_d getVariable ["binv_refreshTime", 0]) + (diag_tickTime - _started)];
};
