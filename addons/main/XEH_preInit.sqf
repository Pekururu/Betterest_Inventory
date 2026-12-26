#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

if (hasInterface) then {
    [
        "betterest_inv_layout",
        "LIST",
        ["Inventory layout", "Betterest shows all containers side by side. Vanilla keeps the original Arma 3 arrangement. AIO fills the screen with equipment, loot and carried gear. Applies the next time the inventory opens."],
        "Betterest Inventory",
        [[0, 1, 2], ["Betterest", "Vanilla", "AIO"], 0],
        2
    ] call CBA_fnc_addSetting;
};
// The inventory config reads this value for every control position.
if (isNil "betterest_inv_layout") then {betterest_inv_layout = 0};

ADDON = true;
