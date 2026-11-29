--!strict
-- Order list (Pesanan) + the HUD "next goal" chip. The list lives in the one Quest Log (tab Pesanan, owner 2026-11-24 butir 2):
-- QuestController calls OrdersController.Fill. The separate Pesanan panel and its dock button are gone.
-- Goal priority: an order you can deliver now -> the next level unlock -> the next Book entry.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Book = require(ReplicatedStorage.Shared.Config.Book)
local Crops = require(ReplicatedStorage.Shared.Config.Crops)
local FishConfig = require(ReplicatedStorage.Shared.Config.Fish)
local Fishing = require(ReplicatedStorage.Shared.Config.Fishing)
local Orders = require(ReplicatedStorage.Shared.Config.Orders)
local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local HudController = require(script.Parent.HudController)
local State = require(script.Parent.Parent.State)
local UiKit = require(script.Parent.Parent.UiKit)

local player = Players.LocalPlayer

local OrdersController = {}

local function haveCount(items: { [string]: number }, itemId: string): number
	if FishConfig.byId[itemId] then
		return (items[`{itemId}@S`] or 0) + (items[`{itemId}@M`] or 0) + (items[`{itemId}@L`] or 0) + (items[`{itemId}@Jumbo`] or 0)
	end
	return items[itemId] or 0
end

local function itemName(itemId: string): string
	return Locale.t(if Crops.byId[itemId] then `crop.{itemId}` else `fish.{itemId}`)
end

local function canDeliver(order: any, items: { [string]: number }): boolean
	for _, request in order.items do
		if haveCount(items, request.item) < request.count then
			return false
		end
	end
	return true
end

local function requestText(order: any, items: { [string]: number }): string
	local parts = {}
	for _, request in order.items do
		table.insert(parts, `{itemName(request.item)} {math.min(haveCount(items, request.item), request.count)}/{request.count}`)
	end
	return table.concat(parts, ", ")
end

-- The Pesanan tab uses the Quest Log's list / detail split: a short card per order, the full request and the actions in the detail.
local function detailOf(order: any, items: { [string]: number }, weekly: boolean, showReroll: boolean): UiKit.DetailDef
	local lines = {}
	for _, request in order.items do
		table.insert(lines, `{itemName(request.item)}  {math.min(haveCount(items, request.item), request.count)}/{request.count}`)
	end
	-- Weekly: Koin + XP saja, tanpa Bunga, tanpa dekor (Bab 14.7).
	table.insert(lines, "")
	table.insert(lines, Locale.t("order.reward", { koin = Locale.formatNumber(order.koin), xp = order.xp }))
	local ready = not order.done and canDeliver(order, items)
	local def: UiKit.DetailDef = {
		title = Locale.t(`npc.{order.npc}`),
		chip = Locale.t(if weekly then "order.weekly" else "order.daily"),
		text = table.concat(lines, "\n"),
		cta = {
			text = Locale.t(if order.done then "ui.done_check" else "ui.deliver"),
			kind = if ready then "green" else "cream",
			enabled = ready,
			onClick = function()
				Net.Send("OrderDeliver", order.uid)
			end,
		},
	}
	if showReroll and not order.done then
		def.extra = {
			text = Locale.t("ui.reroll"),
			kind = "cream",
			onClick = function()
				Net.Send("OrderReroll", order.uid)
			end,
		}
	end
	return def
end

local function addOrderCard(list: ScrollingFrame, order: any, items: { [string]: number }, order_: number, selected: boolean, onSelect: () -> ())
	local status = if order.done then Locale.t("ui.done_check") elseif canDeliver(order, items) then Locale.t("ui.deliver") else Locale.t("order.pending")
	UiKit.listCard(list, order_, {
		title = Locale.t(`npc.{order.npc}`),
		sub = `{status} · {Locale.t("order.reward", { koin = Locale.formatNumber(order.koin), xp = order.xp })}`,
		selected = selected,
	}, onSelect)
end

