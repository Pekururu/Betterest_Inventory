#include "script_component.hpp"

// Single non-stacking PFH keeps uniform/vest/backpack lists visible after native inventory refreshes.
missionNamespace setVariable ["binv_showUntil", diag_tickTime + 1];

{
    ctrlShow [_x, true];
} forEach [633, 638, 619];

if (missionNamespace getVariable ["binv_showPfh", -1] >= 0) exitWith {};

private _handle = [{
    params ["", "_pfhId"];
    if (isNull findDisplay 602 || {diag_tickTime >= (missionNamespace getVariable ["binv_showUntil", 0])}) exitWith {
        missionNamespace setVariable ["binv_showPfh", -1];
        [_pfhId] call CBA_fnc_removePerFrameHandler;
    };
    {ctrlShow [_x, true]} forEach [633, 638, 619];
}, 0.02, []] call CBA_fnc_addPerFrameHandler;

missionNamespace setVariable ["binv_showPfh", _handle];
