/* -----------------------------------------------------------------------------
	Script: settings.sqf

	Description:
		Exercise settings behavior in the inventory.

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
	// 13. Settings menu: swap, transparency and palette apply through the menu, then reopen it
	private _settingsBefore = ["betterest_inv_swapWeapons", "betterest_inv_transparency", "betterest_inv_palette", "betterest_inv_weightWarning", "betterest_inv_pounds"] apply {[_x, missionNamespace getVariable _x]};
	{["betterest_inv_" + (_x select 0), _x select 1] call CBA_settings_fnc_set} forEach [["swapWeapons", false], ["transparency", 0], ["palette", 0], ["weightWarning", true], ["pounds", false]];
	private _settingsDisplay = [0] call _setLayout;
	private _fnc_x = {params ["_d", "_idc"]; (ctrlPosition (_d displayCtrl _idc)) select 0};
	diag_log format ["QOL swap off=%1", ([_settingsDisplay, 611] call _fnc_x) < ([_settingsDisplay, 612] call _fnc_x)];
	[_settingsDisplay] call betterest_inv_main_fnc_settings;
	private _pending = _settingsDisplay getVariable "binv_pending";
	_pending set [1, true];
	_pending set [2, 0.5];
	_pending set [3, 2];
	_pending set [4, (binv_presets select 2) select [1, 3]];
	_pending set [5, false];
	_pending set [6, true];
	[_settingsDisplay] call (_settingsDisplay getVariable "binv_settingsDraw");
	[_settingsDisplay] call (_settingsDisplay getVariable "binv_modalConfirm");
	private _settingsUntil = diag_tickTime + 6;
	waitUntil {(!isNull findDisplay 602 && {!isNull ((findDisplay 602) getVariable ["binv_modal", controlNull])} && {findDisplay 602 isNotEqualTo _settingsDisplay}) || {diag_tickTime > _settingsUntil}};
	_settingsDisplay = findDisplay 602;
	diag_log format ["QOL settings reopened=%1", !isNull (_settingsDisplay getVariable ["binv_modal", controlNull])];
	diag_log format ["QOL swap on=%1", ([_settingsDisplay, 611] call _fnc_x) > ([_settingsDisplay, 612] call _fnc_x)];
	diag_log format ["QOL settings saved=%1", [betterest_inv_swapWeapons, betterest_inv_transparency, betterest_inv_palette, betterest_inv_weightWarning, betterest_inv_pounds] isEqualTo [true, 0.5, 2, false, true]];
	private _accent = ctrlTextColor (_settingsDisplay displayCtrl 9415);
	diag_log format ["QOL palette=%1", (_accent select [0, 3]) vectorDistance (binv_palette select 4) < 0.01];
	diag_log "SHOT SETTINGS";
	sleep 3.0;
	{[_x select 0, _x select 1, 0, "client", true] call CBA_settings_fnc_set} forEach _settingsBefore;
	_settingsDisplay closeDisplay 2;
