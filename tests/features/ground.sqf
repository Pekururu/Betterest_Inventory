/* -----------------------------------------------------------------------------
	Script: ground.sqf

	Description:
		Exercise ground holder discovery and transfers.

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
	// 8. Dynamic GroundWeaponHolder discovery (reacquire while open + ground <-> backpack + empty ground open)
	_d setVariable ["binv_sources", [objNull, _src]];
	sleep 0.5;
	private _resolvedGround = (_d getVariable ["binv_sources", [objNull, objNull]]) select 0;
	private _reacquired = !isNull _d && {!isNull _resolvedGround} && {_resolvedGround isNotEqualTo _src};
	private _res1 = false;
	private _res2 = false;
	if (_reacquired) then {
		_resolvedGround addItemCargoGlobal ["ItemMap", 3];
		private _limG1 = [_resolvedGround, _bag, "ItemMap", -1, 4] call betterest_inv_main_fnc_capacity;
		_res1 = ([_resolvedGround, _bag, "ItemMap", -1, 4, 2, _limG1]) call betterest_inv_main_fnc_move;
		private _limG2 = [_bag, _resolvedGround, "ItemMap", -1, 0] call betterest_inv_main_fnc_capacity;
		_res2 = ([_bag, _resolvedGround, "ItemMap", -1, 0, 1, _limG2]) call betterest_inv_main_fnc_move;
	};
	setMousePosition _start;
	_d closeDisplay 2;
	sleep 0.6;
	private _origPos = getPosATL player;
	player setPos (player modelToWorld [8, 0, 0]);
	sleep 0.4;
	player action ["Gear", objNull];
	sleep 0.8;
	private _dEmpty = findDisplay 602;
	private _emptyGroundOpen = !isNull _dEmpty && {!isNull ((_dEmpty getVariable ["binv_sources", [objNull, objNull]]) select 0)};
	diag_log format [
		"QOL dynamicGround reacquired=%1 toFromGround=[%2,%3] emptyGroundOpen=%4",
		_reacquired,
		_res1,
		_res2,
		_emptyGroundOpen
	];
	_dEmpty closeDisplay 2;
	sleep 0.4;
