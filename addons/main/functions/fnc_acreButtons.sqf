/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_acreButtons

	Description:
		Align ACRE radio buttons with visible inventory rows.

	Parameters:
		0: Inventory display <DISPLAY>
		1: Hide only <BOOLEAN>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602, false] call betterest_inv_main_fnc_acreButtons;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

disableSerialization;
params [
	["_d", displayNull, [displayNull]],
	["_hideOnly", false, [false]]
];
if (isNull _d || {isNil "acre_sys_radio_fnc_isUniqueRadio"} || {isNil "acre_sys_gui_fnc_openRadio"}) exitWith {};

private _pool = _d getVariable ["binv_acrePool", []];
private _moving = _hideOnly
	|| {(_d getVariable ["binv_drag", []]) isNotEqualTo []}
	|| {!isNil {_d getVariable "binv_overlays"}}
	|| {!isNull (_d getVariable ["binv_modal", controlNull])};

if (_moving) exitWith {
	{(_x select 0) ctrlShow false} forEach _pool;
};

private _dx = (safeZoneW min (safeZoneH * 4 / 3)) / 1920;
private _dy = safeZoneH / 1080;
private _grid = ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25);
private _rowH = (1.6 * _grid) min (39 * _dy);
private _btnW = 42 * _dx;
private _btnH = 22 * _dy;
private _used = 0;

{
	private _list = _d displayCtrl _x;
	if !(ctrlShown _list) then {continue};
	(ctrlPosition _list) params ["_lx", "_ly", "_lw", "_lh"];
	private _count = lbSize _list;
	private _contentH = _count * _rowH;
	private _scrollable = _contentH > _lh;
	private _vScroll = (ctrlScrollValues _list) param [0, 0];
	private _offset = if (_scrollable) then {_vScroll * (_contentH - _lh)} else {0};
	private _btnX = _lx + _lw - ([60, 74] select _scrollable) * _dx;

	// Only visible rows can have a button. Include a spare row at either edge for rounding.
	private _first = (floor (_offset / _rowH) - 1) max 0;
	private _last = (ceil ((_offset + _lh) / _rowH) + 1) min (_count - 1);
	for "_i" from _first to _last do {
		private _ry = _ly + _i * _rowH - _offset;
		private _btnY = _ry + (_rowH - _btnH) / 2;
		if (_btnY < _ly || {_btnY + _btnH > _ly + _lh}) then {continue};

		private _class = _list lbData _i;
		if (_class isEqualTo "" || {!(_class call acre_sys_radio_fnc_isUniqueRadio)}) then {continue};
		private _entry = [];
		if (_used < count _pool) then {
			_entry = _pool select _used;
		} else {
			private _group = _d ctrlCreate ["RscControlsGroupNoScrollbars", -1];
			private _border = _d ctrlCreate ["RscText", -1, _group];
			_border ctrlSetPosition [0, 0, _btnW, _btnH];
			_border ctrlSetBackgroundColor [BINV_EDGE, 1];
			_border ctrlEnable false;
			_border ctrlCommit 0;

			private _btn = _d ctrlCreate ["BinvRadioButton", -1, _group];
			_btn ctrlSetPosition [1 * _dx, 1 * _dy, _btnW - 2 * _dx, _btnH - 2 * _dy];
			_btn ctrlCommit 0;
			_btn ctrlAddEventHandler ["ButtonClick", {
				params [["_b", controlNull, [controlNull]]];
				private _radioId = _b getVariable ["binv_radioId", ""];
				if (_radioId isEqualTo "") exitWith {};
				(findDisplay 602) closeDisplay 2;
				[{isNull findDisplay 602}, {
					if (!isNil "acre_sys_gui_fnc_openRadio") then {
						_this call acre_sys_gui_fnc_openRadio;
					};
				}, [_radioId], 3] call CBA_fnc_waitUntilAndExecute;
			}];

			_entry = [_group, _btn];
			_pool pushBack _entry;
		};

		_entry params ["_group", "_btn"];
		_group ctrlSetPosition [_btnX, _btnY, _btnW, _btnH];
		_group ctrlCommit 0;
		_btn setVariable ["binv_radioId", _class];
		_btn ctrlSetTooltip format ["Open %1", _list lbText _i];
		_group ctrlShow true;
		_used = _used + 1;
	};
} forEach [632, 640, 633, 638, 619];

for "_j" from _used to (count _pool - 1) do {
	((_pool select _j) select 0) ctrlShow false;
};

_d setVariable ["binv_acrePool", _pool];
