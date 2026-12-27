#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

params ["_d"];
{(_d displayCtrl _x) ctrlEnable false} forEach [9414, 9420, 9421, 9422, 9423, 9452, 9453, 9454, 9455];
{(_d displayCtrl _x) ctrlShow false} forEach [9443, 9444, 9445, 9446];

(_d displayCtrl 9451) ctrlAddEventHandler ["ButtonClick", {
    [ctrlParent (_this select 0)] call betterest_inv_main_fnc_settings;
}];

if (_d getVariable ["binv_vanilla", false]) then {
    // These labels sit on top of native slots and tabs in this layout.
    {(_d displayCtrl _x) ctrlEnable false} forEach [9401, 9402, 9403, 9438, 9439, 9440, 9441, 9444, 9445, 9446];
    {
        private _slot = _d displayCtrl _x;
        _slot setVariable ["binv_tab", _forEachIndex];
        _slot ctrlAddEventHandler ["MouseButtonDown", {
            params ["_slot", "_button"];
            if (_button == 0) then {[ctrlParent _slot, _slot getVariable "binv_tab"] call betterest_inv_main_fnc_showLists};
            false
        }];
    } forEach [6331, 6381, 6191];
} else {
    // Clicking a worn container makes Arma hide the other two lists. Bring them back right away.
    {
        private _slot = _d displayCtrl _x;
        {
            _slot ctrlAddEventHandler [_x, {[] call betterest_inv_main_fnc_keepVisible; false}];
        } forEach ["MouseButtonDown", "MouseButtonUp"];
    } forEach [6331, 6381, 6191];
};

if (_d getVariable ["binv_aio", false]) then {
    // Labels must not block the native slots and headers below them.
    {(_d displayCtrl _x) ctrlEnable false} forEach [9401, 9402, 9403, 9438, 9439, 9440, 9456, 9457, 9458, 9460, 9461, 9462];
    {(_d displayCtrl _x) ctrlSetBackgroundColor [BINV_SLOT, BINV_FADE]} forEach [9435, 9436, 9437];
};

(_d displayCtrl 9413) ctrlAddEventHandler ["ButtonClick", {
    private _d = ctrlParent (_this select 0);
    (_d displayCtrl 9412) ctrlSetText "";
    ctrlSetFocus (_d displayCtrl 6554);
}];

// Attach drag, snapshot, and Shift/Ctrl list-lock handlers to native inventory lists.
{
    private _list = _d displayCtrl _x;
    _list ctrlAddEventHandler ["LBDrag", {
        _this call betterest_inv_main_fnc_startDrag;
    }];
    // CBA opens its item menu on this event. Style it right away instead of at the next refresh.
    _list ctrlAddEventHandler ["LBDblClick", {
        [betterest_inv_main_fnc_itemMenu, [ctrlParent (_this select 0)]] call CBA_fnc_execNextFrame;
    }];
    _list ctrlAddEventHandler ["MouseButtonDown", {
        private _worn = [uniformContainer player, vestContainer player, backpackContainer player];
        missionNamespace setVariable ["binv_snapshot", [
            _worn,
            _worn apply {loadAbs _x},
            _worn apply {magazinesAmmoCargo _x}
        ]];
        false
    }];
    _list ctrlAddEventHandler ["LBSelChanged", {
        params ["_ctrl", "_sel"];
        private _move5 = inputAction "betterest_inv_stack_5" > 0;
        private _moveAll = inputAction "betterest_inv_stack_all" > 0;
        if (_sel >= 0 && {_sel < lbSize _ctrl} && {(_move5 || {_moveAll}) && {inputAction "defaultAction" < 1}}) then {
            private _disp = ctrlParent _ctrl;
            {(_disp displayCtrl _x) ctrlEnable false} forEach [632, 640, 633, 638, 619];
            [_disp] spawn {
                disableSerialization;
                params ["_disp"];
                private _until = diag_tickTime + 0.4;
                waitUntil {isNull _disp || {!(missionNamespace getVariable ["binv_stackBusy", false]) && {diag_tickTime >= _until}}};
                if (!isNull _disp) then {
                    {(_disp displayCtrl _x) ctrlEnable true} forEach [632, 640, 633, 638, 619];
                };
            };
        };
    }];
} forEach [632, 640, 633, 638, 619];

