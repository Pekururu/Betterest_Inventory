    private _compat=compatibleMagazines primaryWeapon player;
    private _spare=0;
    private _stacks=0;
    {
        {if ((_x select 0) in _compat) then {
            _spare=_spare+(_x select 1);
            _stacks=_stacks+1;
        }} forEach magazinesAmmoCargo _x;
    } forEach [uniformContainer player,_vest,_bag];
    private _loaded=((getUnitLoadout player) select 0 select 4) select 1;
    diag_log format ["PROBE loaded=%1 spare=%2 spareMags=%3",_loaded,_spare,_stacks];
    private _summary=_d ctrlCreate ["RscText",-1];
    private _slotPos=ctrlPosition (_d displayCtrl 610);
    _summary ctrlSetPosition [_slotPos select 0,(_slotPos select 1)-0.055,0.65,0.05];
    _summary ctrlSetBackgroundColor [0.125,0.14,0.15,1];
    _summary ctrlSetTextColor [1,0.71,0.28,1];
    _summary ctrlSetText format ["MX  |  %1 loaded  +  %2 spare  =  %3",_loaded,_spare,_loaded+_spare];
    _summary ctrlCommit 0;
    {
        _x params ["_id","_obj"];
        private _lb=_d displayCtrl _id;
        private _cargo=magazinesAmmoCargo _obj;
        private _old=createHashMap;
        for "_i" from 0 to (lbSize _lb - 1) do {
            private _class=_lb lbData _i;
            _old set [_lb lbValue _i,_lb lbTextRight _i];
            private _sortKey="99999";
            if (_class in _compat) then {
                private _limit=getNumber (configFile >> "CfgMagazines" >> _class >> "count");
                private _tip=(_lb lbTooltip _i) splitString " <>:;";
                private _candidates=(_cargo select {(_x select 0)==_class}) apply {_x select 1};
                private _matches=(_candidates arrayIntersect _candidates) select {format ["%1/%2",_x,_limit] in _tip};
                if (count _matches == 1) then {
                    private _n=_matches select 0;
                    _lb lbSetText [_i,format ["%1   [%2/%3]",_lb lbText _i,_n,_limit]];
                    _sortKey=str (10000+_n);
                };
                _lb lbSetColor [_i,[1,0.71,0.28,1]];
            };
            _lb lbSetTextRight [_i,_sortKey];
        };
        _lb lbSortBy ["TEXT",false,false,true];
        for "_i" from 0 to (lbSize _lb - 1) do {
            _lb lbSetTextRight [_i,_old get (_lb lbValue _i)];
        };
        ["ammoSorted",_id] call _dump;
    } forEach [[640,_src],[638,_vest],[619,_bag]];
    diag_log "BI_TEST CAPTURE";
    sleep 3;
    {["afterWait",_x] call _dump} forEach [640,638,619];
    _d closeDisplay 2;
    sleep 0.25;
    diag_log format ["PROBE unchanged=%1",_check isEqualTo [getItemCargo _src,magazinesAmmoCargo _src,magazinesAmmoCargo _bag]];
    diag_log "BI_TEST DONE";
