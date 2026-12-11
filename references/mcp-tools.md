# rustudio MCP tool catalogue

Read from `src/mcp/tools.rs` on rustudio `main` (2026-12-11). **46 tools** in five groups. Descriptions
are condensed. If `tools/list` disagrees with this file, the server wins.

`PATH` = an instance path (`Workspace.Map.Door`) or a `get_tree` id (`#1a2b…`).
"doc_write" = also refused during Play, and needs the `live` group on a live Team Create place.

The stdio bridge (`rustudio mcp`) adds two tools of its own: `rustudio_windows` (list windows with MCP
on, show which pid calls go to) and `rustudio_use_window` (`pid`, optional; omit to return to the most
recently updated window).

## Group `read` (15, none write)

| Tool | What it does | Parameters |
|---|---|---|
| `session_info` | Window, open place, mode, unsaved state, instance count, enabled groups, other MCP windows | none |
| `get_tree` | Lists instances at a path, paged. With `class`/`name` it searches the whole subtree | `path` (default `"game"`), `depth` 1-64 (default 1), `class` (IsA), `name` (substring, case-insensitive), `offset`, `limit` 1-2000 (default 200) |
| `get_properties` | Class, path, properties, attributes, tags. Script Source omitted unless named | `path` (req), `properties` (string[]) |
| `get_source` | Script Source with line numbers | `path` (req), `start_line`, `end_line` |
| `get_bytecode` | Compiles a script (from place or inline) with Studio's Luau compiler | `path` or `source`, `mode` (`bytecode`/`remarks`/`ir`/`asm`/`hex`), `opt_level` 0-2 (2), `debug_level` 0-2 (1), `type_info_level` 0-1 (1), `target` (`host`/`x64_sysv`/`x64_win`/`arm64`), `include_source`, `include_remarks`, `include_constants`, `include_locals`, `include_types`, `function`, `max_lines` 1-10000 (400) |
| `grep_scripts` | Case-sensitive substring search over all script Source, returns `path:line: text` | `pattern` (req), `limit` 1-2000 (200) |
| `read_output` | Output lines after a cursor, filtered | `since`, `levels` (`print`/`info`/`warn`/`error`), `contains`, `limit` 1-5000 (200) |
| `screenshot` | PNG of the 3D view, optionally saved | `path` (absolute) |
| `list_plugins` | Loaded plugins: id, name, file, running, errors | none |
| `file_sync_status` | Attached Rojo/Argon project, pending changes, sync state, recent log | `log_lines` 0-500 (30) |
| `file_sync_diff` | What "files win" would change. Changes nothing | `source_diffs`, `diff_lines` 1-5000 (200) |
| `team_create_status` | Live session: connection, editing mode, unsynced edits, drafts, pending commits | none |
| `capture_profile` | MicroProfiler + Luau profiler capture, structured report | `seconds` 0.2-60 (3), `scripts` (true), `exact`, `sample_hz` 50-10000 (1000), `instr`, `gpu` (true), `top` 1-200 (25), `spikes` 0-50 (5), `save_path` |
| `profile_diff` | Compares two saved captures | `before`, `after` (absolute paths, req), `top` |
| `inspect_pixel` | Explains what produced one viewport pixel (passes, shading, lighting, GUI layers) | `u`,`v` (0-1) or `x`,`y` (pixels; override u/v), `include_shader_probe` (true). Default = viewport centre |

## Group `edit` (18, all write)

