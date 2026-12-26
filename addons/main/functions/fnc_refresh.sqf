#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

params ["_d"];
private _sources = _d getVariable ["binv_sources", [objNull, objNull]];
if (isNull (_sources select 0)) then {
    private _cargo = _sources select 1;
    private _near = (nearestObjects [player, ["GroundWeaponHolder", "WeaponHolder", "WeaponHolderSimulated"], 5]) select {_x isNotEqualTo _cargo};
    if (_near isNotEqualTo []) then {
        _sources = [_near select 0, _cargo];
        _d setVariable ["binv_sources", _sources];
    };
};
private _items = [primaryWeapon player, secondaryWeapon player, handgunWeapon player, uniform player, vest player, backpack player];
private _boxes = _sources + [uniformContainer player, vestContainer player, backpackContainer player];
private _vanilla = _d getVariable ["binv_vanilla", false];
private _aio = _d getVariable ["binv_aio", false];
if (_vanilla) then {[_d] call betterest_inv_main_fnc_showLists};
if (_aio) then {[_d] call betterest_inv_main_fnc_aio};
// Alt catchers belong to the lists that were open when Alt was pressed. Rebuild them after a tab change.
if (isNil {_d getVariable "binv_pick"} && {(_d getVariable ["binv_overlays", []]) findIf {!ctrlShown ((_x getVariable "binv_from") select 2)} >= 0}) then {
    [_d, "disarm"] call betterest_inv_main_fnc_transfer;
    [_d, "arm"] call betterest_inv_main_fnc_transfer;
};

[_d] call betterest_inv_main_fnc_itemMenu;

// Prefer native tab labels when available.
{
    private _tab = _d displayCtrl _x;
    // The engine recolors the tabs itself, and a focused one is drawn above our label.
    _tab ctrlSetTextColor [0, 0, 0, 0];
    _tab ctrlSetBackgroundColor [0, 0, 0, 0];
    if (focusedCtrl _d isEqualTo _tab && {inputMouse 0 == 0}) then {ctrlSetFocus (_d displayCtrl 6554)};
    private _label = _d displayCtrl (9420 + _forEachIndex);
    private _text = ctrlText _tab;
    if (_text == "") then {
        if (_forEachIndex == 0) then {
            _text = "Ground";
        } else {
            private _cargo = _sources select 1;
            if (isNull _cargo) then {
                _text = "Container";
            } else {
                _text = if (_cargo isKindOf "CAManBase") then {
                    name _cargo
                } else {
                    getText (configOf _cargo >> "displayName")
                };
                if (_text == "") then {_text = "Container"};
            };
        };
    };
    if (_text != "" && {ctrlText _label != _text}) then {
        _label ctrlSetText _text;
        _label ctrlSetTooltip _text;
        private _maxW = (ctrlPosition _label select 2) - 0.004;
        if (ctrlTextWidth _label > _maxW) then {
            private _cut = count _text;
            while {_cut > 1 && {ctrlTextWidth _label > _maxW}} do {
                _cut = _cut - 1;
                _label ctrlSetText ((_text select [0, _cut]) + "...");
            };
        };
    };
    private _active = ctrlShown (_d displayCtrl ([632, 640] select _forEachIndex));
    _label ctrlShow (ctrlShown _tab);
    // Solid at any transparency, because it covers the native tab text.
    _label ctrlSetBackgroundColor (if (_active) then {[BINV_SLOT, 1]} else {[BINV_PANEL, 1]});
    (_d displayCtrl (9422 + _forEachIndex)) ctrlShow _active;
} forEach [6321, 6401];

