#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

disableSerialization;
params ["_d"];
if (isNull _d || {!isNull (_d getVariable ["binv_modal", controlNull])}) exitWith {};
[_d, "disarm"] call betterest_inv_main_fnc_transfer;
[_d, true] call betterest_inv_main_fnc_acreButtons;

private _dx = (safeZoneW min (safeZoneH * 4 / 3)) / 1920;
private _dy = safeZoneH / 1080;
(ctrlPosition (_d displayCtrl 9451)) params ["_bx", "_by", "_bw", "_bh"];

private _scrim = _d ctrlCreate ["BinvScrim", -1];
_scrim ctrlSetPosition [safeZoneX, safeZoneY, safeZoneW, safeZoneH];
_scrim ctrlCommit 0;
_scrim ctrlAddEventHandler ["ButtonClick", {
    private _d = ctrlParent (_this select 0);
    [_d] call (_d getVariable ["binv_modalClose", {}]);
}];

private _group = _d ctrlCreate ["RscControlsGroupNoScrollbars", -1];
_group ctrlSetPosition [_bx + _bw - 575 * _dx, _by + _bh + 6 * _dy, 575 * _dx, 236 * _dy];
_group ctrlCommit 0;

private _make = {
    params ["_type", "_text", "_x0", "_y0", "_w", "_h", ["_color", []]];
    private _c = _d ctrlCreate [_type, -1, _group];
    _c ctrlSetPosition [_x0 * _dx, _y0 * _dy, _w * _dx, _h * _dy];
    _c ctrlCommit 0;
    _c ctrlSetText _text;
    if (_color isNotEqualTo []) then {_c ctrlSetBackgroundColor _color};
    if (_type != "BinvButton") then {_c ctrlEnable false};
    _c
};

["RscText", "", 0, 0, 575, 236, [BINV_EDGE, 1]] call _make;
["RscText", "", 1, 1, 573, 234, [BINV_MAIN, 1]] call _make;
(["BinvLabel", "INVENTORY LAYOUT", 12, 8, 366, 24] call _make) ctrlSetTextColor [BINV_SECONDARY, 1];
(["BinvLabel", "Also in Options > Addon Options", 12, 203, 366, 24] call _make) ctrlSetTextColor [BINV_SECONDARY, 1];

// Preview rectangles on a 152 x 92 canvas.
private _previews = [
    [
        [0, 0, 152, 6], [4, 10, 34, 14], [42, 10, 34, 14], [80, 10, 34, 14], [118, 10, 30, 14],
        [4, 28, 34, 8], [42, 28, 34, 8], [80, 28, 34, 8], [118, 28, 30, 8],
        [4, 39, 34, 46], [42, 39, 34, 46], [80, 39, 34, 46], [118, 39, 30, 46]
    ],
    [
        [0, 0, 48, 14], [0, 17, 48, 68], [54, 0, 98, 4],
        [56, 7, 13, 12], [71, 7, 13, 12], [86, 7, 13, 12], [56, 22, 43, 52], [56, 77, 43, 8],
        [102, 7, 48, 10], [102, 20, 48, 19], [102, 43, 48, 19], [102, 66, 48, 19]
    ],
    [
        [0, 0, 152, 4], [2, 8, 46, 4], [2, 14, 46, 14], [2, 30, 46, 14], [2, 46, 46, 14], [2, 62, 46, 9], [2, 73, 46, 7],
        [56, 8, 44, 5], [56, 15, 44, 38], [56, 56, 44, 5], [56, 63, 44, 17],
        [104, 8, 10, 10], [116, 8, 33, 18], [104, 29, 10, 10], [116, 29, 33, 21], [104, 53, 10, 10], [116, 53, 33, 27], [2, 84, 147, 4]
    ]
];
{
    private _index = _forEachIndex;
    private _left = 13 + _index * 185;
    private _active = _index == betterest_inv_layout;
    ["RscText", "", _left, 38, 179, 160, if (_active) then {[BINV_ACCENT, 1]} else {[BINV_EDGE, 1]}] call _make;
    private _button = ["BinvButton", "", _left + 2, 40, 175, 156] call _make;
    _button ctrlSetTooltip _x;
    _button setVariable ["binv_layout", _index];
    _button ctrlAddEventHandler ["ButtonClick", {
        params ["_button"];
        private _d = ctrlParent _button;
        private _layout = _button getVariable "binv_layout";
        if (_layout == betterest_inv_layout) exitWith {[_d] call (_d getVariable "binv_modalClose")};
        ["betterest_inv_layout", _layout, 0, "client", true] call CBA_settings_fnc_set;
        if (_layout != betterest_inv_layout) exitWith {
            [_d] call (_d getVariable "binv_modalClose");
            hintSilent "Layout is fixed by your CBA settings file.";
        };
        // Positions are read when the display opens, so reopen the same container.
        (_d getVariable ["binv_sources", [objNull, objNull]]) params ["_ground", "_cargo"];
        [_ground, _cargo] spawn {
            params ["_ground", "_cargo"];
            (findDisplay 602) closeDisplay 2;
            private _until = diag_tickTime + 3;
            waitUntil {isNull findDisplay 602 || {diag_tickTime > _until}};
            if (!isNull findDisplay 602 || {!alive player}) exitWith {};
            player action ["Gear", [_cargo, _ground] select (isNull _cargo)];
        };
    }];
    {
        _x params ["_px", "_py", "_pw", "_ph"];
        ["RscText", "", _left + 14 + _px, 50 + _py, _pw, _ph, [BINV_EDGE, 1]] call _make;
    } forEach (_previews select _index);
    private _name = ["BinvLabel", _x, _left + 10, 144, 160, 24] call _make;
    if (_active) then {_name ctrlSetTextColor [BINV_ACCENT, 1]};
    private _note = ["BinvLabel", ["All containers side by side", "One open container", "Full screen, all containers"] select _index, _left + 10, 166, 164, 22] call _make;
    _note ctrlSetFontHeight (14 * _dy);
    _note ctrlSetTextColor [BINV_SECONDARY, 1];
} forEach ["Betterest", "Vanilla", "AIO"];

_d setVariable ["binv_modal", _group];
_d setVariable ["binv_modalCtrls", [_scrim, _group]];
_d setVariable ["binv_modalConfirm", {}];
_d setVariable ["binv_modalClose", {
    params ["_d"];
    if (isNull _d) exitWith {};
    {ctrlDelete _x} forEach (_d getVariable ["binv_modalCtrls", []]);
    _d setVariable ["binv_modal", nil];
    _d setVariable ["binv_modalCtrls", nil];
    [_d] call betterest_inv_main_fnc_acreButtons;
}];
