#include "script_component.hpp"

private _display = findDisplay 602;
if (isNull _display || {isNil "TFAR_fnc_haveSWRadio"} || {isNil "TFAR_fnc_haveLRRadio"}) exitWith {};

(_display displayCtrl 9431) ctrlEnable (!isNil "TFAR_RadioSettingsNamespace" && {call TFAR_fnc_haveSWRadio});
(_display displayCtrl 9433) ctrlEnable (call TFAR_fnc_haveLRRadio);
