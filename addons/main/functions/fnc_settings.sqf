#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

// Settings menu. Choices stay pending until Apply, which reopens the inventory because Arma reads positions and colors then.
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
_group ctrlSetPosition [_bx + _bw - 575 * _dx, _by + _bh + 6 * _dy, 575 * _dx, 588 * _dy];
_group ctrlCommit 0;

private _make = {
    params ["_type", "_text", "_x0", "_y0", "_w", "_h", ["_color", []]];
    private _c = _d ctrlCreate [_type, -1, _group];
    _c ctrlSetPosition [_x0 * _dx, _y0 * _dy, _w * _dx, _h * _dy];
    _c ctrlCommit 0;
    if (_text != "") then {_c ctrlSetText _text};
    if (_color isNotEqualTo []) then {_c ctrlSetBackgroundColor _color};
    if (_type in ["RscText", "BinvLabel"]) then {_c ctrlEnable false};
    _c
};
private _heading = {
    params ["_text", "_top"];
    (["BinvLabel", _text, 12, _top, 300, 24] call _make) ctrlSetTextColor [BINV_SECONDARY, 1];
};
// Transparent and created last: Arma draws a focused button above its neighbours.
private _hit = {
    params ["_x0", "_y0", "_w", "_h", "_index", "_code"];
    private _button = ["BinvScrim", "", _x0, _y0, _w, _h] call _make;
    _button setVariable ["binv_index", _index];
    _button ctrlAddEventHandler ["ButtonClick", _code];
};

["RscText", "", 0, 0, 575, 588, [BINV_EDGE, 1]] call _make;
["RscText", "", 1, 1, 573, 586, [BINV_MAIN, 1]] call _make;

["INVENTORY LAYOUT", 8] call _heading;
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
private _layoutFrames = [];
{
    private _left = 13 + _forEachIndex * 185;
    _layoutFrames pushBack (["RscText", "", _left, 38, 179, 160] call _make);
    ["RscText", "", _left + 2, 40, 175, 156, [BINV_SLOT, 1]] call _make;
    {
        _x params ["_px", "_py", "_pw", "_ph"];
        ["RscText", "", _left + 14 + _px, 50 + _py, _pw, _ph, [BINV_EDGE, 1]] call _make;
    } forEach (_previews select _forEachIndex);
    ["BinvLabel", _x, _left + 10, 144, 160, 24] call _make;
    private _note = ["BinvLabel", ["All containers side by side", "One open container", "Full screen, all containers"] select _forEachIndex, _left + 10, 166, 164, 22] call _make;
    _note ctrlSetFontHeight (14 * _dy);
    _note ctrlSetTextColor [BINV_SECONDARY, 1];
    [_left, 38, 179, 160, _forEachIndex, {
        params ["_button"];
        private _d = ctrlParent _button;
        (_d getVariable "binv_pending") set [0, _button getVariable "binv_index"];
        [_d] call (_d getVariable "binv_settingsDraw");
    }] call _hit;
} forEach ["Betterest", "Vanilla", "AIO"];

["SWAP LAUNCHER AND SIDEARM", 208] call _heading;
private _toggle = {
    params ["_top", "_index"];
    private _button = ["BinvButton", "", 482, _top, 80, 26] call _make;
    _button setVariable ["binv_index", _index];
    _button ctrlAddEventHandler ["ButtonClick", {
        params ["_button"];
        private _d = ctrlParent _button;
        private _pending = _d getVariable "binv_pending";
        private _index = _button getVariable "binv_index";
        _pending set [_index, !(_pending select _index)];
        [_d] call (_d getVariable "binv_settingsDraw");
    }];
    _button
};
private _swapButton = [207, 1] call _toggle;

["WEIGHT UNIT", 242] call _heading;
private _unitButton = [241, 6] call _toggle;

["WEIGHT WARNING", 276] call _heading;
private _warnButton = [275, 5] call _toggle;

["BACKGROUND TRANSPARENCY", 310] call _heading;
private _fadeSlider = ["RscXSliderH", "", 250, 311, 250, 22] call _make;
_fadeSlider sliderSetRange [0, 100];
_fadeSlider sliderSetSpeed [5, 5];
_fadeSlider ctrlAddEventHandler ["SliderPosChanged", {
    params ["_slider", "_value"];
    private _d = ctrlParent _slider;
    (_d getVariable "binv_pending") set [2, round _value / 100];
    [_d] call (_d getVariable "binv_settingsDraw");
}];
private _fadeValue = ["BinvLabel", "", 508, 310, 54, 24] call _make;

