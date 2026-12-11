# Rustudio MCP Dev Skill

An agent skill that teaches AI coding assistants to work with **[rustudio](https://github.com/rustudio-org/rustudio)**
(the open-source, Rust-based Roblox Studio alternative with desktop, Android, iOS and web builds) and its
built-in **MCP server** (`rustudio mcp`).

> **This is a skill, not an MCP server.** It ships no tools or transport. It is Markdown that an agent
> reads. The MCP server it describes is part of rustudio itself.
>
> Not affiliated with rustudio or Roblox Corporation. rustudio is GPL-3.0-only; this repository contains
> original documentation under MIT and no rustudio source code.

## What the skill covers

- Connecting an AI client to rustudio over stdio (`rustudio mcp`), local HTTP, or the web relay
- The full **46-tool** catalogue in five groups (`read`, `edit`, `play`, `places`, `live`) with exact parameters
- Safety rules: dry-run defaults, unsaved-work protection, tokens, confirmations, Team Create live writes
- Known **engine gaps** (stubs and missing APIs) so the agent does not blame user code for rustudio limits
- The CLI harness: headless screenshots, `--play --shots`, input scripting, device simulator, benchmarks
- Worked, verifiable sequences: fix and prove a script, playtest with input, Rojo sync, profiling, Team Create

## Install

The folder must be named `rustudio-mcp-dev-skill` (it has to match the `name` in `SKILL.md`).

**Antigravity (agy)**, user-wide:

```bash
git clone --depth 1 https://github.com/XclassicgRBLX1/Rustudio-mcp-dev-skill.git /tmp/rmds
mkdir -p ~/.gemini/antigravity/skills/rustudio-mcp-dev-skill
cp -r /tmp/rmds/SKILL.md /tmp/rmds/metadata.json /tmp/rmds/LICENSE /tmp/rmds/references \
      ~/.gemini/antigravity/skills/rustudio-mcp-dev-skill/
rm -rf /tmp/rmds
```

Then start a new chat. If your build reads a different folder, copy the same folder to
`~/.gemini/config/skills/` (IDE) or `~/.gemini/antigravity-cli/skills/` (CLI).

**Claude Code:** `~/.claude/skills/rustudio-mcp-dev-skill/`. **Other agents:** any folder that agent
reads for [Agent Skills](https://agentskills.io), or `~/.agents/skills/`.

## Connect your agent to rustudio

1. In the rustudio window, click the **MCP** button in the top bar (next to Collaborate). It is off by default.
2. Register the server with your agent. Generic MCP JSON:

   ```json
   { "mcpServers": { "rustudio": { "command": "rustudio", "args": ["mcp"] } } }
   ```

   Antigravity: `agy mcp add rustudio rustudio mcp`, then `agy mcp list`.
3. Ask the agent something (below). The skill runs a pre-flight (`tools/list`, `session_info`) first.

## Example prompts

- "Open `session_info`, then find every script that uses `wait(` and replace it with `task.wait(`. Show me the plan first."
- "Playtest: press E, tell me what the shop menu looks like, and check Output for errors."
- "Dry-run my Rojo project into the open place and show me what would change."
- "Capture a 5 second profile while the boss spawns and tell me the slowest scripts."

## Status and honesty notes

- Built from rustudio `main` as read on 2026-12-11 (`metadata.json` lists the files). rustudio changes fast; the live `tools/list` always wins.
- **Not verified:** whether the *native* Android/iOS apps expose the MCP server (the web build and desktop do), the stdio bridge's default sessions folder per OS, and the server's protocol version string.
- General Roblox/Luau knowledge is out of scope. Pair this skill with a general Roblox skill.

## Layout

```text
rustudio-mcp-dev-skill/
├── SKILL.md                       router, pre-flight, hard rules
├── metadata.json                  verification date and sources
├── LICENSE                        MIT
└── references/
    ├── mcp-tools.md               all 46 tools, parameters, groups
    ├── mcp-setup-and-safety.md    transports, tokens, groups, confirmations, mobile/web
    ├── engine-gaps.md             stubs and divergences from Roblox Studio
    ├── cli-and-harness.md         CLI flags, env vars, device simulator, building
    └── worked-examples.md         end-to-end sequences with "Not this" lists
```

## Contributing

Facts must be sourced from rustudio's repository or docs. If unsure, mark it as unverified instead of guessing. Update `metadata.json` (`last_verified`, `changelog`) with every change.

## License

MIT, see [LICENSE](LICENSE).
