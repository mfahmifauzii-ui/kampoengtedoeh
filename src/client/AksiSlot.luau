--!strict
-- The Aksi slot rule (K-104, GUI 4.6 / HUD map). Several controllers own a round Aksi button (Pukul, Pancing, Bubu, Kolam,
-- Kelola kandang, Dapur). Only ONE of them is shown at a time:
--   1. Each controller registers a probe: `probe()` returns (distance in studs, object name) when its object is in range,
--      or nothing when it is not. `apply(visible)` shows or hides that controller's button.
--   2. Every 0.1 s the winner is picked: the nearest in-range object wins.
--   3. A tie (distances within TIE_STUDS) goes to the object that a tracked quest points at (its step target, see
--      QuestController -> AksiSlot.setTracked). If still tied, the lower priority number wins (see PRIORITY in the doc).
-- Positions of the buttons are unchanged; the rule only decides which one is visible.

local RunService = game:GetService("RunService")

local AksiSlot = {}

local TIE_STUDS = 1.5
local PERIOD = 0.1

export type Probe = () -> (number?, string?)

type Entry = { id: string, priority: number, probe: Probe, apply: (boolean, number?) -> () }

local entries: { Entry } = {}
local tracked: { [string]: boolean } = {}
local winnerId: string? = nil

-- priority: lower wins a full tie. Pancing 1, Pukul 2, Bubu 3, Kelola 4, Kolam 5, Dapur (Masak / Pasang Tungku) 6.
function AksiSlot.register(id: string, priority: number, probe: Probe, apply: (boolean, number?) -> ())
	table.insert(entries, { id = id, priority = priority, probe = probe, apply = apply })
end

-- The object names a tracked quest points at right now (QuestController calls this on every refresh).
function AksiSlot.setTracked(names: { string })
	tracked = {}
	for _, name in names do
		tracked[name] = true
	end
end

-- The id of the button that is shown now (nil = none). For checks and the Handoff notes.
function AksiSlot.Winner(): string?
	return winnerId
end

-- ML-style HUD (owner 2026-11-28): up to 3 Aksi buttons in an arc. The primary (slot 1, closest or tracked)
-- stays at the original position; slots 2 and 3 fan up and left. A tie still goes to the tracked quest's object, then
-- to the lower priority number, exactly as before; only the number of visible buttons changed.
local MAX_SLOTS = 3

local function pickAll(): { Entry }
	local candidates = {}
	for _, entry in entries do
		local distance, name = entry.probe()
		if distance ~= nil then
			local tied = name ~= nil and tracked[name] == true
			table.insert(candidates, { entry = entry, distance = distance, tied = tied })
		end
	end
	table.sort(candidates, function(a, b)
		if a.tied ~= b.tied then
			return a.tied -- the tracked quest's object is always the primary
		end
		local diff = a.distance - b.distance
		if math.abs(diff) > TIE_STUDS then
			return diff < 0
		end
		return a.entry.priority < b.entry.priority
	end)
	local result = {}
	for i = 1, math.min(MAX_SLOTS, #candidates) do
		result[i] = candidates[i].entry
	end
	return result
end

function AksiSlot.Start()
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < PERIOD then
			return
		end
		elapsed = 0
		local winners = pickAll()
		winnerId = if winners[1] then winners[1].id else nil
		local slotOf = {}
		for i, w in ipairs(winners) do
			slotOf[w] = i
		end
		for _, entry in entries do
			entry.apply(slotOf[entry] ~= nil, slotOf[entry])
		end
	end)
end

return AksiSlot
