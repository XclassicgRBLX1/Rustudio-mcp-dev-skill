# Contributing to rustudio (changing the Rust code)

**Status: Verified** from rustudio's `AGENTS.md`, `docs/DEVELOPING.md`, `docs/ENGINE-GAPS.md` and
README (read 2026-12-11). Use this when the task is to change rustudio itself, not a game.

## License

rustudio is **GPL-3.0-only**. Forks and derivative works stay GPL-3.0, keep copyright and license
notices, and state their changes. Crates under `vendor/` keep their own licenses and should be
changed only when there is no alternative. This skill repository is MIT and contains no rustudio
source.

## Workspace map

| Crate | Edit here for |
|---|---|
| `rustudio` (root, `src/`) | Studio UI, editing tools, plugins, project workflows, MCP (`src/mcp/`) |
| `rustudio-core` | documents, undo, file I/O, math, assets, meshes, terrain data, tuning (`mech.rs`) |
| `rustudio-physics` | rigid bodies, collisions, queries, humanoid physics |
| `rustudio-render` | rendering, shaders, lighting, skinning, world-space GUIs |
| `rustudio-engine` | Luau APIs, simulation, replication, GUIs, avatars, audio |
| `rustudio-player` | Play and Run, game input, game menu, standalone window |
| `rustudio-net` | Team Create connections and live sync |
| `rustudio-account` | sign-in, avatars, asset access, publishing |

MCP code lives in `src/mcp/`: `tools.rs` (registry), `exec.rs`, `server.rs`, `bridge.rs` (stdio),
`settings.rs`, `sessions.rs`, `web_transport.rs`, `native_relay.rs`, `project_apply.rs`, `tree.rs`,
`ui.rs`. Team Create live bridge: `src/cloud_mcp.rs`.

## Build, check, test

```text
cargo build --release
cargo build -p rustudio-player
cargo check --workspace --all-targets
cargo check -p rustudio -j 4
cargo test --workspace
cargo test -p rustudio --lib viewport_fullscreen -j 4
```

Needs Rust 1.95+ and a GPU with Vulkan, OpenGL or Metal. Android: `tools/android/build-apk.sh`.
iOS: `tools/ios/bundle.sh`.

## rustudio's rules for agents (AGENTS.md, paraphrased)

1. **Look at screenshots** you take. A passing test does not prove the result looks right.
2. **Match Roblox Studio.** When you change a behavior or a number, state its basis (Studio behavior,
   the API dump, or a measurement) or mark it as an estimate.
3. New tuning values go in `crates/rustudio-core/src/mech.rs` and `mechanics.json`, and are documented
   in `docs/MECHANICS.md`.
4. Add engine API members **only if they exist in Roblox's `api-dump.json`**. Update
   `docs/ENGINE-GAPS.md` when a gap is closed.
5. One change per change. Match the surrounding style. Add a test for bug fixes where practical.

## Typical contribution flow

1. Read `docs/ENGINE-GAPS.md` and pick one gap, or reproduce a bug with the CLI harness
   (`--screenshot`, `--play --shots`, `--self-test`, `--bench`).
2. Find the owning crate from the table above. Read the neighbouring code first.
3. Make the smallest change. Add or update a test.
4. `cargo check --workspace --all-targets`, `cargo test --workspace`.
5. Re-run the harness and **look at the screenshot**.
6. Update `docs/ENGINE-GAPS.md` or `docs/MECHANICS.md` when your change affects them.
7. Describe the basis for any behavior change in the pull request.

## Headless verification examples

```text
rustudio --screenshot out.png
rustudio place.rbxl --play --shots 2,5,10 --screenshot shot.png
rustudio --self-test out.json
rustudio place.rbxl --bench out.json --play --seconds 10
```

On Linux these run in a headless gamescope; on macOS they open a normal window.

## Do not

- Copy rustudio source into a non-GPL project.
- Add engine API names that are not in Roblox's API dump.
- Change a tuning number without stating where it came from.
- Edit `vendor/` casually.
- Claim an area works because tests pass; show the screenshot or measurement.
