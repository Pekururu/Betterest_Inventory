# Betterest Inventory 0.3.0

Search your gear and move stacks in the Arma 3 inventory. Requires [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997). Optional integrations include ACE3, TFAR, ACRE2, TRE (Tactical Radio Environment), Dual Weapons (`secondary_weapons`), and Exile.

## Installation

Enable CBA_A3 and Betterest Inventory in the Arma 3 Launcher. Disable older builds and other inventory replacements. If installing manually, extract the release ZIP and add the extracted `@betterest_inv` folder as a local mod. Server admins using signature checks can install the included public key in the server's Keys folder.

## Controls

| Action | Result |
|---|---|
| Hover over an equipped weapon | Show primary-muzzle carried rounds and magazine count. Highlight compatible items in amber across visible containers. |
| Hover over a gear label | Read the full localized display name. |
| Ctrl+F or click the search field | Filter by item name or class across the visible source, uniform, vest, and backpack. Esc or X clears the query. |
| Drag normally | Move one. The pale amber segment previews additional capacity used by supported stacks, and the header previews net weight change. |
| Shift or Ctrl while taking or putting | Transfer up to 5 or all matching items that fit. |
| Hold Alt before dragging a list row to another list | Open the in-display quantity prompt for simple items, facewear, or magazines. Enter/Numpad Enter confirms; Esc or clicking outside cancels. |
| Right-click a partial magazine (non-ACE) | **Repack Magazines** combines 2+ partial magazines of that type with exact round conservation. Automatically skipped when `ace_magazinerepack` is loaded. |
| ACRE2 or TRE `Open` button | Open a radio from its cargo row. Load only one of ACRE2 and TRE. |
| TFAR `Open SW` / `Open LR` buttons | Opens the active SW or LR radio dialog directly. Open SW requires TFAR multiplayer radio settings. |

Exact moves require both objects to be local in multiplayer. Keep rapification disabled (`addons/main/addon.toml`) so Arma evaluates optional ACE, TFAR, ACRE2, TRE, and Exile `#if __has_include` guards against the active mod set.

## License

Copyright 2026 Pek. [Arma Public License Share Alike](https://www.bohemia.net/en/licenses/arma-public-license-share-alike) (APL-SA).

## Build and Verification

- Signed release from source: `powershell -ExecutionPolicy Bypass -File ./build.ps1 -Release`. Publish the contents of `.hemttout/release` or distribute the versioned ZIP in `releases`.

- Build: `powershell -ExecutionPolicy Bypass -File ./build.ps1` (requires `hemtt` on `PATH`; outputs `@Betterest_Inventory/addons/betterest_inv_main.pbo`).
- Static check: `hemtt check --no-color`
- Layout checks: `python tests/layout.py` (60 checks across 1920x1080, 2560x1440, 3440x1440, 5 UI scales, and 4 mod profiles).
- Single-player Arma 3 checks: `tests/stratis.sqf` in the source tree.
