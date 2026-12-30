# Troubleshooting

Open Studio's **Output** and start with the first PHO error. Many later errors are consequences of a missing module child or running from the wrong script type.

| Symptom/error | Likely cause | Fix |
| --- | --- | --- |
| CreateWindow must run on the client | Called from a server Script | Use a LocalScript in StarterPlayerScripts |
| Infinite yield waiting for PHO | Module missing or installed in another location | Import PHO directly into ReplicatedStorage |
| Window is not a valid member of PHO | Copied only init.luau | Import the complete model or add every helper child |
| require expects a ModuleScript | PHO was created as a Folder | Make PHO a ModuleScript containing the helpers |
| Blank menu except the sidebar | No tab/section/control created | Run the full minimal example |
| Menu does not appear in edit mode | LocalScripts have not run | Press Play with a local player |
| Two menus overlap | More than one consumer/example is running | Remove the extra script or Destroy its old window |
| Insert does nothing while typing | Focused textbox suppresses shortcuts | Finish editing, use ×, or use the floating P button |
| Both menus toggle together | They share ToggleKey | Assign different keys with SetToggleKey |
| Action key does nothing with menu hidden | Keybind widgets are scoped to active visible pages | Use application-owned global input for always-active actions |
| Rebinding Escape does not work | Escape is reserved to cancel capture | Set an explicit binding in code if appropriate, or choose another key |
| A label shows an ellipsis | Caption exceeds its width | Shorten it or add a taller explanatory Label |
| A long Label gets clipped | Label.Height is fixed | Supply a larger Height |
| Window text is small on portrait mobile | Fixed design was scaled to fit | Reduce text density and verify target-device readability |
| Duplicate control Id | Same ID used anywhere in the window | Give each value control a stable unique ID |
| Unknown control Id | Misspelled/retired ID or removed control | Check GetControl and your profile migration |
| Dropdown value is not in Options | Invalid default/imported selection | Use a current option or migrate the saved choice |
| Callback does not run on construction | Defaults initialize silently | Apply the initial value to your application explicitly |
| Callback does not run for SetValue | Equal normalized value, or silent=true | Check normalized value and silent argument |
| UI value changes but application does not | No integration callback, or silent update | Connect Changed/Callback or apply state once explicitly |
| Reset did not change blur/theme | Reset affects control values | Reset corresponding properties or callback-driven settings explicitly |
| Saved profile disappeared | Demo only stores a local session string | Add your own persistent storage integration |
| Config import fails after an update | Schema/ID/choice changed | Migrate the profile before ImportConfig |
| No world blur | Disabled/zero blur or device quality | Open menu, raise Size, and check graphics quality |
| World remains blurred after PHO closes | Another enabled BlurEffect is stronger | Inspect your other menus/application effects |
| Other GUIs remain sharp | Native blur applies to 3D world | This is expected; it is not a GUI shader |
| Control is destroyed | Consumer retained an old handle | Create/retrieve the current handle after rebuilding |

## Check installation in isolation

Disable your custom consumer, install the complete model, and run `examples/minimal.client.luau`. If that menu opens, compare your construction order, IDs, options, and callbacks. Constructor errors are intentional validation failures; fix the supplied option rather than suppressing the error.

## Callbacks and application failures

PHO warns when a callback throws, so other UI listeners can continue. A responsive menu does not prove that the callback's application action succeeded. Inspect the warning's error text and validate your application's dependencies separately.

For a long asynchronous action, disable the Button while work runs and re-enable it afterward if the menu still exists. Do not recursively change the same value from its own callback unless the new value is guaranteed to converge.

## Debugging ownership

A window owns its `Gui` and a uniquely named `PHO_MenuBlur_…` instance in Lighting. Closing hides/fades; Destroy removes both. The legacy script uses different names. Do not delete all BlurEffects as a cleanup strategy because other systems may own them.

## Reporting a bug

Include the PHO version, constructor/options, smallest reproducing LocalScript, first Output error, target device, and whether the same behavior occurs with the included gallery. For visual issues include viewport dimensions and graphics quality. Keep account tokens and unrelated project files out of reports.
