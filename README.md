<p align="center">
  <img src="artwork/logo/betterest-inventory-transparent.png" alt="" width="200">
</p>

<h1 align="center">Betterest Inventory</h1>

<p align="center">
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3862337708">Steam Workshop</a>
  &nbsp;·&nbsp;
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=450814997">CBA_A3</a>
</p>

<p align="center">
  <img src=".github/assets/ai-assisted-badge.svg" alt="AI-assisted" title="AI-assisted dev. Cope accordingly." height="20">
</p>

Search nearby loot, your uniform, vest and backpack side by side in Arma 3. Hover over a weapon to find compatible ammo, then move exactly as much as you need.

## Installation

Subscribe to Betterest Inventory and CBA_A3 on Steam Workshop. Enable both in the Arma 3 Launcher and disable older builds and other inventory replacements.

For manual installation, extract the release ZIP and add `@betterest_inv` as a local mod. Servers that check signatures need the included public key in their `Keys` folder.

## Controls

| Action | Result |
|---|---|
| Ctrl+F or click the search field | Search all four columns by item name or class. Press Esc or click X to clear. |
| Hover over an equipped weapon | See carried rounds and magazine count for the primary muzzle. Compatible items light up in the accent color. |
| Hover over a shortened label | Read the full localized name. |
| Drag | Move one item. The pale segment previews stack capacity and the header shows the weight change. |
| Shift + drag | Move up to five items. |
| Ctrl + drag | Move as many items as fit. |
| Hold Alt before dragging between lists | Choose a quantity for simple items, facewear or magazines. Press Enter to confirm or Esc to cancel. |
| Double-click a partial magazine | Select **Repack Magazines** to combine two or more partial magazines of the same type. |

In multiplayer, exact transfers require both objects to be local to your client.

## Layouts

- **Betterest** (default) shows nearby loot, uniform, vest and backpack side by side.
- **Vanilla** keeps the original Arma 3 arrangement with one open container. Numbers on the container tabs count search or weapon matches, including in closed containers.
- **AIO** fills the screen: equipment on the left, loot in the middle, and uniform, vest and backpack on the right. Its arrangement is inspired by [AIO - Arma Inventory Overhaul](https://steamcommunity.com/sharedfiles/filedetails/?id=3830570288), a separate mod. No code or artwork from it is used.

Every feature works in all three layouts.

## Settings

Open the settings menu with the button beside the close button. **Apply** saves your choices and reopens the inventory so you can see them.

- **Inventory layout** picks one of the layouts above.
- **Swap launcher and sidearm** trades the positions of those two weapons and their attachments.
- **Weight unit** shows carried weight in kilograms (default) or pounds.
- **Weight warning** (on by default) turns the weight and carried load bar yellow at 80% load and red at 95%, with **Heavy** or **Overloaded** beside the weight, including the item you are dragging. It never affects movement.
- **Background transparency** fades panels and slots from solid (0%) to invisible (100%). Text, buttons, tabs and bars stay solid.
- **Colors** offers five palettes: Amber (default), Olive, Steel, Violet and Mono. Move the red, green and blue sliders to make a Custom palette from your own background, accent and text colors.

The same settings are under **Options > Addon Options > Betterest Inventory**, along with the two weight warning limits.

## Optional mods

- **ACE3** handles repacking when its magazine repack component is loaded.
- **ACRE2 or TRE** adds an **Open** button to radio rows. Load only one of these mods at a time.
- **TFAR** adds **Open SW** and **Open LR** buttons for active radios. Open SW requires TFAR multiplayer radio settings.
- **Dual Weapons** (`secondary_weapons`) and **Exile** are also supported.

## Feedback

Found a problem or have a suggestion? [Open an issue](https://github.com/Pekururu/Betterest_Inventory/issues).

## License

Copyright 2026 Pek. [Arma Public License Share Alike](https://www.bohemia.net/en/licenses/arma-public-license-share-alike) (APL-SA).
