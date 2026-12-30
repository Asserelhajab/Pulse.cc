# Getting started

PHO runs in a Roblox client LocalScript. A server Script can store or validate application data, but cannot create this client menu through `PHO.CreateWindow`.

## Try the complete demo

1. Open [`dist/PHO-demo.rbxlx`](../dist/PHO-demo.rbxlx) in GitHub and download the raw file. Saving the GitHub HTML page will not produce a valid place file.
2. Open the downloaded file with Roblox Studio.
3. Press **Play** so a local player and PlayerGui exist.
4. Open **View → Output** to inspect callbacks or errors.
5. Test General, Appearance, and Profiles. Drag the narrow top edge to move the window.
6. On Appearance, turn Menu blur off/on and adjust Blur strength. Use the scene behind the menu to judge the result.

The demo is a separate place. To add the module to an existing project, follow the next section instead.

## Install the module model

1. Download the raw [`dist/PHO.rbxmx`](../dist/PHO.rbxmx) file.
2. Open your own place in Studio.
3. In Explorer, right-click **ReplicatedStorage** and choose **Insert from File…**.
4. Select `PHO.rbxmx`.
5. Verify the imported object is a ModuleScript named `PHO`, directly beneath ReplicatedStorage.

It must contain these child ModuleScripts:

| Child name | Source file |
| --- | --- |
| `Window` | `src/Window.luau` |
| `Controls` | `src/Controls.luau` |
| `Blur` | `src/Blur.luau` |
| `Theme` | `src/Theme.luau` |
| `Signal` | `src/Signal.luau` |
| `Util` | `src/Util.luau` |
| `Logo` | `src/Logo.luau` |

The parent `PHO` ModuleScript contains `src/init.luau`. Do not rename the helper children: internal `require` calls use those names.

## Manual source installation

If you prefer pasting source:

1. Create a ModuleScript named `PHO` in ReplicatedStorage.
2. Paste `src/init.luau` into it.
3. Create each child ModuleScript from the table above **inside PHO**.
4. Paste each matching file's contents into its child.
5. Add your consumer LocalScript to StarterPlayerScripts.

Copying only `init.luau` is insufficient because it imports its children. A Folder named `PHO` is also insufficient: `require` needs the parent to be a ModuleScript.

## Rojo projects

The repository includes two project files:

| Project | Purpose |
| --- | --- |
| `default.project.json` | Map PHO to ReplicatedStorage and the gallery to StarterPlayerScripts |
| `library.project.json` | Map only the reusable module, useful for a model build |

Run the demo mapping:

```sh
rojo serve default.project.json
```

For a source project you already own, add this entry under its ReplicatedStorage mapping:

```json
"PHO": { "$path": "path/to/Pulse.cc/src" }
```

Replace the example path with the actual location relative to your project JSON. Rojo turns the `src` directory into a ModuleScript because it contains `init.luau`; the other files become child ModuleScripts. The reusable module is mapped to ReplicatedStorage.

You can optionally produce assets with Rojo:

```sh
rojo build library.project.json -o PHO.rbxmx
rojo build default.project.json -o PHO-rojo-demo.rbxlx
```

The repository's Python build also adds simple world scenery to its demo place. Its generated model contains the same module sources.

## Build your first menu

Create a LocalScript named `MyMenu` beneath **StarterPlayer → StarterPlayerScripts**:

```lua
local PHO = require(game:GetService("ReplicatedStorage"):WaitForChild("PHO"))

local window = PHO.CreateWindow({
    Title = "My project",
    Subtitle = "Preferences",
    ToggleKey = Enum.KeyCode.Insert,
    Blur = { Enabled = true, Size = 18 },
})

local tab = window:AddTab({ Id = "preferences", Name = "Preferences" })
local section = tab:AddSection({ Title = "General", Column = 1 })

local hints = section:AddToggle({
    Id = "ShowHints", Text = "Show hints", Default = true,
    Callback = function(enabled)
        print("ShowHints changed to", enabled)
    end,
})

section:AddButton({
    Text = "Restore defaults",
    Callback = function() window:Reset() end,
})

print("Initial state:", hints:GetValue())
script.Destroying:Connect(function() window:Destroy() end)
```

Press Play. Changing the toggle prints a message. The initial default is available immediately and does not trigger `Callback`; this avoids unexpectedly running application actions while the menu is being constructed.

## Add another column or tab

```lua
local display = tab:AddSection({ Title = "Display", Column = 2 })
display:AddDropdown({
    Id = "DetailLevel", Text = "Detail level",
    Options = { "Low", "Medium", "High" }, Default = "Medium",
})

local help = window:AddTab({ Id = "help", Name = "Help" })
help:AddSection({ Title = "About" }):AddLabel("Welcome to the project.")
```

The first tab becomes selected automatically. All IDs for value controls share one namespace inside the window, including controls on other tabs. Sections grow vertically, and each tab scrolls when content exceeds the page.

## Make controls affect your application

Either pass `Callback` when creating a control, connect its `Changed` signal, or connect `window.Changed` for all value changes.

```lua
local function applyHints(enabled)
    print(enabled and "Display hints" or "Hide hints")
end

hints.Changed:Connect(applyHints)
applyHints(hints:GetValue())
```

Replace the print with your own application behavior. If behavior needs server authority, validate it on the server; do not treat a UI value as trusted server data.

## Inputs and cleanup

| Action | Input |
| --- | --- |
| Toggle menu | Insert by default; configurable per window |
| Close menu | Top-right × |
| Reopen on touch | Floating P button |
| Move menu | Drag the thin top edge above the selected tab title |
| Change a slider | Drag its track, or type into its value field |
| Confirm typed input | Enter or move focus away |
| Close a dropdown | Escape, outside click, scrolling, tab change, or hiding |
| Rebind a key | Click its key button and press a key; Escape cancels |

When a UI owner is removed, call `window:Destroy()`. This removes its ScreenGui, blur, widgets, signals, and global input connections. The example hooks its own LocalScript's destruction for that reason. Running the constructor again creates another independent window; it does not guess which old instance to remove.
