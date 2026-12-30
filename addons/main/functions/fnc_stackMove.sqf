/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_stackMove

	Description:
		Resolve the native first item and transfer only the remaining quantity.

	Parameters:
		0: Item class <STRING>
		1: Source unit <OBJECT>
		2: Target unit <OBJECT>
		3: Maximum including native item <NUMBER>

	Returns:
		None

	Examples:
		(begin example)
			["ItemMap", _crate, player, 5] call betterest_inv_main_fnc_stackMove;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [
	["_item", "", [""]],
	["_sourceUnit", objNull, [objNull]],
	["_targetUnit", objNull, [objNull]],
	["_limit", 0, [0]]
];
private _extra = _limit - 1;
if (_item isEqualTo "" || {_extra < 1}) exitWith {};
if (isText (configFile >> "CfgWeapons" >> _item >> "ItemInfo" >> "containerClass")) exitWith {};

private _snap = missionNamespace getVariable ["binv_snapshot", []];
if (count _snap isNotEqualTo 3) exitWith {};

private _worn = [uniformContainer player, vestContainer player, backpackContainer player];
private _curLoads = _worn apply {loadAbs _x};

private _srcBox = objNull;
private _dstBox = objNull;
private _prevMags = [];

if (isPlayer _sourceUnit) then {
	{
		if (_x > (_curLoads select _forEachIndex)) exitWith {
			_srcBox = _worn select _forEachIndex;
			_prevMags = (_snap select 2) select _forEachIndex;
		};
	} forEach (_snap select 1);
} else {
	_srcBox = _sourceUnit;
};

if (isPlayer _targetUnit) then {
	{
		if (_x < (_curLoads select _forEachIndex)) exitWith {
			_dstBox = _worn select _forEachIndex;
			_prevMags = (_snap select 2) select _forEachIndex;
		};
	} forEach (_snap select 1);
} else {
	_dstBox = _targetUnit;
};

if (isNull _srcBox || {isNull _dstBox} || {_srcBox isEqualTo _dstBox}) exitWith {};

private _itemLower = toLower _item;
private _isMag = ((magazineCargo _srcBox) findIf {toLower _x isEqualTo _itemLower}) >= 0;
private _isItem = !_isMag && {((itemCargo _srcBox) findIf {toLower _x isEqualTo _itemLower}) >= 0};
if (!_isMag && {!_isItem}) exitWith {};

private _mass = [_item] call betterest_inv_main_fnc_itemMass;
private _fnc_calcFit = {
	params [["_available", 0, [0]]];
	private _fit = if (_mass <= 0) then {
		_available
	} else {
		floor (((maxLoad _dstBox - loadAbs _dstBox) max 0) / _mass) min _available
	};
	_fit = _fit min _extra;
	if (_fit > 0 && {!(_dstBox canAdd [_item, _fit])}) then {
		private _lo = 0;
		while {_lo < _fit} do {
			private _mid = ceil ((_lo + _fit) / 2);
			if (_dstBox canAdd [_item, _mid]) then {_lo = _mid} else {_fit = _mid - 1};
		};
	};
	_fit
};

if (_isItem) exitWith {
	private _available = [_srcBox, _item, -1] call betterest_inv_main_fnc_cargoCount;
	private _qty = [_available] call _fnc_calcFit;
	if (_qty <= 0) exitWith {};

	private _dstBefore = [_dstBox, _item, -1] call betterest_inv_main_fnc_cargoCount;
	_srcBox addItemCargoGlobal [_item, -_qty];
	private _removed = _available - ([_srcBox, _item, -1] call betterest_inv_main_fnc_cargoCount);
	if (_removed isNotEqualTo _qty) exitWith {
		if (_removed > 0 && {!isNull _srcBox}) then {_srcBox addItemCargoGlobal [_item, _removed]};
	};
	_dstBox addItemCargoGlobal [_item, _qty];
	private _added = ([_dstBox, _item, -1] call betterest_inv_main_fnc_cargoCount) - _dstBefore;
	if (_added < _qty && {!isNull _srcBox}) then {
		_srcBox addItemCargoGlobal [_item, _qty - (_added max 0)];
	};
};

// Magazine path: identify exact round count by comparing pre- and post-move frequencies.
private _now = magazinesAmmoCargo ([_dstBox, _srcBox] select (isPlayer _sourceUnit));
private _normLarger = ([_now, _prevMags] select (isPlayer _sourceUnit)) apply {[toLower (_x select 0), _x select 1]};
private _normSmaller = ([_prevMags, _now] select (isPlayer _sourceUnit)) apply {[toLower (_x select 0), _x select 1]};
private _changed = (_normLarger arrayIntersect _normLarger) select {
	private _pair = _x;
	(_pair select 0) isEqualTo _itemLower && {({_x isEqualTo _pair} count _normLarger) > ({_x isEqualTo _pair} count _normSmaller)}
};
if (count _changed isNotEqualTo 1) exitWith {};

private _rounds = (_changed select 0) select 1;
private _available = [_srcBox, _item, _rounds] call betterest_inv_main_fnc_cargoCount;
private _qty = [_available] call _fnc_calcFit;
if (_qty <= 0) exitWith {};

private _dstBefore = [_dstBox, _item, _rounds] call betterest_inv_main_fnc_cargoCount;
_srcBox addMagazineAmmoCargo [_item, -_qty, _rounds];
private _removed = _available - ([_srcBox, _item, _rounds] call betterest_inv_main_fnc_cargoCount);
if (_removed isNotEqualTo _qty) exitWith {
	if (_removed > 0 && {!isNull _srcBox}) then {_srcBox addMagazineAmmoCargo [_item, _removed, _rounds]};
};
_dstBox addMagazineAmmoCargo [_item, _qty, _rounds];
private _added = ([_dstBox, _item, _rounds] call betterest_inv_main_fnc_cargoCount) - _dstBefore;
if (_added < _qty && {!isNull _srcBox}) then {
	_srcBox addMagazineAmmoCargo [_item, _qty - (_added max 0), _rounds];
};
