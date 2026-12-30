# Menu blur

PHO uses Roblox's native `BlurEffect`. It blurs the **3D world across the viewport** while the menu is open. The GUI text and controls stay sharp. This is a world post-processing effect, not a frosted-glass shader confined to one panel.

## Configure it when creating a window

```lua
local window = PHO.CreateWindow({
    Blur = { Enabled = true, Size = 18 },
    AnimationDuration = 0.18,
})
```

| Setting | Default | Accepted values |
| --- | --- | --- |
| Enabled | true | boolean |
| Size | 18 | finite number from 0 to 56 pixels |
| AnimationDuration | 0.18 | finite seconds from 0 to 5; shared with window fade |
| ReducedMotion | false | boolean; makes transitions immediate |

A Size of zero produces no visible blur. Larger radii soften the world more. Rendering depends on the device and Roblox graphics settings; do not make a menu's readability depend on post-processing being available.

## Change it at runtime

```lua
window:SetBlur({ Size = 24 })
window:SetBlur({ Enabled = false })
window:SetBlur({ Enabled = true, Size = 18 })
```

Only supplied fields change. Passing an invalid Size together with Enabled does not partially apply Enabled. The effect updates immediately through a tween, or without animation in reduced-motion mode. If the menu is hidden, settings are retained for the next open; changing settings does not open it.

To expose these settings in your menu:

```lua
local appearance = window:AddTab({ Name = "Appearance" })
local effects = appearance:AddSection({ Title = "Effects" })
effects:AddToggle({
    Id = "MenuBlur", Text = "Menu blur", Default = true,
    Callback = function(value) window:SetBlur({ Enabled = value }) end,
})
effects:AddSlider({
    Id = "BlurStrength", Text = "Blur strength",
    Min = 0, Max = 56, Default = 18, Suffix = " px",
    Callback = function(value) window:SetBlur({ Size = value }) end,
})
```

These controls are application integrations; the library does not reserve those IDs or attach behavior based on a label.

## Visibility and ownership

Each window creates one uniquely named `PHO_MenuBlur_<guid>` effect in Lighting **on the client**. It modifies only that effect. It does not rename, disable, or delete an application-owned BlurEffect.

| Action | Owned blur behavior |
| --- | --- |
| Construct visible window | Requested strength applied immediately |
| Show window | Fade toward requested strength |
| Hide window | Fade toward zero, then disable |
| Reopen before hide finishes | Cancel old transition and use current open target |
| Set ReducedMotion=true | Finish at current target without an animated transition |
| Set Gui.Enabled=false externally | Immediately disable this window's blur |
| Destroy window or its ScreenGui | Cancel tween and destroy owned effect |
| Replace CurrentCamera | Effect remains in Lighting; viewport tracking updates separately |

A generation counter and disconnected completion listener prevent a cancelled hide tween from disabling a newly reopened effect. There is no per-frame loop to maintain blur.

## Several windows or other blur effects

Roblox uses the enabled BlurEffect with the greatest Size rather than adding all effects together. If another open menu requests 30 and this one requests 18, 30 takes priority. Closing this menu leaves the other menu's blur intact. An application-owned effect can also keep the world blurred after PHO closes.

To ensure only one PHO menu is visible at a time, coordinate your windows through their public Show/Hide methods. The library deliberately does not choose which unrelated window owns focus.

## Device behavior and verification

If blur is missing, verify that the menu is open, Size is above zero, and graphics quality renders post effects. In Studio, test in Play mode with a scene containing visible 3D edges; an empty sky makes blur hard to judge. Test low/high graphics and at least one target mobile device.

The automated suite verifies target values, ownership, cancellation, and cleanup using service doubles. It cannot validate the GPU result or device-specific effect quality.

## Engine references

- [BlurEffect](https://create.roblox.com/docs/reference/engine/classes/BlurEffect): strength, effect placement, and multiple-effect behavior.
- [Post-processing effects](https://create.roblox.com/docs/environment/post-processing-effects): rendering context and quality considerations.
- [CanvasGroup](https://create.roblox.com/docs/reference/engine/classes/CanvasGroup): grouped menu fading.
