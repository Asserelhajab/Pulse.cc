# PHO UI · Pulse.cc

A reusable Roblox **client UI library** with PHO's dark panels, rose accent, and original logo. Build menus from windows, tabs, sections, and controls instead of editing a self-running demo.

**[Installation](docs/getting-started.md) · [API reference](docs/api-reference.md) · [Examples](examples) · [Documentation](docs/README.md)**

## Try it in Studio

1. Download [`dist/PHO-demo.rbxlx`](dist/PHO-demo.rbxlx) using GitHub's **Download raw file** button.
2. Open it in Roblox Studio.
3. Press **Play**, then try General, Appearance, and Profiles.
4. Press **Insert** to hide/show the menu. On touch devices, use **×** and the floating **P** button.

The demo place includes scenery so the menu blur is easy to inspect. The reusable module contains UI behavior; application behavior belongs in your callbacks.

## Add PHO to your own experience

1. Download [`dist/PHO.rbxmx`](dist/PHO.rbxmx).
2. In Studio, right-click **ReplicatedStorage → Insert from File…**, then choose the file.
3. Confirm that a **ModuleScript named PHO** appears, with its helper ModuleScripts inside it.
4. Add a **LocalScript** to **StarterPlayer → StarterPlayerScripts** and paste this:

```lua
local PHO = require(game:GetService("ReplicatedStorage"):WaitForChild("PHO"))

local window = PHO.CreateWindow({
    Title = "My menu",
    Subtitle = "Made with PHO",
    ToggleKey = Enum.KeyCode.Insert,
    Blur = { Enabled = true, Size = 18 },
})

local general = window:AddTab({ Name = "General" })
local preferences = general:AddSection({ Title = "Preferences" })

preferences:AddToggle({
    Id = "Hints", Text = "Show hints", Default = true,
    Callback = function(enabled)
        print("Hints:", enabled)
    end,
})

preferences:AddSlider({
    Id = "Volume", Text = "Volume",
    Min = 0, Max = 100, Step = 1, Default = 60, Suffix = "%",
})

preferences:AddDropdown({
    Id = "Quality", Text = "Quality",
    Options = { "Low", "Medium", "High" }, Default = "High",
})

window.Changed:Connect(function(id, value)
    print(id, value)
end)

script.Destroying:Connect(function()
    window:Destroy()
end)
```

Defaults initialize the UI without firing callbacks. Apply an initial value to your application explicitly if it needs one. See [events and state](docs/state-and-events.md).

## Features

- Independent windows with unique GUI names and separate settings.
- Dynamic, scrollable tabs and sections in two columns.
- Toggle, slider, dropdown, textbox, button, label, and keybind controls.
- Mouse/touch window dragging, viewport fitting, keyboard controls, and a touch reopen button.
- Native menu blur with configurable strength, fade transitions, reduced motion, and cleanup.
- Per-control callbacks plus window-wide change events.
- Public get/set/reset methods and validated, versioned JSON configuration import/export.
- Theme tokens that recolor existing widgets.
- Explicit destruction of controls, sections, tabs, and windows.
- Native text supports custom labels. The original logo uses local vector masks.
- No runtime packages, external images, HTTP requests, or editable-image permissions required by the library.

## Repository map

| Path | Purpose |
| --- | --- |
| [`src/init.luau`](src/init.luau) | Public `PHO` module |
| [`src/Window.luau`](src/Window.luau) | Window, tab, section, input, and state lifecycle |
| [`src/Controls.luau`](src/Controls.luau) | Seven reusable controls |
| [`src/Blur.luau`](src/Blur.luau) | Owned native blur and cancellable transitions |
| [`src/Theme.luau`](src/Theme.luau) | Default palette and token validation |
| [`src/Signal.luau`](src/Signal.luau) | Change signals and listener isolation |
| [`src/Util.luau`](src/Util.luau) | Instance helpers and resource cleanup |
| [`src/Logo.luau`](src/Logo.luau) | Logo masks from the supplied source |
| [`examples/minimal.client.luau`](examples/minimal.client.luau) | Small integration example |
| [`examples/demo.client.luau`](examples/demo.client.luau) | Full gallery, themes, blur, and session profiles |
| [`dist`](dist) | Importable module and demo place |
| [`scripts`](scripts) | Deterministic build and test commands |
| [`tests`](tests) | Behavioral tests using mocked Roblox services |
| [`PHO.client.lua`](PHO.client.lua) | Original, independent demo retained for existing users |

## Rojo

For the included gallery:

```sh
rojo serve default.project.json
```

Connect Studio's Rojo plugin, sync, then Play. For your own project, map `src` to a ModuleScript named `PHO` in ReplicatedStorage. `src/init.luau` becomes that module and the sibling files become its children. The [installation guide](docs/getting-started.md#rojo-projects) includes the exact mapping.

## Documentation

| Guide | Covers |
| --- | --- |
| [Getting started](docs/getting-started.md) | Model import, manual setup, Rojo, first menu |
| [API reference](docs/api-reference.md) | Every public constructor, option, method, return value, and control |
| [State and events](docs/state-and-events.md) | Callbacks, batch updates, JSON profiles, lifecycle |
| [Menu blur](docs/menu-blur.md) | Strength, transitions, multiple menus, device limits |
| [Themes and layout](docs/theming-and-layout.md) | Palette, scaling, columns, long labels, accessibility |
| [Migration](docs/migration.md) | Moving from the original hardcoded LocalScript |
| [Troubleshooting](docs/troubleshooting.md) | Symptoms, causes, and fixes |
| [Development and testing](docs/development.md) | Architecture, build, verification limits, contribution workflow |
| [Original demo](docs/legacy-demo.md) | Existing practice-range and preview interface |

## Build and verification

Python 3.10+ and the [official Luau CLI](https://github.com/luau-lang/luau/releases) are development tools only.

```sh
python3 scripts/build.py
python3 scripts/test.py
```

`build.py` regenerates both Studio files using the standard library. `test.py` compiles the library and examples, runs behavioral tests in Luau with explicit Roblox service doubles, and executes both examples against those doubles. These checks do **not** substitute for checking rendering, touch interaction, or post-processing in Studio. See [validation](docs/development.md#validation).

## Original demo compatibility

The original top-level `PHO.client.lua` remains runnable on its own. Its attributes and preview pages are documented in [the legacy guide](docs/legacy-demo.md), [DEVELOPMENT.md](DEVELOPMENT.md), and [SETTINGS.md](SETTINGS.md). The new module has an explicit API; migration differences are documented [here](docs/migration.md).

## License

The existing repository [LICENSE](LICENSE) is Apache-2.0. Preserve the MIT notice embedded in the supplied PHO source and reproduced in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) when redistributing derived material.
