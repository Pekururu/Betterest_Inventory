/* -----------------------------------------------------------------------------
	Function: betterest_inv_main_fnc_updateQuantity

	Description:
		Validate dialog input and refresh the projected load.

	Parameters:
		0: Inventory display <DISPLAY>

	Returns:
		Valid quantity <BOOLEAN>

	Examples:
		(begin example)
			[findDisplay 602] call betterest_inv_main_fnc_updateQuantity;
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
#include "script_component.hpp"

params [["_d", displayNull, [displayNull]]];
if (isNull _d || {isNil {_d getVariable "binv_modalArgs"}}) exitWith {false};
private _group = _d getVariable ["binv_modal", controlNull];
if (isNull _group) exitWith {false};
(_d getVariable "binv_modalArgs") params ["_disp", "_pick", "_to", "_args", "_limits"];
private _s = ctrlText (_group controlsGroupCtrl 9500);
private _n = parseNumber _s;
private _valid = count _s <= 6 && {_n >= 1} && {_n <= (_limits select 2)} && {str floor _n isEqualTo _s};
(_group controlsGroupCtrl 9506) ctrlEnable _valid;
private _obj = _args select 1;
private _pct = (loadAbs _obj + (_limits select 1) * _n) / (maxLoad _obj max 1);
(_group controlsGroupCtrl 9501) ctrlSetText (if (_valid) then {
	format ["Capacity   %1%2  >  %3%2", round (100 * load _obj), "%", round (100 * _pct)]
} else {
	format ["Enter 1 to %1", _limits select 2]
});
private _mass = _disp getVariable ["binv_mass", loadAbs player];
private _delta = (parseNumber (_to >= 2) - parseNumber ((_pick select 0) >= 2)) * (_limits select 1) * _n;
(_group controlsGroupCtrl 9507) ctrlSetText (if (_valid) then {
	format ["Weight    %1  >  %2", [_mass] call betterest_inv_main_fnc_weightText, [_mass + _delta] call betterest_inv_main_fnc_weightText]
} else {
	""
});
_disp setVariable ["binv_request", if (_valid) then {[_pick, _to, _n]} else {[]}];
// Refresh turns this request into the projected weight in the header.
[_disp, "preview"] call betterest_inv_main_fnc_transfer;
_valid
