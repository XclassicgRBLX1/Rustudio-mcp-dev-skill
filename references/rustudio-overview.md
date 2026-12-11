# rustudio overview

**Status: Mostly verified, with one caveat.** Compiled from notes on the rustudio README and
`docs/DEVELOPING.md` taken on 2026-12-11. A final line-by-line re-read of the README was interrupted
before this file was finished, so **confirm install steps, the platform table and the version
numbers against the live README** before giving them to a user as exact. Lines marked *Unverified*
were not read at all.

## What it is

rustudio is an early-stage, open-source Roblox Studio alternative written in Rust. It opens, edits
and saves Roblox places and runs them with a real Luau VM, physics, characters and GUIs. It does not
need Wine. License: **GPL-3.0-only**. Not affiliated with Roblox Corporation. The official source is
`github.com/rustudio-org/rustudio`.

## Features (from the README)

- **Editor:** Explorer, Properties, Output, script tabs, transform tools, terrain brushes, undo/redo.
  A Command Bar exists (`run_luau` is described as "like the Command Bar").
- **Files:** `.rbxl` / `.rbxlx` places, `.rbxm` / `.rbxmx` models, and Rojo/Argon project folders.
- **File Sync:** with Rojo or Argon, including during Team Create.
- **Play mode:** separate server and client, remotes, R15/R6 characters, teleports.
- **Rendering:** wgpu (Vulkan, OpenGL, Metal).
- **Plugins and Toolbox:** connect to the Creator Store.
- **MicroProfiler:** window opened with **Ctrl+F6**.
- **AI:** a built-in AI Assistant (Roblox Studio Assistant and bring-your-own-key providers) and an
  **MCP server** so external agents can read and edit an open place, run Luau, inspect bytecode,
  capture profiles, upload assets, press Play and send input (`rustudio mcp`).
- **Mobile and touch:** official native Android and iOS apps, a touch-ready mobile UI, a virtual
  cursor, a floating virtual keyboard, touch gizmo and pinch-to-scale editing, and USB/Bluetooth
  keyboard and mouse support.
- **Team Create:** joining and live script editing are in progress (see `team-create.md`).

## Platforms and install

| Platform | Support | Install |
|---|---|---|
| Linux x86_64 | Supported | `./install.sh` from the release archive; installs under `~/.local` |
| Linux ARM64 | Should build, untested | Build from source |
| Windows | Supported | ZIP with `install.cmd`, or portable `rustudio.exe` |
| macOS 11+ | Supported | Not notarized: first launch needs right-click, Open |
| Android 9+ (ARM64, ARM32, x86_64) | Supported (native APK) | Download the APK; later updates install in-app. Vulkan and OpenGL ES 3, Storage Access Framework file access |
| iOS / iPadOS 16+ | Supported (sideload) | `rustudio-*-ios.ipa`, ad-hoc signed, no JIT; use SideStore, AltStore, Sideloadly, KSign or Feather |
| Web | Exists (browser build) | Open the web page; MCP uses a relay (see `mcp-setup-and-safety.md`) |

Official mobile builds are linked from `web.rustudio.org/mobile`.

- Update checks verify against `SHA256SUMS`. `RUSTUDIO_NO_UPDATE_CHECK=1` disables them.
- Uninstalling keeps projects, settings, sign-in and downloaded content.
- **Studio content:** about 60 MB of Studio's built-in content downloads from Roblox's CDN on first
  launch. Prefetch with `rustudio --install-studio-content`, or point `RUSTUDIO_STUDIO_DIR` at an
  existing Studio install.
- Video playback is off on Windows. macOS needs `libvpx` and `opus`.

## Building from source

Rust 1.95 or newer and a GPU with Vulkan, OpenGL, or Metal. `cargo build --release`. Standalone
player: `cargo build -p rustudio-player`. Android: `tools/android/build-apk.sh` (SDK 35, NDK 27,
JDK 17, no Gradle). iOS: `tools/ios/bundle.sh` on macOS (Xcode, XcodeGen). More in
`contributing-to-rustudio.md`.

## Signing in

Everything works signed out. A Roblox account is needed for **publishing, DataStores, and private
content**. Sign in through the browser or by pasting a `.ROBLOSECURITY` cookie. Sessions are stored in
the system keyring (the README says this; `docs/AUTH.md` was not read).

**Never paste a `.ROBLOSECURITY` cookie into a chat, issue, or file.** It is equivalent to the
account password. If it was exposed, sign out of all sessions on Roblox and change the password.

## Documentation map (inside the rustudio repo)

`docs/DEVELOPING.md` (CLI, workspace, tests), `docs/ENGINE-GAPS.md` (missing API),
`docs/MECHANICS.md` (tuning numbers and sources), `docs/TEAMCREATE.md`, `docs/PROFILING.md`,
`docs/MATERIALS.md`, `docs/STUDIO-PANELS.md` (panels and pop-out windows), `docs/UI-PARITY.md`,
`docs/AUTH.md`. This skill did not read the last five, so they are the place to look for details on
panels, materials, profiling output and sign-in. *Unverified here.*

## Forks and naming

A community Android fork exists (`GoyDevv/Rustudio-Android`, MIT OR Apache-2.0, calls itself beta,
and names `rippelz/rustudio` as its upstream). The rustudio-org README says official Android and iOS
apps exist. If sources disagree, prefer the `rustudio-org/rustudio` README and ask the user which
build they are running.

## Realistic expectations

rustudio targets "most of the engine API real games use" but is incomplete. Game-script coverage is
roughly 342 of 1,626 functions and 172 of 410 events real; the rest are stubs. See `engine-gaps.md`
before promising that a feature works.