private _fnc_isMoving = {
    ((_d getVariable ["binv_drag", []]) isNotEqualTo [])
    || {!isNil {_d getVariable "binv_overlays"}}
    || {!isNull (_d getVariable ["binv_modal", controlNull])}
};
private _moving = call _fnc_isMoving;
private _hover = if (_moving) then {-1} else {[_d, [610, 611, 612]] call betterest_inv_main_fnc_underCursor};
private _weapon = if (_hover >= 0) then {_items select _hover} else {""};
private _names = _d getVariable ["binv_names", []];
if (_items isNotEqualTo (_d getVariable ["binv_items", []])) then {
    _names = [];
    {
        private _root = ["CfgWeapons", "CfgVehicles"] select (_forEachIndex == 5);
        _names pushBack (if (_x == "") then {""} else {getText (configFile >> _root >> _x >> "displayName")});
    } forEach _items;
    _d setVariable ["binv_items", _items];
    _d setVariable ["binv_names", _names];
    {
        private _label = _d displayCtrl (9401 + _forEachIndex);
        _label ctrlSetText _x;
        _label ctrlSetTooltip _x;
        if (ctrlTextWidth _label > (ctrlPosition _label select 2)) then {
            private _cut = count _x;
            while {_cut > 1 && {ctrlTextWidth _label > (ctrlPosition _label select 2)}} do {
                _cut = _cut - 1;
                _label ctrlSetText ((_x select [0, _cut]) + "...");
            };
        };
    } forEach _names;
    _d setVariable ["binv_titles", [9401, 9402, 9403] apply {ctrlText (_d displayCtrl _x)}];
};
if (_weapon != (_d getVariable ["binv_weapon", ""])) then {
    _d setVariable ["binv_weapon", _weapon];
    if (_weapon == "") then {
        _d setVariable ["binv_primaryMuzzle", ""];
        _d setVariable ["binv_mags", []];
        _d setVariable ["binv_compat", []];
    } else {
        private _primaryMuzzle = (getArray (configFile >> "CfgWeapons" >> _weapon >> "muzzles")) param [0, "this"];
        private _mags = (compatibleMagazines [_weapon, _primaryMuzzle]) apply {toLower _x};
        if (_mags isEqualTo []) then {_mags = (compatibleMagazines _weapon) apply {toLower _x}};
        private _compat = ((compatibleMagazines _weapon) + compatibleItems _weapon) apply {toLower _x};
        _d setVariable ["binv_primaryMuzzle", _primaryMuzzle];
        _d setVariable ["binv_mags", _mags];
        _d setVariable ["binv_compat", _compat];
    };
    for "_i" from 0 to 2 do {
        private _title = _d displayCtrl (9401 + _i);
        _title ctrlSetText ((_d getVariable "binv_titles") select _i);
        if (_vanilla || _aio) then {_title ctrlSetTextColor (if (_i == _hover) then {[BINV_ACCENT, 1]} else {[BINV_TEXT, 1]})};
    };
    _d setVariable ["binv_nextRows", 0];
};
if (_weapon != "") then {
    private _mags = _d getVariable ["binv_mags", []];
    private _primaryMuzzle = _d getVariable ["binv_primaryMuzzle", "this"];
    private _weaponLower = toLower _weapon;
    private _muzzleLower = toLower _primaryMuzzle;
    private _rounds = 0;
    private _count = 0;
    {
        _x params ["_cls", "_ammo", "_loaded", "", "_loc"];
        if ((toLower _cls) in _mags) then {
            private _locLower = toLower _loc;
            if ((_loaded && {_locLower == _weaponLower || {_locLower == _muzzleLower}}) || {!_loaded && {_locLower in ["uniform", "vest", "backpack"]}}) then {
                _rounds = _rounds + _ammo;
                _count = _count + 1;
            };
        };
    } forEach magazinesAmmoFull player;
    private _title = _d displayCtrl (9401 + _hover);
    private _summary = format ["%1 %2   |   %3 %4", _rounds, ["rounds", "round"] select (_rounds == 1), _count, ["mags", "mag"] select (_count == 1)];
    _title ctrlSetText format ["%1   |   %2", _names select _hover, _summary];
    if (ctrlTextWidth _title > (ctrlPosition _title select 2)) then {_title ctrlSetText _summary};
};

private _edit = _d displayCtrl 9412;
private _text = toLower ctrlText _edit;
(_d displayCtrl 9414) ctrlShow (_text == "" && {(focusedCtrl _d) isNotEqualTo _edit});
(_d displayCtrl 9413) ctrlShow (_text != "");
private _query = _d getVariable ["binv_query", ""];
if (!_moving) then {
    if (_text != (_d getVariable ["binv_input", ""])) then {
        _d setVariable ["binv_input", _text];
        _d setVariable ["binv_due", diag_tickTime + 0.12];
    };
    if (_text != _query && {diag_tickTime >= (_d getVariable ["binv_due", 0])}) then {
        // A shorter query must restore rows previously hidden by lbDelete.
        if (_query != "" && {_text find _query < 0}) then {
            private _filter = _d displayCtrl 6554;
            private _was = lbCurSel _filter;
            if (_was >= 0 && {lbSize _filter > 1}) then {
                _filter lbSetCurSel (parseNumber (_was == 0));
                uiSleep 0.04;
                if (!isNull _filter) then {_filter lbSetCurSel _was};
            };
        };
        if (isNull _d) exitWith {};
        _query = _text;
        _d setVariable ["binv_query", _query];
        _d setVariable ["binv_nextRows", 0];
        _moving = call _fnc_isMoving;
    };
    if (!_moving && {!isNull _d} && {diag_tickTime >= (_d getVariable ["binv_nextRows", 0])}) then {
        [_d, _query, _d getVariable ["binv_compat", []], _boxes] call betterest_inv_main_fnc_rows;
        _d setVariable ["binv_nextRows", diag_tickTime + 0.32];
    };
};
if (isNull _d) exitWith {};
private _who = if (isStreamFriendlyUIEnabled) then {""} else {name player};
(_d displayCtrl 9410) ctrlSetText _who;
private _mass = loadAbs player;
if (isClass (configFile >> "CfgPatches" >> "ace_movement")) then {
    {_mass = _mass + (_x getVariable ["ace_movement_vLoad", 0])} forEach ([player] + (_boxes select [2, 3]));
};
_d setVariable ["binv_mass", _mass];
private _delta = [_d, "preview", _boxes] call betterest_inv_main_fnc_transfer;
// Weight warning: 0 none, 1 heavy, 2 overloaded. The native bar reads slightly above load, so follow the bar.
private _bar = _d displayCtrl 6308;
private _level = 0;
if (betterest_inv_weightWarning) then {
    private _load = ((progressPosition _bar) max (load player)) + (_mass - loadAbs player + _delta) / (maxLoad player max 1);
    _level = if (_load >= betterest_inv_weightOverloaded) then {2} else {parseNumber (_load >= betterest_inv_weightHeavy)};
};
private _weight = _d displayCtrl 9411;
_weight ctrlSetText ((["", "Heavy    ", "Overloaded    "] select _level) + (["", ">  "] select (_delta != 0)) + ([_mass + _delta] call betterest_inv_main_fnc_weightText));
_weight ctrlSetTextColor ([[BINV_TEXT, 1], [BINV_HEAVY, 1], [BINV_OVERLOADED, 1]] select _level);
_bar ctrlSetTextColor ([[BINV_ACCENT, 1], [BINV_HEAVY, 1], [BINV_OVERLOADED, 1]] select _level);
[_d] call betterest_inv_main_fnc_acreButtons;
