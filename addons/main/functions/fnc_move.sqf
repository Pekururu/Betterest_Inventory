#include "script_component.hpp"

// Called unscheduled from the confirmation button. Never rebuild a container.
params ["_source", "_target", "_item", "_ammo", "_to", "_qty", "_expected"];
if (_qty < 1 || {_qty != floor _qty} || {!alive player}) exitWith {false};
if (isMultiplayer && {!(local _source && local _target)}) exitWith {false};
private _limits = [_source, _target, _item, _ammo, _to] call betterest_inv_main_fnc_capacity;
if (_limits isNotEqualTo _expected || {_qty > (_limits select 2)}) exitWith {false};
private _itemLower = toLower _item;
private _count = {
    params ["_box"];
    if (isNull _box) exitWith {0};
    if (_ammo >= 0) exitWith {
        {_x isEqualTo [_itemLower, _ammo]} count ((magazinesAmmoCargo _box) apply {[toLower (_x select 0), _x select 1]})
    };
    {toLower _x == _itemLower} count itemCargo _box
};
private _adjust = {
    params ["_box", "_n"];
    if (isNull _box) exitWith {};
    if (_ammo >= 0) then {
        _box addMagazineAmmoCargo [_item, _n, _ammo];
    } else {
        _box addItemCargoGlobal [_item, _n];
    };
};
private _before = [_target] call _count;
[_source, -_qty] call _adjust;
private _removed = (_expected select 0) - ([_source] call _count);
if (_removed != _qty) exitWith {
    if (_removed > 0 && {!isNull _source}) then {[_source, _removed] call _adjust};
    false
};
[_target, _qty] call _adjust;
private _added = ([_target] call _count) - _before;
if (_added < _qty && {!isNull _source}) then {[_source, _qty - (_added max 0)] call _adjust};
_added == _qty