// Attach drag validity feedback for equipped gear and weapon attachment slots.
private _slotGetters = [
    [620, {primaryWeaponItems player param [0, ""]}],
    [641, {primaryWeaponItems player param [3, ""]}],
    [622, {primaryWeaponItems player param [1, ""]}],
    [621, {primaryWeaponItems player param [2, ""]}],
    [644, {primaryWeaponMagazine player param [1, ""]}],
    [623, {primaryWeaponMagazine player param [0, ""]}],
    [624, {secondaryWeaponItems player param [0, ""]}],
    [642, {secondaryWeaponItems player param [3, ""]}],
    [626, {secondaryWeaponItems player param [1, ""]}],
    [625, {secondaryWeaponItems player param [2, ""]}],
    [627, {secondaryWeaponMagazine player param [0, ""]}],
    [628, {handgunItems player param [0, ""]}],
    [643, {handgunItems player param [3, ""]}],
    [630, {handgunItems player param [1, ""]}],
    [629, {handgunItems player param [2, ""]}],
    [631, {handgunMagazine player param [0, ""]}],
    [6240, {player getSlotItemName 605}],
    [6216, {player getSlotItemName 603}],
    [6217, {player getSlotItemName 616}],
    [6238, {player getSlotItemName 617}],
    [6211, {player getSlotItemName 608}],
    [6215, {player getSlotItemName 612}],
    [6214, {player getSlotItemName 611}],
    [6212, {player getSlotItemName 609}],
    [6213, {player getSlotItemName 610}]
];
{
    _x params ["_idc", "_getter"];
    private _ctrl = _d displayCtrl _idc;
    if (!isNull _ctrl) then {
        _ctrl setVariable ["binv_slotGetter", _getter];
        _ctrl ctrlAddEventHandler ["MouseButtonDown", {
            params ["_c", "_btn"];
            if (_btn == 0) then {
                private _item = call (_c getVariable ["binv_slotGetter", {""}]);
                if (_item != "") then {
                    [ctrlParent _c, _c, _item] call betterest_inv_main_fnc_dragFeedback;
                };
            };
            false
        }];
    };
} forEach _slotGetters;

_d displayAddEventHandler ["KeyDown", {
    params ["_d", "_key", "_shift", "_ctrl"];
    private _edit = _d displayCtrl 9412;
    if (!isNull (_d getVariable ["binv_modal", controlNull])) exitWith {
        if (_key == 1) exitWith {[_d] call (_d getVariable ["binv_modalClose", {}]); true};
        if (_key in [28, 156]) exitWith {[_d] call (_d getVariable ["binv_modalConfirm", {}]); true};
        false
    };
    if (!isNil {_d getVariable "binv_overlays"}) then {
        if (_key == 1) exitWith {[_d, "disarm"] call betterest_inv_main_fnc_transfer; true};
        if (_key == 15) then {[_d, "disarm"] call betterest_inv_main_fnc_transfer};
    };
    if (_key == 1 && {!isNil {_d getVariable "binv_overlays"}}) exitWith {true};
    if (_ctrl && _key == 33) exitWith {ctrlSetFocus _edit; true};
    if (_key == 1 && {ctrlText _edit != "" || {focusedCtrl _d isEqualTo _edit}}) exitWith {
        _edit ctrlSetText "";
        ctrlSetFocus (_d displayCtrl 6554);
        true
    };
    if (focusedCtrl _d isEqualTo _edit) exitWith {
        if (_key in [28, 156]) then {ctrlSetFocus (_d displayCtrl 6554)};
        _key in [28, 156]
    };
    if (_key in [56, 184]) exitWith {[_d, "arm"] call betterest_inv_main_fnc_transfer; true};
    false
}];

_d displayAddEventHandler ["KeyUp", {
    params ["_d", "_key"];
    if (_key in [56, 184] && {isNil {_d getVariable "binv_pick"}}) then {
        [_d, "disarm"] call betterest_inv_main_fnc_transfer;
    };
    false
}];

_d displayAddEventHandler ["MouseButtonUp", {
    params ["_d", "_button"];
    if (_button == 1 && {!isNil {_d getVariable "binv_overlays"}}) exitWith {
        [_d, "disarm"] call betterest_inv_main_fnc_transfer;
        true
    };
    if (_button == 0) then {
        if (!isNil {_d getVariable "binv_pick"}) then {[_d, "drop"] call betterest_inv_main_fnc_transfer};
        _d setVariable ["binv_drag", nil];
    };
    false
}];

_d displayAddEventHandler ["Unload", {
    missionNamespace setVariable ["binv_stackBusy", false];
    missionNamespace setVariable ["binv_snapshot", nil];
}];

[_d] spawn {
    disableSerialization;
    params ["_d"];
    while {!isNull _d} do {
        [_d] call betterest_inv_main_fnc_refresh;
        uiSleep 0.1;
    };
};

if (!isNil "acre_sys_radio_fnc_isUniqueRadio") then {
    [{
        params ["_args", "_handle"];
        _args params ["_d"];
        if (isNull _d) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
        private _scroll = [632, 640, 633, 638, 619] apply {ctrlScrollValues (_d displayCtrl _x)};
        if (_scroll isNotEqualTo (_d getVariable ["binv_acreScroll", []])) then {
            _d setVariable ["binv_acreScroll", _scroll];
            [_d] call betterest_inv_main_fnc_acreButtons;
        };
    }, 0, [_d]] call CBA_fnc_addPerFrameHandler;
};
