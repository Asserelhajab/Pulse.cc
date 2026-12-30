# Development and testing

The library is written in Roblox Luau and has no runtime package dependencies. Python is only used to build XML assets and assemble the automated test runner.

## Architecture

| Module | Responsibility | Main boundary |
| --- | --- | --- |
| init | Public constructor, version, default theme | Refuse server construction |
| Window | GUI hierarchy, tabs/sections, input, settings, profiles | All values isolated per window |
| Controls | Widget construction and handles | Normalize before committing state |
| Blur | Owned native effect and transition cancellation | Never mutate unrelated effects |
| Theme | Palette and validation | Color3 tokens, known names only |
| Signal | Ordered notifications and listener isolation | Disconnect safely while notifying |
| Util | GUI primitives and cleanup stack | Reverse-order, idempotent cleanup |
| Logo | Preserved original vector masks | Local data, no network/asset initialization |

Internal modules use `require(script.Parent.<Module>)`; the root uses `require(script.Window)`. Keep the model hierarchy and sibling names consistent. Underscore-prefixed fields are private implementation details.

## Ownership

The returned window owns its ScreenGui, blur, global input/camera listeners, tabs, sections, controls, and signals. A section owns its controls. A control owns its UI, theme subscription, local/global listeners, and dropdown popup if present.

Destroying a control unregisters its value and ID so the ID can be reused. Destroying a section/tab recursively releases descendants. Destroying the ScreenGui directly calls the window's cleanup path. Destroy is idempotent at every level.

Each window tracks only its own blur and unique GUI. There is no global singleton registry that destroys a previous consumer's window. Application ownership is explicit: keep the handle and call Destroy when its feature is removed.

## Animation and event cost

Menu opacity and blur use TweenService. A new transition disconnects and cancels the previous completion path and advances a generation counter. A cancelled close cannot later hide a reopened menu.

Layout uses Roblox's automatic sizing/list layouts and scroll canvases. Theme updates repaint on request. The reusable module does not maintain a RenderStepped loop, particle engine, or continuously repainted preview. Input listeners are attached while widgets are alive and removed on destruction.

The logo uses multiple small local Frames. If you need a much larger number of simultaneous windows, measure instance count on your target devices and consider replacing the logo with an experience-owned image asset in your own fork.

## Build

Requirements: Python 3.10+ and the repository sources. No Python packages are needed.

```sh
python3 scripts/build.py
```

Outputs:

| File | Contents |
| --- | --- |
| dist/PHO.rbxmx | Root PHO ModuleScript plus seven children |
| dist/PHO-demo.rbxlx | Same module, gallery LocalScript, baseplate/spawn, blur sample scenery |

The builder uses XML escaping, unique referents, and deterministic source order. Run it after source/example changes so committed distribution files stay synchronized. XML construction is not an engine load test. `scripts/check.py` verifies relative documentation links, unique XML referents, and exact agreement between embedded sources and the current source/example files.

Rojo users can also build from library.project.json/default.project.json. Python's demo adds scenery; the Rojo demo mapping focuses on script placement.

## Validation

Install the official [Luau command-line tools](https://github.com/luau-lang/luau/releases), then run:

```sh
python3 scripts/test.py
python3 scripts/check.py
```

Or provide exact executable paths:

```sh
python3 scripts/test.py --luau /path/to/luau --compiler /path/to/luau-compile
```

The runner compiles all files under src and examples with the real Luau compiler, assembles their module loaders in a temporary directory, and runs tests in the real Luau VM using an explicit Roblox mock. It also executes both examples against the same environment and checks that destruction releases event connections.

The behavioral cases cover:

- Constructor/type validation, duplicate IDs, defaults, and client-only construction.
- Toggle behavior; slider snapping, clamping, decimals, and finite-number checks.
- Dropdown membership, changing lists, and repeated-list listener cleanup.
- UTF-8 textbox limits and disabled controls.
- Snapshots, per-control/window events, silent updates, and batch validation.
- Config schema boundaries and key-name conversion.
- Independent windows, blur ownership, rapid transition cancellation, and reduced motion.
- Processed/focused input, hidden controls, key capture, dropdown dismissal, and drag cancellation.
- Viewport/camera changes and repeated creation/destruction.
- Signal Once/disconnect behavior and error isolation.

### What the tests cannot establish

The doubles do not emulate Roblox rendering, automatic layouts, actual GUI hit-testing, a GPU post-processing pipeline, or device-specific touch behavior. The JSON service double tests data shape and conversion; JSON syntax itself is delegated to Roblox HttpService at runtime. XML parse/source checks do not prove Studio can render or load the place correctly.

The initial implementation was compiled and behaviorally tested with Luau **0.751**. It was not run in Roblox Studio in the authoring environment. Complete the following target-engine checks before treating a release as visually verified.

### Studio acceptance checks

| Area | Check |
| --- | --- |
| Import | Insert PHO.rbxmx into ReplicatedStorage and confirm child modules |
| Demo place | Open PHO-demo.rbxlx and Play; inspect Output for errors |
| Layout | Tabs/panels stack correctly, scroll, and remain within the window |
| Inputs | Toggle, drag sliders, type values/text, select dropdown items, rebind keys |
| Visibility | Spam Insert/×/P; final opacity and blur agree with final state |
| Blur | Compare on/off with visible 3D scenery at low/high graphics |
| Touch | Use Device Emulator, then test on a real target device |
| Resize | Rotate/resize viewport and verify window remains accessible |
| State | Save, change, load, reset, and reject incompatible profiles |
| Cleanup | Destroy menu during interaction; verify no owned blur/GUI remains |
| Multiple windows | Give them different hotkeys and verify independent state/cleanup |

## Changing the API

Keep validation before mutation, especially for batch/profile imports. Use stable IDs in examples. Extend the API table and relevant guide whenever adding a public member. Keep new widget behavior out of unrelated application logic.

For a new control, add its implementation to Controls, expose it on Section, document its accepted value/default/normalization, and add tests for meaningful failure cases and lifecycle behavior. Do not copy the existing no-state Button behavior if the new widget needs persisted values.

## Contribution workflow

1. Work on a feature branch.
2. Change source and relevant guides/examples.
3. Run compile/behavior tests and the build.
4. Check generated distributions are current and relative documentation links resolve.
5. Run the relevant Studio acceptance checks when Studio is available.
6. Describe changed behavior, validation, and any unverified engine behavior in the pull request.

The original PHO.client.lua and its old guides remain available for existing users. Changes to the reusable module should not silently rewrite that independent demo or remove its source/license notices.
