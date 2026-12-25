#include "script_component.hpp"

params ["_list", "_info"];
if (_info isEqualTo []) exitWith {};
(_info select 0) params ["_text", "_value", "_item"];
private _d = ctrlParent _list;
private _from = [632, 640, 633, 638, 619] find ctrlIDC _list;
if (_from < 0) exitWith {};
private _boxes = (_d getVariable ["binv_sources", [objNull, objNull]]) + [uniformContainer player, vestContainer player, backpackContainer player];
private _source = _boxes select _from;
private _ammo = -1;
if (!isNull _source && {isClass (configFile >> "CfgMagazines" >> _item)}) then {
    for "_i" from 0 to (lbSize _list - 1) do {
        if (_list lbValue _i == _value) exitWith {
            _ammo = [_list, _i, magazinesAmmoCargo _source] call betterest_inv_main_fnc_rounds;
        };
    };
};
_d setVariable ["binv_drag", [_from, _source, _item, _ammo]];
[_d, _list, _item] call betterest_inv_main_fnc_dragFeedback;
