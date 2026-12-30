/* -----------------------------------------------------------------------------
	Script: stratis.sqf

	Description:
		Run the Stratis inventory regression scenario.

	Parameters:
		None

	Returns:
		None

	Examples:
		(begin example)
			Run from the test mission.
		(end)

	Author:
		Pek
----------------------------------------------------------------------------- */
[] spawn {
	waitUntil {time > 1 && {!isNull player}};
	disableSerialization;
	player addVest "V_PlateCarrier2_rgr";
	player addBackpack "B_AssaultPack_khk";
	player addWeapon "arifle_MX_GL_F";
	player addPrimaryWeaponItem "30Rnd_65x39_caseless_mag";
	player addPrimaryWeaponItem "1Rnd_HE_Grenade_shell";
	player addWeapon "launch_NLAW_F";
	player addWeapon "hgun_P07_F";
	player addHandgunItem "16Rnd_9x21_Mag";
	player addWeapon "Binocular";
	player linkItem "ItemGPS";
	player linkItem "NVGoggles";
	private _src = "Box_NATO_Ammo_F" createVehicle (player modelToWorld [0, 1, 0]);
	clearItemCargoGlobal _src;
	clearWeaponCargoGlobal _src;
	clearMagazineCargoGlobal _src;
	clearBackpackCargoGlobal _src;
	_src addItemCargoGlobal ["ItemMap", 9];
	_src addItemCargoGlobal ["optic_Hamr", 1];
	_src addItemCargoGlobal ["G_Combat", 3];
	_src addMagazineAmmoCargo ["HandGrenade", 3, 1];
	private _mag = "30Rnd_65x39_caseless_mag";
	private _vest = vestContainer player;
	private _bag = backpackContainer player;
	_src addMagazineAmmoCargo [_mag, 8, 30];
	_vest addMagazineAmmoCargo [_mag, 3, 30];
	_vest addMagazineAmmoCargo [_mag, 1, 17];
	_vest addMagazineAmmoCargo ["1Rnd_HE_Grenade_shell", 2, 1];
	_bag addMagazineAmmoCargo [_mag, 1, 6];
	sleep 1;
	player action ["Gear", _src];
	sleep 2;
	private _d = findDisplay 602;
	private _sizes = {[640, 633, 638, 619] apply {lbSize (_d displayCtrl _x)}};
	diag_log format [
		"QOL ready=%1 boxes=%2 expected=%3 names=%4 tabs=%5 sizes=%6",
		_d getVariable ["binv_ready", false],
		_d getVariable ["binv_sources", []],
		_src,
		[9401, 9402, 9403, 9404, 9405, 9406, 9410, 9411] apply {ctrlText (_d displayCtrl _x)},
		[9420, 9421] apply {ctrlText (_d displayCtrl _x)},
		call _sizes
	];
	diag_log format [
		"QOL ace=%1 acre=%2 slotRadioW=%3",
		isClass (configFile >> "CfgPatches" >> "ace_inventory"),
		isClass (configFile >> "CfgPatches" >> "acre_main"),
		(ctrlPosition (_d displayCtrl 6214)) select 2
	];
	diag_log "SHOT BASE";
	sleep 3.0;

#include "features\weapon-hover.sqf"
#include "features\search.sqf"
#include "features\transfers.sqf"
#include "features\ground.sqf"
#include "features\stack-and-respawn.sqf"
#include "features\tfar.sqf"
#include "features\acre-tre.sqf"
#include "features\repack.sqf"
#include "features\vanilla-layout.sqf"
#include "features\settings.sqf"
#include "features\weight-warning.sqf"
	diag_log "BI_TEST DONE";
};
