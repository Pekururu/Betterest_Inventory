/* -----------------------------------------------------------------------------
	Script: search.sqf

	Description:
		Exercise inventory search and clearing.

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
	private _beforeSearch = call _sizes;
	private _originalFilter = lbCurSel (_d displayCtrl 6554);
	(_d displayCtrl 9412) ctrlSetText "6.5";
	sleep 0.85;
	diag_log format ["QOL search=%1", call _sizes];
	diag_log "SHOT SEARCH";
	sleep 3.0;
	(_d displayCtrl 9412) ctrlSetText "6";
	sleep 0.85;
	diag_log format ["QOL shorter query=%1 filter restored=%2", (_d getVariable ["binv_query", ""]) isEqualTo "6",
		lbCurSel (_d displayCtrl 6554) isEqualTo _originalFilter];
	(_d displayCtrl 9412) ctrlSetText "";
	sleep 0.85;
	diag_log format ["QOL reset=%1", call _sizes];
	diag_log format ["QOL search reset complete=%1", (call _sizes) isEqualTo _beforeSearch && {
		!(_d getVariable ["binv_restoringRows", false]) && {lbCurSel (_d displayCtrl 6554) isEqualTo _originalFilter}
	}];
