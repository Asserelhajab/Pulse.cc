# Migrating the original PHO demo

The top-level `PHO.client.lua` remains the original self-running practice-range/preview demo. The reusable module lives in `src`. The two can be used independently.

## What changes

| Original LocalScript | Reusable module |
| --- | --- |
| Builds itself when run | `require(PHO)` returns constructors; call CreateWindow |
| Hardcoded tabs and definitions | AddTab, AddSection, and Add… control constructors |
| Values exposed as read-only attributes | GetValue, SetValue, handles, and Changed signals |
| One named PHOUI; rerunning removes the prior one | Unique GUI per window; explicitly Destroy the old owner |
| 0–100 sliders | Configurable Min, Max, Step, and Suffix |
| Dropdown implementation tied to original atlas labels | Arbitrary string choices with native text |
| Save slots tied to demo commands | GetValues/ApplyValues and versioned JSON profiles |
| Fixed profile name/date in artwork | Local player's display name and library version |
| HATUI-sensitive toggle shortcut | Explicit ToggleKey per window |
| Local practice range/preview code mixed with menu code | Application behavior supplied in callbacks |

The new module is a reconstruction of the reusable UI layer, not a drop-in replacement for the demo's private `build` function. It uses native text instead of the original Poppins text atlas, so typography can differ. The dark palette, card layout, and original logo are retained.

## Replace construction

Install PHO in ReplicatedStorage and move menu construction into a separate LocalScript. A former definition such as `"ShowAccount|Show profile"` becomes:

```lua
local section = window:AddTab({ Name = "Main" }):AddSection({ Title = "Preferences" })
local showProfile = section:AddToggle({
    Id = "ShowProfile", Text = "Show profile", Default = true,
    Callback = function(value) print("Requested profile visibility", value) end,
})
```

The label and ID do not imply behavior. Connect the setting to the appropriate object in your own application. The original demo's preview pages and particle effects remain in the legacy script; the reusable module does not automatically add them to every consumer menu.

## Replace attribute reads and writes

| Original pattern | Module pattern |
| --- | --- |
| `state:GetAttribute("Fov")` | `window:GetValue("Fov")` |
| Attribute-changed connection | `window.Changed:Connect(function(id, value) ... end)` |
| Setting an attribute directly | `window:SetValue("Fov", 60)` |
| Firing the Minimize BindableEvent | `window:Hide()` |
| Looking up PlayerGui.PHOUI | Keep the returned window; its GUI is window.Gui |

The legacy demo's attributes remain read-only integration points. Setting one does not update its widget. Do not mix the legacy attribute table with the new window's state API.

## Linked settings

The original demo explicitly linked some controls. The new library keeps every registered value independent by default. Share a setting by using one application value and updating another control silently:

```lua
local first = section:AddToggle({ Id = "First", Text = "Primary setting" })
local second = section:AddToggle({ Id = "Second", Text = "Linked display" })
first.Changed:Connect(function(value) second:SetValue(value, true) end)
second.Changed:Connect(function(value) first:SetValue(value, true) end)
```

The silent writes prevent a notification loop. Only the directly changed control notifies window listeners; decide whether that matches your application's expectations.

## Existing saved data

Legacy session-slot tables are not JSON profiles and are not automatically imported. Read the values you need, map them to current IDs, then pass the known table to ApplyValues. Review dropdown strings and range changes explicitly. ExportConfig can produce the new versioned format afterward.

## Lifecycle

Store the window handle outside transient callbacks. When rebuilding the same feature, Destroy its old handle before creating the replacement. Different features may intentionally keep separate windows alive. Give simultaneous menus different ToggleKeys and coordinate Show/Hide if only one should be open at a time.
