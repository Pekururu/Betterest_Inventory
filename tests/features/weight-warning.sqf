    // 14. Weight warning: levels, unit, drag projection, Alt hint and the off switch
    private _weightNames = ["betterest_inv_weightWarning", "betterest_inv_weightHeavy", "betterest_inv_weightOverloaded"];
    private _weightBefore = (_weightNames + ["betterest_inv_pounds"]) apply {[_x, missionNamespace getVariable _x]};
    private _fnc_limits = {{[_weightNames select _forEachIndex, _x] call CBA_settings_fnc_set} forEach _this; sleep 0.5};
    {
        ["betterest_inv_pounds", false] call CBA_settings_fnc_set;
        [true, 1, 1] call _fnc_limits;
        private _weightDisplay = [_x] call _setLayout;
        // The level is whatever stands before the number.
        private _fnc_label = {
            private _text = ctrlText (_weightDisplay displayCtrl 9411);
            ["", "Heavy", "Overloaded"] select ((["Heavy    ", "Overloaded    "] findIf {_text find _x == 0}) + 1)
        };
        private _fnc_state = {
            [call _fnc_label] + ([9411, 6308] apply {(ctrlTextColor (_weightDisplay displayCtrl _x)) apply {round (_x * 100)}})
        };
        private _load = progressPosition (_weightDisplay displayCtrl 6308);
        private _normal = call _fnc_state;
        [true, _load - 0.01, 1] call _fnc_limits;
        private _heavy = call _fnc_state;
        diag_log format ["SHOT HEAVY%1", _x];
        sleep 2;
        [true, _load - 0.02, _load - 0.01] call _fnc_limits;
        private _over = call _fnc_state;
        diag_log format ["SHOT OVER%1", _x];
        sleep 2;
        private _readout = _weightDisplay displayCtrl 9411;
        ["betterest_inv_pounds", true] call CBA_settings_fnc_set;
        sleep 0.3;
        private _pounds = ctrlText _readout;
        ["betterest_inv_pounds", false] call CBA_settings_fnc_set;
        sleep 0.3;
        private _kilos = ctrlText _readout;
        _readout ctrlSetText "Overloaded    >  188.88 kg";
        diag_log format ["QOL weight unit layout=%1 lb=%2 kg=%3 fits=%4", _x,
            _pounds == format ["Overloaded    %1 lb", (loadAbs player / 10) toFixed 2],
            _kilos == format ["Overloaded    %1 kg", (loadAbs player / 22.046) toFixed 2],
            ctrlTextWidth _readout < (ctrlPosition _readout select 2)];
        [_weightDisplay, "arm"] call betterest_inv_main_fnc_transfer;
        sleep 0.3;
        private _hint = ctrlText (_weightDisplay displayCtrl 9415);
        [_weightDisplay, "disarm"] call betterest_inv_main_fnc_transfer;
        [false, _load - 0.02, _load - 0.01] call _fnc_limits;
        private _off = call _fnc_state;
        // Three labels, the normal text and bar colors, then one shared color per level.
        diag_log format ["QOL weight layout=%1 levels=%2 colors=%3 off=%4 hint=%5", _x,
            [_normal, _heavy, _over] apply {_x select 0} isEqualTo ["", "Heavy", "Overloaded"],
            count ((_normal + _heavy + _over) arrayIntersect (_normal + _heavy + _over)) == 7,
            _off isEqualTo _normal, _hint == "Drag a stack to choose quantity"];
        // A pending transfer from the ground must warn before anything moves.
        private _loadBefore = loadAbs player;
        [true, _load + 0.005, 1] call _fnc_limits;
        private _calm = call _fnc_label;
        private _ground = "GroundWeaponHolder_Scripted" createVehicle getPosATL player;
        _ground addMagazineAmmoCargo ["30Rnd_65x39_caseless_mag", 3, 30];
        _weightDisplay setVariable ["binv_request", [[0, _ground, "30Rnd_65x39_caseless_mag", 30], 4, 3]];
        sleep 0.3;
        diag_log format ["QOL weight projected layout=%1 before=%2 during=%3 held=%4", _x, _calm == "", ctrlText (_weightDisplay displayCtrl 9411) find "Heavy    >  " == 0, loadAbs player == _loadBefore];
        _weightDisplay setVariable ["binv_request", nil];
        deleteVehicle _ground;
    } forEach [0, 1, 2];
    {[_x select 0, _x select 1] call CBA_settings_fnc_set} forEach _weightBefore;
    [_layoutBefore] call _setLayout;
