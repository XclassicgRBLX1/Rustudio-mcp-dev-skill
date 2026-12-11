# Performance and profiling

**Status:** rustudio tooling (MicroProfiler window, benchmark and profiler flags, environment
variables, MCP `capture_profile` / `profile_diff`) is **Verified** (README, `docs/DEVELOPING.md`, MCP
source). `docs/PROFILING.md` was **not read**, so capture file details are unverified. Optimization
advice is **General**.

## Measure first

Do not optimize on a guess. Capture, change one thing, capture again, compare.

| Tool | Use |
|---|---|
| MicroProfiler window | **Ctrl+F6** in the app: live frame breakdown |
| MCP `capture_profile` | Records a MicroProfiler and Luau profiler capture and returns a report |
| MCP `profile_diff` | Compares two saved captures: frame deltas and changed scopes |
| `rustudio place.rbxl --bench out.json [--play] [--seconds 10]` | Frame times (average, 1% low, slowest) and slowest Lua/engine calls |
| `--shots` with `shot.frames.json` | Frame times at timed screenshots |
| `RUSTUDIO_HITCH=1` | Prints slow Lua resumes (>10 ms) and slow engine calls (>5 ms) |
| `RUSTUDIO_BENCH_SLOW=MS` | Prints `BENCH_SLOW` lines for frames at or above MS |
| `RUSTUDIO_MOTION_TRACE=FILE` | Per-frame character movement for stutter hunting |

### `capture_profile` parameters

`seconds` 0.2-60 (default 3), `scripts` (default true), `exact`, `sample_hz` 50-10000 (default 1000),
`instr`, `gpu` (default true), `top` 1-200 (default 25), `spikes` 0-50 (default 5), `save_path`
(absolute). Save captures with `save_path` so `profile_diff` can compare them later.

## Isolating rendering cost

`RUSTUDIO_CULL_OFF=LIST` (or `RUSTUDIO_CULL_OFF_FILE=PATH`) switches culling stages off:
`occlusion`, `frustum`, `lod`, `distance`, or `all`. Comparing frame time with and without a stage
tells you whether culling is helping or the cost is elsewhere. `inspect_pixel` (MCP) explains what
produced one viewport pixel (colour passes, shading, geometry stack, lighting, GUI layers).

## Workflow for a stutter report

1. Reproduce with `play` and a fixed input script (`send_input` or CLI `--key` / `--click`).
2. `capture_profile` with `seconds` covering the stutter. Save as `before.json`.
3. Name the slowest Luau scopes and the frames where they spike. Report numbers, not feelings.
4. Change **one** thing.
5. Capture `after.json`, run `profile_diff`, report the delta. Stop Play when done.

## Luau-side advice (General)

- Avoid allocating tables, strings and closures every frame. Reuse them.
- `RunService.Heartbeat` handlers should be tiny. Do work in events or batches.
- Disconnect connections you no longer need. Leaked connections grow forever.
- Use `CollectionService` tags and one script managing many objects instead of one script per object.
- Cache `game:GetService` results and `FindFirstChild` lookups outside hot loops.
- Use `task.wait()` loops sparingly; prefer events.
- Anchor parts that do not need physics. Reduce part count and unions in dense areas.
- Streaming and level-of-detail help large maps; confirm what rustudio implements before relying on it.

## Mobile

Profile on the target device class. Desktop numbers are not mobile numbers. The Device Simulator
changes view size and input, not CPU or GPU speed.

## Offline Luau cost benchmark (for rustudio contributors)

```text
cargo test --profile agent -p rustudio-engine --lib luau_bench -- --ignored --nocapture
```
