> This guide describes the original self-running demo. For the reusable module, start with the [main README](../README.md).

# PHO

A client-side Roblox menu UI with an animated window, a 2D practice range and visual previews, in one LocalScript.

> PHO's aim, ESP-style, crosshair and world options draw sample shapes inside the menu. They do not move your camera, read other players or change gameplay.

## Contents
- [Features](#features)
- [Installation](#installation)
- [Controls](#controls)
- [Tabs](#tabs)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Documentation](#documentation)
- [Contributing](#contributing)
- [License](#license)

## Features
- Draggable window that scales to the screen, with mouse and touch input
- Background blur that fades with the menu
- Checkboxes, sliders and dropdowns that publish their values as attributes
- Aim and snap practice with hit, accuracy and streak counters
- Player, world, crosshair and item previews
- Two save slots for the current session
- No HTTP calls or external assets

## Installation
1. Open your place in Roblox Studio.
2. In **StarterPlayer > StarterPlayerScripts**, insert a **LocalScript** named `PHO`.
3. Paste in the contents of [`PHO.client.lua`](../PHO.client.lua).
4. Press **Play**.

Rojo users: map `PHO.client.lua` to a LocalScript in `StarterPlayerScripts`; the `.client.lua` suffix makes it a LocalScript.

## Controls
| Action | Input |
|---|---|
| Show or hide | `Insert`, or `Right Shift` when a `HATUI` gui exists |
| Hide | Click or tap the logo |
| Return | Click or tap the small logo |
| Move window | Drag the logo or the top edge |
| Close dropdown | `Esc` or click outside |
| Type a slider value | `Ctrl` + click |

## Tabs
| Tab | Contents |
|---|---|
| Legit Bot | Aim practice; **Original UI** opens the demo controls |
| Rage Bot | Snap practice |
| Anti-Aims | Direction and angle preview |
| Players | Sample figure preview |
| World | Sky and weather preview |
| View | Crosshair preview |
| Main | Particles, window and interface settings |
| Inventory | Sample item card |
| Configs | Save, load, clear, reset, recenter |

## Configuration
Edit the constants at the top of the script:

| Constant | Default | Effect |
|---|---|---|
| `BLUR_SIZE` | `18` | Blur strength from 0 to 56; `0` disables it |
| `LINKED` | `false` | When `true`, grouped checkboxes switch together |

The blur is a `BlurEffect` named `PHOBlur` in `Lighting`, created on your client. It blurs the 3D world, not other GUIs.

## Troubleshooting
| Symptom | Check |
|---|---|
| Plain text and simple icons | The artwork texture failed to load. Check Output and your experience's Mesh and Image API settings |
| `Insert` does nothing | Make sure no text box is focused. With `HATUI` present, use `Right Shift` |
| No blur | Confirm `BLUR_SIZE` is above 0 and your graphics quality shows post effects |
| Saves disappeared | Slots last only for the current session |

## Documentation
- [Developer guide](../DEVELOPMENT.md)
- [Settings reference](../SETTINGS.md)

## Contributing
Open an issue describing the change, then send a pull request. Test in Studio with both mouse and device emulation, and keep attribute IDs unique.

## License
The script ends with an MIT notice, Copyright (c) 2014-2022 Omar Cornut; keep it in copies. The repository LICENSE is Apache-2.0. Preserve the embedded MIT notice as well; see [third-party notices](../THIRD_PARTY_NOTICES.md).
