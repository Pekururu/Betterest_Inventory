/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_dragFeedback

	Description:
		Highlight compatible equipment and attachment slots during a drag.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Source ctrl <CONTROL>
		2: Item class <STRING>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602, _sourceCtrl, "ItemMap"] call betterest_inv_main_fnc_dragFeedback;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

disableSerialization;
params [
	["_display", displayNull, [displayNull]],
	["_sourceCtrl", controlNull, [controlNull]],
	["_item", "", [""]]
];
if (isNull _display || {_item isEqualTo ""}) exitWith {};

private _cfg = switch (true) do {
	case (isClass (configFile >> "CfgMagazines" >> _item)): {configFile >> "CfgMagazines" >> _item};
	case (isClass (configFile >> "CfgWeapons" >> _item)): {configFile >> "CfgWeapons" >> _item};
	case (isClass (configFile >> "CfgGlasses" >> _item)): {configFile >> "CfgGlasses" >> _item};
	case (isClass (configFile >> "CfgVehicles" >> _item)): {configFile >> "CfgVehicles" >> _item};
	default {configNull};
};
if (isNull _cfg) exitWith {};

// Ignore worn containers and non-magazine weapons for container-slot drag tinting.
private _typeInfo = _item call BIS_fnc_itemType;
if ((_typeInfo select 0 isEqualTo "Weapon" && {_typeInfo select 1 isNotEqualTo "Magazine"}) || {(_typeInfo select 1) in ["Uniform", "Vest", "Backpack"]}) exitWith {};

private _slots = getArray (_cfg >> "allowedSlots");
{
	if (isArray (_cfg >> _x >> "allowedSlots")) then {
		_slots = getArray (_cfg >> _x >> "allowedSlots");
	};
} forEach ["ItemInfo", "WeaponSlotsInfo"];

private _mass = [_item] call betterest_inv_main_fnc_itemMass;
private _srcIdc = ctrlIDC _sourceCtrl;
private _targets = [
	[633, uniformContainer player, 801],
	[638, vestContainer player, 701],
	[619, backpackContainer player, 901]
];

{
	_x params ["_idc", "_box", "_slotCode"];
	private _ctrl = _display displayCtrl _idc;
	if (isNull _ctrl || {isNull _box} || {_idc isEqualTo _srcIdc}) then {continue};

	private _slotAllowed = _slots isEqualTo [] || {(_slots select 0) isEqualTo 0} || {_slotCode in _slots};
	private _fits = _slotAllowed && {(_mass <= ((maxLoad _box - loadAbs _box) max 0)) && {_box canAdd [_item, 1]}};
	// Vanilla hides closed lists, so tint the container's tab instead.
	if !(ctrlShown _ctrl) then {
		private _panel = _display displayCtrl (9435 + _forEachIndex);
		_panel setVariable ["binv_tinted", true];
		_panel ctrlSetBackgroundColor (if (_fits) then {[BINV_ACCENT, 0.32]} else {[BINV_INVALID, 0.45]});
		continue;
	};
	if (_fits) then {
		_ctrl ctrlSetBackgroundColor [BINV_ACCENT, 0.32];
		_ctrl ctrlEnable true;
	} else {
		_ctrl ctrlSetBackgroundColor [BINV_INVALID, 0.45];
		_ctrl ctrlEnable false;
	};
} forEach _targets;

if (_display getVariable ["binv_dragResetPfh", -1] < 0) then {
	private _handle = [{
		params [
			["_args", [], [[]]],
			["_pfhId", 0, [0]]
		];
		_args params ["_d"];
		if (isNull _d || {inputMouse 0 isEqualTo 0}) exitWith {
			if (!isNull _d) then {
				{
					private _c = _d displayCtrl _x;
					_c ctrlSetBackgroundColor [0, 0, 0, 0];
					_c ctrlEnable true;
				} forEach [633, 638, 619];
				{(_d displayCtrl _x) setVariable ["binv_tinted", false]} forEach [9435, 9436, 9437];
				if (_d getVariable ["binv_vanilla", false]) then {[_d] call betterest_inv_main_fnc_showLists};
				_d setVariable ["binv_dragResetPfh", -1];
			};
			[_pfhId] call CBA_fnc_removePerFrameHandler;
		};
	}, 0.02, [_display]] call CBA_fnc_addPerFrameHandler;
	_display setVariable ["binv_dragResetPfh", _handle];
};
