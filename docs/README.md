# PHO UI documentation

This documentation covers the reusable ModuleScript in `src`, version **1.0.0**. Start with [Getting started](getting-started.md) if you have never installed a Roblox module before.

## Find the right guide

| You want to… | Read |
| --- | --- |
| Open the ready-made demonstration | [Getting started](getting-started.md#try-the-complete-demo) |
| Install PHO in your own experience | [Installation](getting-started.md#install-the-module-model) |
| Set up source files with Rojo | [Rojo projects](getting-started.md#rojo-projects) |
| Create a menu and controls | [First menu](getting-started.md#build-your-first-menu) |
| Find an exact option, method, or default | [API reference](api-reference.md) |
| Connect controls to application behavior | [State and events](state-and-events.md) |
| Save and restore settings | [JSON profiles](state-and-events.md#json-profiles) |
| Change the menu blur | [Menu blur](menu-blur.md) |
| Change colors, layout, or size | [Themes and layout](theming-and-layout.md) |
| Migrate the original LocalScript | [Migration](migration.md) |
| Resolve a runtime or installation error | [Troubleshooting](troubleshooting.md) |
| Modify or contribute to the library | [Development](development.md) |
| Use the original practice-range demo | [Legacy demo](legacy-demo.md) |

## Core concepts

| Object | Created by | Owns |
| --- | --- | --- |
| Library | `require(PHO)` | Constructors and default theme |
| Window | `PHO.CreateWindow(options)` | GUI, input listeners, blur, state, tabs |
| Tab | `window:AddTab(options)` | Scrollable page and two layout columns |
| Section | `tab:AddSection(options)` | Titled panel and stacked controls |
| Handle | `section:AddToggle(options)` and related constructors | Widget, value, validation, signals, cleanup |

Value controls have stable, unique string IDs **within a window**. A display label may change without changing its ID. Keep the handle if you plan to update or remove a widget later.

The library creates client UI. Its callbacks are where your own application reacts to settings. Saving JSON does not automatically persist it across visits.

## Complete runnable examples

- [`minimal.client.luau`](../examples/minimal.client.luau): a compact menu with three value controls and reset.
- [`demo.client.luau`](../examples/demo.client.luau): all seven widgets, menu effects, theme updates, and session profiles.

Copy exactly one example into StarterPlayerScripts after installing PHO in ReplicatedStorage. Running both intentionally creates two independent windows; give them different toggle keys if you do so.
