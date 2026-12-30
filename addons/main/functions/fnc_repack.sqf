/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_repack

	Description:
		Consolidate partial magazines while conserving ammunition.

	Parameters:
		0: Player unit <OBJECT>
		1: Item class <STRING>

	Returns:
		Repack committed <BOOLEAN>

	Examples:
		(begin example)
			[player, "30Rnd_65x39_caseless_mag"] call betterest_inv_main_fnc_repack;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_unit", objNull, [objNull]],
	["_item", "", [""]]
];
// Keep planning and cargo edits in the same frame, including scheduled callers.
if (canSuspend) exitWith {
	private _result = false;
	isNil {_result = [_unit, _item] call betterest_inv_main_fnc_repack};
	_result
};
private _plan = [_unit, _item] call betterest_inv_main_fnc_repackPlan;
if (_plan isEqualTo []) exitWith {false};
private _cap = getNumber (configFile >> "CfgMagazines" >> _item >> "count");
private _totalRounds = 0;
private _changes = _plan apply {
	_totalRounds = _totalRounds + (_x select 1);
	[_x select 0, _x select 1, -1]
};
private _fullCount = floor (_totalRounds / _cap);
private _rem = _totalRounds mod _cap;
// Reuse vacated slots in order. Never route a failed insert to another container.
for "_i" from 0 to (ceil (_totalRounds / _cap) - 1) do {
	_changes pushBack [(_plan select _i) select 0, [_cap, _rem] select (_i isEqualTo _fullCount), 1];
};
if !([_unit, _item, _changes] call betterest_inv_main_fnc_commitRepack) exitWith {
	hintSilent "Repack stopped: inventory changed.";
	false
};
private _d = findDisplay 602;
if (!isNull _d) then {
	_d setVariable ["binv_nextRows", 0];
	[] call betterest_inv_main_fnc_keepVisible;
};

private _summary = if (_rem > 0) then {
	format ["Repacked %1 mags > %2 full, 1 partial (%3 rounds)", count _plan, _fullCount, _totalRounds]
} else {
	format ["Repacked %1 mags > %2 full (%3 rounds)", count _plan, _fullCount, _totalRounds]
};
hintSilent _summary;
true
