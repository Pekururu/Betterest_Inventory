#include "script_component.hpp"

// AIO layout only: load percentages and empty search results.
params ["_d"];
{
    _x params ["_label", "_track"];
    (_d displayCtrl _label) ctrlSetText format ["%1%2", round (100 * progressPosition (_d displayCtrl _track)), "%"];
} forEach [[9448, 6307], [9450, 6308], [9456, 6304], [9457, 6305], [9458, 6306]];

private _query = _d getVariable ["binv_query", ""];
{
    (_d displayCtrl (9460 + _forEachIndex)) ctrlShow (_query != "" && {lbSize (_d displayCtrl _x) == 0});
} forEach [633, 638, 619];
