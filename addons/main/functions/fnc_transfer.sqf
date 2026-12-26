#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

disableSerialization;
params ["_d", "_action", ["_boxes", []]];
private _ids = [632, 640, 633, 638, 619];
// The container tabs only have a size in the Vanilla layout, where they accept drops for closed lists.
private _fnc_target = {
    private _hit = [_d, _ids + [6332, 6382, 6192]] call betterest_inv_main_fnc_underCursor;
    if (_hit > 4) then {_hit - 3} else {_hit}
};
private _pick = _d getVariable ["binv_pick", []];
private _status = _d displayCtrl 9415;
private _overlays = _d getVariable ["binv_overlays", []];
if (_boxes isEqualTo []) then {
    _boxes = (_d getVariable ["binv_sources", [objNull, objNull]]) + [uniformContainer player, vestContainer player, backpackContainer player];
};
if (_action == "disarm") exitWith {
    {ctrlDelete _x} forEach _overlays;
    private _hl = _d getVariable ["binv_pickHl", controlNull];
    if (!isNull _hl) then {ctrlDelete _hl};
    _d setVariable ["binv_overlays", nil];
    _d setVariable ["binv_pick", nil];
    _d setVariable ["binv_pickHl", nil];
    _status ctrlSetText "";
    [_d] call betterest_inv_main_fnc_acreButtons;
};
if (_action == "arm") exitWith {
    if (_overlays isNotEqualTo [] || {!isNil {_d getVariable "binv_drag"}} || {!isNull (_d getVariable ["binv_modal", controlNull])}) exitWith {};
    [_d, true] call betterest_inv_main_fnc_acreButtons;
    // Alt mode places invisible hit-catchers over the native lists so visuals stay 100% identical.
    {
        private _list = _d displayCtrl _x;
        if !(ctrlShown _list) then {continue};
        private _obj = _boxes select _forEachIndex;
        private _catcher = _d ctrlCreate ["BinvScrim", -1];
        _catcher ctrlSetPosition ctrlPosition _list;
        _catcher ctrlCommit 0;
        _catcher setVariable ["binv_from", [_forEachIndex, _obj, _list]];
        _catcher ctrlAddEventHandler ["MouseButtonDown", {
            params ["_c", "_button", "", "_my"];
            private _d = ctrlParent _c;
            if (_button == 1) exitWith {[_d, "disarm"] call betterest_inv_main_fnc_transfer; true};
            if (_button == 0) exitWith {
                (_c getVariable "binv_from") params ["_from", "_obj", "_list"];
                if (isNull _list) exitWith {true};
                (ctrlPosition _list) params ["_lx", "_ly", "_lw", "_lh"];
                private _dy = safeZoneH / 1080;
                private _grid = ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25);
                private _rowH = (1.6 * _grid) min (39 * _dy);
                private _contentH = (lbSize _list) * _rowH;
                private _offset = if (_contentH > _lh) then {((ctrlScrollValues _list) param [0, 0]) * (_contentH - _lh)} else {0};
                private _row = floor ((_my - _ly + _offset) / _rowH);
                if (_row >= 0 && {_row < lbSize _list}) then {
                    private _class = _list lbData _row;
                    private _ammo = -1;
                    if (!isNull _obj && {isClass (configFile >> "CfgMagazines" >> _class)}) then {
                        _ammo = [_list, _row, magazinesAmmoCargo _obj] call betterest_inv_main_fnc_rounds;
                    };
                    _d setVariable ["binv_pick", [_from, _obj, _class, _ammo]];
                    private _hl = _d getVariable ["binv_pickHl", controlNull];
                    if (isNull _hl) then {
                        _hl = _d ctrlCreate ["RscText", -1];
                        _hl ctrlSetBackgroundColor [BINV_ACCENT, 0.22];
                        _hl ctrlEnable false;
                        _d setVariable ["binv_pickHl", _hl];
                    };
                    private _yTop = (_ly + _row * _rowH - _offset) max _ly;
                    private _yBot = (_ly + (_row + 1) * _rowH - _offset) min (_ly + _lh);
                    _hl ctrlSetPosition [_lx, _yTop, _lw, (_yBot - _yTop) max 0];
                    _hl ctrlCommit 0;
                    _hl ctrlShow true;
                };
                true
            };
            false
        }];
        _catcher ctrlAddEventHandler ["MouseButtonUp", {
            params ["_c", "_button"];
            private _d = ctrlParent _c;
            if (_button == 0 && {!isNil {_d getVariable "binv_pick"}}) exitWith {
                [_d, "drop"] call betterest_inv_main_fnc_transfer;
                true
            };
            false
        }];
        _overlays pushBack _catcher;
    } forEach _ids;
    _d setVariable ["binv_overlays", _overlays];
    _status ctrlSetText "Drag a stack to choose quantity";
};
if (count _pick == 2 && {(_pick select 0) isEqualType controlNull}) then {
    _pick params ["_catcher", "_row"];
    (_catcher getVariable "binv_from") params ["_from", "_obj", "_list"];
    if (!isNull _list && {_row >= 0} && {_row < lbSize _list}) then {
        private _class = _list lbData _row;
        private _ammo = -1;
        if (!isNull _obj && {isClass (configFile >> "CfgMagazines" >> _class)}) then {
            _ammo = [_list, _row, magazinesAmmoCargo _obj] call betterest_inv_main_fnc_rounds;
        };
        _pick = [_from, _obj, _class, _ammo];
        _d setVariable ["binv_pick", _pick];
    };
};
if (_action == "drop") exitWith {
    private _to = call _fnc_target;
    [_d, "disarm"] call betterest_inv_main_fnc_transfer;
    if (_to < 0 || {count _pick != 4}) exitWith {};
    _pick params ["_from", "_source", "_class", "_ammo"];
    private _target = _boxes select _to;
    if (_to == _from || {_source isNotEqualTo (_boxes select _from)}) exitWith {};
    if (isMultiplayer && {!(local _source && local _target)}) exitWith {hintSilent "Use native drag for remote cargo"};
    private _args = [_source, _target, _class, _ammo, _to];
    private _limits = _args call betterest_inv_main_fnc_capacity;
    if (_limits select 2 < 1) exitWith {hintSilent "No space or unsupported stack"};
    [_d, _pick, _to, _args, _limits] call betterest_inv_main_fnc_quantity;
};
if (!isGameFocused && {_overlays isNotEqualTo []}) exitWith {
    [_d, "disarm"] call betterest_inv_main_fnc_transfer;
    0
};
private _request = _d getVariable ["binv_request", []];
private _drag = if (count _pick == 4) then {_pick} else {_d getVariable ["binv_drag", []]};
private _last = _d getVariable ["binv_bar", controlNull];
if (!isNull _last) then {_last ctrlShow false};
if (_drag isEqualTo [] && {_request isEqualTo []}) exitWith {
    0
};
if (_request isEqualTo [] && {inputMouse 0 == 0}) exitWith {
    if (_pick isNotEqualTo []) then {[_d, "drop"] call betterest_inv_main_fnc_transfer};
    _d setVariable ["binv_drag", nil];
    0
};
private _to = -1;
private _qty = 1;
if (_request isEqualTo []) then {
    _to = call _fnc_target;
    if (inputAction "betterest_inv_stack_5" > 0) then {_qty = 5};
    if (inputAction "betterest_inv_stack_all" > 0) then {_qty = 1e6};
} else {
    _request params ["_pending", "_index", "_quantity"];
    _drag = _pending;
    _to = _index;
    _qty = _quantity;
};
_drag params ["_from", "_source", "_class", "_ammo"];
if (_to < 0 || {_to == _from}) exitWith {0};
private _target = _boxes select _to;
private _limits = [_source, _target, _class, _ammo, _to] call betterest_inv_main_fnc_capacity;
private _delta = (_qty min (_limits select 2)) * (_limits select 1);
if (_delta <= 0) exitWith {0};
private _track = _d displayCtrl ([6307, 6307, 6304, 6305, 6306] select _to);
private _start = progressPosition _track;
private _extra = (_delta / (maxLoad _target max 1)) min (1 - _start);
if (isNull _last) then {
    _last = _d ctrlCreate ["RscText", -1];
    _last ctrlSetBackgroundColor [1, 0.878, 0.678, 1];
    _last ctrlEnable false;
    _d setVariable ["binv_bar", _last];
};
(ctrlPosition _track) params ["_x0", "_y0", "_width", "_height"];
_last ctrlSetPosition [_x0 + _width * _start, _y0, _width * _extra, _height];
_last ctrlCommit 0;
_last ctrlShow true;
_delta * (parseNumber (_to >= 2) - parseNumber (_from >= 2))
