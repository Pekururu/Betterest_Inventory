/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_updateEquipment

	Description:
		Update equipment labels, compatible items and hovered weapon totals.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Drag or dialog active <BOOLEAN>

	Returns:
		None

	Examples:
		(begin example)
			[_d, _moving] call betterest_inv_main_fnc_updateEquipment;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

params [
	["_d", displayNull, [displayNull]],
	["_moving", false, [false]]
];
if (isNull _d) exitWith {};
private _items = [primaryWeapon player, secondaryWeapon player, handgunWeapon player, uniform player, vest player, backpack player];
private _vanilla = _d getVariable ["binv_vanilla", false];
private _aio = _d getVariable ["binv_aio", false];
private _hover = if (_moving) then {-1} else {[_d, [610, 611, 612]] call betterest_inv_main_fnc_underCursor};
private _weapon = if (_hover >= 0) then {_items select _hover} else {""};
private _names = _d getVariable ["binv_names", []];
if (_items isNotEqualTo (_d getVariable ["binv_items", []])) then {
	_names = [];
	{
		private _root = ["CfgWeapons", "CfgVehicles"] select (_forEachIndex isEqualTo 5);
		_names pushBack (if (_x isEqualTo "") then {""} else {getText (configFile >> _root >> _x >> "displayName")});
	} forEach _items;
	_d setVariable ["binv_items", _items];
	_d setVariable ["binv_names", _names];
	{
		private _label = _d displayCtrl (9401 + _forEachIndex);
		_label ctrlSetText _x;
		_label ctrlSetTooltip _x;
		if (ctrlTextWidth _label > (ctrlPosition _label select 2)) then {
			private _cut = count _x;
			while {_cut > 1 && {ctrlTextWidth _label > (ctrlPosition _label select 2)}} do {
				_cut = _cut - 1;
				_label ctrlSetText ((_x select [0, _cut]) + "...");
			};
		};
	} forEach _names;
	_d setVariable ["binv_titles", [9401, 9402, 9403] apply {ctrlText (_d displayCtrl _x)}];
};
if (_weapon isNotEqualTo (_d getVariable ["binv_weapon", ""])) then {
	_d setVariable ["binv_weapon", _weapon];
	if (_weapon isEqualTo "") then {
		_d setVariable ["binv_primaryMuzzle", ""];
		_d setVariable ["binv_mags", []];
		_d setVariable ["binv_compat", []];
	} else {
		private _primaryMuzzle = (getArray (configFile >> "CfgWeapons" >> _weapon >> "muzzles")) param [0, "this"];
		private _mags = (compatibleMagazines [_weapon, _primaryMuzzle]) apply {toLower _x};
		if (_mags isEqualTo []) then {_mags = (compatibleMagazines _weapon) apply {toLower _x}};
		private _compat = ((compatibleMagazines _weapon) + compatibleItems _weapon) apply {toLower _x};
		_d setVariable ["binv_primaryMuzzle", _primaryMuzzle];
		_d setVariable ["binv_mags", _mags];
		_d setVariable ["binv_compat", _compat];
	};
	for "_i" from 0 to 2 do {
		private _title = _d displayCtrl (9401 + _i);
		_title ctrlSetText ((_d getVariable "binv_titles") select _i);
		if (_vanilla || _aio) then {_title ctrlSetTextColor (if (_i isEqualTo _hover) then {[BINV_ACCENT, 1]} else {[BINV_TEXT, 1]})};
	};
	_d setVariable ["binv_nextRows", 0];
};
if (_weapon isNotEqualTo "") then {
	private _mags = _d getVariable ["binv_mags", []];
	private _primaryMuzzle = _d getVariable ["binv_primaryMuzzle", "this"];
	private _weaponLower = toLower _weapon;
	private _muzzleLower = toLower _primaryMuzzle;
	private _rounds = 0;
	private _count = 0;
	{
		_x params ["_cls", "_ammo", "_loaded", "", "_loc"];
		if ((toLower _cls) in _mags) then {
			private _locLower = toLower _loc;
			if ((_loaded && {_locLower isEqualTo _weaponLower || {_locLower isEqualTo _muzzleLower}}) || {!_loaded && {_locLower in ["uniform", "vest", "backpack"]}}) then {
				_rounds = _rounds + _ammo;
				_count = _count + 1;
			};
		};
	} forEach magazinesAmmoFull player;
	private _title = _d displayCtrl (9401 + _hover);
	private _summary = format ["%1 %2   |   %3 %4", _rounds, ["rounds", "round"] select (_rounds isEqualTo 1), _count, ["mags", "mag"] select (_count isEqualTo 1)];
	_title ctrlSetText format ["%1   |   %2", _names select _hover, _summary];
	if (ctrlTextWidth _title > (ctrlPosition _title select 2)) then {_title ctrlSetText _summary};
};
