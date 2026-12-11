# Team Create

**Status: Verified** from rustudio's `docs/TEAMCREATE.md` (read 2026-12-11, document dated
2026-11-05) and the MCP source (`src/cloud_mcp.rs`, `src/mcp/tools.rs`). Team Create support is
**in progress**: several protocol details are listed as unknown in rustudio's own document.

## State of support (per rustudio's doc, 2026-11-05)

Working: direct QUIC joining, initial DataModel loading, cross-account object sync, script `Source`
round trips, native atomic script commits, live save/publish requests, collaborator lists, selection,
idle presence, and fly-to.

Not resolved: the live operation string format, RbxTransport framing and SessionCrypto details,
replicator wire formats, tenure rules, chat transport. Undo stays local.

## How it works (short)

- **The server saves.** The cloud edit server autosaves about every 240 seconds and on request. The
  client does not upload place files itself in a Team Create session.
- **Joining is a game join** to a cloud-edit server. Each collaborator appears as a `Player`.
- Prerequisites on the Roblox side: the place is published, Team Create is enabled for the universe,
  the user has Edit permission, and has tenure.

## Editing modes

| Mode | What it is |
|---|---|
| **Collaborative Editing** | live scripting through `LiveScriptingService`; edits are merged operationally |
| **Drafts** | private local drafts committed through a drafts service; conflicts can be compared with the server version |

rustudio keeps private, recoverable drafts and offers a server comparison on conflicts. Draft states
shown by the MCP layer: `NotLive`, `Clean`, `Local`, `Conflict`, `Committing`, `Submitted`, `Rejected`.

## MCP tools

| Tool | Group | Purpose |
|---|---|---|
| `team_create_status` | read | connection, editing mode, unsynced edits, drafts, pending commits |
| `team_create_commit_drafts` | live | commit script drafts (Collaborative Editing mode) |
| `team_create_discard_drafts` | live | restore server Source (Drafts mode) |
| `team_create_wait` | live | wait until nothing is pending for a quiet period, then report failures |
| `join_team_create` | places | join a session (`universe_id`, `place_id`), waits up to 3 minutes |

The **`live`** tool group is **off by default**. Writes while the open place is a live session are
blocked unless it is on.

## Rules for agents

1. Check `team_create_status` before any write. If the place is live and `live` is off, **stop** and
   explain. Offer a local copy: `save_place` (copies by default), then work on the copy.
2. A write to a live session reaches every collaborator immediately. Get explicit approval first.
3. Never override a `Conflict` or `Rejected` draft. Show the user the difference.
4. After committing, call `team_create_wait` then `team_create_status` and report failures.
5. Never use `discard_changes: true` on `join_team_create` or `open_*` to "get unstuck".
6. `save_place` with `copy: false` is not allowed on live places.
7. rustudio's doc says not to call Roblox endpoints that start servers or change access
   (`team-create-preemptive`, `team-create`, the Team Create toggle, membership deletes, permission
   writes) without explicit user approval. Do not call them yourself.

## Troubleshooting (from rustudio's doc)

| Symptom | Likely cause |
|---|---|
| `403 RccForbidden` on join | No Edit permission on the universe |
| Empty data from the Team Create multiget | Universe not editable by this user |
| "trusted connections are required" | Missing trusted connection (user-owned experiences) |
| "SessionCrypto not found" / "Decryption failed" | Transport/encryption mismatch |
| Protocol incompatibility | Protocol byte mismatch |

Logs: `~/.local/share/rustudio/run/requests.log` and `bodies.log` (Linux path as documented).
`requests.log` can contain account-related data. Do not paste it publicly.

## File Sync during Team Create

rustudio supports File Sync with Rojo or Argon during Team Create. Treat it like any live write:
`file_sync_diff` first, `live` group required, user approval before `file_sync_apply`.
