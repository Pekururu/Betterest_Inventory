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
