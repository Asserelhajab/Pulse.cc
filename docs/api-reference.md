# API reference

Version **1.0.0**. All examples assume `PHO` was required from the imported ModuleScript and run on the client. A method returning `self` supports chaining. Except for `Destroy`, methods on destroyed objects raise an error.

## Library

| Member | Result |
| --- | --- |
| `PHO.Version` | `"1.0.0"` |
| `PHO.DefaultTheme` | Frozen default palette; copy it or pass overrides |
| `PHO.CreateWindow(options?)` | New independent window |

Requiring the module does not construct a GUI. `CreateWindow` requires a LocalScript/client environment with a LocalPlayer. `options` defaults to an empty table.

### Window options

| Field | Type | Default | Rules and effect |
| --- | --- | --- | --- |
| `Title` | string | `"PHO"` | Nonempty sidebar title |
| `Subtitle` | string | `"Reusable interface"` | Secondary sidebar text |
| `ToggleKey` | Enum.KeyCode | `Insert` | Cannot be `Unknown`; ignored while typing or when Roblox processed input |
| `Visible` | boolean | `true` | Initial visibility |
| `Parent` | PlayerGui | LocalPlayer's PlayerGui | Must be a PlayerGui; constructor waits for the default if needed |
| `DisplayOrder` | integer | `30` | Between -100000 and 100000 |
| `Scale` | number | `1` | 0.25–2; capped further so the fixed design fits the viewport |
| `AnimationDuration` | number | `0.18` | Seconds, 0–5; zero applies transitions instantly |
| `ReducedMotion` | boolean | `false` | Makes menu and blur transitions immediate |
| `ReopenButton` | boolean | `true` | Shows a floating P button while hidden |
| `Theme` | table | default palette | Partial Color3 token overrides; unknown tokens raise an error |
| `Blur` | table | `{Enabled=true, Size=18}` | Native blur options below |
| `Blur.Enabled` | boolean | `true` | Whether an open window requests blur |
| `Blur.Size` | number | `18` | Blur radius, 0–56 pixels |

False booleans and numeric zero are preserved as supplied. Options with invalid documented types raise an error. Undocumented extra option fields have no effect; do not rely on them as extensions.

## Window methods

| Method | Return | Behavior |
| --- | --- | --- |
| `AddTab({Name, Id?})` | Tab | Append tab; first tab selects itself |
| `SelectTab(id)` | window | Select tab by stable ID; unknown ID raises an error |
| `Show()` | window | Enable GUI if needed and show window |
| `Hide()` | window | Close window and release focus, popup, capture, drag |
| `Toggle()` | window | Invert requested menu visibility |
| `SetVisible(boolean)` | window | Explicit form of Show/Hide |
| `IsVisible()` | boolean | True when requested open and ScreenGui.Enabled is true |
| `SetToggleKey(Enum.KeyCode)` | window | Replace menu shortcut |
| `SetBlur({Enabled?, Size?})` | window | Update supplied blur fields, preserve the others |
| `SetReducedMotion(boolean)` | window | Switch transitions to/from immediate mode |
| `SetScale(number)` | window | Set requested scale from 0.25 to 2, then fit viewport |
| `Center()` | window | Remove saved drag position and center in usable viewport |
| `SetTheme(overrides)` | window | Merge partial theme and repaint existing widgets |
| `GetTheme()` | table | Independent shallow copy of current theme |
| `GetControl(id)` | handle or nil | Look up a value control |
| `GetValue(id)` | value | Read current value; unknown ID raises an error |
| `SetValue(id, value, silent?)` | window | Validate, normalize, paint, and optionally notify |
| `GetValues()` | table | Independent shallow copy of all value controls |
| `ApplyValues(values, silent?)` | window | Validate the entire batch before applying any value |
| `Reset(silent?)` | window | Restore control defaults only |
| `ExportConfig()` | string | JSON `{Version=1, Values=...}`; keybinds become key names |
| `ImportConfig(json, silent?)` | window | Validate JSON/version/IDs/types and apply values as a batch |
| `Destroy()` | nothing | Idempotently remove all resources owned by the window |

`silent` defaults to false. It suppresses both control `Changed`/`Callback` and window `Changed` notifications for value changes. Validation and repaint still occur.

`Reset` does not reset theme, scale, blur, window position, selected tab, or visibility on its own. If controls' callbacks change those properties, a nonsilent reset invokes those callbacks for changed values. Defaults already equal to their current values do not produce notifications.

### Window fields and signals

