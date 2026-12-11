# rustudio CLI harness, device simulator, environment, building

From `docs/DEVELOPING.md` and `AGENTS.md` (read 2026-12-11). These run on the **desktop** binary. Use
them when MCP is unavailable or for reproducible headless checks.

## Screenshots, self-test, benchmarks

```text
rustudio --screenshot out.png                 # ~120 frames, saves the window, exits
rustudio --self-test out.json                 # scripted editor input, then exits
rustudio place.rbxl --bench out.json [--play] [--seconds 10]   # frame times, slowest Lua/engine calls
rustudio --stats place.rbxl                   # contents of a place, counted by class
rustudio --camera X,Y,Z,YAW,PITCH             # start camera (angles in degrees)
rustudio --write-corpus tools/fidelity/corpus # regenerate demo/control places
rustudio --install-studio-content             # prefetch Studio's built-in content
```

## Play-session flags (use with `place.rbxl --play`)

| Flag | Meaning |
|---|---|
| `--window WxH` | Window size, e.g. `1148x1072` |
| `--shots 2,5,10,20,40` | Several shots (`shot-2s.png` ...) plus `shot.frames.json` of frame times |
| `--screenshot FILE.png` + `--shot-after T` | One shot at time T; also writes `FILE.view.png` (viewport only) |
| `--from-play` | Time shots from the start of Play |
| `--click X,Y@T` | Click at a position at time T seconds |
| `--type "text"@T` | Type into a focused TextBox |
| `--key Enter@T` | Key press (`F11@2` etc.) |
| `--wheel -3@4:400,250` | Scroll at a view position |
| `--ldrag alt+X1,Y1>X2,Y2@S` | Drag; `alt+` pinches with two fingers, `alt+shift+` pans |
| `--luau client FILE.luau@T` | Run a Luau file on the client (or `server`) at time T |
| `--log FILE.txt` | Write the log |

Example: `rustudio place.rbxl --play --shots 2,5,10 --screenshot shot.png --key Space@3`

## Device Simulator (mobile preview on desktop)

```text
rustudio place.rbxl --play-only --window 1914x718 --device iphone_14 --portrait
rustudio place.rbxl --play-only --device iphone_14 --action device_rotate@5
```

Device ids are listed in `crates/rustudio-core/src/devices.rs`. `--action ID@T` switches mid-run.
Values: `device:ID`, `device:none`, `device_rotate`, `device_simulator`,
`device_form:mobile|desktop|console|headset`, `device_scaling:fit|actual|physical`,
`device_popup:devices|scaling|lan|quality|touch`, `device_calibrate`, `device_manage`,
`device_back`, `device_controller`, `device_pad_layout:generic|xbox`.

Known simulator gaps (touch tap, insets, 16 unimplemented members) are in `engine-gaps.md`.

## Environment variables

| Variable | Effect |
|---|---|
| `RUSTUDIO_MCP`, `RUSTUDIO_MCP_TOKEN`, `RUSTUDIO_MCP_SETTINGS`, `RUSTUDIO_MCP_SESSIONS` | MCP port / token / settings file / sessions folder (see setup reference) |
| `RUSTUDIO_GUI_DEBUG=1` | Log GUI clicks and remote calls to Output |
| `RUSTUDIO_NO_GUI=1` | Hide all GUI |
| `RUSTUDIO_HEADLESS_HZ=144` | Pace headless runs (default 60) |
| `RUSTUDIO_MOTION_TRACE=FILE` | Per-frame character movement, for stutter hunting |
| `RUSTUDIO_HITCH=1` | Print slow Lua resumes (>10 ms) and slow engine calls (>5 ms) |
| `RUSTUDIO_BENCH_SLOW=MS` | Print `BENCH_SLOW` lines for frames at or above MS |
| `RUSTUDIO_SAVE_PLACE=FILE.rbxl` | Save Workspace and Lighting at the first shot |
| `RUSTUDIO_CULL_OFF=LIST` / `_FILE=PATH` | Switch culling stages off: `occlusion`, `frustum`, `lod`, `distance`, `all` |
| `RUSTUDIO_VISIBLE_TESTS=1` | Show headless gamescope windows on Linux |
| `RUSTUDIO_STUDIO_DIR` | Reuse an existing Studio's content |
| `RUSTUDIO_NO_UPDATE_CHECK=1` | Disable update checks |

On Linux, screenshot/self-test/bench runs use headless gamescope. On macOS they open a normal window.

## Building from source

- Needs Rust 1.95+ and a GPU with Vulkan, OpenGL, or Metal.
- `cargo build --release`; standalone player: `cargo build -p rustudio-player`.
- `cargo check --workspace --all-targets`, `cargo test --workspace`.
- Android: `tools/android/build-apk.sh` (SDK 35, NDK 27, JDK 17, no Gradle).
- iOS: `tools/ios/bundle.sh` on macOS (Xcode and XcodeGen).

## Workspace crates (where to change what)

| Crate | Area |
|---|---|
| `rustudio` (root) | Studio UI, editing tools, plugins, project workflows, MCP (`src/mcp/`) |
| `rustudio-core` | Documents, undo, file I/O, math, assets, meshes, terrain data |
| `rustudio-physics` | Rigid bodies, collisions, queries, humanoid physics |
| `rustudio-render` | Rendering, shaders, lighting, skinning, world-space GUIs |
| `rustudio-engine` | Luau APIs, simulation, replication, GUIs, avatars, audio |
| `rustudio-player` | Play and Run, game input, game menu, standalone window |
| `rustudio-net` | Team Create connections and live sync |
| `rustudio-account` | Sign-in, avatars, asset access, publishing |

## Contributing conventions (when the task is to change rustudio itself)

rustudio's `AGENTS.md` asks agents to: look at screenshots instead of trusting passing tests; state the
basis (Studio behavior, API dump, or measurement) for any behavior or number you change, or mark it as
an estimate; put tuning values in `crates/rustudio-core/src/mech.rs` and `mechanics.json` and document
them in `docs/MECHANICS.md`; add engine members only if they exist in Roblox's `api-dump.json`; update
`docs/ENGINE-GAPS.md` when closing a gap; keep each change to one thing and add a test for bug fixes.
rustudio is GPL-3.0-only: derivative work must stay GPL-3.0 with notices kept. Vendored crates in
`vendor/` keep their own licenses and should only be edited when there is no alternative.
