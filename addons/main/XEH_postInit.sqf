/* -----------------------------------------------------------------------------
	Script: XEH_postInit.sqf

	Description:
		Install client inventory handlers.

	Parameters:
		None

	Returns:
		None

	Examples:
		(begin example)
			Run by CBA extended event handlers.
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

if (!hasInterface) exitWith {};
binv_stackBusy = false;
["CAManBase", "Put", {[_this, false] call betterest_inv_main_fnc_inventoryChange}, true, [], true] call CBA_fnc_addClassEventHandler;
["CAManBase", "Take", {[_this, true] call betterest_inv_main_fnc_inventoryChange}, true, [], true] call CBA_fnc_addClassEventHandler;

if (!isClass (configFile >> "CfgPatches" >> "ace_magazinerepack")) then {
	[
		"#Magazine",
		["CONTAINER"],
		["Repack Magazines", "Combine partial magazines of this type"],
		[],
		"\A3\ui_f\data\igui\cfg\actions\reload_ca.paa",
		[
			{true},
			{
				params [
					["_unit", objNull, [objNull]],
					"",
					["_item", "", [""]]
				];
				[_unit, _item] call betterest_inv_main_fnc_canRepack
			}
		],
		{
			params [
				["_unit", objNull, [objNull]],
				"",
				["_item", "", [""]]
			];
			[_unit, _item] call betterest_inv_main_fnc_repack;
			false
		},
		false,
		[],
		"betterest_inv_repack"
	] call CBA_fnc_addItemContextMenuOption;
};
