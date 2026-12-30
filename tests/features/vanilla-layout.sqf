/* -----------------------------------------------------------------------------
	Script: vanilla-layout.sqf

	Description:
		Compare visible lists across the three layouts.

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
	// 12. Layouts: Vanilla shows one container with search badges, AIO and Betterest show all three
	private _setLayout = {
		params ["_value"];
		if (!isNull findDisplay 602) then {(findDisplay 602) closeDisplay 2; sleep 1};
		["betterest_inv_layout", _value] call CBA_settings_fnc_set;
		player action ["Gear", objNull];
		private _until = diag_tickTime + 6;
		waitUntil {(findDisplay 602) getVariable ["binv_ready", false] || {diag_tickTime > _until}};
		sleep 1.5;
		findDisplay 602
	};
	private _fnc_shown = {
		params ["_d"];
		[633, 638, 619] apply {ctrlShown (_d displayCtrl _x)}
	};
	private _layoutBefore = betterest_inv_layout;
	clearAllItemsFromBackpack player;
	if (backpack player == "") then {player addBackpack "B_AssaultPack_khk"};
	if (vest player == "") then {player addVest "V_PlateCarrier2_rgr"};
	(backpackContainer player) addMagazineAmmoCargo ["30Rnd_65x39_caseless_mag", 1, 6];
	private _layoutDisplay = [1] call _setLayout;
	[_layoutDisplay, 1] call betterest_inv_main_fnc_showLists;
	diag_log format ["QOL vanilla one=%1", (([_layoutDisplay] call _fnc_shown) isEqualTo [false, true, false])];
	(_layoutDisplay displayCtrl 9412) ctrlSetText "6.5";
	sleep 1;
	diag_log format [
		"QOL vanilla badge=%1 text=%2",
		ctrlShown (_layoutDisplay displayCtrl 9446),
		ctrlText (_layoutDisplay displayCtrl 9446)
	];
	// Closed tabs show whether a dragged item fits, then reset because no mouse button is held.
	[_layoutDisplay, _layoutDisplay displayCtrl 638, "ItemMap"] call betterest_inv_main_fnc_dragFeedback;
	private _tinted = [9435, 9436, 9437] apply {(_layoutDisplay displayCtrl _x) getVariable ["binv_tinted", false]};
	sleep 0.5;
	diag_log format ["QOL vanilla tint=%1 reset=%2", _tinted, [9435, 9436, 9437] apply {(_layoutDisplay displayCtrl _x) getVariable ["binv_tinted", false]}];
	// Alt catchers follow a tab change made while Alt is held.
	[_layoutDisplay, "arm"] call betterest_inv_main_fnc_transfer;
	[_layoutDisplay, 2] call betterest_inv_main_fnc_showLists;
	sleep 0.5;
	private _armed = (_layoutDisplay getVariable ["binv_overlays", []]) apply {(_x getVariable "binv_from") select 0};
	diag_log format ["QOL alt follows tab=%1 armed=%2", 4 in _armed && {!(3 in _armed)}, _armed];
	[_layoutDisplay, "disarm"] call betterest_inv_main_fnc_transfer;
	[_layoutDisplay, 1] call betterest_inv_main_fnc_showLists;
	diag_log "SHOT VANILLA";
	sleep 3.0;
	_layoutDisplay = [2] call _setLayout;
	diag_log format ["QOL aio all=%1", (([_layoutDisplay] call _fnc_shown) isEqualTo [true, true, true])];
	diag_log "SHOT AIO";
	sleep 3.0;
	_layoutDisplay = [0] call _setLayout;
	diag_log format ["QOL betterest all=%1", (([_layoutDisplay] call _fnc_shown) isEqualTo [true, true, true])];
	["betterest_inv_layout", _layoutBefore] call CBA_settings_fnc_set;
	_layoutDisplay closeDisplay 2;
