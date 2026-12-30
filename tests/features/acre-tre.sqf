/* -----------------------------------------------------------------------------
	Script: acre-tre.sqf

	Description:
		Check ACRE and TRE radio controls.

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
