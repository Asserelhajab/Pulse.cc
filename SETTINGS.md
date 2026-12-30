> Legacy demo reference. For the reusable PHO library, see [the documentation](docs/README.md).

# Settings reference

Generated from `PHO.client.lua`. Read these from `PlayerGui.PHOUI.State`. Buttons store no attribute.

## Legit Bot

| Panel | Label | Attribute | Type | Default |
|---|---|---|---|---|
| Aim assist | Enabled | `AimEnabled` | boolean | on |
| Aim assist | Track outside FOV | `AimOutside` | boolean | off |
| Aim assist | Show FOV | `LabRing` | boolean | on |
| Aim assist | Auto shot | `LabFire` | boolean | off |
| Aim assist | Field of view | `LabFov` | number 0–100 | 72 |
| Movement | Smoothing | `LabSmooth` | number 0–100 | 34 |
| Movement | Target speed | `LabSpeed` | number 0–100 | 43 |
| Movement | Pause target | `LabPause` | boolean | off |
| Movement | Horizontal sweep | `LabSweep` | boolean | off |
| Aim point | Upper point | `LabUpper` | boolean | off |
| Aim point | Show point | `LabDot` | boolean | on |
| Aim point | Grid | `LabGrid` | boolean | on |
| Aim point | Hit feedback | `LabFeedback` | boolean | on |
| Aim point | Target size | `LabSize` | number 0–100 | 54 |

## Rage Bot

| Panel | Label | Attribute | Type | Default |
|---|---|---|---|---|
| Rage Bot | Enabled | `RageEnabled` | boolean | on |
| Rage Bot | Show FOV | `ShowCircle` | boolean | on |
| Rage Bot | Crosshair | `RageMarker` | boolean | on |
| Rage Bot | Auto shot | `RageFocus` | boolean | off |
| Rage Bot | Field of view | `RageRadius` | number 0–100 | 83 |
| Profile | Hit markers | `RageHits` | boolean | off |
| Profile | Aim point | `RagePoints` | boolean | on |
| Profile | Lower point | `RageBody` | boolean | off |
| Profile | Grid | `RageGuide` | boolean | off |
| Profile | Target size | `RageSize` | number 0–100 | 54 |
| Display | Pulse | `RagePulse` | boolean | off |
| Display | Outline | `RageOutline` | boolean | off |
| Display | Show values | `RageValues` | boolean | on |
| Display | Invert colors | `RageInvert` | boolean | off |
| Display | Opacity | `RageOpacity` | number 0–100 | 85 |

## Anti-Aims

| Panel | Label | Attribute | Type | Default |
|---|---|---|---|---|
| Anti-Aims | Enabled | `Pose` | boolean | on |
| Anti-Aims | Direction arrow | `PoseDir` | boolean | on |
| Anti-Aims | Base ring | `PoseBase` | boolean | on |
| Anti-Aims | Angle guides | `PoseLines` | boolean | off |
| Anti-Aims | Yaw | `PoseAngle` | number 0–100 | 50 |
| Animation | Rotation | `PoseSpin` | boolean | off |
| Animation | Sway | `PoseOsc` | boolean | off |
| Animation | Mirror | `PoseFlip` | boolean | off |
| Animation | Pause | `PoseLock` | boolean | off |
| Animation | Speed | `PoseRate` | number 0–100 | 45 |
| Indicators | Side indicator | `PoseSide` | boolean | off |
| Indicators | Center cross | `PoseAxis` | boolean | off |
| Indicators | Show angle | `PoseDegrees` | boolean | on |
| Indicators | Highlight tip | `PoseGlow` | boolean | off |
| Indicators | Arrow length | `PoseLength` | number 0–100 | 66 |

## Players

| Panel | Label | Attribute | Type | Default |
|---|---|---|---|---|
| Players | Show figure | `ShowPlayer` | boolean | on |
| Players | Box | `Boxes` | boolean | on |
| Players | Corner box | `Corners` | boolean | off |
| Players | Skeleton | `Bones` | boolean | on |
| Players | Scale | `BoxSize` | number 0–100 | 65 |
| Details | Username | `Names` | boolean | on |
| Details | Distance | `Distance` | boolean | off |
| Details | Health bar | `Health` | boolean | on |
| Details | Armor bar | `Armor` | boolean | off |
| Details | Health | `PlayerHealth` | number 0–100 | 78 |
| Appearance | Head dot | `Head` | boolean | off |
| Appearance | Joint markers | `Joints` | boolean | off |
| Appearance | Fill | `PlayerFill` | boolean | off |
| Appearance | Outline | `PlayerOutline` | boolean | off |
| Appearance | Fill opacity | `FillAlpha` | number 0–100 | 35 |

## World