| Field | Type / arguments | Purpose |
| --- | --- | --- |
| `Gui` | ScreenGui | Root GUI for explicit ownership/integration |
| `Changed` | Signal `(id, value)` | Any changed value control |
| `VisibilityChanged` | Signal `(visible)` | A change requested through Show/Hide/Toggle/SetVisible |
| `Destroyed` | Signal `()` | Window teardown; intended for consumers to release their own resources |

Treat `Gui` as library-owned. Destroying it directly triggers window cleanup. Setting `Gui.Enabled=false` clears active input and disables this window's blur, but does not fire `VisibilityChanged` or discard the requested open state. Use public visibility methods for ordinary integration. Underscore-prefixed fields are implementation details.

## Tabs and sections

### `window:AddTab(options)`

| Field | Type | Default |
| --- | --- | --- |
| `Name` | nonempty string | required |
| `Id` | nonempty string | `Name` |

IDs must be unique within the window. Display names may repeat if IDs differ.

| Tab member | Behavior |
| --- | --- |
| `Id`, `Name` | Identity and display name; treat as read-only |
| `Select()` | Select this page; returns tab |
| `AddSection({Title, Column?})` | Create and return section |
| `Destroy()` | Destroy contained sections and widgets; if selected, select first remaining tab |

The sidebar scrolls as tabs are added. Removing the last tab leaves an empty state and allows a new first tab to be created.

### `tab:AddSection(options)`

| Field | Type | Default |
| --- | --- | --- |
| `Title` | nonempty string | required |
| `Column` | number, 1 or 2 | `1` |

Each column stacks its sections in creation order. Each section stacks its controls and grows automatically. Section titles do not need to be unique. `section.Instance` is the panel Frame. `section:Destroy()` removes the panel, all its controls, their values, and their listeners.

## Common control options

| Field | Type | Default | Applies to |
| --- | --- | --- | --- |
| `Id` | nonempty string | required | Toggle, Slider, Dropdown, Textbox, Keybind |
| `Text` | string | Id, otherwise widget kind | All controls |
| `Disabled` | boolean | `false` | All controls |
| `Callback` | function | none | Value changes; for Button, presses |
| `Default` | control-specific | see below | Value controls |

IDs are unique **across all tabs and sections in the same window**. A separate window may reuse them. Buttons and labels do not publish values, do not appear in snapshots, and do not need IDs. Use their returned handles directly.

### Common handle members

| Member | Meaning |
| --- | --- |
| `Id`, `Kind`, `Instance`, `Disabled` | Identity, widget type, root GUI, disabled state; read-only convention |
| `Changed` | Signal `(value)` for value controls |
| `GetValue()` | Read the value; buttons/labels have no meaningful stored value |
| `SetValue(value, silent?)` | Validate/normalize and update value; raises for buttons/labels; returns handle |
| `SetDisabled(boolean)` | Disable user interaction; returns handle |
| `SetText(string)` | Update display label, leaving ID/value unchanged; returns handle |
| `Destroy()` | Idempotently remove widget, state, listeners, and ID registration |

Disabled controls remain addressable through application code: `SetValue` can still update them. A disabled Button's `Press()` is ignored. Disabling an active slider stops its drag; disabling a dropdown closes it; disabling a textbox releases focus; disabling a keybind cancels key capture.

A destroyed value control's ID can be reused by a new control. `window:GetControl(id)` returns nil after removal.

## Toggle

```lua
local hints = section:AddToggle({
    Id = "Hints", Text = "Show hints", Default = true,
    Callback = function(enabled) print(enabled) end,
})
hints:SetValue(false)
```

Value type: boolean. Default: false. Other types raise an error; numeric 0/1 are not accepted as booleans. Clicking toggles once. Equal assignments do not notify.

## Slider

```lua
local opacity = section:AddSlider({
    Id = "Opacity", Text = "Opacity", Min = 0, Max = 1,
    Step = 0.05, Default = 0.75, Suffix = "",
})
```

| Field | Type | Default | Rules |
| --- | --- | --- | --- |
| `Min` | finite number | `0` | Must be below Max |
| `Max` | finite number | `100` | Must be above Min |
| `Step` | finite positive number | `1` | Snapping interval anchored at Min |
| `Default` | finite number | Min | Normalized exactly like later values |
| `Suffix` | string | `""` | Display-only text, e.g. `%` or ` px` |

Assignments clamp to range and snap to the nearest step. Decimal normalization uses ten significant digits. An explicit assignment of Max remains Max even if the range is not divisible by Step. NaN and infinity are rejected. Use ordinary UI-sized ranges and steps.