| Tool | Notes | Parameters |
|---|---|---|
| `run_luau` | Like the Command Bar; returns values and Output | `code` (req), `target` (`edit`/`server`/`client`, default `edit`), `timeout` 0.1-600 (15) |
| `set_properties` | doc_write. One undo step; validates everything first | `path` (req), `properties` (object), `attributes` (object; `null` removes), `tags` (string[], replaces) |
| `set_source` | doc_write. Replaces whole Source, one undo step | `path`, `source` (both req) |
| `create_instance` | doc_write | `parent`, `class` (req), `name`, `properties` |
| `clone_instance` | doc_write. Copies with descendants | `path` (req), `parent` |
| `delete_instances` | doc_write. Services and DataModel cannot be deleted | `paths` (req) |
| `move_instance` | doc_write. Move and/or rename | `path` (req), `parent`, `name` |
| `insert_model` | doc_write. Inserts a .rbxm/.rbxmx | `file` (absolute, req), `parent` (default Workspace) |
| `apply_project` | doc_write. Pushes a Rojo/Argon project into the place | `project` (`*.project.json` or its folder, req), `dry_run` (**default true**), `delete_extra` (default false) |
| `file_sync_attach` | doc_write. Live file sync | `project` (absolute, req), `on_attach` (`preview`/`files`/`place`, default `preview`), `remember` (true) |
| `file_sync_apply` | doc_write. Apply pending changes; `all` makes place match files; `skip` drops pending | `all`, `skip` |
| `file_sync_detach` | Stops syncing | `forget` |
| `undo` / `redo` | doc_write | none |
| `load_plugin` | Loads and runs a plugin file | `file` (absolute, req) |
| `reload_plugin` | Reloads from its file | `plugin` (id or name, req) |
| `unload_plugin` | Stops and removes | `plugin` (id or name, req) |
| `ui_action` | Runs an editor menu/ribbon action by id (`save`, `test`, `stop`, plugin actions) | `action` (req) |

`run_luau` in the `edit` DataModel, `apply_project`, `ui_action`, `load_plugin` and `reload_plugin`
are also gated by the `live` group on a live Team Create place.

## Group `play` (4, all write)

| Tool | What it does | Parameters |
|---|---|---|
| `play` | Starts a test session and waits until running | `mode`: `play` (server + client, default) or `run` (server only) |
| `stop` | Stops Play/Run and waits for edit mode | none |
| `send_input` | Keyboard, mouse, text, wheel, raw motion | `steps` (req): objects of type `key`+`hold`, `click` [x,y], `type`, `wheel`, `move` [dx,dy], optional `at` seconds |
| `set_camera` | Moves editor or server-view camera | `position` [x,y,z] (req), `yaw`, `pitch`, `fov` |

`run_luau` with `target: server` or `client` also falls under this group.

## Group `places` (6, all write)

| Tool | What it does | Parameters |
|---|---|---|
| `open_place` | Opens a place/model/project, **replacing the open place**. Refuses with unsaved changes unless told to discard | `file` (req), `discard_changes` |
| `open_roblox_place` | Opens a place from Roblox (optional version or local copy), waits for load | `place_id` (req), `version`, `local_copy`, `discard_changes` |
| `join_team_create` | Joins a Team Create session, waits up to 3 minutes | `universe_id`, `place_id` (req), `discard_changes` |
| `save_place` | Writes .rbxl/.rbxlx. Saves a copy by default; `copy=false` not allowed for live places | `file` (absolute, req), `copy` (true) |
| `upload_asset` | Uploads one asset, returns ids. `asset_id` updates an existing asset | `file` (req), `display_name`, `description`, `asset_type` (`Decal`/`Image`/`Audio`/`Model`/`Animation`), `group_id`, `asset_id`, `expected_price`, `resolve_image_id` (true) |
| `upload_assets` | Batch upload of a folder and/or list, parallel, manifest with per-file errors | `dir`, `recursive`, `files`, `group_id`, `expected_price`, `resolve_image_id`, `concurrency` 1-32 (12), `manifest_path` |

## Group `live` (3)

| Tool | Notes | Parameters |
|---|---|---|
| `team_create_commit_drafts` | write. Commits live script drafts (Collaborative Editing mode) | `paths` (default all) |
| `team_create_discard_drafts` | write. Restores server Source (Drafts mode) | `paths` (default all) |
| `team_create_wait` | read. Waits until no edits/commits pending for a quiet period, reports failures | `quiet` 0-60 (3), `timeout` 1-600 (30) |

## Counts and platform gaps

- 30 tools are write-flagged (they carry `destructiveHint`); 16 are read-only.
- On `wasm32` (web build) 17 tools are hidden: all `file_sync_*`, `insert_model`, `apply_project`,
  the three plugin tools, `list_plugins`, `profile_diff`, `send_input`, `open_place`, `save_place`,
  `upload_asset`, `upload_assets`.
- Mode matters: some calls need `edit` mode (doc writes), some need Play or Run
  (`run_luau` with `server`/`client`, `send_input` for gameplay).

## Draft states (Team Create)

A script draft is one of: `NotLive`, `Clean`, `Local`, `Conflict`, `Committing`, `Submitted`,
`Rejected`. After committing, call `team_create_wait`, then `team_create_status`, and report any
`Rejected` or `Conflict` drafts instead of overriding them.
