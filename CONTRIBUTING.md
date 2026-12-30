# Developing Betterest Inventory

Run these commands from the project root with HEMTT 1.24.0 and Python 3 on PATH.

```powershell
hemtt check
python tests/layout.py
hemtt build
```

Add `.hemttout/build` as a local mod in the Arma 3 Launcher alongside CBA_A3. Disable the Workshop copy. The layout test checks three resolutions, five UI scales, all three inventory layouts, both weapon orders and four mod profiles.

Control positions in `layout.hpp` hold every layout. `BINV_TRIO` takes the Betterest rectangle, then Vanilla, then AIO, and the `betterest_inv_layout` CBA setting picks one when the inventory opens. Colors work the same way: `fnc_colors.sqf` builds the shades and `palette.hpp` reads them.

Keep rapification disabled in `addons/main/addon.toml`. Arma evaluates the optional mod guards at runtime. The logo paths in `mod.cpp` use the PBO prefix from `addons/main/$PBOPREFIX$`. Editable artwork lives in [artwork](artwork).

See [engineering notes](NOTES.md) for local diagnostics, refresh timing and transfer behavior.

## In-game tests

Use a disposable single-player Stratis mission with an unarmed NATO soldier on clear ground. The test changes equipment, creates cargo and switches the player unit.

Copy [stratis.sqf](tests/stratis.sqf) into the mission root as `init.sqf` and copy [features](tests/features) beside it. Preserve the folder name. The feature files share mission state and run in include order.

Start with CBA_A3 alone. Repeat with ACE3 and each radio integration separately. Inspect the Arma RPT for `QOL` results and script errors. `BI_TEST DONE` indicates completion only. Use the [manual checklist](tests/manual-checklist.md) for interactive checks.

GitHub Actions runs the addon checks, build and layout tests. It does not launch Arma or sign files.

## Signed releases

1. Update the version in [project.toml](.hemtt/project.toml) and the [changelog](CHANGELOG.md). Commit, push and wait for Validate to pass on that commit.
2. On the signing machine, run `powershell -NoProfile -ExecutionPolicy Bypass -File ./tools/release.ps1`. The script expects Arma 3 Tools and the established key pair under `Documents/Arma 3 Signing Keys/Betterest_Inventory`. Override the paths with `-Signer` and `-KeyDirectory`. Keep the private key outside Git and back it up securely.
3. Test the signed `.hemttout/release` folder in Arma. The script checks the public key fingerprint and verifies each PBO before writing `releases/betterest_inv-<version>.zip`. A rebuild replaces the local ZIP for that version. Use a new version for any change after publication.
4. After testing, create a GitHub Release at the tested commit with a matching `v<version>` tag, changelog notes and that exact ZIP. Upload the same tested mod folder to the existing Steam Workshop item. Keep its visibility unchanged.

Use the script for distribution. Plain `hemtt release` produces unsigned staging files and replaces the release folder. Neither command publishes anything.
