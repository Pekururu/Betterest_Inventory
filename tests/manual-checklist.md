# Betterest Inventory — Manual Test Checklist

Load **`.hemttout/build`** (`betterest_inv_main.pbo`) + **CBA_A3**. Disable the original Better Inventory if installed.
Pek confirmed multiplayer testing before the rename. Individual boxes below track separate checks on the renamed build.

Mark passing items with `[x]`. Add details under `Notes:` for anything that fails or feels off.

---

## 1. Setup & Quick Sanity

- [ ] Mod loads cleanly with no popup warnings or RPT errors (`betterest_inv_main.pbo` active, no previous inventory PBOs).
  - Notes:
- [ ] Layout fits cleanly at your normal resolution and UI scale (no clipping, overlap, or cut-off labels).
  - Notes:
- [ ] Ground / Container tabs show localized/crate names and switch cleanly.
  - Notes:
- [ ] Opening inventory on empty ground and dropping items works normally (partial mag tags & drag preview still work).
  - Notes:

## 2. Layout, Gear Labels & Hover

- [ ] Equipped weapon, uniform, vest, and backpack names read cleanly; hovering a truncated label shows the full name tooltip.
  - Notes:
- [ ] Hovering an equipped weapon shows carried primary-muzzle rounds & mag count (GL 40mm grenades excluded from rifle total).
  - Notes:
- [ ] Compatible magazines & attachments highlight in amber across visible containers and restore to original colors on hover exit.
  - Notes:
- [ ] Partial magazines show `[x/y]` suffix; full magazines keep their normal name; long modded mag names truncate cleanly without overlapping the quantity count.
  - Notes:
- [ ] With ACE loaded, total weight matches ACE readout; without ACE, vanilla weight readout displays cleanly.
  - Notes:

## 3. Search (`Ctrl+F`)

- [ ] `Ctrl+F` focuses the search box; typing filters by display name or class across all 4 visible columns.
  - Notes:
- [ ] Typing in the search box does not trigger inventory/game hotkeys (including `Alt`, `Shift`, `Ctrl` keys).
  - Notes:
- [ ] `Esc` clears a non-empty query and restores hidden rows; clicking `X` also clears and restores.
  - Notes:
- [ ] `Enter` and `Numpad Enter` unfocus the search box cleanly without closing inventory.
  - Notes:
- [ ] Starting a drag right as search resets does not glitch or drop items.
  - Notes:

## 4. Normal, Shift & Ctrl Drag

- [ ] Normal drag moves 1 item; pale amber bar segment previews capacity change and header previews net weight change.
  - Notes:
- [ ] Dragging attachments/items tints invalid worn containers red (and blocks drop) and valid ones amber; colors reset cleanly on release.
  - Notes:
- [ ] `Shift`-drag moves up to 5 matching items (respects available space).
  - Notes:
- [ ] `Ctrl`-drag moves all matching items that fit (respects available space).
  - Notes:
- [ ] `Shift`/`Ctrl`-dragging partial magazines moves only magazines with the exact same round count (never mixes or loses rounds).
  - Notes:
- [ ] Sprinting (`Shift`) or crouching (`Ctrl`) while picking up an item via the scroll menu **outside** inventory only picks up 1 item (does not trigger `StackMove`).
  - Notes:

## 5. Alt-Drag & In-Display Quantity Modal

- [ ] Holding `Alt` shows `"Drag a stack to choose quantity"` with **zero visual shift** in the 4 item lists (row backgrounds, orange mag fill bars, icons, and counts stay identical).
  - Notes:
- [ ] Clicking and dragging a row picks the exact row you clicked (not a previous selection), even if you drag diagonally across other rows or click inside a scrolled list.
  - Notes:
- [ ] Releasing `Alt`, pressing `Esc`, pressing `Tab`, right-clicking, or **`Alt+Tab`bing out of Arma and back** never leaves invisible overlays stuck blocking normal clicks.
  - Notes:
- [ ] Start an Alt+drag with an active search. Press Esc once before dropping. The drag ends, the inventory stays open and the search remains unchanged.
  - Notes:
- [ ] Dropping onto another container opens the in-display modal **on top of** the visible inventory (live amber capacity bar and header weight preview remain visible behind it).
  - Notes:
- [ ] Modal works for: full magazines, partial magazines, 1-round items (grenades/smokes/40mm), facewear (`CfgGlasses`), and simple items.
  - Notes:
- [ ] `-`, `+`, `Max`, and typing numbers update capacity/weight preview immediately; invalid values disable `Move`.
  - Notes:
- [ ] `Enter` and `Numpad Enter` confirm the exact move.
  - Notes:
- [ ] `Esc`, `Cancel`, and clicking outside the modal cancel with **zero** items moved, hide the preview bar and leave the inventory open.
  - Notes:

## 6. Magazine Repack (Double-Click Item Menu)

- [ ] **CBA-only (no ACE):** Double-clicking a partial magazine when you carry 2+ partials of that type shows **Repack Magazines**.
  - Notes:
- [ ] Repacking combines exact rounds into full mags + at most one remainder mag (verify total rounds before == after).
  - Notes:
- [ ] Spread two 15-round partials across vest and backpack alongside a full 30-round magazine. Repack once and verify two full magazines. Repeating leaves both untouched.
  - Notes:
- [ ] In multiplayer, check that a locked backpack is untouched and that a second client sees the same contents after repacking and dropping the backpack.
  - Notes:
