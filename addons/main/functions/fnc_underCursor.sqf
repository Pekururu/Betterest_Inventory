#include "script_component.hpp"

params ["_d","_ids"];
getMousePosition params ["_mx","_my"];
_ids findIf {
    private _c = _d displayCtrl _x;
    (ctrlPosition _c) params ["_x0","_y0","_w","_h"];
    ctrlShown _c && {_mx >= _x0 && _mx < _x0 + _w && _my >= _y0 && _my < _y0 + _h}
}
