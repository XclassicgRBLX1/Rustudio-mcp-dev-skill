# Luau fundamentals for rustudio

**Status: General.** Standard Luau and Roblox conventions. rustudio runs a real Luau VM, so the
language behaves as in Roblox. The *engine API* around it is partial, so check
`engine-gaps.md` before using a less common service or member. Whether the script editor in
rustudio shows strict-mode type errors was **not verified**; do not promise it.

## Strict mode and types

```lua
--!strict

type PlayerData = {
	coins: number,
	level: number,
	inventory: { string },
}

local function addCoins(data: PlayerData, amount: number): number
	data.coins += amount
	return data.coins
end
```

- Annotate parameters and return types. Prefer `type` aliases over repeating table shapes.
- Use optional types (`string?`) and narrow them (`if value then`, `typeof(x) == "string"`).
- Use `unknown` for data you did not create (remote arguments, decoded JSON) and refine it.
- Casting with `::` is a promise to the checker. Use it sparingly and only after a real check.

## Naming (Roblox style)

| Kind | Style | Example |
|---|---|---|
| Classes, modules, services | `PascalCase` | `CombatService`, `PlayerData` |
| Variables, functions, parameters | `camelCase` | `playerHealth`, `calculateDamage()` |
| Constants | `UPPER_SNAKE_CASE` | `MAX_HEALTH` |
| Private members | leading `_` is common | `_cache` |

Spell words out. Acronyms are not fully capitalized in `camelCase`/`PascalCase` names (`JsonTable`).

## Modern Luau features worth using

- Compound assignment: `x += 1`.
- `continue` in loops.
- If-expressions: `local label = if score > 10 then "high" else "low"`.
- Generalized iteration: `for key, value in someTable do` (no `pairs` needed).
- String interpolation: `` `Hello {name}` `` (backticks).
- `table.clear`, `table.find`, `table.freeze`, `table.clone`.
- Type refinement with `typeof`, `assert`, and early returns.

## Task library, not legacy globals

```lua
task.spawn(function() ... end)      -- run now, in a new thread
task.defer(function() ... end)      -- run at the end of the current resumption cycle
task.delay(2, function() ... end)   -- run after about 2 seconds (at least)
task.wait(0.5)                      -- yield; returns actual elapsed time
local thread = task.delay(5, fn); task.cancel(thread)
```

Do not use `wait()`, `spawn()`, `delay()`. They are legacy and throttled.

## Errors and cleanup

```lua
local ok, result = pcall(function()
	return someRiskyCall()
end)
if not ok then
	warn("[Feature] failed:", result)
	-- recover: defaults, retry with backoff, or surface to the player
end
```

- Wrap anything that can fail for reasons outside your control: DataStores, HTTP, marketplace calls.
- Store connections and disconnect them when the owner goes away.
- Use `warn` for recoverable problems and `error` for programmer mistakes.

```lua
local connections: { RBXScriptConnection } = {}
table.insert(connections, part.Touched:Connect(onTouched))
-- cleanup
for _, connection in connections do
	connection:Disconnect()
end
table.clear(connections)
```

## Modules

- One responsibility per `ModuleScript`. Return a table.
- `require` runs a module once and caches the result.
- Avoid circular `require`s. Break cycles with an events/"signal" module or by passing dependencies in.
- Prefer `ModuleScript`s over globals (`_G`, `shared`).

## Gotchas

- Tables are 1-indexed. `#t` is only reliable for arrays without holes.
- `nil` in the middle of an array breaks `#` and `ipairs`.
- Mixed `Vector3` and number math: `Vector3 * number` works, `number * Vector3` also works, but
  `Vector3 + number` does not.
- `os.time()` is whole seconds. `os.clock()` is high resolution and good for measuring or throttling.
- Strings are immutable. Build big strings with `table.concat`.

## Probing rustudio's Luau

A cheap sanity probe for a suspect API (run in the Command Bar or with `run_luau`):

```lua
local ok, result = pcall(function()
	return game:GetService("PathfindingService"):CreatePath()
end)
print("CreatePath ok:", ok, "result:", result)
```

If it returns a default or errors, check `engine-gaps.md` and tell the user what you found.
