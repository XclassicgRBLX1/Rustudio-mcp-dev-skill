# Connecting to and securing the rustudio MCP server

Built from `src/mcp/` (`mod.rs`, `settings.rs`, `bridge.rs`, `sessions.rs`, `web_transport.rs`) on
rustudio `main`, 2026-12-11. Verify against the app's own MCP panel.

## 1. Turn it on (the user does this)

MCP is **off by default**. In the rustudio window, use the **MCP button in the top bar, next to
Collaborate**. Each window runs its own server. An agent cannot enable it.

Defaults: enabled `false`, port `44755`, `require_token` `true`, groups `read`/`edit`/`play`/`places`
on and `live` off, confirm mode "Live Team Create writes".

## 2. Transports

| Transport | Where | Details |
|---|---|---|
| **stdio bridge** | `rustudio mcp` (desktop CLI) | Opens no window. Newline-delimited JSON-RPC on stdin/stdout. Finds MCP-enabled windows and forwards each call. `tools/list` works even with no window open. |
| **Streamable HTTP** | `http://127.0.0.1:<port>/mcp` | Localhost only, bearer token. One port per window, starting at 44755; if taken, it tries the next 20 ports. |
| **Web relay** | web build, `{origin}/__mcp/{session_id}` | Tab connects out over WebSocket to `/__mcp_ws`. External clients pair with OAuth 2.1-style approval in the tab. |

The bridge answers `initialize`, `ping`, `tools/list`, `tools/call`, and empty `resources/list` and
`prompts/list`. Everything else returns "Method not found".

### Client configuration (generic MCP JSON)

```json
{
  "mcpServers": {
    "rustudio": { "command": "rustudio", "args": ["mcp"] }
  }
}
```

If `rustudio` is not on `PATH`, use the full path to the binary. Pin a window with `["mcp", "--pid", "<PID>"]`.

Antigravity (agy), using the syntax from its docs (not tested against rustudio):

```bash
agy mcp add rustudio rustudio mcp
agy mcp list
```

HTTP clients need `Authorization: Bearer <token>` against `http://127.0.0.1:<port>/mcp`. Whether a
given client can send that header is client-specific.

## 3. Window selection (stdio bridge)

Order of precedence for which window receives a call:

1. the pid chosen with `rustudio_use_window` (sticky until changed),
2. the `--pid` flag, if that window has MCP on,
3. the only window, or the most recently updated one.

Each window writes `<pid>.json` into a sessions folder, refreshed about once a second, with `pid`,
`port`, `url`, `title`, `file`, `place_id`, `universe_id`, `live`, and `mode` (`edit`/`run`/`play`).
`RUSTUDIO_MCP_SESSIONS` appears to override the folder (seen in tests).

## 4. Authentication

- The token is generated automatically (32 hex chars from `/dev/urandom` on desktop) and stored in the
  settings file.
- Bridge token order: env `RUSTUDIO_MCP_TOKEN`, else the settings file. A `401` means the window
  rejected it; restart the bridge after changing the token.
- Settings file (desktop): `$XDG_CONFIG_HOME/rustudio/mcp.json`, mode 0600. Override with
  `RUSTUDIO_MCP_SETTINGS=<file>`. Web: localStorage key `rustudio.mcp.settings.v1`.
- **Never** read, print or commit that file. Add `mcp.json` to `.gitignore` in any project that
  could contain a copy.

## 5. Tool groups and confirmations

The user picks groups under **top bar > MCP > Allowed tools**. A call to a disabled group returns an error.

| Group | Enables | Default |
|---|---|---|
| `read` | tree, properties, source, Output, screenshots, profiler captures, Team Create status | on |
| `edit` | properties, scripts, instances, edit-mode Luau, projects, models, plugins, undo | on |
| `play` | Play/Run/Stop, server/client Luau, input, camera | on |
| `places` | open/save places, Roblox places, Team Create join, asset upload | on |
| `live` | writes while the open place is a live Team Create session, commit/discard drafts | **off** |

Confirm modes: `Never`, `Live Team Create writes` (default; asks for writes touching a live session),
`Every write`. Unanswered confirmations expire after **120 seconds** and return an error. Declined
calls return an error. "Allow all" lasts until the window closes. It is the user's choice, never
something to request.

If a group is off, say which one and what it unlocks, and let the user decide.

## 6. Mobile and web

- The web build runs the MCP bridge through a relay. The tab must stay open and in the foreground;
  iOS Safari may suspend background tabs and the client reconnects when the tab returns.
- Pairing: external client connects, the tab shows an `auth_request` (client name and id), the user
  approves or denies. Revoke one or all clients from the same panel.
- Reconnect uses exponential backoff capped at 8 s. A sticky `Error` state does not retry by itself;
  switching away from and back to the tab can recover it.
- 17 tools are unavailable on web (see `mcp-tools.md`).
- Native Android/iOS apps are in the README. This skill could not confirm they expose the same MCP
  server. Check the in-app MCP panel and `tools/list`.

## 7. Failure modes

| Symptom | Likely cause | What to tell the user |
|---|---|---|
| `No rustudio window has MCP on.` | MCP not enabled, or no window | Turn on the MCP button in the top bar |
| `can't reach 127.0.0.1:<port>` | Window closed, firewall, wrong port | Check the window is open; re-run `rustudio_windows` |
| `401` | Token mismatch | Update `RUSTUDIO_MCP_TOKEN` and restart the bridge |
| Group error | Group disabled | Name the group; the user enables it |
| Confirmation timed out | Prompt unanswered for 120 s | Ask them to approve in the window; do not spam retries |
| Live write blocked | `live` group off on a Team Create place | Explain; suggest working on a local copy |
| Doc write refused | Play/Run is active | Call `stop` first |
