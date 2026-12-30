/* -----------------------------------------------------------------------------
	Script: transfers.sqf

	Description:
		Exercise quantity, capacity and stale transfer handling.

	Parameters:
		None

	Returns:
		None

	Examples:
		(begin example)
			Included by tests/stratis.sqf.
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
	// 5. Alt-drag transparent hit-catchers
	[_d, "arm"] call betterest_inv_main_fnc_transfer;
	private _armed = !isNil {_d getVariable "binv_overlays"};
	private _dragEsc = [_d, 1, false, false, true] call betterest_inv_main_fnc_keyDown;
	diag_log format ["QOL dragEsc=%1", _armed && _dragEsc && {isNil {_d getVariable "binv_overlays"}} && {!isNull _d}];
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
	private _beforeEsc = [magazinesAmmoCargo _src, magazinesAmmoCargo _vest];
	private _modalEsc = [_d, 1, false, false, false] call betterest_inv_main_fnc_keyDown;
	diag_log format ["QOL quantityEsc=%1", _modalEsc && {!isNull _d} && {isNil {_d getVariable "binv_request"}} && {
		_beforeEsc isEqualTo [magazinesAmmoCargo _src, magazinesAmmoCargo _vest]
	}];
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