-- The order cards for the Quest Log's Pesanan tab (cleared by the caller). Numbers start at `order`. Returns the detail of the
-- selected order (the first one when `selectedUid` is nil or gone), or nil when there are none.
-- Reroll: 2 Bunga per Order, max 1x per Order per hari (Bab 14.7). Tombol hanya untuk order harian yang belum di-reroll hari ini.
function OrdersController.Fill(list: ScrollingFrame, order: number, selectedUid: string?, onSelect: (uid: string) -> ()): UiKit.DetailDef?
	local snapshot = State.current :: any
	if not snapshot or not snapshot.orders then
		return nil
	end
	local items = snapshot.items
	local orders = snapshot.orders
	local rerolled = orders.rerolled or {}

	local entries: { { order: any, weekly: boolean } } = {}
	for _, daily in orders.daily do
		table.insert(entries, { order = daily, weekly = false })
	end
	if orders.weekly and orders.weekly.uid then
		table.insert(entries, { order = orders.weekly, weekly = true })
	end
	local chosen = entries[1]
	for _, entry in entries do
		if entry.order.uid == selectedUid then
			chosen = entry
		end
	end
	local slot = order
	local lastWeekly: boolean? = nil
	for _, entry in entries do
		if entry.weekly ~= lastWeekly then
			UiKit.sectionTitle(list, slot, Locale.t(if entry.weekly then "order.weekly" else "order.daily"))
			slot += 1
			lastWeekly = entry.weekly
		end
		addOrderCard(list, entry.order, items, slot, entry == chosen, function()
			onSelect(entry.order.uid)
		end)
		slot += 1
	end
	UiKit.sectionTitle(list, slot, Locale.t("order.rerolls_paid", { n = Orders.REROLL_BUNGA }))
	if not chosen then
		return nil
	end
	return detailOf(chosen.order, items, chosen.weekly, not chosen.weekly and rerolled[chosen.order.uid] ~= true)
end


-- Goal chip -------------------------------------------------------------------------------

local function nextUnlock(level: number): (number?, string?)
	local bestLevel, bestKey = math.huge, nil
	local function consider(unlockLevel: number, key: string)
		if unlockLevel > level and unlockLevel < bestLevel then
			bestLevel, bestKey = unlockLevel, key
		end
	end
	for _, crop in Crops.list do
		consider(crop.unlockLevel, `crop.{crop.id}`)
	end
	for _, rod in Fishing.rodList do
		consider(rod.unlockLevel, `rod.{rod.id}`)
	end
	for location, config in Fishing.LOCATIONS do
		consider(config.unlockLevel, `location.{location}`)
	end
	if bestKey then
		return bestLevel, bestKey
	end
	return nil, nil
end

local function updateGoal()
	local snapshot = State.current :: any
	if not snapshot or not snapshot.orders then
		return
	end
	if snapshot.farm and #snapshot.farm.tiles == 0 then
		HudController.SetGoal(Locale.t("goal.till")) -- a new player has no soil yet
		return
	end
	local items = snapshot.items
	for _, order in snapshot.orders.daily do
		if not order.done and canDeliver(order, items) then
			HudController.SetGoal(Locale.t("goal.order_ready", { npc = Locale.t(`npc.{order.npc}`) }))
			return
		end
	end
	local weekly = snapshot.orders.weekly
	if weekly and weekly.uid and not weekly.done and canDeliver(weekly, items) then
		HudController.SetGoal(Locale.t("goal.order_ready", { npc = Locale.t(`npc.{weekly.npc}`) }))
		return
	end

	local level = player:GetAttribute("Level")
	local xp = player:GetAttribute("XP")
	local xpNext = player:GetAttribute("XPNext")
	if typeof(level) == "number" and typeof(xp) == "number" and typeof(xpNext) == "number" then
		local unlockLevel, key = nextUnlock(level)
		if unlockLevel and key then
			if unlockLevel == level + 1 then
				HudController.SetGoal(Locale.t("goal.next_unlock", { level = unlockLevel, item = Locale.t(key), xp = Locale.formatNumber(xpNext - xp) }))
			else
				HudController.SetGoal(Locale.t("goal.next_unlock_far", { level = unlockLevel, item = Locale.t(key) }))
			end
			return
		end
	end

	-- Kandang/Dapur/Varian dilewati: pencatatnya belum ada (Ternak P2-2, Dapur P2-3, Gerobak P2-6).
	for _, category in { "ladang", "sungai", "rumah" } do
		local recorded = snapshot.book[category]
		for _, id in Book.ENTRIES[category] do
			if not recorded[id] then
				local item: string
				if category == "ladang" then
					item = Locale.t(`crop.{id:match("^(.+):") or id}`)
				elseif category == "sungai" then
					item = Locale.t(`fish.{id:match("^(.+)@") or id}`)
				else
					item = Locale.t(`decor.{id}`)
				end
				HudController.SetGoal(Locale.t("goal.book", { item = item }))
				return
			end
		end
	end
	HudController.SetGoal(Locale.t("goal.max"))
end

function OrdersController.Init()
	-- no panel of its own: the Quest Log (QuestController) draws the order list
end

function OrdersController.Start()
	State.Changed:Connect(updateGoal)
	player:GetAttributeChangedSignal("XP"):Connect(updateGoal)
	updateGoal()
end

return OrdersController
