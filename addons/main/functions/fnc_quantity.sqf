#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

disableSerialization;
params ["_d", "_pick", "_to", "_args", "_limits"];
if (isNull _d) exitWith {};
_pick params ["_from", "_source", "_class", "_ammo"];

if (!isNull (_d getVariable ["binv_modal", controlNull])) then {
    [_d] call (_d getVariable ["binv_modalClose", {}]);
};
[_d, true] call betterest_inv_main_fnc_acreButtons;

private _dx = (safeZoneW min (safeZoneH * 4 / 3)) / 1920;
private _dy = safeZoneH / 1080;
private _cx = safeZoneX + safeZoneW / 2;
private _cy = safeZoneY + safeZoneH / 2;

private _scrim = _d ctrlCreate ["BinvScrim", -1];
_scrim ctrlSetPosition [safeZoneX, safeZoneY, safeZoneW, safeZoneH];
_scrim ctrlCommit 0;
_scrim ctrlAddEventHandler ["ButtonClick", {
    private _d = ctrlParent (_this select 0);
    [_d] call (_d getVariable ["binv_modalClose", {}]);
}];

private _group = _d ctrlCreate ["RscControlsGroupNoScrollbars", -1];
_group ctrlSetPosition [_cx - 170 * _dx, _cy - 118 * _dy, 340 * _dx, 236 * _dy];
_group ctrlCommit 0;

private _make = {
    params ["_type", "_id", "_text", "_x0", "_y0", "_w", "_h"];
    private _c = _d ctrlCreate [_type, _id, _group];
    _c ctrlSetPosition [_x0 * _dx, _y0 * _dy, _w * _dx, _h * _dy];
    _c ctrlCommit 0;
    _c ctrlSetText _text;
    _c
};

private _border = ["RscText", -1, "", 0, 0, 340, 236] call _make;
_border ctrlSetBackgroundColor [BINV_EDGE, 1];
private _bg = ["RscText", -1, "", 1, 1, 338, 234] call _make;
_bg ctrlSetBackgroundColor [BINV_MAIN, 0.98];

private _tabNames = [
    ctrlText (_d displayCtrl 9420),
    ctrlText (_d displayCtrl 9421),
    "Uniform",
    "Vest",
    "Backpack"
];
private _fromName = _tabNames select _from;
if (_fromName == "") then {_fromName = ["Ground", "Container", "Uniform", "Vest", "Backpack"] select _from};
private _toName = _tabNames select _to;
if (_toName == "") then {_toName = ["Ground", "Container", "Uniform", "Vest", "Backpack"] select _to};

private _title = ["BinvLabel", -1, format ["%1  >  %2", _fromName, _toName], 14, 8, 312, 24] call _make;
_title ctrlSetTextColor [BINV_ACCENT, 1];

private _root = switch (true) do {
    case (_ammo >= 0): {"CfgMagazines"};
    case (isClass (configFile >> "CfgWeapons" >> _class)): {"CfgWeapons"};
    case (isClass (configFile >> "CfgGlasses" >> _class)): {"CfgGlasses"};
    default {"CfgWeapons"};
};
private _name = getText (configFile >> _root >> _class >> "displayName");
if (_name == "") then {_name = _class};
if (_ammo >= 0) then {
    private _cap = getNumber (configFile >> _root >> _class >> "count");
    if (_ammo < _cap) then {_name = format ["%1  [%2/%3]", _name, _ammo, _cap]};
};

private _nameLabel = ["BinvLabel", -1, _name, 14, 34, 312, 25] call _make;
_nameLabel ctrlSetTooltip _name;
private _maxNameW = 312 * _dx;
if (ctrlTextWidth _nameLabel > _maxNameW) then {
    private _cut = count _name;
    while {_cut > 1 && {ctrlTextWidth _nameLabel > _maxNameW}} do {
        _cut = _cut - 1;
        _nameLabel ctrlSetText ((_name select [0, _cut]) + "...");
    };
};

private _edit = ["BinvEdit", 9500, "1", 64, 70, 88, 36] call _make;
["BinvLabel", -1, format ["of %1", _limits select 0], 208, 70, 72, 36] call _make;
["BinvLabel", 9501, "", 14, 112, 312, 28] call _make;
["BinvLabel", 9507, "", 14, 142, 312, 28] call _make;

{
    _x params ["_id", "_text", "_left", "_width"];
    private _btn = ["BinvButton", _id, _text, _left, 70, _width, 36] call _make;
    _btn ctrlAddEventHandler ["ButtonClick", {
        params ["_btn"];
        private _d = ctrlParent _btn;
        private _group = _d getVariable ["binv_modal", controlNull];
        if (isNull _group) exitWith {};
        private _max = ((_d getVariable "binv_modalArgs") select 4) select 2;
        private _edit = _group controlsGroupCtrl 9500;
        private _n = floor parseNumber ctrlText _edit;
        _n = switch (ctrlIDC _btn) do {
            case 9502: {_n - 1};
            case 9503: {_n + 1};
            default {_max};
        };
        _edit ctrlSetText str ((_n max 1) min _max);
        [_d] call (_d getVariable "binv_modalUpdate");
    }];
} forEach [[9502, "-", 16, 40], [9503, "+", 160, 40], [9504, "Max", 275, 49]];

