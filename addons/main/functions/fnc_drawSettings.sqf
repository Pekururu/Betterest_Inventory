/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_drawSettings

	Description:
		Render pending settings without changing saved preferences.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		None

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_drawSettings;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

#include "\x\betterest_inv\addons\main\palette.hpp"

params [["_d", displayNull, [displayNull]]];
if (isNull _d || {isNil {_d getVariable "binv_pending"}}) exitWith {};
(_d getVariable "binv_pending") params ["_layout", "_swap", "_fade", "_palette", "_colors", "_warn", "_pounds"];
(_d getVariable "binv_settingsCtrls") params ["_layoutFrames", "_swapButton", "_fadeSlider", "_fadeValue", "_paletteFrames", "_customSwatches", "_roleButtons", "_swatch", "_channels", "_warnButton", "_unitButton"];
private _role = _d getVariable "binv_settingsRole";
private _color = _colors select _role;
{
	_x params ["_frames", "_selected"];
	{
		_x ctrlSetBackgroundColor (if (_forEachIndex isEqualTo _selected) then {[BINV_ACCENT, 1]} else {[BINV_EDGE, 1]});
	} forEach _frames;
} forEach [[_layoutFrames, _layout], [_paletteFrames, _palette]];
{
	_x params ["_button", "_on"];
	_button ctrlSetText (["Off", "On"] select _on);
	_button ctrlSetTextColor (if (_on) then {[BINV_ACCENT, 1]} else {[BINV_TEXT, 1]});
} forEach [[_swapButton, _swap], [_warnButton, _warn]];
_unitButton ctrlSetText (["kg", "lb"] select _pounds);
_fadeSlider sliderSetPosition (_fade * 100);
_fadeValue ctrlSetText format ["%1%2", round (_fade * 100), "%"];
{_x ctrlSetBackgroundColor (((_d getVariable "binv_custom") select _forEachIndex) + [1])} forEach _customSwatches;
{_x ctrlSetTextColor (if (_forEachIndex isEqualTo _role) then {[BINV_ACCENT, 1]} else {[BINV_TEXT, 1]})} forEach _roleButtons;
_swatch ctrlSetBackgroundColor (_color + [1]);
{
	_x params ["_slider", "_value"];
	private _level = round ((_color select _forEachIndex) * 255);
	_slider sliderSetPosition _level;
	_value ctrlSetText str _level;
} forEach _channels;
