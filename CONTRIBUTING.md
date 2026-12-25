# Developing Betterest Inventory

Run these commands from the project root with HEMTT and Python 3 on PATH.

```powershell
hemtt check
python tests/layout.py
hemtt build
```

Add `.hemttout/build` as a local mod in the Arma 3 Launcher alongside CBA_A3. Disable the Workshop copy. The layout test checks three resolutions, five UI scales and four mod profiles.

Keep rapification disabled in `addons/main/addon.toml`. Arma evaluates the optional mod guards at runtime. The logo paths in `mod.cpp` use the PBO prefix from `addons/main/$PBOPREFIX$`. Editable artwork lives in [artwork](artwork).

## In-game tests

Use a disposable single-player Stratis mission with an unarmed NATO soldier on clear ground. The test changes equipment, creates cargo and switches the player unit.

Copy [stratis.sqf](tests/stratis.sqf) into the mission root as `init.sqf` and copy [features](tests/features) beside it. Preserve the folder name. The feature files share mission state and run in include order.

Start with CBA_A3 alone. Repeat with ACE3 and each radio integration separately. Inspect the Arma RPT for `QOL` results and script errors. `BI_TEST DONE` indicates completion only. Use the [manual checklist](tests/manual-checklist.md) for interactive checks.

## Signed releases

Update the version in [project.toml](.hemtt/project.toml) and the [changelog](CHANGELOG.md). Run the release script from PowerShell.

```powershell
powershell -ExecutionPolicy Bypass -File ./tools/release.ps1
```

The script runs HEMTT and verifies the PBO signature against the generated public key. Test the signed mod in `.hemttout/release` before distributing the versioned ZIP in `releases`. Keep the PBO, signature and public key from the same build together. The script does not upload to Steam.
