#include "script_component.hpp"

if ((_this param [0, objNull]) isNotEqualTo player) exitWith {};

binv_openCount = (missionNamespace getVariable ["binv_openCount", 0]) + 1;
[_this, binv_openCount] spawn {
    disableSerialization;
    params ["_event", "_count"];
    _event params ["_unit", "_container", ["_secondContainer", objNull]];
    private _deadline = diag_tickTime + 3;
    // Skip a previous inventory that is still closing. Only the latest opening may claim the display.
    waitUntil {
        _count != binv_openCount
        || {diag_tickTime > _deadline}
        || {!isNull findDisplay 602 && {!((findDisplay 602) getVariable ["binv_ready", false])}}
    };
    private _display = findDisplay 602;
    if (_count != binv_openCount || {isNull _display} || {_display getVariable ["binv_ready", false]}) exitWith {};
    _display setVariable ["binv_ready", true];
    _display setVariable ["binv_vanilla", betterest_inv_layout == 1];
    _display setVariable ["binv_aio", betterest_inv_layout == 2];

    private _isGround = _container isKindOf "GroundWeaponHolder"
        || {_container isKindOf "WeaponHolder"}
        || {_container isKindOf "WeaponHolderSimulated"};
    private _ground = [_secondContainer, _container] select _isGround;
    private _cargo = [_container, _secondContainer] select _isGround;
    _display setVariable ["binv_sources", [_ground, _cargo]];

    [_display] call betterest_inv_main_fnc_setup;
    [] call betterest_inv_main_fnc_keepVisible;
    [] call betterest_inv_main_fnc_tfarButtons;

    if (diag_tickTime < missionNamespace getVariable ["binv_reopenSettings", 0]) then {
        binv_reopenSettings = 0;
        [_display] call betterest_inv_main_fnc_settings;
    };

    // Soft-compat: Dual Weapons / secondary_weapons buttons swap player loadout and hide worn lists.
    if (isClass (configFile >> "CfgPatches" >> "secondary_weapons")) then {
        {
            _x params ["_idc", "_fn"];
            [_display, _idc, _fn] spawn {
                disableSerialization;
                params ["_display", "_idc", "_fn"];
                waitUntil {isNull _display || {!isNull (_display displayCtrl _idc)}};
                if (isNull _display) exitWith {};
                buttonSetAction [_idc, format [
                    "(primaryWeapon player) spawn %1; [] spawn { waitUntil {isNull findDisplay 602 || {!(ctrlVisible 633) || {!(ctrlVisible 638)} || {!(ctrlVisible 619)}}}; if (!isNull findDisplay 602) then {[] call betterest_inv_main_fnc_keepVisible}; };",
                    _fn
                ]];
            };
        } forEach [
            [1337, "SecondaryWeapons_events_swapSecondaryWeapon"],
            [6969, "SecondaryWeapons_events_addSecondaryWeapon"]
        ];
    };
};
