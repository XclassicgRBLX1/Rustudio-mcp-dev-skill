# Data saving and publishing

**Status:** the sign-in requirement is **Verified** (rustudio README: a Roblox account is needed for
publishing and DataStores). DataStore patterns are **General**. Whether DataStores work in an
unpublished or local-only place under rustudio was **not verified**. Probe before building on them.

## Preconditions

- Sign in first (browser, or a `.ROBLOSECURITY` cookie). Everything else works signed out.
- A place that uses DataStores normally has to be published to a Roblox experience. A local file with
  no universe may fail or fall back to nothing. Report what actually happens.
- Cloud places and Team Create need the same account access.

## Safe load/save pattern

```lua
--!strict
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local store = DataStoreService:GetDataStore("PlayerData_v1")

type Profile = { coins: number, level: number }
local DEFAULT: Profile = { coins = 0, level = 1 }

local cache: { [Player]: Profile } = {}

local function loadProfile(player: Player): Profile
	local key = "u_" .. player.UserId
	for attempt = 1, 3 do
		local ok, result = pcall(function()
			return store:GetAsync(key)
		end)
		if ok then
			local data = (result :: any) or table.clone(DEFAULT)
			return data :: Profile
		end
		warn("[Data] load failed, attempt", attempt, result)
		task.wait(2 ^ attempt)
	end
	return table.clone(DEFAULT) -- see note below
end
```

Notes:

- Wrap every DataStore call in `pcall`. Retry with backoff. Never assume success.
- If loading fails after retries, **do not overwrite the player's saved data with defaults**. Mark
  the session "unsaved/read-only" and tell the player. A default profile that later saves destroys data.
- Save on `PlayerRemoving` and in `game:BindToClose`. Autosave every few minutes, not on every change.
- Use `UpdateAsync` when two servers might write the same key, so the write is based on the latest value.
- Version the key or the data (`PlayerData_v1`, a `schemaVersion` field) so you can migrate later.
- Session locking (so a player is never active on two servers) is the hardest part; consider a
  well-tested community library rather than writing it from scratch.

## Publishing

- Publishing needs a signed-in account with permission for the target experience.
- Publish from the app or via the `ui_action` / `save_place` tooling the user approves. Never publish
  automatically on the user's behalf.
- `upload_asset` / `upload_assets` (MCP) create permanent Roblox assets and may cost; always confirm
  file, type, group and price with the user first.

## What to tell the user when it does not work

1. What you tried (the exact call).
2. The exact error or the suspicious default value you got.
3. Whether it matches a known gap in `engine-gaps.md`.
4. A workaround, such as saving to an in-memory store in local tests and testing real saves in
   Roblox Studio.
