[] spawn {
    waitUntil {time > 1 && {!isNull player}};
    disableSerialization;
    player addVest "V_PlateCarrier2_rgr";
    player addBackpack "B_AssaultPack_khk";
    player addWeapon "arifle_MX_GL_F";
    player addPrimaryWeaponItem "30Rnd_65x39_caseless_mag";
    player addPrimaryWeaponItem "1Rnd_HE_Grenade_shell";
    player addWeapon "launch_NLAW_F";
    player addWeapon "hgun_P07_F";
    player addHandgunItem "16Rnd_9x21_Mag";
    player addWeapon "Binocular";
    player linkItem "ItemGPS";
    player linkItem "NVGoggles";
    private _src = "Box_NATO_Ammo_F" createVehicle (player modelToWorld [0, 1, 0]);
    clearItemCargoGlobal _src;
    clearWeaponCargoGlobal _src;
    clearMagazineCargoGlobal _src;
    clearBackpackCargoGlobal _src;
    _src addItemCargoGlobal ["ItemMap", 9];
    _src addItemCargoGlobal ["optic_Hamr", 1];
    _src addItemCargoGlobal ["G_Combat", 3];
    _src addMagazineAmmoCargo ["HandGrenade", 3, 1];
    private _mag = "30Rnd_65x39_caseless_mag";
    private _vest = vestContainer player;
    private _bag = backpackContainer player;
    _src addMagazineAmmoCargo [_mag, 8, 30];
    _vest addMagazineAmmoCargo [_mag, 3, 30];
    _vest addMagazineAmmoCargo [_mag, 1, 17];
    _vest addMagazineAmmoCargo ["1Rnd_HE_Grenade_shell", 2, 1];
    _bag addMagazineAmmoCargo [_mag, 1, 6];
    sleep 1;
    player action ["Gear", _src];
    sleep 2;
    private _d = findDisplay 602;
    private _sizes = {[640, 633, 638, 619] apply {lbSize (_d displayCtrl _x)}};
    diag_log format [
        "QOL ready=%1 boxes=%2 expected=%3 names=%4 tabs=%5 sizes=%6",
        _d getVariable ["binv_ready", false],
        _d getVariable ["binv_sources", []],
        _src,
        [9401, 9402, 9403, 9404, 9405, 9406, 9410, 9411] apply {ctrlText (_d displayCtrl _x)},
        [9420, 9421] apply {ctrlText (_d displayCtrl _x)},
        call _sizes
    ];
    diag_log format [
        "QOL ace=%1 acre=%2 slotRadioW=%3",
        isClass (configFile >> "CfgPatches" >> "ace_inventory"),
        isClass (configFile >> "CfgPatches" >> "acre_main"),
        (ctrlPosition (_d displayCtrl 6214)) select 2
    ];
    diag_log "SHOT BASE";
    sleep 3.0;

    // 3. Weapon hover, UGL exclusion, and color backup/restore
    private _start = getMousePosition;
    private _vestList = _d displayCtrl 638;
    private _magIdx638 = -1;
    for "_i" from 0 to (lbSize _vestList - 1) do {if (_vestList lbData _i == _mag) exitWith {_magIdx638 = _i}};
    private _origColor = if (_magIdx638 >= 0) then {_vestList lbColor _magIdx638} else {[]};
    (ctrlPosition (_d displayCtrl 610)) params ["_wx", "_wy", "_ww", "_wh"];
    setMousePosition [_wx + _ww / 2, _wy + _wh / 2];
    sleep 0.6;
    private _hoverColor = if (_magIdx638 >= 0) then {_vestList lbColor _magIdx638} else {[]};
    diag_log format [
        "QOL hover=%1 mag=%2 origColor=%3 hoverColor=%4",
        ctrlText (_d displayCtrl 9401),
        (_d displayCtrl 619) lbText 0,
        _origColor,
        _hoverColor
    ];
    diag_log "SHOT HOVER";
    sleep 3.0;
    setMousePosition [0.5, 0.5];
    sleep 0.5;
    private _exitColor = if (_magIdx638 >= 0) then {_vestList lbColor _magIdx638} else {[]};
    diag_log format [
        "QOL cursorExit=%1 exitColor=%2 colorRestored=%3",
        ctrlText (_d displayCtrl 9401),
        _exitColor,
        _exitColor isEqualTo _origColor
    ];

    // 4. Search & reset
    (_d displayCtrl 9412) ctrlSetText "6.5";
    sleep 0.85;
    diag_log format ["QOL search=%1", call _sizes];
    diag_log "SHOT SEARCH";
    sleep 3.0;
    (_d displayCtrl 9412) ctrlSetText "";
    sleep 0.85;
    diag_log format ["QOL reset=%1", call _sizes];

    // 5. Alt-drag transparent hit-catchers
    [_d, "arm"] call betterest_inv_main_fnc_transfer;
    private _overlays = _d getVariable ["binv_overlays", []];
    private _nativeLists = _overlays apply {(_x getVariable "binv_from") select 2};
    private _mirror = _overlays select (_overlays findIf {((_x getVariable "binv_from") select 0) == 1});
    private _nativeSrc = (_mirror getVariable "binv_from") select 2;
    diag_log format ["QOL arm=%1 nativeSizes=%2", count _overlays, _nativeLists apply {lbSize _x}];
    diag_log "SHOT ALT";
    sleep 3.0;

    private _idx = -1;
    for "_i" from 0 to (lbSize _nativeSrc - 1) do {if (_nativeSrc lbData _i == _mag) then {_idx = _i}};
    _d setVariable ["binv_pick", [_mirror, _idx]];
    private _oldMouse = getMousePosition;
    (ctrlPosition (_d displayCtrl 638)) params ["_x0", "_y0", "_w", "_h"];
    setMousePosition [_x0 + _w / 2, _y0 + _h / 2];
    [_d, "drop"] call betterest_inv_main_fnc_transfer;
    setMousePosition _oldMouse;
    private _pick = [1, _src, _mag, 30];
    private _args = [_src, _vest, _mag, 30, 3];
    private _limits = _args call betterest_inv_main_fnc_capacity;
    diag_log format ["QOL limits=%1", _limits];

    // 6. In-display quantity modal & live preview
    sleep 0.3;
    private _modal = _d getVariable ["binv_modal", controlNull];
    (_modal controlsGroupCtrl 9500) ctrlSetText "3";
    [_d] call (_d getVariable "binv_modalUpdate");
    sleep 0.3;
    private _bar = _d getVariable ["binv_bar", controlNull];
    diag_log format [
        "QOL prompt=%1 d602Open=%2 barShown=%3 cap=%4 modalWeight=%5 headerWeight=%6",
        !isNull _modal,
        !isNull findDisplay 602,
        (!isNull _bar && {ctrlShown _bar}),
        ctrlText (_modal controlsGroupCtrl 9501),
        ctrlText (_modal controlsGroupCtrl 9507),
        ctrlText (_d displayCtrl 9411)
    ];
    diag_log "SHOT MOVE";
    sleep 3.0;
    [_d] call (_d getVariable "binv_modalClose");
    sleep 0.35;
    diag_log format [
        "QOL cancel=%1 modalNull=%2 barHidden=%3",
        count magazinesAmmoCargo _src,
        isNull (_d getVariable ["binv_modal", controlNull]),
        (isNull _bar || {!(ctrlShown _bar)})
    ];
    [_d, _pick, 3, _args, _limits] call betterest_inv_main_fnc_quantity;
    sleep 0.3;
    _modal = _d getVariable ["binv_modal", controlNull];
    (_modal controlsGroupCtrl 9500) ctrlSetText "3";
    [_d] call (_d getVariable "binv_modalConfirm");
    sleep 0.55;
    diag_log format ["QOL confirm=%1 vest=%2 visible=%3", count magazinesAmmoCargo _src, magazinesAmmoCargo _vest, call _sizes];

    // 7. Edge-case exact moves
    private _args2 = [_vest, _bag, _mag, 17, 4];
    private _lim2 = _args2 call betterest_inv_main_fnc_capacity;
    private _result = (_args2 + [1, _lim2]) call betterest_inv_main_fnc_move;
    diag_log format ["QOL partial=%1 bag=%2", _result, magazinesAmmoCargo _bag];

    private _args3 = [_src, _bag, "ItemMap", -1, 4];
    private _lim3 = _args3 call betterest_inv_main_fnc_capacity;
    private _result3 = (_args3 + [4, _lim3]) call betterest_inv_main_fnc_move;
    diag_log format ["QOL items=%1 left=%2 bag=%3", _result3, getItemCargo _src, getItemCargo _bag];
    private _stale = (_args3 + [1, _lim3]) call betterest_inv_main_fnc_move;
    diag_log format ["QOL stale=%1 items=%2", _stale, getItemCargo _src];

    // 1-round magazine (HandGrenade)
    private _srcList = _d displayCtrl 640;
    private _hgRow = -1;
    for "_i" from 0 to (lbSize _srcList - 1) do {if (_srcList lbData _i == "HandGrenade") exitWith {_hgRow = _i}};
    private _hgRounds = if (_hgRow >= 0) then {[_srcList, _hgRow, magazinesAmmoCargo _src] call betterest_inv_main_fnc_rounds} else {-99};
    private _argsG = [_src, _bag, "HandGrenade", 1, 4];
    private _limG = _argsG call betterest_inv_main_fnc_capacity;
    private _resG = (_argsG + [2, _limG]) call betterest_inv_main_fnc_move;
    diag_log format ["QOL grenade row=%1 rounds=%2 limits=%3 moved=%4", _hgRow, _hgRounds, _limG, _resG];

    // CfgGlasses (G_Combat)
    private _argsGl = [_src, _bag, "G_Combat", -1, 4];
    private _limGl = _argsGl call betterest_inv_main_fnc_capacity;
    [_d, [1, _src, "G_Combat", -1], 4, _argsGl, _limGl] call betterest_inv_main_fnc_quantity;
    sleep 0.2;
    private _glModal = _d getVariable ["binv_modal", controlNull];
    private _glTexts = ((allControls _d) select {ctrlParentControlsGroup _x isEqualTo _glModal}) apply {ctrlText _x};
    diag_log format ["QOL glasses limits=%1 modalOpen=%2 modalTexts=%3", _limGl, !isNull _glModal, _glTexts];
    [_d] call (_d getVariable "binv_modalClose");
    private _resGl = (_argsGl + [2, _limGl]) call betterest_inv_main_fnc_move;
    diag_log format ["QOL glasses moved=%1 bagItems=%2", _resGl, getItemCargo _bag];

    // Transfer back to crate (_vest -> _src)
    private _argsBack = [_vest, _src, _mag, 30, 1];
    private _limBack = _argsBack call betterest_inv_main_fnc_capacity;
    private _resBack = (_argsBack + [2, _limBack]) call betterest_inv_main_fnc_move;
    diag_log format ["QOL toCrate limits=%1 moved=%2 srcMags=%3", _limBack, _resBack, count magazinesAmmoCargo _src];

    // 8. Dynamic GroundWeaponHolder discovery (reacquire while open + ground <-> backpack + empty ground open)
    _d setVariable ["binv_sources", [objNull, _src]];
    sleep 0.5;
    private _resolvedGround = (_d getVariable ["binv_sources", [objNull, objNull]]) select 0;
    private _reacquired = !isNull _d && {!isNull _resolvedGround} && {_resolvedGround isNotEqualTo _src};
    private _res1 = false;
    private _res2 = false;
    if (_reacquired) then {
        _resolvedGround addItemCargoGlobal ["ItemMap", 3];
        private _limG1 = [_resolvedGround, _bag, "ItemMap", -1, 4] call betterest_inv_main_fnc_capacity;
        _res1 = ([_resolvedGround, _bag, "ItemMap", -1, 4, 2, _limG1]) call betterest_inv_main_fnc_move;
        private _limG2 = [_bag, _resolvedGround, "ItemMap", -1, 0] call betterest_inv_main_fnc_capacity;
        _res2 = ([_bag, _resolvedGround, "ItemMap", -1, 0, 1, _limG2]) call betterest_inv_main_fnc_move;
    };
    setMousePosition _start;
    _d closeDisplay 2;
    sleep 0.6;
    private _origPos = getPosATL player;
    player setPos (player modelToWorld [8, 0, 0]);
    sleep 0.4;
    player action ["Gear", objNull];
    sleep 0.8;
    private _dEmpty = findDisplay 602;
    private _emptyGroundOpen = !isNull _dEmpty && {!isNull ((_dEmpty getVariable ["binv_sources", [objNull, objNull]]) select 0)};
    diag_log format [
        "QOL dynamicGround reacquired=%1 toFromGround=[%2,%3] emptyGroundOpen=%4",
        _reacquired,
        _res1,
        _res2,
        _emptyGroundOpen
    ];
    _dEmpty closeDisplay 2;
    sleep 0.4;

    // 9. StackMove partial conservation + fresh post-postInit unit (respawn path)
    player setPosATL _origPos;
    sleep 0.4;
    _src addMagazineAmmoCargo [_mag, 2, 17];
    _src addMagazineAmmoCargo [_mag, 2, 6];
    call { private _w = [uniformContainer player, vestContainer player, backpackContainer player]; missionNamespace setVariable ["binv_snapshot", [_w, _w apply {loadAbs _x}, _w apply {magazinesAmmoCargo _x}]]; };
    _src addMagazineAmmoCargo [_mag, -1, 17];
    _bag addMagazineAmmoCargo [_mag, 1, 17];
    [_mag, _src, player, 5] call betterest_inv_main_fnc_stackMove;
    diag_log format ["QOL nativePartial=%1 remaining=%2", magazinesAmmoCargo _bag, magazinesAmmoCargo _src];

    // Post-postInit unit switch test (verifies CAManBase class EHs & InventoryOpened on a new unit)
    private _oldPlayer = player;
    private _newUnit = (group player) createUnit ["B_Soldier_unarmed_F", _origPos, [], 0, "NONE"];
    selectPlayer _newUnit;
    sleep 0.6;
    if (alive player && {player == _newUnit && {player != _oldPlayer}}) then {
        player addVest "V_PlateCarrier2_rgr";
        player action ["Gear", _src];
        sleep 1.2;
        _d = findDisplay 602;
        private _readyAfter = _d getVariable ["binv_ready", false];
        private _rVest = vestContainer player;
        private _rBefore = {_x == "ItemMap"} count itemCargo _rVest;
        call { private _w = [uniformContainer player, vestContainer player, backpackContainer player]; missionNamespace setVariable ["binv_snapshot", [_w, _w apply {loadAbs _x}, _w apply {magazinesAmmoCargo _x}]]; };
        _src addItemCargoGlobal ["ItemMap", -1];
        _rVest addItemCargoGlobal ["ItemMap", 1];
        ["ItemMap", _src, player, 3] call betterest_inv_main_fnc_stackMove;
        private _rAfter = {_x == "ItemMap"} count itemCargo _rVest;
        diag_log format ["QOL respawn switched=true ready=%1 movedMaps=%2", _readyAfter, _rAfter - _rBefore];
        _d closeDisplay 2;
    } else {
        diag_log "QOL respawn switched=false";
    };

    // 10. TFAR compatibility checks (only when TFAR is loaded)
    if (isClass (configFile >> "CfgPatches" >> "tfar_core") || {!isNil "TFAR_fnc_haveSWRadio"}) then {
        // TFAR skips ClientInit in Singleplayer; seed minimal globals so SP can test radio checks and dialogs.
        if (isNil "TFAR_core_VehicleConfigCacheNamespace") then {
            TFAR_core_VehicleConfigCacheNamespace = false call CBA_fnc_createNamespace;
        };
        TFAR_currentUnit = player;
        TFAR_lastLoadoutChange = diag_tickTime;
        diag_log format [
            "QOL tfar fncs=[%1,%2,%3,%4] patchCore=%5 patchLegacy=%6",
            !isNil "TFAR_fnc_haveSWRadio",
            !isNil "TFAR_fnc_haveLRRadio",
            !isNil "TFAR_fnc_onSwDialogOpen",
            !isNil "TFAR_fnc_onLrDialogOpen",
            isClass (configFile >> "CfgPatches" >> "tfar_core"),
            isClass (configFile >> "CfgPatches" >> "task_force_radio")
        ];
        // No-radio state
        {
            if (_x isKindOf ["ItemRadio", configFile >> "CfgWeapons"]) then {player unlinkItem _x};
        } forEach assignedItems player;
        removeBackpack player;
        TFAR_lastLoadoutChange = diag_tickTime;
        sleep 0.5;
        player action ["Gear", _src];
        sleep 1.0;
        _d = findDisplay 602;
        diag_log format [
            "QOL tfar noRadio ctrls=%1 enabled=%2",
            [9430, 9431, 9432, 9433] apply {!isNull (_d displayCtrl _x)},
            [ctrlEnabled (_d displayCtrl 9431), ctrlEnabled (_d displayCtrl 9433)]
        ];
        _d closeDisplay 2;
        sleep 0.4;

        // SW-only state
        player linkItem "TFAR_anprc152_1";
        TFAR_lastLoadoutChange = diag_tickTime;
        sleep 0.5;
        player action ["Gear", _src];
        sleep 1.0;
        _d = findDisplay 602;
        diag_log format [
            "QOL tfar swOnly enabled=%1 haveSW=%2 haveLR=%3",
            [ctrlEnabled (_d displayCtrl 9431), ctrlEnabled (_d displayCtrl 9433)],
            call TFAR_fnc_haveSWRadio,
            call TFAR_fnc_haveLRRadio
        ];
        _d closeDisplay 2;
        sleep 0.4;

        // Multi-SW + LR state + screenshot
        player addItemToVest "TFAR_anprc152_2";
        player addBackpack "TFAR_rt1523g";
        TFAR_lastLoadoutChange = diag_tickTime;
        sleep 0.5;
        player action ["Gear", _src];
        sleep 1.0;
        _d = findDisplay 602;
        diag_log format [
            "QOL tfar both enabled=%1 haveSW=%2 haveLR=%3",
            [ctrlEnabled (_d displayCtrl 9431), ctrlEnabled (_d displayCtrl 9433)],
            call TFAR_fnc_haveSWRadio,
            call TFAR_fnc_haveLRRadio
        ];
        diag_log "SHOT TFAR";
        sleep 3.0;

        // Open SW button action (with 2 SW radios equipped!)
        private _beforeSW = allDisplays apply {ctrlIDD _x};
        ctrlSetFocus (_d displayCtrl 9431);
        ctrlActivate (_d displayCtrl 9431);
        sleep 1.2;
        diag_log format [
            "QOL tfar swClicked d602Closed=%1 newDisplays=%2",
            isNull findDisplay 602,
            (allDisplays apply {ctrlIDD _x}) - _beforeSW
        ];
        if (!isNull findDisplay 602) then {
            call compile (buttonAction (_d displayCtrl 9431));
            sleep 1.2;
            diag_log format [
                "QOL tfar swAction d602Closed=%1 newDisplays=%2",
                isNull findDisplay 602,
                (allDisplays apply {ctrlIDD _x}) - _beforeSW
            ];
        };
        {if (!(ctrlIDD _x in [0, 46])) then {_x closeDisplay 2}} forEach allDisplays;
        sleep 0.5;

        // Open LR button action
        player action ["Gear", _src];
        sleep 1.0;
        _d = findDisplay 602;
        private _beforeLR = allDisplays apply {ctrlIDD _x};
        ctrlSetFocus (_d displayCtrl 9433);
        ctrlActivate (_d displayCtrl 9433);
        sleep 1.2;
        diag_log format [
            "QOL tfar lrClicked d602Closed=%1 newDisplays=%2",
            isNull findDisplay 602,
            (allDisplays apply {ctrlIDD _x}) - _beforeLR
        ];
        if (!isNull findDisplay 602) then {
            call compile (buttonAction (_d displayCtrl 9433));
            sleep 1.2;
            diag_log format [
                "QOL tfar lrAction d602Closed=%1 newDisplays=%2",
                isNull findDisplay 602,
                (allDisplays apply {ctrlIDD _x}) - _beforeLR
            ];
        };
        {if (!(ctrlIDD _x in [0, 46])) then {_x closeDisplay 2}} forEach allDisplays;
        sleep 0.4;
    };

    // 11. ACRE2 and TRE quick-open row buttons
    if (!isNil "acre_sys_radio_fnc_isUniqueRadio" && {!isNil "acre_sys_gui_fnc_openRadio"}) then {
        player addItemToVest "ACRE_PRC152";
        sleep 2.0;
        player action ["Gear", _src];
        sleep 1.2;
        _d = findDisplay 602;
        private _pool = _d getVariable ["binv_acrePool", []];
        private _shown = _pool select {ctrlShown (_x select 0)};
        private _ids = _shown apply {(_x select 1) getVariable ["binv_radioId", ""]};
        private _tips = _shown apply {ctrlTooltip (_x select 1)};
        diag_log format ["QOL acre pool=%1 shown=%2 ids=%3 tips=%4", count _pool, count _shown, _ids, _tips];
        diag_log "SHOT ACRE";
        sleep 3.0;

        [_d, "arm"] call betterest_inv_main_fnc_transfer;
        private _shownArmed = {ctrlShown (_x select 0)} count (_d getVariable ["binv_acrePool", []]);
        [_d, "disarm"] call betterest_inv_main_fnc_transfer;
        private _shownDisarm = {ctrlShown (_x select 0)} count (_d getVariable ["binv_acrePool", []]);
        diag_log format ["QOL acre armHide=%1 disarmShow=%2", _shownArmed, _shownDisarm];

        if (_ids isNotEqualTo []) then {
            private _targetRadio = _ids select 0;
            private _beforeACRE = allDisplays apply {ctrlIDD _x};
            (findDisplay 602) closeDisplay 2;
            private _until = diag_tickTime + 3;
            waitUntil {isNull findDisplay 602 || {diag_tickTime > _until}};
            [_targetRadio] call acre_sys_gui_fnc_openRadio;
            sleep 1.0;
            diag_log format [
                "QOL acre openRadio=%1 d602Closed=%2 dialogVar=%3 newDisplays=%4",
                _targetRadio,
                isNull findDisplay 602,
                missionNamespace getVariable ["tre_sys_radio_currentRadioDialog", missionNamespace getVariable ["acre_sys_radio_currentRadioDialog", ""]],
                (allDisplays apply {ctrlIDD _x}) - _beforeACRE
            ];
            {if (!(ctrlIDD _x in [0, 46])) then {_x closeDisplay 2}} forEach allDisplays;
            sleep 0.4;
        };
    };

    // 12. Repack Magazines context menu registration & exact round conservation
    private _magOpts = ["#Magazine"] call CBA_fnc_getItemContextMenuOptionIDs;
    private _repackRegistered = false;
    {
        if ((_x select 0) == "#Magazine" && {"betterest_inv_repack" in (_x select 1)}) exitWith {_repackRegistered = true};
    } forEach _magOpts;
    private _repackMag = "30Rnd_65x39_caseless_mag";
    private _rpVest = vestContainer player;
    private _rpBag = backpackContainer player;
    if (isNull _rpVest) then {player addVest "V_PlateCarrier2_rgr"; _rpVest = vestContainer player};
    if (isNull _rpBag) then {player addBackpack "B_AssaultPack_khk"; _rpBag = backpackContainer player};
    clearMagazineCargoGlobal _rpVest;
    clearMagazineCargoGlobal _rpBag;
    _rpVest addMagazineAmmoCargo [_repackMag, 1, 17];
    _rpVest addMagazineAmmoCargo [_repackMag, 1, 10];
    _rpBag addMagazineAmmoCargo [_repackMag, 1, 6];
    private _rpBeforeCan = [player, _repackMag] call betterest_inv_main_fnc_canRepack;
    private _rpBeforeRounds = 0;
    {
        {_rpBeforeRounds = _rpBeforeRounds + (_x select 1)} forEach ((magazinesAmmoCargo _x) select {(_x select 0) == _repackMag});
    } forEach [_rpVest, _rpBag];
    private _rpResult = [player, _repackMag] call betterest_inv_main_fnc_repack;
    private _rpAfterMags = [];
    {
        {_rpAfterMags pushBack (_x select 1)} forEach ((magazinesAmmoCargo _x) select {(_x select 0) == _repackMag});
    } forEach [_rpVest, _rpBag];
    _rpAfterMags sort false;
    private _rpAfterRounds = 0;
    {_rpAfterRounds = _rpAfterRounds + _x} forEach _rpAfterMags;
    private _rpAfterCan = [player, _repackMag] call betterest_inv_main_fnc_canRepack;
    diag_log format [
        "QOL repack aceRepack=%1 menuRegistered=%2 beforeCan=%3 ok=%4 rounds=%5->%6 mags=%7 afterCan=%8",
        isClass (configFile >> "CfgPatches" >> "ace_magazinerepack"),
        _repackRegistered,
        _rpBeforeCan,
        _rpResult,
        _rpBeforeRounds,
        _rpAfterRounds,
        _rpAfterMags,
        _rpAfterCan
    ];

    diag_log "BI_TEST DONE";
};