- [ ] Does not show for single-round items (grenades/smokes) or when only 1 partial magazine exists.
  - Notes:
- [ ] **With ACE (`ace_magazinerepack`):** **Repack Magazines** is **not** duplicated (only ACE's own option appears).
  - Notes:
- [ ] The menu uses the inventory font and palette with a thin border, fits its text, lights up the option under the cursor and does not scroll. The border disappears with the menu.
  - Notes:
- [ ] Open the menu, click the search field to dismiss it, then reopen it. Repeat with another mod's CBA item action. Each opening shows one styled menu and dismissal leaves no panel behind.
  - Notes:

## 7. ACRE2 and TRE Integration (repeat with each mod separately)

- [ ] Vanilla `SlotRadio` is hidden.
  - Notes:
- [ ] An amber **`Open`** button appears neatly beside each visible unique radio row (uniform, vest, backpack, crate, ground) with no overlap against radio names, `"1"` counts, or scrollbars.
  - Notes:
- [ ] Scrolling a long list keeps `Open` buttons aligned with their radio rows and hides any scrolled out of view.
  - Notes:
- [ ] Holding `Alt` or opening the quantity modal hides the `Open` buttons; cancelling/closing brings them back.
  - Notes:
- [ ] Clicking **`Open`** closes inventory and opens that exact radio's interface.
  - Notes:

## 8. TFAR Integration (Load TFAR in MP)

- [ ] With no radios, both `Open SW` and `Open LR` are disabled.
  - Notes:
- [ ] With only an SW radio, only `Open SW` is enabled; with SW + LR backpack, both are enabled.
  - Notes:
- [ ] Clicking `Open SW` with **1 SW radio** closes inventory and opens the radio dialog.
  - Notes:
- [ ] Clicking `Open SW` with **2+ SW radios** closes inventory and opens the active radio dialog (no silent no-op).
  - Notes:
- [ ] Clicking `Open LR` closes inventory and opens the active LR radio dialog with normal frequencies/settings.
  - Notes:

## 9. Multiplayer, Respawn & Heavy Loadouts

- [ ] In MP, Alt-dragging onto a remote/shared crate shows the hint to use native drag (no errors or lost items).
  - Notes:
- [ ] Two players looting the same crate simultaneously cause no duplication or lost items.
  - Notes:
- [ ] After a real MP respawn, inventory opens cleanly and `Shift`/`Ctrl` drag still works.
  - Notes:
- [ ] Quick check with a heavy modded loadout (RHS/CUP/ACE Medical/long weapon names) for truncation, tooltips, and smoothness.
  - Notes:

## 10. Inventory Layouts

- [ ] A fresh profile opens in Betterest. **Addon Options > Betterest Inventory** lists `Betterest`, `Vanilla` and `AIO`.
  - Notes:
- [ ] The settings button opens the settings menu. Choosing another layout and **Apply** reopens the same container, and the choice survives a game restart.
  - Notes:
- [ ] Betterest and AIO: clicking the uniform, vest and backpack, briefly and holding, keeps all three lists visible.
  - Notes:
- [ ] Vanilla: clicking the uniform, vest and backpack switches the open list and moves the amber line.
  - Notes:
- [ ] Vanilla: dragging an item onto a closed container's tab stores it there. `Shift`, `Ctrl` and `Alt` drags work the same way.
  - Notes:
- [ ] Vanilla: tab numbers appear during search and weapon hover, and clearing the search restores rows in every container.
  - Notes:
- [ ] AIO: with a crate open and items on the ground, the Ground and crate tabs switch lists, and drops land in the open one.
  - Notes:
- [ ] AIO with TFAR: **Open SW** and **Open LR** sit below the radio and backpack slots. With Exile, its controls replace the shortcut row.
  - Notes:
- [ ] Repeat sections 4 to 8 in Vanilla and AIO.
  - Notes:
- [ ] Hold `Alt`, change container tab (Vanilla) or Ground/crate tab (any layout), then drag: the item comes from the list now shown.
  - Notes:
- [ ] Vanilla: while dragging, tabs of closed containers turn accent-colored if the item fits and red if not, and reset on release.
  - Notes:
- [ ] Click the Ground and crate tabs back and forth in every layout: each label stays centered, appears once, and the accent line follows the open tab.
  - Notes:

## 11. Settings Menu

- [ ] The default look matches 0.3.0. Close, `Esc` and clicking outside discard unapplied choices. **Apply** and `Enter` reopen the inventory with the menu open.
  - Notes:
- [ ] Swap: launcher and sidearm trade places with their attachments, names and hover highlights in all three layouts.
  - Notes:
- [ ] Transparency at 0%, 50% and 100%: panels and slots fade, text, buttons, search and load bars stay solid.
  - Notes:
- [ ] Weight warning: drag a heavy item across the 80% and 95% limits in each layout. Weight, carried load bar and label change before the drop and reset on release. With the setting off, nothing changes color.
  - Notes:
- [ ] Weight unit: kg and lb change the header and quantity prompt. **Apply** reopens the inventory with a crate open and with only the ground open.
  - Notes:
- [ ] Each palette recolors lists, tabs, selection, load bars and native drag highlights.
  - Notes:
- [ ] Moving a color slider selects Custom. Custom colors survive a game restart and switching to another palette and back.
  - Notes:

---

## Overall Result

- Ready to repackage release zip? `[ ] Yes`  `[ ] No`
- Extra notes / bugs found:
