# Inventory feasibility probes

Use only in a disposable local mission. The scripts equip the test player, create a crate, change cargo, open inventory and exercise temporary list modifications. They belong outside the mod package.

Use an unarmed NATO soldier on Stratis with clear ground in front of the player. Place init.sqf and rows.sqf in the mission root. Load CBA and the Betterest Inventory package. Leave the original Better Inventory disabled. Start a fresh mission for each pass.

Historical logs are stored locally in `.workspace/archive/tests/feasibility/` from the project root.

1. With CBA alone, run the default init.sqf. Repeat with ACE. Compare RPT lines containing PROBE with CBA.log and ACE.log. The first.log file records an earlier exploratory pass with fewer measurements.
2. With ACE, set BI_testRows = true at the top of the test mission’s init.sqf before starting. This invokes rows.sqf instead of the general list tests. Compare against Rows.log and ammo-1440p.png. The saved run used an unconditional call to the same rows script at this point.
3. BI_TEST CAPTURE marks a three-second window for capturing the game window with the inventory visible. BI_TEST DONE indicates completion. Verify the actual results and look for script errors before accepting a pass.

The row demo deliberately sorts lowest rounds first. Expect 17 before 30 in the vest, 6 before 17 in the backpack and 30 loaded plus 147 spare. The eight crate magazines and loaded grenade must stay out of the total. Displayed stack quantities should remain native. The summary is forced on for inspection. No physical drag, hover transition, keybinding or multiplayer transfer is simulated.

The general test temporarily sets right text on the optic and replaces two item names with a test marker. The screenshot native-right-text-1440p.png shows why changing right text alone does not display an ammo count. The filter reset restores the original names.
