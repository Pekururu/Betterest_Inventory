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
