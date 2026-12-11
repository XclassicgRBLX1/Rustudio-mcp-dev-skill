# Networking and security

**Status:** server-authority patterns are **General** Roblox practice. rustudio facts (Play mode with
a separate server and client, remotes working, the `RUSTUDIO_GUI_DEBUG` log) are **Verified**.
Anti-exploit behavior under rustudio (how a modified client would be handled) was **not verified**.

## The one rule

**The client is untrusted.** Anything it sends can be forged, repeated, or malformed. The server owns
state: currency, inventory, health, position-affecting rules, cooldowns, permissions.

## Remotes

- `RemoteEvent`: fire and forget. `RemoteFunction`: request/response. Prefer events. A client-invoked
  `RemoteFunction` can hang the server thread if the client never answers, so never invoke the
  client from the server and wait on it for important logic.
- Put remotes in one folder under `ReplicatedStorage` (`Remotes`). Create them on the server.
- The first argument of `OnServerEvent` is always the `Player`. It is set by the engine and trusted.
  Every argument after it is not.

## Validated handler template

```lua
--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:WaitForChild("PurchaseItem") :: RemoteEvent

local ITEM_PRICES: { [string]: number } = {
	Sword = 100,
	Shield = 80,
}
local MIN_INTERVAL = 0.25 -- seconds between calls per player

local lastCall: { [Player]: number } = {}

remote.OnServerEvent:Connect(function(player: Player, itemId: unknown)
	-- 1. rate limit
	local now = os.clock()
	if now - (lastCall[player] or 0) < MIN_INTERVAL then
		return
	end
	lastCall[player] = now

	-- 2. validate type
	if typeof(itemId) ~= "string" then
		return
	end

	-- 3. validate value against a server-side table
	local price = ITEM_PRICES[itemId]
	if price == nil then
		return
	end

	-- 4. validate state from SERVER-owned data (not from the client)
	-- local coins = PlayerDataService.getCoins(player)
	-- if coins < price then return end

	-- 5. apply the change on the server, then tell the client the result
end)

Players.PlayerRemoving:Connect(function(player: Player)
	lastCall[player] = nil
end)
```

Check, in order: rate, type, range or membership, permission, state, then act. Reject silently or
log with `warn`, never trust "the UI wouldn't let them".

## What to validate

| Input | Check |
|---|---|
| Strings | `typeof`, length cap, allow-list or pattern; never build `require` paths or instance paths from them |
| Numbers | `typeof`, `math.isfinite`-style checks (`value == value` rules out NaN), min/max, integer where required |
| Instances | `typeof(x) == "Instance"`, `x:IsDescendantOf(expectedParent)`, class check, ownership by that player |
| Tables | shape, size cap, element types; do not iterate unbounded client tables |
| Positions / directions | distance from the character, line of sight, cooldown |

## Never do these

- Trust a client-reported price, damage, currency amount or position.
- Put admin lists, keys, webhooks or secrets in `ReplicatedStorage`, `StarterGui` or any `LocalScript`.
- Expose a remote that takes a path or a script source.
- Give clients ownership of anything that decides a win or a payment.

## Testing remotes in rustudio

rustudio Play mode runs a separate server and client with remotes (Verified). Useful tools:

- `RUSTUDIO_GUI_DEBUG=1` logs GUI clicks and remote calls to Output.
- `run_luau` with `target: "client"` can fire a remote with bad arguments to test validation.
- `run_luau` with `target: "server"` can inspect server state afterwards.
- `read_output` shows warnings your handler logged.

Test the unhappy paths on purpose: wrong type, negative number, missing argument, rapid repeat,
another player's instance. A feature is not done until junk input is rejected.

## Moderation and bans

Exposing ban/kick tools through a GUI means every call must be authorized on the server (a server
list of allowed user IDs). A button hidden from non-admins is not access control. Log every use.

## Unverified in this skill

How anti-cheat scripts behave when the client is a different engine implementation, and whether
Roblox-side services such as `BanAsync` work in rustudio. Probe and report; do not assume.
