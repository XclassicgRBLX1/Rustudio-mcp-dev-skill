# UI, touch and mobile

**Status:** rustudio's mobile features, Device Simulator flags and known gaps are **Verified**
(README, `docs/DEVELOPING.md`, `docs/ENGINE-GAPS.md`). Layout advice is **General** Roblox practice.
Exact panel names and layouts (`docs/STUDIO-PANELS.md`, `docs/UI-PARITY.md`) were **not read**.

## What rustudio gives you on mobile

- Official native Android (9+) and iOS/iPadOS (16+) apps (README), plus a touch-ready mobile UI.
- A virtual cursor, a floating virtual keyboard, touch gizmos and pinch-to-scale editing.
- USB and Bluetooth keyboard and mouse support.
- A **Device Simulator** to preview a game on phone, tablet, console and headset profiles from any
  desktop build.

## Device Simulator

```text
rustudio place.rbxl --play-only --window 1914x718 --device iphone_14 --portrait
rustudio place.rbxl --play-only --device iphone_14 --action device_rotate@5
```

Device ids come from `crates/rustudio-core/src/devices.rs`. `--action ID@T` switches things mid-run
(`device:ID`, `device_rotate`, `device_form:mobile|desktop|console|headset`,
`device_scaling:fit|actual|physical`, `device_popup:...`, `device_controller`,
`device_pad_layout:generic|xbox`). Full list in `cli-and-harness.md`.

### Known simulator gaps (Verified)

- `GuiObject.TouchTap` is **not fired yet**. Use `Activated` on buttons, or `UserInputService.TouchTap`
  style input, and test on a real device.
- Edit-mode ScreenGui insets and view size on a device are **estimates**.
- Touch to Input Action System mapping (which fingers count, pinch units) is an **estimate**.
- `StudioDeviceSimulatorService` has 16 members still unimplemented (`GetDeviceInfoAsync`,
  `SetDeviceAsync`, `StopSimulationAsync`, `ConfigurationChanged` among them).

## Layout rules that survive many screens

1. **Scale over offset.** Size and position with `UDim2` scale. Use `Offset` only for small fixed
   things like borders.
2. `UIAspectRatioConstraint` for things that must stay square or round.
3. `UISizeConstraint` to keep buttons readable on tiny screens and sane on tablets.
4. `UIListLayout` / `UIGridLayout` / `UIPadding` instead of hand-placed rows.
5. **Touch targets:** a common guideline is at least about 44 by 44 points. Test with a thumb, not a mouse.
6. Respect safe areas and notches (`ScreenGui.ScreenInsets`, `GuiService:GetGuiInset()` in Roblox).
   rustudio's inset values are estimates, so verify with a screenshot.
7. Put the main controls in the thumb zone (bottom corners). Keep important info away from the notch.
8. Avoid text smaller than a legible size; use `TextScaled` with `UITextSizeConstraint`.

## Input

```lua
--!strict
local UserInputService = game:GetService("UserInputService")

if UserInputService.TouchEnabled then
	-- show touch controls
end
if UserInputService.KeyboardEnabled then
	-- show key hints
end
```

- Do not assume one input type. Many mobile players also have a keyboard or gamepad attached.
- Prefer high-level input (`ProximityPrompt`, `GuiButton.Activated`, the Input Action System) over raw
  touch positions.
- Pinch and multi-finger gestures: test the exact gesture; mapping to the Input Action System is an estimate.

## Testing flow

1. Run Play on the Device Simulator at a phone profile in **portrait** and **landscape**.
2. `screenshot` each orientation and look at them (also `--shots 2,5,10`).
3. Check: nothing under the notch, buttons reachable by thumbs, text readable, no overlap.
4. Repeat at a tablet profile.
5. Tell the user what was only an estimate and still needs a real device.

## Performance on mobile

Keep part count, particle emitters and per-frame Luau work low. Profile with `capture_profile` or
`--bench` on the target class of device. See `performance-and-profiling.md`.
