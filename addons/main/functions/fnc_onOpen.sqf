/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_onOpen

	Description:
		Bind the newest inventory opening to its display.

	Parameters:
		0: Player unit <OBJECT>
		1: Container <OBJECT>
		2: Second container <OBJECT>

	Returns:
		None

	Examples:
		(begin example)
			[player, _container, _secondContainer] call betterest_inv_main_fnc_onOpen;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

if (!hasInterface) exitWith {};
params [
	["_unit", objNull, [objNull]],
	["_container", objNull, [objNull]],
	["_secondContainer", objNull, [objNull]]
];
if (_unit isNotEqualTo player) exitWith {};
binv_openCount = (missionNamespace getVariable ["binv_openCount", 0]) + 1;
[{
	params [["_count", 0, [0]]];
	_count isNotEqualTo binv_openCount || {!isNull findDisplay 602 && {!((findDisplay 602) getVariable ["binv_ready", false])}}
}, {
	params [
		["_count", 0, [0]],
		["_container", objNull, [objNull]],
		["_secondContainer", objNull, [objNull]]
	];
	private _display = findDisplay 602;
	if (_count isNotEqualTo binv_openCount || {isNull _display} || {_display getVariable ["binv_ready", false]}) exitWith {};
	_display setVariable ["binv_ready", true];
	_display setVariable ["binv_vanilla", betterest_inv_layout isEqualTo 1];
	_display setVariable ["binv_aio", betterest_inv_layout isEqualTo 2];

	private _isGround = _container isKindOf "GroundWeaponHolder"
		|| {_container isKindOf "WeaponHolder"}
		|| {_container isKindOf "WeaponHolderSimulated"};
	private _ground = [_secondContainer, _container] select _isGround;
	private _cargo = [_container, _secondContainer] select _isGround;
	_display setVariable ["binv_sources", [_ground, _cargo]];

	if (binv_debug) then {
		[format ["Open %1, layout %2, ground %3, cargo %4", _count, betterest_inv_layout, typeOf _ground, typeOf _cargo], "binv inventory", [false, true, false]] call CBA_fnc_debug;
	};
	[_display] call betterest_inv_main_fnc_setup;
	[] call betterest_inv_main_fnc_keepVisible;
	[] call betterest_inv_main_fnc_tfarButtons;

	if (diag_tickTime < missionNamespace getVariable ["binv_reopenSettings", 0]) then {
		binv_reopenSettings = 0;
		[_display] call betterest_inv_main_fnc_settings;
	};

	// Soft-compat: Dual Weapons / secondary_weapons buttons swap player loadout and hide worn lists.
	if (isClass (configFile >> "CfgPatches" >> "secondary_weapons")) then {
		{
			_x params ["_idc", "_fn"];
			[{
				params [
					["_display", displayNull, [displayNull]],
					["_idc", 0, [0]]
				];
				isNull _display || {!isNull (_display displayCtrl _idc)}
			}, {
				params [
					["_display", displayNull, [displayNull]],
					["_idc", 0, [0]],
					["_fn", "", [""]]
				];
				if (isNull _display) exitWith {};
				buttonSetAction [_idc, format [
					"(primaryWeapon player) spawn %1; [] spawn { waitUntil {isNull findDisplay 602 || {!(ctrlVisible 633) || {!(ctrlVisible 638)} || {!(ctrlVisible 619)}}}; if (!isNull findDisplay 602) then {[] call betterest_inv_main_fnc_keepVisible}; };",
					_fn
				]];
			}, [_display, _idc, _fn]] call CBA_fnc_waitUntilAndExecute;
		} forEach [
			[1337, "SecondaryWeapons_events_swapSecondaryWeapon"],
			[6969, "SecondaryWeapons_events_addSecondaryWeapon"]
		];
	};
}, [binv_openCount, _container, _secondContainer], 3] call CBA_fnc_waitUntilAndExecute;
