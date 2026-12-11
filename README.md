# Rustudio Dev Skill

An agent skill for **[rustudio](https://github.com/rustudio-org/rustudio)**, the open-source,
Rust-based Roblox Studio alternative (desktop, Android, iOS, web). It is modelled on
[roblox-dev-skill](https://github.com/msayib/roblox-dev-skill): one `SKILL.md` that routes an AI
assistant to focused reference files, plus rules that keep it honest and safe.

> **This is a skill, not an app or an MCP server.** It is Markdown that an agent reads. The MCP
> server it documents (`rustudio mcp`) is part of rustudio itself.
>
> Not affiliated with rustudio or Roblox Corporation. rustudio is GPL-3.0-only. This repository holds
> original documentation under MIT and contains no rustudio source code.

The GitHub repository is named `Rustudio-mcp-dev-skill`. The skill inside it is named
`rustudio-dev-skill`, and that is the folder name agents need.

## What it covers

| Area | File |
|---|---|
| What rustudio is, platforms, install, sign-in | `references/rustudio-overview.md` |
| Luau style, strict types, task library | `references/luau-fundamentals.md` |
| Containers, Rojo/Argon, File Sync, file formats | `references/project-structure.md` |
| RemoteEvents, validation, server authority | `references/networking-and-security.md` |
| DataStores, publishing, sign-in requirements | `references/datastores-and-publishing.md` |
| Touch, mobile layout, Device Simulator | `references/ui-and-mobile.md` |
| Profiling, benchmarks, culling toggles | `references/performance-and-profiling.md` |
| Team Create | `references/team-create.md` |
| Plugins and Toolbox | `references/plugins-and-extensions.md` |
| Stubbed or missing APIs vs Roblox Studio | `references/engine-gaps.md` |
| CLI flags, headless screenshots, env vars | `references/cli-and-harness.md` |
| MCP setup, tokens, groups, confirmations | `references/mcp-setup-and-safety.md` |
| All 46 MCP tools and parameters | `references/mcp-tools.md` |
| What an agent may and may not do | `references/agent-safety.md` |
| Changing rustudio's own Rust code | `references/contributing-to-rustudio.md` |
| End-to-end recipes (10) | `references/worked-examples.md` |

## Install

Needs `git` only. Nothing is downloaded by the installer, and it never uses sudo.

```bash
git clone --depth 1 https://github.com/XclassicgRBLX1/Rustudio-mcp-dev-skill.git
cd Rustudio-mcp-dev-skill
./install.sh --dry-run      # see exactly what it will do
./install.sh                # Antigravity (agy): ~/.gemini/antigravity/skills/rustudio-dev-skill
```

Other targets: `./install.sh --target claude` (`~/.claude/skills`), `--target agents`
(`~/.agents/skills`), `--target all`, or `--dir PATH`. Remove it again with
`./install.sh --uninstall` (same `--target` or `--dir`). It only deletes a folder whose `SKILL.md`
says `name: rustudio-dev-skill`.

Prefer to do it by hand? Copy `SKILL.md`, `metadata.json`, `LICENSE` and `references/` into
`~/.gemini/antigravity/skills/rustudio-dev-skill/`.

Then **start a new chat**. If your Antigravity build does not pick it up, copy the same folder to
`~/.gemini/config/skills/` (IDE) or `~/.gemini/antigravity-cli/skills/` (CLI); these paths come from
roblox-dev-skill's README and were not tested here.

## Connect your agent to rustudio (optional, for the MCP tools)

1. In rustudio, click the **MCP** button in the top bar. It is off by default.
2. Register the server. Generic MCP JSON:

   ```json
   { "mcpServers": { "rustudio": { "command": "rustudio", "args": ["mcp"] } } }
   ```

   Antigravity: `agy mcp add rustudio rustudio mcp`, then `agy mcp list`. (Syntax per agy's
   documented form; not tested against rustudio.)

The skill works without MCP: it then writes code and gives you steps to run in rustudio.

## Example prompts

- "Make a mobile-friendly shop UI for my game and check it in the Device Simulator."
- "Does `PathfindingService` work in rustudio? If not, what should I use?"
- "Dry-run my Rojo project into the open place and show me the changes first."
- "Profile the stutter when the boss spawns and tell me the slowest scripts."
- "Review my RemoteEvent handlers for exploits."

## Honest limits

- Snapshot of rustudio `main` as of **2026-12-11**. rustudio changes quickly. `metadata.json` lists
  what was read, what was **not** read, and what is unverified.
- The install steps in `rustudio-overview.md` came from README notes whose final re-read was
  interrupted. Check them against the live README.
- Not confirmed: whether the native Android/iOS apps expose the MCP server; DataStore behaviour in an
  unpublished local place; plugin API coverage.
- A skill cannot enforce safety. rustudio's tool groups and confirmations do that; the skill only
  tells the agent how to behave inside them.
- General Roblox/Luau questions beyond rustudio are better served by roblox-dev-skill.

## Layout

```text
Rustudio-mcp-dev-skill/
├── SKILL.md          router, pre-flight, standards, safety summary
├── metadata.json     version, what was read, what was not
├── install.sh        copies the skill into your agent's skills folder
├── LICENSE           MIT
└── references/       16 focused files (see table above)
```

## Contributing

Source every fact from rustudio's repository or docs, or label it unverified. Bump `metadata.json`
(`last_verified`, `changelog`) with every change.

## License

MIT, see [LICENSE](LICENSE).
