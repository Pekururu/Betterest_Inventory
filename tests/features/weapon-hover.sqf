/* -----------------------------------------------------------------------------
	Script: weapon-hover.sqf

	Description:
		Check weapon hover and compatibility highlighting.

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
