/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_colors

	Description:
		Derive UI colors from the selected palette.

	Parameters:
		None

	Returns:
		None

	Examples:
		(begin example)
			[] call betterest_inv_main_fnc_colors;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

// Build every shade from the background, accent and text colors of the selected palette.
private _colors = if (betterest_inv_palette < count binv_presets) then {
	(binv_presets select betterest_inv_palette) select [1, 3]
} else {
	[betterest_inv_colorBackground, betterest_inv_colorAccent, betterest_inv_colorText]
};
_colors params ["_main", "_accent", "_text"];
private _fnc_mix = {
	params [
		["_from", [], [[]]],
		["_to", [], [[]]],
		["_part", 0, [0]]
	];
	_from vectorAdd ((_to vectorDiff _from) vectorMultiply _part)
};
// Order matches the indices in palette.hpp.
binv_palette = [
	_main,
	[_main, _text, 0.06] call _fnc_mix,
	[_main, _text, 0.125] call _fnc_mix,
	[_main, _text, 0.23] call _fnc_mix,
	_accent,
	_text,
	[_main, _text, 0.74] call _fnc_mix,
	[_accent, [1, 1, 1], 0.56] call _fnc_mix
];