private _cancel = ["BinvButton", 9505, "Cancel", 16, 184, 140, 36] call _make;
private _ok = ["BinvAccentButton", 9506, "Move", 164, 184, 160, 36] call _make;
_cancel ctrlAddEventHandler ["ButtonClick", {
    private _d = ctrlParent (_this select 0);
    [_d] call (_d getVariable ["binv_modalClose", {}]);
}];

_d setVariable ["binv_modal", _group];
_d setVariable ["binv_modalCtrls", [_scrim, _group]];
_d setVariable ["binv_modalArgs", [_d, _pick, _to, _args, _limits]];
_d setVariable ["binv_modalBusy", false];

_d setVariable ["binv_modalClose", {
    params ["_d"];
    if (isNull _d) exitWith {};
    {ctrlDelete _x} forEach (_d getVariable ["binv_modalCtrls", []]);
    _d setVariable ["binv_modal", nil];
    _d setVariable ["binv_modalCtrls", nil];
    _d setVariable ["binv_modalArgs", nil];
    _d setVariable ["binv_modalBusy", nil];
    _d setVariable ["binv_request", nil];
    private _bar = _d getVariable ["binv_bar", controlNull];
    if (!isNull _bar) then {_bar ctrlShow false};
    _d setVariable ["binv_nextRows", 0];
    [] call betterest_inv_main_fnc_keepVisible;
    [_d] call betterest_inv_main_fnc_acreButtons;
}];

_d setVariable ["binv_modalUpdate", {
    params ["_d"];
    private _group = _d getVariable ["binv_modal", controlNull];
    if (isNull _group) exitWith {false};
    (_d getVariable "binv_modalArgs") params ["_disp", "_pick", "_to", "_args", "_limits"];
    private _s = ctrlText (_group controlsGroupCtrl 9500);
    private _n = parseNumber _s;
    private _valid = count _s <= 6 && {_n >= 1} && {_n <= (_limits select 2)} && {str floor _n == _s};
    (_group controlsGroupCtrl 9506) ctrlEnable _valid;
    private _obj = _args select 1;
    private _pct = (loadAbs _obj + (_limits select 1) * _n) / (maxLoad _obj max 1);
    (_group controlsGroupCtrl 9501) ctrlSetText (if (_valid) then {
        format ["Capacity   %1%2  >  %3%2", round (100 * load _obj), "%", round (100 * _pct)]
    } else {
        format ["Enter 1 to %1", _limits select 2]
    });
    private _mass = _disp getVariable ["binv_mass", loadAbs player];
    private _delta = (parseNumber (_to >= 2) - parseNumber ((_pick select 0) >= 2)) * (_limits select 1) * _n;
    private _fromKg = (_mass / 22.046) toFixed 2;
    private _toKg = ((_mass + _delta) / 22.046) toFixed 2;
    private _toLb = ((_mass + _delta) / 10) toFixed 2;
    (_group controlsGroupCtrl 9507) ctrlSetText (if (_valid) then {
        format ["Weight    %1 kg  >  %2 kg  (%3 lb)", _fromKg, _toKg, _toLb]
    } else {
        ""
    });
    _disp setVariable ["binv_request", if (_valid) then {[_pick, _to, _n]} else {[]}];
    [_disp, "preview"] call betterest_inv_main_fnc_transfer;
    if (_valid) then {
        (_disp displayCtrl 9411) ctrlSetText format ["%1%2 kg    %3 lb", ["", ">  "] select (_delta != 0), _toKg, _toLb];
    };
    _valid
}];

_d setVariable ["binv_modalConfirm", {
    params ["_d"];
    if (isNull _d || {_d getVariable ["binv_modalBusy", false]}) exitWith {};
    if !([_d] call (_d getVariable "binv_modalUpdate")) exitWith {};
    (_d getVariable "binv_modalArgs") params ["_disp", "_pick", "_to", "_args", "_limits"];
    _d setVariable ["binv_modalBusy", true];
    private _boxes = (_disp getVariable ["binv_sources", [objNull, objNull]]) + [uniformContainer player, vestContainer player, backpackContainer player];
    private _n = (_disp getVariable "binv_request") select 2;
    private _valid = !isNull _disp && {_disp isEqualTo findDisplay 602} && {(_boxes select (_pick select 0)) == (_args select 0)} && {(_boxes select _to) == (_args select 1)};
    {
        if (_x < 2) then {
            private _box = _boxes select _x;
            if (isNull _box || {player distance _box > 8 && {vehicle player != _box}} || {locked _box in [2, 3] && {vehicle player != _box}}) then {_valid = false};
        };
    } forEach [_pick select 0, _to];
    if (!_valid || {!((_args + [_n, _limits]) call betterest_inv_main_fnc_move)}) then {
        hintSilent "Transfer stopped. Check container contents and space.";
    };
    [_d] call (_d getVariable "binv_modalClose");
}];

_edit ctrlAddEventHandler ["KeyUp", {
    private _d = ctrlParent (_this select 0);
    [_d] call (_d getVariable ["binv_modalUpdate", {}]);
}];
_ok ctrlAddEventHandler ["ButtonClick", {
    private _d = ctrlParent (_this select 0);
    [_d] call (_d getVariable ["binv_modalConfirm", {}]);
}];

[_d] call (_d getVariable "binv_modalUpdate");
ctrlSetFocus _edit;
_edit ctrlSetTextSelection [0, 1];