["COLORS", 344] call _heading;
private _paletteFrames = [];
private _customSwatches = [];
private _custom = ["Custom", betterest_inv_colorBackground, betterest_inv_colorAccent, betterest_inv_colorText];
{
    _x params ["_name", "_background", "_accent", "_text"];
    private _left = 13 + _forEachIndex * 92.5;
    _paletteFrames pushBack (["RscText", "", _left, 372, 87, 56] call _make);
    ["RscText", "", _left + 2, 374, 83, 52, [BINV_SLOT, 1]] call _make;
    private _swatches = [];
    {
        _swatches pushBack (["RscText", "", _left + 6 + _forEachIndex * 25, 378, 25, 20, _x + [1]] call _make);
    } forEach [_background, _accent, _text];
    if (_forEachIndex == count binv_presets) then {_customSwatches = _swatches};
    ["BinvLabel", _name, _left + 4, 401, 79, 22] call _make;
    [_left, 372, 87, 56, _forEachIndex, {
        params ["_button"];
        private _d = ctrlParent _button;
        private _index = _button getVariable "binv_index";
        private _pending = _d getVariable "binv_pending";
        _pending set [3, _index];
        _pending set [4, if (_index < count binv_presets) then {
            (binv_presets select _index) select [1, 3]
        } else {
            +(_d getVariable "binv_custom")
        }];
        [_d] call (_d getVariable "binv_settingsDraw");
    }] call _hit;
} forEach (binv_presets + [_custom]);

// Red, green and blue of one color at a time. Moving a slider turns the shown palette into the Custom one.
private _roleButtons = [];
{
    private _button = ["BinvButton", _x, 13 + _forEachIndex * 112, 438, 106, 26] call _make;
    _button setVariable ["binv_index", _forEachIndex];
    _button ctrlAddEventHandler ["ButtonClick", {
        params ["_button"];
        private _d = ctrlParent _button;
        _d setVariable ["binv_settingsRole", _button getVariable "binv_index"];
        [_d] call (_d getVariable "binv_settingsDraw");
    }];
    _roleButtons pushBack _button;
} forEach ["Background", "Accent", "Text"];
["RscText", "", 349, 438, 213, 26, [BINV_EDGE, 1]] call _make;
private _swatch = ["RscText", "", 350, 439, 211, 24] call _make;

private _channels = [];
{
    private _top = 472 + _forEachIndex * 26;
    ["BinvLabel", _x, 13, _top, 60, 22] call _make;
    private _slider = ["RscXSliderH", "", 80, _top, 420, 22] call _make;
    _slider sliderSetRange [0, 255];
    _slider sliderSetSpeed [5, 5];
    _slider setVariable ["binv_index", _forEachIndex];
    _slider ctrlAddEventHandler ["SliderPosChanged", {
        params ["_slider", "_value"];
        private _d = ctrlParent _slider;
        private _pending = _d getVariable "binv_pending";
        private _colors = +(_pending select 4);
        (_colors select (_d getVariable "binv_settingsRole")) set [_slider getVariable "binv_index", round _value / 255];
        _pending set [3, count binv_presets];
        _pending set [4, _colors];
        _d setVariable ["binv_custom", +_colors];
        [_d] call (_d getVariable "binv_settingsDraw");
    }];
    _channels pushBack [_slider, ["BinvLabel", "", 508, _top, 54, 22] call _make];
} forEach ["Red", "Green", "Blue"];

(["BinvLabel", "Also in Options > Addon Options", 12, 554, 300, 24] call _make) ctrlSetTextColor [BINV_SECONDARY, 1];
(["BinvAccentButton", "Apply", 374, 553, 91, 26] call _make) ctrlAddEventHandler ["ButtonClick", {
    private _d = ctrlParent (_this select 0);
    [_d] call (_d getVariable "binv_modalConfirm");
}];
(["BinvButton", "Close", 471, 553, 91, 26] call _make) ctrlAddEventHandler ["ButtonClick", {
    private _d = ctrlParent (_this select 0);
    [_d] call (_d getVariable "binv_modalClose");
}];

