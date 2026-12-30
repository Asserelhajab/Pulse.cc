# State and events

PHO's state is scoped to a window. Every value control registers its ID, normalized default, read/write behavior, and current value. Buttons and labels do not register values.

## Stable IDs and mutable labels

```lua
local hints = section:AddToggle({ Id = "ShowHints", Text = "Show hints", Default = true })
hints:SetText("Display help hints")
print(window:GetValue("ShowHints"))
```

Changing a label leaves the ID and value unchanged. Keep IDs stable across releases if you want existing profiles to keep loading. IDs are case-sensitive. `ShowHints` and `showHints` are different; an identical ID on another tab in the same window is rejected.

## Three ways to observe changes

| Hook | Arguments | Scope |
| --- | --- | --- |
| Constructor `Callback` | `(value)` | One value control |
| `handle.Changed` | `(value)` | One value control; multiple listeners allowed |
| `window.Changed` | `(id, value)` | Any value control in this window |

The constructor Callback is connected to the handle's Changed signal during creation. Later Changed listeners run after it. The window signal runs after the handle signal for that update. Buttons use Callback for a press instead. Keybind OnPressed/Pressed are separate from value changes.

Creating a control publishes its normalized default without notifications. If your application needs initial state applied, call its handler once yourself:

```lua
local function applyVolume(value)
    print("Requested volume:", value)
end
local volume = section:AddSlider({ Id = "Volume", Default = 60, Callback = applyVolume })
applyVolume(volume:GetValue())
```

## Normal and silent writes

```lua
volume:SetValue(75)
window:SetValue("Volume", 80)
window:SetValue("Volume", 60, true)
```

The first two writes notify when the normalized value differs. The last write updates state and UI without notifications. `true` is the optional `silent` argument. Equal normalized assignments do nothing: assigning 51 to a slider with Step=5 may normalize to its existing 50 and therefore produce no event.

Disabling a widget prevents user input, while programmatic writes remain available. This lets your application show a server-provided value in a read-only control. Disabled Button presses are ignored even when called programmatically.

## Batch updates

```lua
window:ApplyValues({ Hints = true, Volume = 35, Quality = "Medium" })
```

PHO first validates every ID and normalizes every proposed value. If any entry is invalid, no value is applied. It then commits all changed values silently, before delivering notifications in alphabetical ID order. A callback for Hints can read the newly committed Volume and Quality values.

This is atomic validation and state commit, not a transaction around application side effects. An error inside your callback does not roll back state. A callback can also change values again or destroy controls. Later notifications observe the live values at their delivery time; avoid mutating the same batch from its callbacks when you need one stable application snapshot.

Use a silent batch and one explicit application update for tightly coupled settings:

```lua
window:ApplyValues({ Hints = true, Volume = 35 }, true)
local snapshot = window:GetValues()
print("Apply once:", snapshot.Hints, snapshot.Volume)
```

`GetValues()` returns a copy. Editing that table does not change widgets. Its values are primitive booleans, numbers, strings, or Enum.KeyCode items. Use SetValue/ApplyValues to change the actual state.

## Reset

`window:Reset()` applies each existing control's default through the same batch mechanism. It notifies only for changed values. `Reset(true)` stays silent. Removed controls are absent; new controls use their own defaults.

A reset restores values, not the entire window. If an Appearance control changes blur through a callback, nonsilent Reset invokes that callback when its value changes. Silent Reset does not call application integrations. If you have changed a window property directly, reapply its desired default yourself.

## JSON profiles

```lua
local saved = window:ExportConfig()
window:SetValue("Volume", 15)
window:ImportConfig(saved)
```

ExportConfig returns a JSON string with this schema:

```json
{
  "Version": 1,
  "Values": {
    "Hints": true,
    "Volume": 60,
    "Quality": "High",
    "ActionKey": "K"
  }
}
```

Enum.KeyCode values are encoded as their names. Import resolves those names back to Enum.KeyCode items before control validation. This avoids passing EnumItems directly into a JSON encoder.

| Import condition | Result |
| --- | --- |
| Invalid JSON or non-object result | Error |
| Missing/unsupported Version | Error |
| Missing/non-table Values | Error |
| Unknown control ID | Error before state mutation |
| Wrong value type or unavailable dropdown choice | Error before state mutation |
| Invalid key name or Unknown key | Error before state mutation |
| Valid subset of known IDs | Only supplied controls change |
| String larger than 65536 bytes | Error before decoding |

Catch errors when loading user-controlled or old profiles:

```lua
local ok, failure = pcall(function()
    window:ImportConfig(saved)
end)
if not ok then
    warn("Could not load preferences:", failure)
end
```

ImportConfig also accepts `silent=true`. Exported profiles contain only control values. They exclude theme, visibility, blur settings, selected tab, window position, and scale unless your application represents those settings as controls and restores them through callbacks.

## Session storage versus persistent storage

The complete demo stores the JSON string in a local variable. That profile disappears when the session ends. The library does not write files, clipboard content, DataStores, or external services.

For persistence, send an application-approved settings schema to your own server storage layer. Validate known keys, types, ranges, and rate limits on the server. On a later visit, pass the returned JSON or values to the constructed menu. This documentation does not add a generic remote endpoint to your experience.

## Migrating profiles

Changing an ID or removing a dropdown choice can invalidate an old profile. Migrate before importing: rename your known old keys, remove retired keys deliberately, and map removed choice names to current ones. Keep migration logic in your application, where the meaning of those settings is known. Import stays strict so misspelled IDs do not disappear silently.

## Listener ownership and reentrancy

```lua
local connection = window.Changed:Connect(function(id, value)
    print(id, value)
end)
connection:Disconnect()
```

Control signals and input listeners are released by control/window destruction. Your own connections to unrelated game objects remain your responsibility. Listen to `window.Destroyed` if a consumer has resources tied to the menu.

Signals isolate callback errors, but run synchronously and can yield. A slow callback delays later listeners; an event arriving while a callback yields can interleave with it. Prefer short state updates in callbacks and explicit queues for work that needs serial execution. Use `silent=true` when synchronizing two controls if notifying the other would create a feedback loop.

Always call `window:Destroy()` when the owning script or feature is removed. Destroy is idempotent. Ordinary calls after destruction raise a clear error instead of operating on detached GUI objects.
