# Project structure, file sync and place formats

**Status:** layout and Rojo conventions are **General**. rustudio's file formats and File Sync tools
are **Verified** (README, MCP tool schemas). How rustudio's File Sync behaves in detail (conflict
rules, exact meaning of each attach mode) is **Unverified**: preview with `file_sync_diff` and read the
app's own panel before applying.

## Where code goes

| Container | Runs on | Use for |
|---|---|---|
| `ServerScriptService` | server | game logic, data saving, anything the client must not read |
| `ServerStorage` | server | server-only assets and modules |
| `ReplicatedStorage` | both | shared modules, remotes, shared config |
| `StarterPlayer/StarterPlayerScripts` | client | client logic, input, camera |
| `StarterPlayer/StarterCharacterScripts` | client | per-character client scripts |
| `StarterGui` | client | UI (`ScreenGui` and children) |
| `Workspace` | both | world objects |

Rule of thumb: anything in `ReplicatedStorage` or `StarterGui` is visible to the client. Never put
secrets, admin lists or server-only logic there.

## Architecture

- **Service/Controller pattern:** services on the server (`CombatService`), controllers on the client
  (`CameraController`). Each is a `ModuleScript` with `Init` and `Start` called from one bootstrap
  script per side.
- **Shared types** live in a module under `ReplicatedStorage` and are `require`d by both sides.
- Keep each system self-contained: its own folder, its own remotes, its own tests.
- Name remotes after what they do (`PurchaseItem`, `RequestRespawn`), group them in a `Remotes` folder.

## Rojo / Argon project folders

rustudio reads Rojo and Argon project folders and can keep them in sync with the open place. A minimal
Rojo-style `default.project.json`:

```json
{
  "name": "MyGame",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": { "Shared": { "$path": "src/shared" } },
    "ServerScriptService": { "Server": { "$path": "src/server" } },
    "StarterPlayer": {
      "StarterPlayerScripts": { "Client": { "$path": "src/client" } }
    }
  }
}
```

Script file naming (Rojo convention): `Name.server.luau` is a `Script`, `Name.client.luau` is a
`LocalScript`, `Name.luau` is a `ModuleScript`, and a folder with `init.luau` becomes a script with
children. Rojo also accepts `.lua`. Confirm that Argon uses the same names in your version.

Suggested tree:

```text
MyGame/
├── default.project.json
├── src/
│   ├── shared/   (types, config, utility modules)
│   ├── server/   (services, bootstrap.server.luau)
│   └── client/   (controllers, bootstrap.client.luau)
└── README.md
```

## File Sync in rustudio (MCP tools; Verified names, Unverified semantics)

| Tool | Purpose |
|---|---|
| `file_sync_status` | Attached project, pending changes, sync state, recent log |
| `file_sync_diff` | Lists what "files win" would change. Changes nothing. Add `source_diffs: true` for script diffs |
| `file_sync_attach` | Attach a project for live sync. `on_attach`: `preview` (default), `files`, or `place` |
| `file_sync_apply` | Apply pending changes. `all: true` makes the place match all files. `skip: true` drops pending changes |
| `file_sync_detach` | Stop syncing. `forget: true` stops re-attaching on open |
| `apply_project` | One-shot push of a project into the place. `dry_run` defaults to **true** |

The `on_attach` values read as "show a preview", "files win", "place wins", but this was inferred from
the names. Run `file_sync_diff` and show the user before choosing anything other than `preview`.

Safe order: `file_sync_status`, `file_sync_diff`, show the plan, user approves, then apply. These tools
are not available in the web build.

## Place and model formats

| Extension | What | Notes |
|---|---|---|
| `.rbxl` | binary place | default for saving; compact |
| `.rbxlx` | XML place | human-diffable, large |
| `.rbxm` | binary model | reusable assets |
| `.rbxmx` | XML model | |

`save_place` writes `.rbxl` or `.rbxlx`. It saves a copy by default (`copy: true`). `copy: false` is
not allowed for live Team Create places. `insert_model` inserts a `.rbxm` / `.rbxmx`.

Keep binary places out of git when a Rojo project is the source of truth. The repo's `.gitignore`
should list `*.rbxl` and `*.rbxlx` unless you really want them versioned.

## Checklist for a new project

1. Create the folder tree and `default.project.json`.
2. Open the project folder in rustudio (or attach it with File Sync).
3. Add a `README.md` with how to run it and which rustudio version was used.
4. Add `*.rbxl`, `*.rbxlx`, `mcp.json` to `.gitignore`.
5. Run Play once to confirm both server and client start without errors.
