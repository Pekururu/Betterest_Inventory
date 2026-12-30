# Betterest Inventory engineering notes

## Diagnostics

Set `binv_debug = true;` locally in a test mission before opening the inventory. Set it to `false` to stop. It defaults to off each mission. CBA writes these messages to the local Arma RPT with chat and network output disabled.

- `binv inventory` records the layout and container types on open. Closing the inventory reports the refresh count, mean refresh duration and number of ground scans. The mean covers only synchronous work in the refresh function. It excludes delayed callbacks, rendering and other mods’ frame handlers.
- `binv move` records quantities requested, removed and added by Alt+drag. A cancellation can show the expected and current stacks as [available quantity, mass per item, quantity that fits].
- `binv repack` records the failed edit index and number of changes to undo. A failure at final verification has index -1. Incomplete restoration is always logged as an error.

Compare the same layout, loadout, mods and inventory-open duration when measuring performance. Check empty ground, a full crate and a long list of radios separately.

## Inventory lifetime

Display 602 owns the refresh callbacks and UI state. CBA runs callbacks without suspension. When a search broadens, Arma needs time to repopulate deleted rows. The filter restoration callback checks the original display before touching its controls.

The UI checks hover, drag and native list state every 100 ms. When no ground holder is available, the fallback proximity search runs once per second at most between inventory events or ground row count changes. Taking, dropping or confirming a quantity allows a fresh lookup on the next refresh.

## Transfers

Native Put and Take events account for the first item in a Shift or Ctrl drag. The snapshot contains the worn containers, their loads and magazine cargo in uniform, vest and backpack order. Alt+drag checks both containers for locality in multiplayer and rechecks capacity at confirmation.

A magazine stack is identified by class and rounds remaining. Ordinary items use -1 for rounds. Repacking compares sorted round counts per container so a row reorder alone does not invalidate the operation. ACE magazine repacking takes precedence.
