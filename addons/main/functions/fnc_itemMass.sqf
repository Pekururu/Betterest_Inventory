#include "script_component.hpp"

params ["_item"];
if (_item isEqualType "" && {_item != ""}) exitWith {
    private _cfgW = configFile >> "CfgWeapons" >> _item;
    private _cfgM = configFile >> "CfgMagazines" >> _item;
    private _cfgG = configFile >> "CfgGlasses" >> _item;
    switch (true) do {
        case (isNumber (_cfgW >> "mass")): {getNumber (_cfgW >> "mass")};
        case (isNumber (_cfgW >> "ItemInfo" >> "mass")): {getNumber (_cfgW >> "ItemInfo" >> "mass")};
        case (isNumber (_cfgW >> "WeaponSlotsInfo" >> "mass")): {getNumber (_cfgW >> "WeaponSlotsInfo" >> "mass")};
        case (isNumber (_cfgM >> "mass")): {getNumber (_cfgM >> "mass")};
        case (isNumber (_cfgG >> "mass")): {getNumber (_cfgG >> "mass")};
        default {0};
    };
};

0
