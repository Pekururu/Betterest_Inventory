# Betterest Inventory

## 0.5.1

### Fixed

- Pressing Esc during Alt+drag cancels the drag without also clearing search or closing the inventory.
- Repacking now checks each magazine change and attempts to restore the original magazines if a step fails. This fixes a fallback that could duplicate magazines or report success after losing rounds.

### Performance

- The inventory skips the search for the item menu when it is closed and checks less often for nearby loot when the ground is empty.
- ACRE2 and TRE radio buttons now check only visible rows in long lists.

## 0.5.0

See when you are carrying too much, and keep every container in view.

### Added

- **Weight warning.** The weight and carried load bar turn yellow at 80% load and red at 95%, with Heavy or Overloaded beside the weight. The item you are dragging counts before you drop it. Turn it off in the settings menu, or change both limits in CBA Addon Options.
- **Weight unit.** Choose kilograms (default) or pounds in the settings menu.

### Changed

- The header and quantity prompt show one weight unit instead of both.

### Fixed

- Clicking the uniform, vest or backpack in the Betterest and AIO layouts hid the other two lists.
- Applying settings with only the ground open closed the inventory instead of reopening it.

## 0.4.0

Make the inventory your own: three layouts, a settings menu, color palettes and transparency.

### Added

- **Layouts.** Choose Betterest (default), Vanilla with one open container and match counts on its tabs, or the full-screen AIO.
- **Settings menu.** Open it with the button beside the close button. Everything in it is also under CBA Addon Options.
- **Color palettes.** Pick Amber (default), Olive, Steel, Violet or Mono, or make your own from a background, accent and text color.
- **Background transparency.** Fade panels and slots while text, buttons and bars stay solid.
- **Weapon swap.** Trade the positions of the launcher and sidearm, attachments included.

### Changed

- The Repack Magazines menu matches the inventory, has an icon and highlights the option under the cursor.

### Fixed

- Alt-drag no longer picks an item from the previous list after you change tabs with Alt held.
- The Ground and container tab labels stay in place after you click them.
- Quickly closing and reopening the inventory could leave it without names, search or weight.

### Server admins

- Releases are now signed with a persistent key. Install the included Betterest_Inventory.bikey when upgrading from 0.3.0.

## 0.3.0

First Workshop release.

- Search visible containers by item name or class with Ctrl+F.
- Hover over equipped weapons to see ammunition and compatible items.
- Drag with Shift for five, Ctrl for all that fit, or Alt to choose a quantity.
- Preview capacity and weight before dropping a stack.
- Repack partial magazines when ACE magazine repacking is absent.
- Open supported ACRE2, TRE and TFAR radios from the inventory.
