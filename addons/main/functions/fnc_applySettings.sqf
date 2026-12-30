/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_applySettings

	Description:
		Apply changed CBA settings and reopen the same inventory.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_applySettings;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [["_d", displayNull, [displayNull]]];
if (isNull _d || {isNil {_d getVariable "binv_pending"}}) exitWith {};
(_d getVariable "binv_pending") params ["_layout", "_swap", "_fade", "_palette", "_colors", "_warn", "_pounds"];
private _settings = [
	["betterest_inv_layout", _layout],
	["betterest_inv_swapWeapons", _swap],
	["betterest_inv_transparency", _fade],
	["betterest_inv_palette", _palette],
	["betterest_inv_weightWarning", _warn],
	["betterest_inv_pounds", _pounds]
];
if (_palette isEqualTo count binv_presets) then {
	_settings append [
		["betterest_inv_colorBackground", _colors select 0],
		["betterest_inv_colorAccent", _colors select 1],
		["betterest_inv_colorText", _colors select 2]
	];
};
_settings = _settings select {(missionNamespace getVariable (_x select 0)) isNotEqualTo (_x select 1)};
if (_settings isEqualTo []) exitWith {};
{
	_x params ["_name", "_value"];
	[_name, _value, 0, "client", true] call CBA_settings_fnc_set;
} forEach _settings;
if (_settings findIf {(missionNamespace getVariable (_x select 0)) isNotEqualTo (_x select 1)} >= 0) then {
	hintSilent "Some settings are fixed by your CBA settings file.";
};
private _cargo = (_d getVariable ["binv_sources", [objNull, objNull]]) select 1;
if (["GroundWeaponHolder", "WeaponHolder", "WeaponHolderSimulated"] findIf {_cargo isKindOf _x} >= 0) then {_cargo = objNull};
_d closeDisplay 2;
[{isNull findDisplay 602}, {
	// Arma sometimes ignores Gear during teardown. Retry only if no opening started.
	params [["_cargo", objNull, [objNull]]];
	if (!alive player) exitWith {};
	private _count = binv_openCount;
	binv_reopenSettings = diag_tickTime + 5;
	player action ["Gear", _cargo];
	[{
		params ["", "", ["_due", 0, [0]]];
		!isNull findDisplay 602 || {diag_tickTime >= _due}
	}, {
		params [
			["_cargo", objNull, [objNull]],
			["_count", 0, [0]]
		];
		if (alive player && {isNull findDisplay 602} && {_count isEqualTo binv_openCount}) then {
			binv_reopenSettings = diag_tickTime + 5;
			player action ["Gear", _cargo];
		};
	}, [_cargo, _count, diag_tickTime + 2.5]] call CBA_fnc_waitUntilAndExecute;
}, [_cargo], 3] call CBA_fnc_waitUntilAndExecute;
