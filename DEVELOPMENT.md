> Legacy demo reference. For the reusable PHO library, see [the documentation](docs/README.md).

# PHO developer guide

Written from reading the source; not run in Roblox.

## Layout of the script
| Part | Job |
|---|---|
| `make`, `surface`, `outline`, `button` | Instance helpers |
| `build(packed, regions, masks)` | Creates the whole UI |
| `image`, `mask`, `text`, `art` | Artwork with fallbacks |
| `checkbox`, `slider`, `combo` | Widgets |
| `definitions`, `tools`, `addPanel` | Data-driven pages |
| `range` | Practice range |
| `stagePaint` | Previews for tabs 3 to 9 |
| `regions`, `masks`, packed string | Embedded artwork |

The GUI is `PlayerGui.PHOUI` and the blur is `Lighting.PHOBlur`. Running the script again destroys the old one first.

## Using PHO from another script
Settings are attributes on `PlayerGui.PHOUI.State`. From a client script, wait for `PHOUI`, then `State`, then use `GetAttribute(id)` or `GetAttributeChangedSignal(id)`.

- Checkboxes are booleans, sliders are numbers from 0 to 100, dropdowns are the selected text.
- `Tab` holds the current tab name.
- `RangeHits`, `RangeShots`, `RangeStreak`, `SnapHits`, `SnapShots`, `SnapStreak` hold practice scores.
- Treat attributes as **read-only**. Setting one does not update the widget.
- To hide the menu, fire the BindableEvent `PHOUI.Minimize`.
- A script that waited on an old `PHOUI` must reconnect if PHO is re-run.

### Linked settings
- `Particles2` shares its value with `Particles`.
- `LabFire` shares its value with `Autofire`.
- `LabFov` and `Fov` move together and start at 72.
- `LINKED = false` keeps other checkboxes independent. `true` makes checkboxes in the same group switch together.

## Frame loop
One `RenderStepped` connection updates the fade, blur, widget animations, particles and the current preview (previews repaint at up to 30 per second). Connections are disconnected when the GUI is destroyed.

## Customizing
**Add a toggle or slider:** edit `definitions`.
- Toggle: a string, `"UniqueId|Label"`. Add `UniqueId=true` to `defaults` to start it on.
- Slider: a table, `{"UniqueId", "Label", initial}`.
- Button: `"!Name|Label"`, handled in `command`.

Panels are 245 px tall. A toggle uses 34 px and a slider 54 px, starting at 45 px, and most panels are already full.

**Add a tab:** update `tabs`, `definitions`, the `for i=1,9` loop, the sidebar positions and `stagePaint`. Tab 9 is treated specially as Configs in `selectTab`.

**Dropdowns:** they appear only on the Original UI page. Within one dropdown, either every item must have an entry in `regions` or none should. Mixing them can cause an error on selection.

**Profile card:** `"bouy"` and `"25.09.2023"` are hard-coded in the `account` block.

**Accent color:** change `accent` at the top. Some artwork and preview colors are set separately.

**Label mismatch:** `regions` has `Prefer a pont` and `ignore limbs when moving`, while the widgets use `Prefer a point` and `Ignore limbs when moving`. Those two labels use the fallback font.

## Reuse: current limits
PHO is one LocalScript that builds itself on run. It has no `require`-able interface, so to reuse it today you copy the script and edit `definitions`.

A reusable version would need:
1. A ModuleScript that returns a constructor.
2. Title, profile, hotkey, tabs and pages passed in as configuration.
3. Artwork data in its own module.
4. Practice range and previews separated from the window and widgets.
5. Public get, set, change-event and destroy methods.
6. A unique GUI name per instance.
