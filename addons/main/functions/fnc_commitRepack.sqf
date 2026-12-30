/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_commitRepack

	Description:
		Check each change to worn magazine cargo and reverse verified edits on failure.

	Parameters:
		0: Player unit <OBJECT>
		1: Magazine class <STRING>
		2: Container, rounds and signed count triples <ARRAY>

	Returns:
		All edits verified and ammunition conserved <BOOLEAN>

	Examples:
		(begin example)
			[_unit, _item, _changes] call betterest_inv_main_fnc_commitRepack;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_unit", objNull, [objNull]],
	["_item", "", [""]],
	["_changes", [], [[]]]
];
if (_changes isEqualTo [] || {_item isEqualTo ""} || {isNull _unit} || {_unit isNotEqualTo player} || {!alive _unit} || {!local _unit}) exitWith {false};

private _boxes = [];
private _balance = 0;
{
	_x params ["_box", "_ammo", "_delta"];
	_boxes pushBackUnique _box;
	_balance = _balance + _ammo * _delta;
} forEach _changes;
private _fnc_writable = {
	params [["_container", objNull, [objNull]]];
	!isNull _container && {local _container} && {!lockedInventory _container} && {_container in [uniformContainer _unit, vestContainer _unit, backpackContainer _unit]}
};
if (_balance isNotEqualTo 0 || {_boxes findIf {!([_x] call _fnc_writable)} >= 0}) exitWith {false};

// Compare round counts independently of the order Arma gives the stacks.
private _fnc_rounds = {
	params [["_container", objNull, [objNull]]];
	private _rounds = ((magazinesAmmoCargo _container) select {(_x select 0) == _item}) apply {_x select 1};
	_rounds sort true;
	_rounds
};
private _original = _boxes apply {[_x] call _fnc_rounds};
private _expected = +_original;
private _undo = [];
private _fnc_apply = {
	params [
		["_box", objNull, [objNull]],
		["_ammo", 0, [0]],
		["_delta", 0, [0]]
	];
	if !(_delta in [-1, 1]) exitWith {false};
	if !([_box] call _fnc_writable) exitWith {false};
	private _index = _boxes find _box;
	private _before = _expected select _index;
	if (([_box] call _fnc_rounds) isNotEqualTo _before) exitWith {false};
	private _after = +_before;
	if (_delta < 0 && {!(_ammo in _before)}) exitWith {false};
	if (_delta < 0) then {
		_after deleteAt (_after find _ammo);
	} else {
		_after pushBack _ammo;
		_after sort true;
	};
	_box addMagazineAmmoCargo [_item, _delta, _ammo];
	private _actual = [_box] call _fnc_rounds;
	if (_actual isNotEqualTo _after) exitWith {false};
	_undo pushBack [_box, _ammo, -_delta, _before];
	_expected set [_index, _after];
	true
};
private _failed = _changes findIf {!(_x call _fnc_apply)};
if (_failed < 0 && {(_boxes apply {[_x] call _fnc_rounds}) isEqualTo _expected}) exitWith {true};

// Undo outputs first so the original partials have space again.
if (binv_debug) then {
	[format ["%1 failed at edit %2, reversing %3 edits", _item, _failed, count _undo], "binv repack", [false, true, false]] call CBA_fnc_debug;
};
reverse _undo;
{
	_x params ["_box", "_ammo", "_delta", "_before"];
	private _index = _boxes find _box;
	private _restored = false;
	if ([_box] call _fnc_writable && {([_box] call _fnc_rounds) isEqualTo (_expected select _index)}) then {
		_box addMagazineAmmoCargo [_item, _delta, _ammo];
		_restored = ([_box] call _fnc_rounds) isEqualTo _before;
		if (_restored) then {_expected set [_index, _before]};
	};
	// Restoring inputs while a new output remains would duplicate ammunition.
	if (!_restored && _delta < 0) exitWith {
		diag_log format ["[betterest_inv_main_fnc_commitRepack] ERROR: could not undo output %1 in %2", _item, _box];
	};
} forEach _undo;
if ((_boxes apply {[_x] call _fnc_rounds}) isNotEqualTo _original) then {
	diag_log format ["[betterest_inv_main_fnc_commitRepack] ERROR: could not restore %1, expected %2", _item, _original];
};
false
