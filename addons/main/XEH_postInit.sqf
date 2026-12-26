#include "script_component.hpp"

if (!hasInterface) exitWith {};

missionNamespace setVariable ["binv_stackBusy", false];

["CAManBase", "Put", {
    params ["_unit", "_container", "_item"];
    if (_unit isNotEqualTo player || {isNull findDisplay 602}) exitWith {};

    [] call betterest_inv_main_fnc_keepVisible;
    [] call betterest_inv_main_fnc_tfarButtons;

    if (missionNamespace getVariable ["binv_stackBusy", false]) exitWith {};
    private _move5 = inputAction "betterest_inv_stack_5" > 0;
    private _moveAll = inputAction "betterest_inv_stack_all" > 0;
    if ((_move5 || {_moveAll}) && {!isNil {missionNamespace getVariable "binv_snapshot"}}) then {
        missionNamespace setVariable ["binv_stackBusy", true];
        private _limit = [5, 1e6] select _moveAll;
        [_item, _unit, _container, _limit] call betterest_inv_main_fnc_stackMove;
        missionNamespace setVariable ["binv_stackBusy", false];
    };
}, true, [], true] call CBA_fnc_addClassEventHandler;

["CAManBase", "Take", {
    params ["_unit", "_container", "_item"];
    if (_unit isNotEqualTo player || {isNull findDisplay 602}) exitWith {};

    [] call betterest_inv_main_fnc_keepVisible;
    [] call betterest_inv_main_fnc_tfarButtons;

    if (missionNamespace getVariable ["binv_stackBusy", false]) exitWith {};
    private _move5 = inputAction "betterest_inv_stack_5" > 0;
    private _moveAll = inputAction "betterest_inv_stack_all" > 0;
    if ((_move5 || {_moveAll}) && {!isNil {missionNamespace getVariable "binv_snapshot"}}) then {
        missionNamespace setVariable ["binv_stackBusy", true];
        private _limit = [5, 1e6] select _moveAll;
        [_item, _container, _unit, _limit] call betterest_inv_main_fnc_stackMove;
        missionNamespace setVariable ["binv_stackBusy", false];
    };
}, true, [], true] call CBA_fnc_addClassEventHandler;

if (!isClass (configFile >> "CfgPatches" >> "ace_magazinerepack")) then {
    [
        "#Magazine",
        ["CONTAINER"],
        ["Repack Magazines", "Combine partial magazines of this type"],
        [],
        "\A3\ui_f\data\igui\cfg\actions\reload_ca.paa",
        [
            {true},
            {
                params ["_unit", "", "_item"];
                [_unit, _item] call betterest_inv_main_fnc_canRepack
            }
        ],
        {
            params ["_unit", "", "_item"];
            [_unit, _item] call betterest_inv_main_fnc_repack;
            false
        },
        false,
        [],
        "betterest_inv_repack"
    ] call CBA_fnc_addItemContextMenuOption;
};
