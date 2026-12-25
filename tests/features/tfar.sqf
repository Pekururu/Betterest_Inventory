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
