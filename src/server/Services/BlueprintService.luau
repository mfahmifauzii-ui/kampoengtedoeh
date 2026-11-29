--!strict
-- Blueprint (GDD 8.7, R2.6, K-39): simpan desain dekor, bagikan lewat kode 6 karakter, atau kirim langsung
-- ke pemain di server yang sama. Bukan gating: penerima tetap pakai bahan sendiri (DecorService).
-- Kode hanya ada di memori server (hilang saat server mati). Simpan permanen menunggu DataStore (R10.2).
-- Nama lewat TextService (R10.6). Gagal filter = nama standar, jadi nama mentah tidak pernah tersimpan.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Net = require(ReplicatedStorage.Shared.Modules.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)

local BlueprintService = {}

local FREE_SLOTS = 3
local MAX_EXTRA = 3
local EXTRA_PRICE = 30 -- Bunga per slot tambahan (USULAN, K-162)
local MAX_NAME = 24
local CODE_LEN = 6
local CODE_CHARS = "ABCDEFGHJKMNPQRSTUVWXYZ23456789" -- tanpa I, L, O, 0, 1 (mudah salah baca)
local CODE_TTL = 24 * 3600
local RATE = { rate = 3, burst = 6 }

local rng = Random.new()
local codes: { [string]: { name: string, items: { Types.BlueprintItem }, expires: number } } = {}

local function slotCount(data: Types.PlayerData): number
	return FREE_SLOTS + data.blueprints.extra
end

local function validSlot(data: Types.PlayerData, slot: any): number?
	if typeof(slot) ~= "number" or slot ~= math.floor(slot) or slot < 1 or slot > slotCount(data) then
		return nil
	end
	return slot
end

local function cleanName(player: Player, name: any, slot: number): string
	local fallback = `Blueprint {slot}`
	local text = if typeof(name) == "string" then name:match("^%s*(.-)%s*$") else ""
	if text == nil or text == "" then
		return fallback
	end
	-- Nama dilihat pemain lain (kirim, kode), jadi pakai teks untuk siaran. Gagal filter = nama standar.
	local ok, filtered = pcall(function()
		return TextService:FilterStringAsync(text:sub(1, MAX_NAME), player.UserId):GetNonChatStringForBroadcastAsync()
	end)
	if not ok or filtered == "" then
		return fallback
	end
	return filtered
end

local function copyItems(items: { Types.BlueprintItem }): { Types.BlueprintItem }
	local out = {}
	for _, item in items do
		table.insert(out, { id = item.id, x = item.x, z = item.z, r = item.r })
	end
	return out
end

local function snapshot(data: Types.PlayerData): { Types.BlueprintItem }
	local items = {}
	for _, entry in data.decor.placed do
		table.insert(items, { id = entry.id, x = entry.x, z = entry.z, r = entry.r })
	end
	return items
end

-- Isi slot kosong pertama. Kembalikan nomor slot, atau nil kalau penuh.
local function placeInFreeSlot(data: Types.PlayerData, name: string, items: { Types.BlueprintItem }): number?
	for slot = 1, slotCount(data) do
		if data.blueprints.slots[slot] == nil then
			data.blueprints.slots[slot] = { name = name, items = copyItems(items) }
			return slot
		end
	end
	return nil
end

local function newCode(): string
	for _ = 1, 20 do
		local chars = {}
		for i = 1, CODE_LEN do
			local k = rng:NextInteger(1, #CODE_CHARS)
			chars[i] = CODE_CHARS:sub(k, k)
		end
		local code = table.concat(chars)
		if codes[code] == nil then
			return code
		end
	end
	error("[Blueprint] tidak bisa membuat kode unik")
end

local function onList(player: Player)
	local data = DataService.Get(player)
	if not data then
		return {}
	end
	local out = {}
	for slot = 1, slotCount(data) do
		local bp = data.blueprints.slots[slot]
		table.insert(out, { slot = slot, name = if bp then bp.name else "", n = if bp then #bp.items else 0 })
	end
	return out
end

local function onSave(player: Player, slot: any, name: any)
	local data = DataService.Get(player)
	local s = if data then validSlot(data, slot) else nil
	if not data or not s then
		return "slot"
	end
	if #data.decor.placed == 0 then
		return "empty"
	end
	data.blueprints.slots[s] = { name = cleanName(player, name, s), items = snapshot(data) }
	return "ok"
end

-- Isi slot untuk ghost di klien. Klien mencocokkan dengan dekor yang sudah ada, lalu memasang sisanya lewat DecorPlace.
local function onGet(player: Player, slot: any)
	local data = DataService.Get(player)
	local s = if data then validSlot(data, slot) else nil
	if not data or not s then
		return "slot"
	end
	local bp = data.blueprints.slots[s]
	if not bp then
		return "empty"
	end
	return copyItems(bp.items)
end

local function onDelete(player: Player, slot: any)
	local data = DataService.Get(player)
	local s = if data then validSlot(data, slot) else nil
	if not data or not s then
		return "slot"
	end
	data.blueprints.slots[s] = nil
	return "ok"
end

local function onShare(player: Player, slot: any)
	local data = DataService.Get(player)
	local s = if data then validSlot(data, slot) else nil
	if not data or not s then
		return "slot"
	end
	local bp = data.blueprints.slots[s]
	if not bp then
		return "empty"
	end
	local code = newCode()
	codes[code] = { name = bp.name, items = copyItems(bp.items), expires = os.time() + CODE_TTL }
	return code
end

local function onImport(player: Player, code: any)
	local data = DataService.Get(player)
	if not data or typeof(code) ~= "string" or #code ~= CODE_LEN then
		return "invalid"
	end
	local entry = codes[string.upper(code)]
	if not entry or entry.expires < os.time() then
		return "unknown"
	end
	if placeInFreeSlot(data, entry.name, entry.items) == nil then
		return "full"
	end
	return "ok"
end

local function onSend(player: Player, slot: any, userId: any)
	local data = DataService.Get(player)
	local s = if data then validSlot(data, slot) else nil
	if not data or not s then
		return "slot"
	end
	local bp = data.blueprints.slots[s]
	if not bp then
		return "empty"
	end
	local target = if typeof(userId) == "number" then Players:GetPlayerByUserId(math.floor(userId)) else nil
	local targetData = if target and target ~= player then DataService.Get(target) else nil
	if not target or not targetData then
		return "noTarget"
	end
	if placeInFreeSlot(targetData, bp.name, bp.items) == nil then
		return "full"
	end
	Net.Fire("Notify", target, "blueprint.received", { name = bp.name })
	return "ok"
end

local function onBuySlot(player: Player)
	local data = DataService.Get(player)
	if not data then
		return "noBunga"
	end
	if data.blueprints.extra >= MAX_EXTRA then
		return "max"
	end
	if not EconomyService.TrySpend(player, "bunga", EXTRA_PRICE, "blueprint:slot") then
		return "noBunga"
	end
	data.blueprints.extra += 1
	return "ok"
end

function BlueprintService.Init()
	-- tidak ada sinyal; semua lewat remote di Start
end

function BlueprintService.Start()
	Net.On("BlueprintList", onList, RATE)
	Net.On("BlueprintSave", onSave, RATE)
	Net.On("BlueprintGet", onGet, RATE)
	Net.On("BlueprintDelete", onDelete, RATE)
	Net.On("BlueprintShare", onShare, RATE)
	Net.On("BlueprintImport", onImport, RATE)
	Net.On("BlueprintSend", onSend, RATE)
	Net.On("BlueprintBuySlot", onBuySlot, RATE)
end

return BlueprintService