Dragging updates continuously. Click the value field to type a number; losing focus or pressing Enter commits a finite number. A matching suffix is accepted and removed before parsing. Invalid typed input restores the current value. Arrow/D-pad keys step the control while its track is selected through Roblox GUI navigation.

## Dropdown

```lua
local quality = section:AddDropdown({
    Id = "Quality", Text = "Quality",
    Options = { "Low", "Medium", "High" }, Default = "Medium",
})
quality:SetValue("High")
quality:SetOptions({ "Balanced", "Performance" }, "Balanced")
```

| Field | Type | Default |
| --- | --- | --- |
| `Options` | dense array of unique, nonempty strings | required |
| `Default` | one of the strings | first option |

The stored value is the selected **string**, not an index. Empty choices, duplicate choices, holes/non-array keys, and unknown selected values raise an error. One popup is open per window. Long lists scroll; a popup is positioned above/below its anchor within the window.

`dropdown:SetOptions(items, preferredValue?, silent?)` returns the handle. It validates before replacing the list, closes any popup, and selects `preferredValue`, otherwise the current value if still present, otherwise the first option. If the original reset default disappears, the first new option becomes its replacement default. A changed selection follows normal notification rules. Keep choices compatible with saved profiles or explicitly migrate them before import.

## Textbox

```lua
local nickname = section:AddTextbox({
    Id = "Nickname", Text = "Display name", Default = "Guest",
    Placeholder = "Your display name", MaxLength = 24,
})
```

| Field | Type | Default |
| --- | --- | --- |
| `Default` | valid UTF-8 string | `""` |
| `Placeholder` | string | `"Enter text"` |
| `MaxLength` | integer 0–10000 | `256` |

The value commits on focus loss/Enter. It does not notify for every keystroke. Programmatic assignments update immediately. Text is truncated by UTF-8 code points, so a multibyte character is not split. Combining sequences and emoji joined from several code points can still count as multiple characters. Invalid UTF-8 is rejected. This widget stores a plain single-line string; add application-specific validation in your integration.

## Button

```lua
local reset = section:AddButton({
    Text = "Restore defaults",
    Callback = function() window:Reset() end,
})
reset:Press()
```

`Callback()` receives no arguments. `Press()` executes it unless disabled and returns the handle. A programmatic press is allowed even if its tab is hidden; physical clicks require the active visible tab. Buttons do not appear in saved values. Callback errors are warned and isolated. If an action yields, repeated presses can overlap; disable the button around long work in your own callback when needed.

## Label

```lua
local status = section:AddLabel({ Text = "Ready.", Height = 62 })
status:SetText("Preferences loaded.")
section:AddLabel("A shorter construction form.")
```

`Height` is a number from 22 to 1000, default 44 design pixels. Labels wrap within that fixed height. Choose enough height for your text; they do not automatically grow vertically. Text uses `RichText=false`. Labels do not publish state.

## Keybind

```lua
local action = section:AddKeybind({
    Id = "ActionKey", Text = "Example action", Default = Enum.KeyCode.K,
    Callback = function(key) print("New binding:", key.Name) end,
    OnPressed = function(inputObject) print("Action pressed", inputObject.KeyCode) end,
})
action.Pressed:Connect(function(inputObject) print(inputObject.KeyCode.Name) end)
```

Value type: Enum.KeyCode other than Unknown. Default: K. `Callback(key)`/`Changed(key)` report a **binding change**. `OnPressed(inputObject)`/`Pressed(inputObject)` report pressing the bound key. Press events require the owning window to be visible, its tab selected, and the control enabled. Processed input and typing are ignored.

Click the key button to capture the next valid, unprocessed key. Escape cancels. A captured key does not also trigger that window's menu toggle or keybind actions for the same input. Hide, tab change, focus loss, or destruction cancels capture. The menu's ToggleKey is independent; prefer a different key for an action.

## Signals

Public signals support:

| Call | Result |
| --- | --- |
| `signal:Connect(function(...) ... end)` | Connection with `Connected` and `Disconnect()` |
| `signal:Once(function(...) ... end)` | Connection that disconnects before its first callback |
| `connection:Disconnect()` | Idempotently stop receiving notifications |

Callbacks run synchronously in connection order. Errors are caught, warned, and do not prevent later listeners. A listener added during a notification starts on the next notification. A listener disconnected before its turn is skipped. Keep callbacks fast; move slow work into an explicit task or application queue. Signals are owned by their window/control and are destroyed with it. See [state and events](state-and-events.md) for ordering and reentrancy guidance.
