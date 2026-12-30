/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_bindDrag

	Description:
		Connect worn slots and inventory lists to drag feedback and stack transfers.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[_d] call betterest_inv_main_fnc_bindDrag;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_d", displayNull, [displayNull]]
];
if (isNull _d) exitWith {};
// Attach drag, snapshot, and Shift/Ctrl list-lock handlers to native inventory lists.
{
	private _list = _d displayCtrl _x;
	_list ctrlAddEventHandler ["LBDrag", {
		_this call betterest_inv_main_fnc_startDrag;
	}];
	// CBA opens its item menu on this event. Style it right away instead of at the next refresh.
	_list ctrlAddEventHandler ["LBDblClick", {
		[betterest_inv_main_fnc_itemMenu, [ctrlParent (_this select 0)]] call CBA_fnc_execNextFrame;
	}];
	_list ctrlAddEventHandler ["MouseButtonDown", {
		binv_snapshot = [] call betterest_inv_main_fnc_snapshot;
		false
	}];
	_list ctrlAddEventHandler ["LBSelChanged", {
		params [
			["_ctrl", controlNull, [controlNull]],
			["_sel", 0, [0]]
		];
		private _move5 = inputAction "betterest_inv_stack_5" > 0;
		private _moveAll = inputAction "betterest_inv_stack_all" > 0;
		if (_sel >= 0 && {_sel < lbSize _ctrl} && {(_move5 || {_moveAll}) && {inputAction "defaultAction" < 1}}) then {
			private _disp = ctrlParent _ctrl;
			{(_disp displayCtrl _x) ctrlEnable false} forEach [632, 640, 633, 638, 619];
			[{
				params [
					["_disp", displayNull, [displayNull]],
					["_due", 0, [0]]
				];
				isNull _disp || {!binv_stackBusy && {diag_tickTime >= _due}}
			}, {
				params [["_disp", displayNull, [displayNull]]];
				if (!isNull _disp) then {
					{(_disp displayCtrl _x) ctrlEnable true} forEach [632, 640, 633, 638, 619];
				};
			}, [_disp, diag_tickTime + 0.4]] call CBA_fnc_waitUntilAndExecute;
		};
	}];
} forEach [632, 640, 633, 638, 619];

// Attach drag validity feedback for equipped gear and weapon attachment slots.
private _slotGetters = [
	[620, {primaryWeaponItems player param [0, ""]}],
	[641, {primaryWeaponItems player param [3, ""]}],
	[622, {primaryWeaponItems player param [1, ""]}],
	[621, {primaryWeaponItems player param [2, ""]}],
	[644, {primaryWeaponMagazine player param [1, ""]}],
	[623, {primaryWeaponMagazine player param [0, ""]}],
	[624, {secondaryWeaponItems player param [0, ""]}],
	[642, {secondaryWeaponItems player param [3, ""]}],
	[626, {secondaryWeaponItems player param [1, ""]}],
	[625, {secondaryWeaponItems player param [2, ""]}],
	[627, {secondaryWeaponMagazine player param [0, ""]}],
	[628, {handgunItems player param [0, ""]}],
	[643, {handgunItems player param [3, ""]}],
	[630, {handgunItems player param [1, ""]}],
	[629, {handgunItems player param [2, ""]}],
	[631, {handgunMagazine player param [0, ""]}],
	[6240, {player getSlotItemName 605}],
	[6216, {player getSlotItemName 603}],
	[6217, {player getSlotItemName 616}],
	[6238, {player getSlotItemName 617}],
	[6211, {player getSlotItemName 608}],
	[6215, {player getSlotItemName 612}],
	[6214, {player getSlotItemName 611}],
	[6212, {player getSlotItemName 609}],
	[6213, {player getSlotItemName 610}]
];
{
	_x params ["_idc", "_getter"];
	private _ctrl = _d displayCtrl _idc;
	if (!isNull _ctrl) then {
		_ctrl setVariable ["binv_slotGetter", _getter];
		_ctrl ctrlAddEventHandler ["MouseButtonDown", {
			params [
				["_c", controlNull, [controlNull]],
				["_btn", 0, [0]]
			];
			if (_btn isEqualTo 0) then {
				private _item = call (_c getVariable ["binv_slotGetter", {""}]);
				if (_item isNotEqualTo "") then {
					[ctrlParent _c, _c, _item] call betterest_inv_main_fnc_dragFeedback;
				};
			};
			false
		}];
	};
} forEach _slotGetters;
