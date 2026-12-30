/* -----------------------------------------------------------------------------
	Script: repack.sqf

	Description:
		Exercise repack behavior in the inventory.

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
	private _aceRepack = isClass (configFile >> "CfgPatches" >> "ace_magazinerepack");
	private _fnc_repackState = {
		[_rpVest, _rpBag] apply {
			private _rounds = ((magazinesAmmoCargo _x) select {(_x select 0) == _repackMag}) apply {_x select 1};
			_rounds sort true;
			_rounds
		}
	};
	private _rpBeforeCan = [player, _repackMag] call betterest_inv_main_fnc_canRepack;
	private _rpResult = [player, _repackMag] call betterest_inv_main_fnc_repack;
	private _rpExpected = [[[3, 30], []], [[10, 17], [6]]] select _aceRepack;
	diag_log format ["QOL repack menu=%1 eligible=%2 result=%3 cargo=%4 repeatBlocked=%5",
		_repackRegistered isNotEqualTo _aceRepack,
		_rpBeforeCan isNotEqualTo _aceRepack,
		_rpResult isNotEqualTo _aceRepack,
		(call _fnc_repackState) isEqualTo _rpExpected,
		!([player, _repackMag] call betterest_inv_main_fnc_canRepack)];

	if (!_aceRepack) then {
		clearMagazineCargoGlobal _rpVest;
		clearMagazineCargoGlobal _rpBag;
		_rpVest addMagazineAmmoCargo [_repackMag, 1, 30];
		_rpVest addMagazineAmmoCargo [_repackMag, 1, 15];
		_rpBag addMagazineAmmoCargo [_repackMag, 1, 15];

		// Simulate a missing input after both removals and a verified insert.
		private _staleChanges = [
			[_rpVest, 15, -1], [_rpBag, 15, -1], [_rpVest, 30, 1],
			[_rpBag, 7, -1], [_rpBag, 7, 1]
		];
		private _staleResult = [player, _repackMag, _staleChanges] call betterest_inv_main_fnc_commitRepack;
		diag_log format ["QOL repack rollback=%1", !_staleResult && {(call _fnc_repackState) isEqualTo [[15, 30], [15]]}];

		private _exact = [player, _repackMag] call betterest_inv_main_fnc_repack;
		private _repeat = [player, _repackMag] call betterest_inv_main_fnc_repack;
		diag_log format ["QOL repack exact=%1", _exact && !_repeat && {(call _fnc_repackState) isEqualTo [[30, 30], []]}];
	};
