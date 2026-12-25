#include "script_component.hpp"

params ["_unit", "_item"];
if (_unit != player || {!alive _unit} || {_item == ""}) exitWith {false};

private _cfg = configFile >> "CfgMagazines" >> _item;
private _cap = getNumber (_cfg >> "count");
if (_cap <= 1 || {getNumber (_cfg >> "ACE_isBelt") == 1}) exitWith {false};

private _itemLower = toLower _item;
private _partials = 0;
{
    if (!isNull _x) then {
        {
            _x params ["_cls", "_ammo"];
            if (toLower _cls == _itemLower && {_ammo > 0} && {_ammo < _cap}) then {
                _partials = _partials + 1;
            };
        } forEach magazinesAmmoCargo _x;
    };
    if (_partials >= 2) exitWith {};
} forEach [uniformContainer _unit, vestContainer _unit, backpackContainer _unit];

_partials >= 2
