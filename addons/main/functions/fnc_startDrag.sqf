/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_startDrag

	Description:
		Capture the source and item of a native list drag.

	Parameters:
		0: List <CONTROL>
		1: Native drag data <ARRAY>

	Returns:
		None

	Examples:
		(begin example)
			[_list, _info] call betterest_inv_main_fnc_startDrag;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_list", controlNull, [controlNull]],
	["_info", [], [[]]]
];
if (isNull _list || {_info isEqualTo []}) exitWith {};
(_info select 0) params ["_text", "_value", "_item"];
private _d = ctrlParent _list;
private _from = [632, 640, 633, 638, 619] find ctrlIDC _list;
if (_from < 0) exitWith {};
private _boxes = (_d getVariable ["binv_sources", [objNull, objNull]]) + [uniformContainer player, vestContainer player, backpackContainer player];
private _source = _boxes select _from;
private _ammo = -1;
if (!isNull _source && {isClass (configFile >> "CfgMagazines" >> _item)}) then {
	for "_i" from 0 to (lbSize _list - 1) do {
		if (_list lbValue _i isEqualTo _value) exitWith {
			_ammo = [_list, _i, magazinesAmmoCargo _source] call betterest_inv_main_fnc_rounds;
		};
	};
};
_d setVariable ["binv_drag", [_from, _source, _item, _ammo]];
[_d, _list, _item] call betterest_inv_main_fnc_dragFeedback;
