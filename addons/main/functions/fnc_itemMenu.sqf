/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_itemMenu

	Description:
		Style the native CBA item menu while preserving its input handling.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_itemMenu;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"
#include "\x\betterest_inv\addons\main\palette.hpp"

// Draw CBA's item context menu in our style. CBA's list stays on top, invisible, and handles the clicks:
// its fixed margins and row padding cannot center an icon and text.
disableSerialization;
params [["_d", displayNull, [displayNull]]];
if (isNull _d) exitWith {};
private _panel = _d getVariable ["binv_menuPanel", controlNull];
if (!isNull _panel && {isNull (_panel getVariable ["binv_menu", controlNull])}) then {ctrlDelete _panel};

private _controls = allControls _d;
private _index = _controls findIf {ctrlClassName _x == "cba_ui_ItemContextMenu" && {!(_x getVariable ["binv_styled", false])}};
if (_index < 0) exitWith {};
private _menu = _controls select _index;
_menu setVariable ["binv_styled", true];
private _count = lbSize _menu;
if (_count isEqualTo 0) exitWith {};

private _dx = (safeZoneW min (safeZoneH * 4 / 3)) / 1920;
private _dy = safeZoneH / 1080;
private _grid = ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25);
private _font = (0.78 * _grid) min (17 * _dy);
private _rowH = (0.95 * _grid) min (22 * _dy);
// Square icon, as tall as the text. Labels start their text 0.008 from the edge.
private _iconH = 0.8 * _rowH;
private _iconW = _iconH * _dx / _dy;
private _pad = 7 * _dx;
private _margin = 0.008;

private _rows = [];
private _textW = 0;
private _hasIcon = false;
for "_i" from 0 to (_count - 1) do {
	_rows pushBack [_menu lbText _i, _menu lbPicture _i, _menu lbColor _i];
	_textW = _textW max ((_menu lbText _i) getTextWidth ["RobotoCondensed", _font]);
	if (_menu lbPicture _i isNotEqualTo "") then {_hasIcon = true};
};
private _textX = _pad + ([0, _iconW + 5 * _dx] select _hasIcon);
private _width = _textX + _textW + _pad;
private _height = _count * _rowH;
(ctrlPosition _menu) params ["_left", "_top"];
_left = _left min (safeZoneX + safeZoneW - _width - pixelW);
_top = _top min (safeZoneY + safeZoneH - _height - pixelH);

_panel = _d ctrlCreate ["RscControlsGroupNoScrollbars", -1];
_panel ctrlSetPosition [_left - pixelW, _top - pixelH, _width + 2 * pixelW, _height + 2 * pixelH];
_panel ctrlEnable false;
_panel ctrlCommit 0;
private _fnc_make = {
	params [
		["_type", "", [""]],
		["_x0", 0, [0]],
		["_y0", 0, [0]],
		["_w", 0, [0]],
		["_h", 0, [0]]
	];
	private _c = _d ctrlCreate [_type, -1, _panel];
	_c ctrlSetPosition [pixelW + _x0, pixelH + _y0, _w, _h];
	_c ctrlEnable false;
	_c ctrlCommit 0;
	_c
};
(["RscText", -pixelW, -pixelH, _width + 2 * pixelW, _height + 2 * pixelH] call _fnc_make) ctrlSetBackgroundColor [BINV_SECONDARY, 0.6];
(["RscText", 0, 0, _width, _height] call _fnc_make) ctrlSetBackgroundColor [BINV_SLOT, 1];
private _bar = ["RscText", 0, 0, _width, _rowH] call _fnc_make;
_bar ctrlSetBackgroundColor [BINV_ACCENT, 1];
_bar ctrlShow false;

private _default = getArray (configFile >> "cba_ui_ItemContextMenu" >> "colorText") select [0, 3];
private _drawn = [];
{
	_x params ["_text", "_picture", "_color"];
	// CBA swaps the statement of an unavailable option for {true}.
	private _disabled = ((_menu getVariable [_menu lbData _forEachIndex, []]) param [1, {}]) isEqualTo {true};
	// Keep colors that other mods chose for their options.
	if ((_color select [0, 3]) vectorDistance _default < 0.01) then {_color = [BINV_TEXT, 1]};
	if (_disabled) then {_color = [BINV_SECONDARY, 0.6]};
	private _y = _forEachIndex * _rowH;
	private _icon = ["RscPicture", _pad, _y + (_rowH - _iconH) / 2, _iconW, _iconH] call _fnc_make;
	_icon ctrlSetText _picture;
	_icon ctrlSetTextColor _color;
	private _label = ["BinvLabel", _textX - _margin, _y, _textW + 2 * _margin, _rowH] call _fnc_make;
	_label ctrlSetFontHeight _font;
	_label ctrlSetText _text;
	_label ctrlSetTextColor _color;
	_drawn pushBack [_icon, _label, _color, _disabled];
} forEach _rows;
for "_i" from 0 to (_count - 1) do {
	_menu lbSetColor [_i, [0, 0, 0, 0]];
	_menu lbSetSelectColor [_i, [0, 0, 0, 0]];
	// An empty path or a transparent color leaves the icon visible.
	_menu lbSetPicture [_i, "#(argb,8,8,3)color(0,0,0,0)"];
};

// The extra height keeps rounding from making the invisible list scrollable.
_menu ctrlSetPosition [_left, _top, _width, _height + 3 * _dy];
_menu ctrlCommit 0;

// Highlight the option under the cursor. Selecting it instead would run it.
_menu setVariable ["binv_rows", [_bar, _drawn, _rowH]];
_menu setVariable ["binv_hover", -1];
private _fnc_hover = {
	params [["_menu", controlNull, [controlNull]]];
	(_menu getVariable "binv_rows") params ["_bar", "_drawn", "_rowH"];
	(ctrlPosition _menu) params ["_x0", "_y0", "_w"];
	getMousePosition params ["_mx", "_my"];
	private _row = floor ((_my - _y0) / _rowH);
	if (_mx < _x0 || {_mx > _x0 + _w} || {_row < 0} || {_row >= count _drawn} || {(_drawn param [_row, []]) param [3, true]}) then {_row = -1};
	if (_row isEqualTo (_menu getVariable "binv_hover")) exitWith {};
	_menu setVariable ["binv_hover", _row];
	{
		_x params ["_icon", "_label", "_color"];
		if (_forEachIndex isEqualTo _row) then {_color = [BINV_MAIN, 1]};
		_icon ctrlSetTextColor _color;
		_label ctrlSetTextColor _color;
	} forEach _drawn;
	_bar ctrlShow (_row >= 0);
	if (_row >= 0) then {
		_bar ctrlSetPosition [pixelW, pixelH + _row * _rowH];
		_bar ctrlCommit 0;
	};
};
_menu ctrlAddEventHandler ["MouseMoving", _fnc_hover];
_menu ctrlAddEventHandler ["MouseExit", _fnc_hover];

_panel setVariable ["binv_menu", _menu];
_d setVariable ["binv_menuPanel", _panel];
