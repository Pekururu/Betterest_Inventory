#include "script_component.hpp"

// Return exact available quantity, unit mass and the number that fits.
params ["_source", "_target", "_item", "_ammo", "_to"];
if (isNull _source || {isNull _target} || {_source == _target} || {_item == ""}) exitWith {[0, 0, 0]};
private _mass = [_item] call betterest_inv_main_fnc_itemMass;
if (_mass < 0) exitWith {[0, 0, 0]};
private _mag = isClass (configFile >> "CfgMagazines" >> _item);
private _cfg = switch (true) do {
    case _mag: {configFile >> "CfgMagazines" >> _item};
    case (isClass (configFile >> "CfgWeapons" >> _item)): {configFile >> "CfgWeapons" >> _item};
    case (isClass (configFile >> "CfgGlasses" >> _item)): {configFile >> "CfgGlasses" >> _item};
    default {configNull};
};
if (isNull _cfg || {isText (_cfg >> "ItemInfo" >> "containerClass")}) exitWith {[0, 0, 0]};
private _itemLower = toLower _item;
private _available = if (_mag) then {
    {_x isEqualTo [_itemLower, _ammo]} count ((magazinesAmmoCargo _source) apply {[toLower (_x select 0), _x select 1]})
} else {
    {toLower _x == _itemLower} count itemCargo _source
};
private _slots = getArray (_cfg >> "allowedSlots");
{if (isArray (_cfg >> _x >> "allowedSlots")) then {_slots = getArray (_cfg >> _x >> "allowedSlots")}} forEach ["ItemInfo", "WeaponSlotsInfo"];
if (_to >= 2 && {_slots isNotEqualTo []} && {!((_slots select 0) == 0 || {([801, 701, 901] select (_to - 2)) in _slots})}) exitWith {[_available, _mass, 0]};
private _fit = if (_mass == 0) then {
    _available
} else {
    floor (((maxLoad _target - loadAbs _target) max 0) / _mass) min _available
};
if (_fit > 0 && {!(_target canAdd [_item, _fit])}) then {
    private _low = 0;
    while {_low < _fit} do {
        private _mid = ceil ((_low + _fit) / 2);
        if (_target canAdd [_item, _mid]) then {_low = _mid} else {_fit = _mid - 1};
    };
};
[_available, _mass, _fit]
