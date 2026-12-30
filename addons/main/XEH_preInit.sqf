/* -----------------------------------------------------------------------------
	Script: XEH_preInit.sqf

	Description:
		Register functions, preferences and initial colors.

	Parameters:
		None

	Returns:
		None

	Examples:
		(begin example)
			Run by CBA extended event handlers.
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

ADDON = false;
binv_debug = false;

#include "XEH_PREP.hpp"

// Name, background, accent, text. The palette setting's last value, after these, is Custom.
binv_presets = [
	["Amber", [0.07843, 0.09020, 0.09412], [1, 0.70980, 0.27843], [0.90196, 0.91373, 0.90980]],
	["Olive", [0.08235, 0.09412, 0.06275], [0.68627, 0.76863, 0.35686], [0.90196, 0.90980, 0.86275]],
	["Steel", [0.06667, 0.08627, 0.11373], [0.40000, 0.69804, 0.94902], [0.89020, 0.91373, 0.94118]],
	["Violet", [0.08627, 0.07843, 0.10980], [0.72157, 0.59216, 0.95686], [0.91373, 0.90196, 0.93725]],
	["Mono", [0.07059, 0.07059, 0.07059], [0.85098, 0.85098, 0.85098], [0.92157, 0.92157, 0.92157]]
];
(binv_presets select 0) params ["", "_background", "_accent", "_text"];

if (hasInterface) then {
	private _names = (binv_presets apply {_x select 0}) + ["Custom"];
	private _recolor = {[] call betterest_inv_main_fnc_colors};
	{
		_x params ["_name", "_type", "_title", "_tooltip", "_value", ["_script", {}]];
		[_name, _type, [_title, _tooltip + " Applies the next time the inventory opens."], "Betterest Inventory", _value, 2, _script] call CBA_fnc_addSetting;
	} forEach [
		["betterest_inv_layout", "LIST", "Inventory layout", "Betterest shows all containers side by side. Vanilla keeps the original Arma 3 arrangement. AIO fills the screen with equipment, loot and carried gear.", [[0, 1, 2], ["Betterest", "Vanilla", "AIO"], 0]],
		["betterest_inv_swapWeapons", "CHECKBOX", "Swap launcher and sidearm", "Trades the positions of the launcher and sidearm slots.", false],
		["betterest_inv_pounds", "LIST", "Weight unit", "Unit for the carried weight and the quantity prompt.", [[false, true], ["Kilograms (kg)", "Pounds (lb)"], 0]],
		["betterest_inv_weightWarning", "CHECKBOX", "Weight warning", "Colors the weight and the carried load bar, and names the level beside the weight, when you carry a lot. Includes the item you are dragging. Does not affect movement.", true],
		["betterest_inv_weightHeavy", "SLIDER", "Heavy from", "Carried load that counts as heavy.", [0.05, 1, 0.8, 0, true]],
		["betterest_inv_weightOverloaded", "SLIDER", "Overloaded from", "Carried load that counts as overloaded.", [0.05, 1, 0.95, 0, true]],
		["betterest_inv_transparency", "SLIDER", "Background transparency", "Fades panels and slots. Text, buttons and bars stay solid.", [0, 1, 0, 0, true]],
		["betterest_inv_palette", "LIST", "Color palette", "Custom uses the three colors below.", [[0, 1, 2, 3, 4, 5], _names, 0], _recolor],
		["betterest_inv_colorBackground", "COLOR", "Custom background", "Used by the Custom palette.", _background, _recolor],
		["betterest_inv_colorAccent", "COLOR", "Custom accent", "Used by the Custom palette.", _accent, _recolor],
		["betterest_inv_colorText", "COLOR", "Custom text", "Used by the Custom palette.", _text, _recolor]
	];
};
// The inventory config reads these for every control, so they need values before CBA loads the settings.
{
	_x params ["_name", "_default"];
	if (isNil _name) then {missionNamespace setVariable [_name, _default]};
} forEach [
	["betterest_inv_layout", 0],
	["betterest_inv_swapWeapons", false],
	["betterest_inv_pounds", false],
	["betterest_inv_weightWarning", true],
	["betterest_inv_weightHeavy", 0.8],
	["betterest_inv_weightOverloaded", 0.95],
	["betterest_inv_transparency", 0],
	["betterest_inv_palette", 0],
	["betterest_inv_colorBackground", _background],
	["betterest_inv_colorAccent", _accent],
	["betterest_inv_colorText", _text]
];
[] call betterest_inv_main_fnc_colors;

ADDON = true;
