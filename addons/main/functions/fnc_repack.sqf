#include "script_component.hpp"

params ["_unit", "_item"];
if (_unit != player || {!alive _unit} || {!local _unit} || {_item == ""}) exitWith {false};

private _cfg = configFile >> "CfgMagazines" >> _item;
private _cap = getNumber (_cfg >> "count");
if (_cap <= 1 || {getNumber (_cfg >> "ACE_isBelt") == 1}) exitWith {false};

private _itemLower = toLower _item;
private _plan = [];
{
    private _box = _x;
    if (!isNull _box && {local _box}) then {
        {
            _x params ["_cls", "_ammo"];
            if (toLower _cls == _itemLower && {_ammo > 0} && {_ammo < _cap}) then {
                _plan pushBack [_box, _ammo];
            };
        } forEach magazinesAmmoCargo _box;
    };
} forEach [uniformContainer _unit, vestContainer _unit, backpackContainer _unit];

if (count _plan < 2) exitWith {false};

private _countMag = {
    params ["_box", "_rounds"];
    if (isNull _box) exitWith {0};
    {_x isEqualTo [_itemLower, _rounds]} count ((magazinesAmmoCargo _box) apply {[toLower (_x select 0), _x select 1]})
};

// Remove each partial magazine one by one and verify count dropped before committing.
private _removed = [];
private _failed = false;
{
    _x params ["_box", "_ammo"];
    private _before = [_box, _ammo] call _countMag;
    _box addMagazineAmmoCargo [_item, -1, _ammo];
    if (([_box, _ammo] call _countMag) != (_before - 1)) exitWith {
        _failed = true;
    };
    _removed pushBack [_box, _ammo];
} forEach _plan;

if (_failed) exitWith {
    {
        _x params ["_box", "_ammo"];
        if (!isNull _box) then {_box addMagazineAmmoCargo [_item, 1, _ammo]};
    } forEach _removed;
    hintSilent "Repack stopped: inventory changed.";
    false
};

private _totalRounds = 0;
{_totalRounds = _totalRounds + (_x select 1)} forEach _removed;
private _fullCount = floor (_totalRounds / _cap);
private _rem = _totalRounds mod _cap;

private _out = [];
for "_i" from 1 to _fullCount do {_out pushBack _cap};
if (_rem > 0) then {_out pushBack _rem};

// Place consolidated magazines back into the original containers (count _out <= count _removed).
{
    private _rounds = _x;
    private _dest = (_removed select _forEachIndex) select 0;
    if (!isNull _dest) then {
        private _before = [_dest, _rounds] call _countMag;
        _dest addMagazineAmmoCargo [_item, 1, _rounds];
        if (([_dest, _rounds] call _countMag) != (_before + 1)) then {
            // Fallback to another worn container if the original unexpectedly refused it
            {
                if (!isNull _x && {_x isNotEqualTo _dest}) then {
                    private _fbBefore = [_x, _rounds] call _countMag;
                    _x addMagazineAmmoCargo [_item, 1, _rounds];
                    if (([_x, _rounds] call _countMag) == (_fbBefore + 1)) exitWith {};
                };
            } forEach [vestContainer _unit, backpackContainer _unit, uniformContainer _unit];
        };
    };
} forEach _out;

private _d = findDisplay 602;
if (!isNull _d) then {
    _d setVariable ["binv_nextRows", 0];
    [] call betterest_inv_main_fnc_keepVisible;
};

private _summary = if (_rem > 0) then {
    format ["Repacked %1 mags > %2 full, 1 partial (%3 rounds)", count _removed, _fullCount, _totalRounds]
} else {
    format ["Repacked %1 mags > %2 full (%3 rounds)", count _removed, _fullCount, _totalRounds]
};
hintSilent _summary;
true