private _colors = if (betterest_inv_palette < count binv_presets) then {
    (binv_presets select betterest_inv_palette) select [1, 3]
} else {
    _custom select [1, 3]
};
_d setVariable ["binv_custom", +(_custom select [1, 3])];
_d setVariable ["binv_pending", [betterest_inv_layout, betterest_inv_swapWeapons, betterest_inv_transparency, betterest_inv_palette, +_colors, betterest_inv_weightWarning, betterest_inv_pounds]];
_d setVariable ["binv_settingsRole", 0];
_d setVariable ["binv_settingsCtrls", [_layoutFrames, _swapButton, _fadeSlider, _fadeValue, _paletteFrames, _customSwatches, _roleButtons, _swatch, _channels, _warnButton, _unitButton]];
_d setVariable ["binv_settingsDraw", {
    params ["_d"];
    (_d getVariable "binv_pending") params ["_layout", "_swap", "_fade", "_palette", "_colors", "_warn", "_pounds"];
    (_d getVariable "binv_settingsCtrls") params ["_layoutFrames", "_swapButton", "_fadeSlider", "_fadeValue", "_paletteFrames", "_customSwatches", "_roleButtons", "_swatch", "_channels", "_warnButton", "_unitButton"];
    private _role = _d getVariable "binv_settingsRole";
    private _color = _colors select _role;
    {
        _x params ["_frames", "_selected"];
        {
            _x ctrlSetBackgroundColor (if (_forEachIndex == _selected) then {[BINV_ACCENT, 1]} else {[BINV_EDGE, 1]});
        } forEach _frames;
    } forEach [[_layoutFrames, _layout], [_paletteFrames, _palette]];
    {
        _x params ["_button", "_on"];
        _button ctrlSetText (["Off", "On"] select _on);
        _button ctrlSetTextColor (if (_on) then {[BINV_ACCENT, 1]} else {[BINV_TEXT, 1]});
    } forEach [[_swapButton, _swap], [_warnButton, _warn]];
    _unitButton ctrlSetText (["kg", "lb"] select _pounds);
    _fadeSlider sliderSetPosition (_fade * 100);
    _fadeValue ctrlSetText format ["%1%2", round (_fade * 100), "%"];
    {_x ctrlSetBackgroundColor (((_d getVariable "binv_custom") select _forEachIndex) + [1])} forEach _customSwatches;
    {_x ctrlSetTextColor (if (_forEachIndex == _role) then {[BINV_ACCENT, 1]} else {[BINV_TEXT, 1]})} forEach _roleButtons;
    _swatch ctrlSetBackgroundColor (_color + [1]);
    {
        _x params ["_slider", "_value"];
        private _level = round ((_color select _forEachIndex) * 255);
        _slider sliderSetPosition _level;
        _value ctrlSetText str _level;
    } forEach _channels;
}];

_d setVariable ["binv_modal", _group];
_d setVariable ["binv_modalCtrls", [_scrim, _group]];
_d setVariable ["binv_modalConfirm", {
    params ["_d"];
    (_d getVariable "binv_pending") params ["_layout", "_swap", "_fade", "_palette", "_colors", "_warn", "_pounds"];
    private _settings = [
        ["betterest_inv_layout", _layout],
        ["betterest_inv_swapWeapons", _swap],
        ["betterest_inv_transparency", _fade],
        ["betterest_inv_palette", _palette],
        ["betterest_inv_weightWarning", _warn],
        ["betterest_inv_pounds", _pounds]
    ];
    if (_palette == count binv_presets) then {
        _settings append [
            ["betterest_inv_colorBackground", _colors select 0],
            ["betterest_inv_colorAccent", _colors select 1],
            ["betterest_inv_colorText", _colors select 2]
        ];
    };
    _settings = _settings select {(missionNamespace getVariable (_x select 0)) isNotEqualTo (_x select 1)};
    if (_settings isEqualTo []) exitWith {};
    {
        _x params ["_name", "_value"];
        [_name, _value, 0, "client", true] call CBA_settings_fnc_set;
    } forEach _settings;
    if (_settings findIf {(missionNamespace getVariable (_x select 0)) isNotEqualTo (_x select 1)} >= 0) then {
        hintSilent "Some settings are fixed by your CBA settings file.";
    };
    // Reopen the same container, with this menu on top.
    [(_d getVariable ["binv_sources", [objNull, objNull]]) select 1] spawn {
        params ["_cargo"];
        // With only the ground open, the container is a ground holder that Arma deletes on closing.
        if (["GroundWeaponHolder", "WeaponHolder", "WeaponHolderSimulated"] findIf {_cargo isKindOf _x} >= 0) then {_cargo = objNull};
        (findDisplay 602) closeDisplay 2;
        private _until = diag_tickTime + 3;
        waitUntil {isNull findDisplay 602 || {diag_tickTime > _until}};
        // Arma can ignore the action right after closing, so retry once. Stop if an inventory is already
        // on its way, because a second one would open on top of it. Without a container, objNull opens
        // the ground: the old ground holder may be deleted once the inventory closes.
        private _count = missionNamespace getVariable ["binv_openCount", 0];
        for "_i" from 1 to 2 do {
            if (!isNull findDisplay 602 || {!alive player} || {_count != missionNamespace getVariable ["binv_openCount", 0]}) exitWith {};
            // Expires, so a failed reopen cannot surprise the player later.
            binv_reopenSettings = diag_tickTime + 5;
            player action ["Gear", _cargo];
            _until = diag_tickTime + 2.5;
            waitUntil {!isNull findDisplay 602 || {diag_tickTime > _until}};
        };
    };
}];
_d setVariable ["binv_modalClose", {
    params ["_d"];
    if (isNull _d) exitWith {};
    {ctrlDelete _x} forEach (_d getVariable ["binv_modalCtrls", []]);
    _d setVariable ["binv_modal", nil];
    _d setVariable ["binv_modalCtrls", nil];
    [_d] call betterest_inv_main_fnc_acreButtons;
}];
[_d] call (_d getVariable "binv_settingsDraw");