| Panel | Label | Attribute | Type | Default |
|---|---|---|---|---|
| World | Night mode | `DarkSky` | boolean | on |
| World | Stars | `Stars` | boolean | on |
| World | Sun | `Sun` | boolean | on |
| World | Grid | `Grid` | boolean | off |
| World | Brightness | `Sky` | number 0–100 | 45 |
| Weather | Rain | `Rain` | boolean | off |
| Weather | Snow | `Snow` | boolean | off |
| Weather | Wind | `Wind` | boolean | off |
| Weather | Pause weather | `Freeze` | boolean | off |
| Weather | Speed | `FallSpeed` | number 0–100 | 40 |
| Environment | Horizon | `Horizon` | boolean | on |
| Environment | Fog | `Fog` | boolean | off |
| Environment | Sunset | `Sunset` | boolean | off |
| Environment | Clouds | `Clouds` | boolean | off |
| Environment | Fog density | `FogLevel` | number 0–100 | 50 |

## View

| Panel | Label | Attribute | Type | Default |
|---|---|---|---|---|
| View | Crosshair | `Reticle` | boolean | on |
| View | Center dot | `Center` | boolean | on |
| View | Ring | `Ring` | boolean | off |
| View | Scope mask | `Scope` | boolean | off |
| View | Center gap | `Gap` | number 0–100 | 22 |
| Style | Outer lines | `Outer` | boolean | off |
| Style | Accent color | `Accent` | boolean | on |
| Style | Pulse | `Dynamic` | boolean | off |
| Style | Outline | `Shadow` | boolean | off |
| Style | Line length | `Length` | number 0–100 | 65 |
| Frame | Thirds grid | `Guides` | boolean | off |
| Frame | Safe zone | `Safe` | boolean | off |
| Frame | Horizon | `HLine` | boolean | off |
| Frame | Coordinates | `Coords` | boolean | off |
| Frame | Thickness | `Thickness` | number 0–100 | 33 |

## Main

| Panel | Label | Attribute | Type | Default |
|---|---|---|---|---|
| Main | Enable particles | `Particles2` | boolean | on |
| Main | Pause particles | `Still` | boolean | off |
| Main | Small particles | `SmallDots` | boolean | off |
| Main | Soft particles | `SoftDots` | boolean | off |
| Main | Particle speed | `Speed` | number 0–100 | 50 |
| Window | Lock position | `FixPos` | boolean | off |
| Window | Compact window | `Smaller` | boolean | off |
| Window | Instant open | `NoFade` | boolean | off |
| Window | Show profile | `ShowAccount` | boolean | on |
| Window | Panel opacity | `Solid` | number 0–100 | 100 |
| Interface | Brighter tabs | `Bright` | boolean | off |
| Interface | Hide tab icons | `HideIcons` | boolean | off |
| Interface | Reduced motion | `NoMotion` | boolean | off |
| Interface | Show logo | `ShowLogo` | boolean | on |
| Interface | Animation speed | `HoverSpeed` | number 0–100 | 50 |

## Inventory

| Panel | Label | Attribute | Type | Default |
|---|---|---|---|---|
| Inventory | Display item | `Item` | boolean | on |
| Inventory | Rarity accent | `Rare` | boolean | off |
| Inventory | Card outline | `Frame` | boolean | on |
| Inventory | Item number | `Code` | boolean | off |
| Inventory | Item size | `ItemScale` | number 0–100 | 60 |
| Finish | Gold tint | `Gold` | boolean | off |
| Finish | Blue tint | `Blue` | boolean | off |
| Finish | Shimmer | `Shine` | boolean | on |
| Finish | Rotate | `Spin` | boolean | on |
| Finish | Rotation speed | `SpinRate` | number 0–100 | 36 |
| Item details | Item name | `Name` | boolean | on |
| Item details | Quality meter | `Quality` | boolean | on |
| Item details | Sparkles | `Spark` | boolean | off |
| Item details | Favorite | `Tag` | boolean | off |
| Item details | Wear | `Wear` | number 0–100 | 24 |

## Original UI page (Legit Bot)

| Label | Attribute | Type | Default |
|---|---|---|---|
| Override config | `Override` | string | Auto Snipers (G3SG1, SCAR-20, SC...) |
| Enable Particles | `Particles` | boolean | on |
| Fov | `Fov` | number 0–100 | 72 (set by `LabFov`) |
| Autofire | `Autofire` | boolean | off |
| Autowall | `Autowall` | boolean | on |
| Silent aim | `SilentAim` | boolean | on |
| Quick peek | `QuickPeek` | boolean | on |
| Lag Peek | `LagPeek` | boolean | on |
| Hide Shots | `HideShots` | boolean | on |
| Double Tab | `DoubleTab` | boolean | on |
| Automatic stop | `AutomaticStop` | boolean | on |
| Combo | `Combo` | string | Type |
| Hitchance | `Hitchance` | boolean | on |
| Hitchance value | `HitchanceValue` | number 0–100 | 60 |
| Damage value | `DamageValue` | number 0–100 | 20 |
| Damage override value | `DamageOverrideValue` | number 0–100 | 56 |
| Prefer a point | `PreferPoint` | boolean | off |
| Prefer body aim | `PreferBodyAim` | boolean | on |
| Ignore limbs when moving | `IgnoreLimbs` | boolean | on |

`LabFire` and `Autofire` share one value and start off. `Particles2` and `Particles` share one value and start on.
