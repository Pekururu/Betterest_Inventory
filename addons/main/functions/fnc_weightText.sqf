#include "script_component.hpp"

// Arma mass (tenths of a pound) as text in the player's unit.
params ["_mass"];
if (betterest_inv_pounds) then {
    format ["%1 lb", (_mass / 10) toFixed 2]
} else {
    format ["%1 kg", (_mass / 22.046) toFixed 2]
}
