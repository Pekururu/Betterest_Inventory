# Amber UI

Use these opaque swatches across Arma 3 displays. Keep the main layer nearly opaque when the world is visible behind it. Use a solid panel under text.

| Role | Hex | RGB | Usage | Arma macro |
|---|---|---|---|---|
| Main | `#141718` | 20, 23, 24 | Window background | `UI_AMBER_MAIN` |
| Panel | `#202426` | 32, 36, 38 | Lists and headers | `UI_AMBER_PANEL` |
| Row | `#262B2D` | 38, 43, 45 | Item rows | `UI_AMBER_ROW` |
| Slot | `#2D3335` | 45, 51, 53 | Controls and equipment | `UI_AMBER_SLOT` |
| Edge | `#41494B` | 65, 73, 75 | Dividers and capacity tracks | `UI_AMBER_EDGE` |
| Muted | `#889393` | 136, 147, 147 | Secondary symbols | `UI_AMBER_MUTED` |
| Secondary | `#ABB5B5` | 171, 181, 181 | Labels and supporting text | `UI_AMBER_SECONDARY` |
| Text | `#E6E9E8` | 230, 233, 232 | Primary text and icons | `UI_AMBER_TEXT` |
| Amber | `#FFB547` | 255, 181, 71 | Focus, selection and progress | `UI_AMBER_ACCENT` |
| Invalid | `#D66B65` | 214, 107, 101 | Blocked actions and errors | `UI_AMBER_INVALID` |
| Error panel | `#483233` | 72, 50, 51 | Unavailable row background | `UI_AMBER_ERROR_PANEL` |
| Error text | `#ED9792` | 237, 151, 146 | Warning on an error panel | `UI_AMBER_ERROR_TEXT` |

## Applying the palette

Use text on panel or row. Use main on a solid amber selection. Keep the surrounding controls neutral so the active one stands out. Pair errors with a reason or an icon. Use edge for decorative separators only.

Include `amber.hpp` from the consuming config or SQF script. The macros provide three normalized channels. Append alpha as the fourth value.

```cpp
#include "amber.hpp"
colorText[] = {UI_AMBER_TEXT,1};
colorBackground[] = {UI_AMBER_PANEL,1};
colorSelect[] = {UI_AMBER_MAIN,1};
colorSelectBackground[] = {UI_AMBER_ACCENT,1};
```

```sqf
#include "amber.hpp"
_control ctrlSetBackgroundColor [UI_AMBER_ERROR_PANEL,1];
_control ctrlSetTextColor [UI_AMBER_ERROR_TEXT,1];
```
