# rustudio vs Roblox Studio: known engine gaps

From rustudio's own `docs/ENGINE-GAPS.md` (read 2026-12-11) plus its README. rustudio tracks the
real Roblox API dump, but coverage is partial. **Check here before blaming user code.** Then confirm
at runtime with a tiny `run_luau` probe, since the project closes gaps often.

## The big caveat: stubs look like working APIs

About **4,646 members are generated stubs** that return typed defaults instead of real behavior.
Game-script coverage is incomplete: roughly **342 of 1,626 functions** and **172 of 410 events** are
real. A stubbed call succeeds and returns a plausible empty value. If a result looks suspiciously
default (empty table, 0, nil, `false`) on an API you expected to work, suspect a stub.

## Known gaps by area

**EditableMesh / EditableImage / Content**
- Edits to an `EditableMesh` made after `AssetService:CreateMeshPartAsync` do not reach the MeshPart;
  it keeps a snapshot.
- Stubs: bones and FACS, `EditableImage` `DrawImageProjected` / `SampleImageProjected`,
  `MergeVertices`, `Triangulate`, and the `*WithAttribute` queries.
- No Editable* memory budget: `Create*` never returns nil.
- `typeof()` on an `EditableImage` or `EditableMesh` returns `"Instance"` (Roblox returns `"Object"`).

**Input and UI**
- `UIButton` / `UIModifier` behavior is an estimate (Roblox docs do not specify it).
- Server Authority with the five settings, and `InputAction` state replication, are estimates.

**Device Simulator**
- `GuiObject.TouchTap` is not fired yet.
- Edit-mode ScreenGui insets and view size on a device are estimates.
- Touch-to-Input Action System mapping (which fingers count, pinch units) is an estimate.
- `StudioDeviceSimulatorService` has 16 unimplemented members, including `GetDeviceInfoAsync`,
  `SetDeviceAsync`, `StopSimulationAsync`, `ConfigurationChanged`.

**Terrain**
- `Terrain:WriteVoxels`, `ReadVoxels`, `SetCell` are open (not done).
- Water is not hit by terrain rays (`WorldRoot:Raycast`, `FindPartOnRay`).

**Rendering**
- Realistic local lights are 2-4x dimmer than Studio within a few studs of the source.
- Open: soft SpotLight spread, glass transparency, skybox and stud scale.
- The ForceField spawn bubble is not drawn. Character shadow edges are harder than Studio's.

**Services and APIs**
- Not implemented: `PathfindingService:CreatePath`, `Path:ComputeAsync`, `GetWaypoints`;
  `TextService:GetTextSize`, `GetTextBoundsAsync`.
- Studio-only classes are left out: debugger, dragger, `Selection`, `ChangeHistoryService`.

## Platform notes

- Video playback is off on Windows and needs `libvpx` and `opus` on macOS.
- Studio's built-in content (about 60 MB) downloads from Roblox's CDN on first launch
  (`rustudio --install-studio-content` to prefetch; `RUSTUDIO_STUDIO_DIR` to reuse a Studio install).
- Publishing and DataStores need a signed-in Roblox account. Everything else works signed out.

## How to handle a gap

1. Say plainly: "this API may be missing or stubbed in rustudio."
2. Probe with the smallest possible `run_luau` call and report the actual return value.
3. Offer a workaround that avoids the gap (for example, avoid `PathfindingService` with simple
   waypoint movement), and do not edit the user's design around a guess.
4. If it looks like a real bug, suggest reporting it to the rustudio repository with the probe
   code and the `get_properties`/`screenshot` evidence.
