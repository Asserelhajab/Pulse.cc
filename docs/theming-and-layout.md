# Themes and layout

PHO retains the supplied menu's dark background, panel cards, rose accent, and logo. Arbitrary labels use native Roblox text so adding controls does not require extending a text atlas.

## Theme tokens

Pass any subset to CreateWindow.Theme, or update an existing window with SetTheme.

| Token | Default RGB | Used for |
| --- | --- | --- |
| Background | 26, 26, 26 | Window and control tracks |
| Surface | 32, 32, 32 | Sidebar, panels, popups |
| Raised | 41, 41, 41 | Selected tabs and button surfaces |
| Border | 50, 50, 50 | Panel and control outlines |
| Text | 245, 242, 243 | Primary/active text |
| Muted | 157, 153, 154 | Secondary labels |
| Accent | 174, 139, 148 | Checkmarks, slider fills, logo, selections |
| Hover | 75, 75, 75 | Hover outlines and disabled text |

```lua
local window = PHO.CreateWindow({
    Theme = {
        Accent = Color3.fromRGB(117, 173, 230),
        Background = Color3.fromRGB(20, 23, 29),
    },
})
window:SetTheme({ Accent = Color3.fromRGB(129, 188, 158) })
```

SetTheme merges into the current theme and repaints existing widgets, including dynamically replaced dropdown choices. Unknown token names and values other than Color3 raise an error. Recoloring does not reconstruct the GUI or change values.

`window:GetTheme()` returns a copy. Editing the returned table has no effect until you pass overrides to SetTheme. `PHO.DefaultTheme` is frozen. To restore all default colors:

```lua
window:SetTheme(PHO.DefaultTheme)
```

Theme is not included in exported profiles. Represent a theme choice as a dropdown and apply its callback if your application needs it in a profile. The gallery demonstrates this pattern.

## Window size and fitting

The design canvas is 838 × 535 pixels. PHO fits that fixed canvas into the available viewport with UIScale and a margin for the top GUI inset. The Scale option is an upper requested limit; viewport fitting can reduce it further. SetScale accepts 0.25–2.

```lua
window:SetScale(0.85)
window:Center()
```

On small portrait screens, the same two-column design is scaled down; it does not reflow into a one-column mobile layout. Keep labels concise and check readability on actual target devices. The sidebar, page body, and long dropdown lists scroll independently as needed.

Dragging uses the thin top edge above the selected tab title. The window is clamped into the current viewport, including after camera replacement or viewport rotation. Center discards the dragged position. Position is session-only and is not included in exported profiles.

## Tabs and columns

```lua
local tab = window:AddTab({ Id = "preferences", Name = "Preferences" })
local left = tab:AddSection({ Title = "Audio", Column = 1 })
local right = tab:AddSection({ Title = "Display", Column = 2 })
```

Sections stack in creation order within their chosen column. Controls stack in section creation order. You do not need to calculate Y coordinates or panel heights. Removing a panel allows layout to close the gap.

Long tab names and most control captions truncate at the end. Use a short label plus a separate AddLabel explanation for detailed instructions. Labels wrap within their configured fixed Height:

```lua
left:AddLabel({
    Text = "These preferences apply to the current session until you save them.",
    Height = 82,
})
```

## Text, fonts, and assets

Widgets use GothamMedium native text, mostly at 13–14 design pixels. RichText is disabled so user-supplied strings are treated literally. The original logo is preserved as local rectangular vector masks. There is no external asset upload or editable-image initialization in the reusable module.

The original self-running demo still has its original atlas and fallback behavior. Those engine settings do not affect the new library.

## Accessibility and input

- Keep text legible against your palette and avoid expressing state by color alone; toggles also show a checkmark.
- Expose ReducedMotion if you want users to choose immediate menu transitions.
- Keep the floating reopen button enabled on devices without the chosen keyboard shortcut.
- Native GUI buttons support Roblox selection/navigation, and sliders handle left/right input on their selected tracks. Comprehensive gamepad navigation should be verified in your experience.
- Keybind actions only run on the currently selected visible tab. Use your own application input layer for global actions that must remain active with the menu closed.

PHO's ReducedMotion option is explicit. It is not automatically bound to account-wide Roblox accessibility preferences. If your application reads those preferences, pass the desired boolean into SetReducedMotion.
