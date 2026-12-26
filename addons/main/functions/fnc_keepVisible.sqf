#include "script_component.hpp"

// Single non-stacking PFH keeps the worn container lists for the current layout visible after native inventory refreshes.
missionNamespace setVariable ["binv_showUntil", diag_tickTime + 1];

[findDisplay 602] call betterest_inv_main_fnc_showLists;

if (missionNamespace getVariable ["binv_showPfh", -1] >= 0) exitWith {};

private _handle = [{
    params ["", "_pfhId"];
    if (isNull findDisplay 602 || {diag_tickTime >= (missionNamespace getVariable ["binv_showUntil", 0])}) exitWith {
        missionNamespace setVariable ["binv_showPfh", -1];
        [_pfhId] call CBA_fnc_removePerFrameHandler;
    };
    [findDisplay 602] call betterest_inv_main_fnc_showLists;
}, 0.02, []] call CBA_fnc_addPerFrameHandler;

missionNamespace setVariable ["binv_showPfh", _handle];
