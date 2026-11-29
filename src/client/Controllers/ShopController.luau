--!strict
-- NPC shop panel: opened by the dialogue's [Jual / Beli] button. What it shows comes from the NPC's config
-- (Config/Npcs): what it sells (seeds, rods, bait, upgrades, fish) and what it buys from you.
--
-- Two tabs, Beli and Jual (a tab only shows when the NPC does that at all). Every row has a picture slot (a placeholder
-- icon until the model's image exists, see UiAssets.THUMBS), a number picker, the total and one button. A total the player
-- cannot pay turns red and the button stays grey. Beli always asks first (UiKit.confirm, Batal left / Setuju right);
-- so does Jual Semua. Jual of one item is a deliberate pick (item + number) and goes straight through.
-- Buttons only send requests; prices, levels and stock are re-checked on the server.
--
-- UI CONTRACT: ScreenGui "ShopPanel" (UiKit.panel). The title is the NPC's name.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Crops = require(ReplicatedStorage.Shared.Config.Crops)
local Farm = require(ReplicatedStorage.Shared.Config.Farm)
local FishConfig = require(ReplicatedStorage.Shared.Config.Fish)
local Fishing = require(ReplicatedStorage.Shared.Config.Fishing)
local Npcs = require(ReplicatedStorage.Shared.Config.Npcs)
local Shop = require(ReplicatedStorage.Shared.Config.Shop)
local Items = require(ReplicatedStorage.Shared.Modules.Items)
local Trade = require(ReplicatedStorage.Shared.Modules.Trade)
local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local State = require(script.Parent.Parent.State)
local FeatureClient = require(script.Parent.Parent.FeatureClient)
local UiKit = require(script.Parent.Parent.UiKit)
local UiAssets = require(ReplicatedStorage.Shared.Config.UiAssets)

local player = Players.LocalPlayer

local ShopController = {}

local LIST_TOP_PLAIN = 0 -- GUI v2: list top inside the shell body when there are no tabs
local LIST_TOP_TABS = UiKit.TOUCH + 8
local FOOTER_H = 38 -- Koin line on the left, Jual Semua on the right

local panel: UiKit.Panel
local tabs: UiKit.TabRow
local sellAllButton: TextButton
local currentNpc: string? = nil
local tab = "buy" -- "buy" | "sell"
local qtyBuy: { [string]: number } = {} -- picked amounts, kept across rebuilds (reset when a shop opens)
local qtySell: { [string]: number } = {}
-- The basket: what the player put in before paying. Seeds and fish only (they have a number picker); a rod, a tool or an
-- upgrade is a single purchase and still goes straight to its own confirm.
type CartLine = { kind: string, id: string, name: string, unit: number, qty: number }
local cart: { [string]: CartLine } = {}
local cartOrder: { string } = {}
local boardHolder: Frame
local payButton: TextButton
local clearButton: TextButton
local basketIcon: ImageLabel? = nil
local render: () -> ()
local addToCart: (itemId: string, kind: string, id: string, name: string, unit: number, qty: number) -> ()

local function level(): number
	local value = player:GetAttribute("Level")
	return if typeof(value) == "number" then value else 1
end

local function money(): number
	local value = player:GetAttribute("Koin")
	return if typeof(value) == "number" then value else 0
end

local function bunga(): number
	local value = player:GetAttribute("Bunga")
	return if typeof(value) == "number" then value else 0
end

local function koin(n: number): string
	return Locale.t("ui.koin", { n = Locale.formatNumber(n) })
end

-- "10 Bambu + 15 Batu" untuk biaya bahan (Bab 6.3 / 17.5). nil = tanpa bahan.
local function matsText(mats: { { id: string, count: number } }?): string?
	if not mats or #mats == 0 then
		return nil
	end
	local parts = {}
	for _, mat in mats do
		table.insert(parts, `{mat.count} {Locale.t(`item.{mat.id}`)}`)
	end
	return table.concat(parts, " + ")
end

-- Returns (current tier, detail text) for an upgrade.
local function upgradeInfo(upgradeId: string, snapshot: any): (number, string)
	if upgradeId == "pond" then
		local tier = snapshot.pondTier
		local nextCap = Fishing.POND.CAPS[tier + 2]
		return tier, Locale.t("upgrade.pond.detail", { from = Fishing.POND.CAPS[tier + 1], to = nextCap or "-" })
	end
end

local UPGRADE_ICON = { pond = "kolam" }

-- Asks "buy this?" with the total; Setuju sends the purchase. `amount` nil = a one-off purchase (rod, upgrade).
local function confirmBuy(npcId: string, kind: string, id: string, itemName: string, unitPrice: number, amount: number?)
	if amount then
		addToCart(`{kind}:{id}`, kind, id, itemName, unitPrice, amount) -- a number picker row goes to the basket, paid in one go
		return
	end
	local count = amount or 1
	local total = unitPrice * count
	UiKit.confirm({
		title = Locale.t("confirm.buy_title"),
		body = if amount then Locale.t("confirm.buy_body", { item = itemName, n = count }) else itemName,
		totalText = koin(total),
		totalRed = total > money(),
		canConfirm = total <= money(),
		onConfirm = function()
			Net.Send("ShopBuy", npcId, kind, id, amount)
		end,
	})
end

-- Names (comma separated) of what unfinished orders still need and "Jual Semua" would sell away.
local function neededByOrders(snapshot: any, sellable: { string }): string
	local orders = snapshot.orders
	local names: { string } = {}
	local seen: { [string]: boolean } = {}
	local function check(entry: any)
		if typeof(entry) ~= "table" or entry.done or typeof(entry.items) ~= "table" then
			return
		end
		for _, need in entry.items do
			local base = need.item
			for _, itemId in sellable do
				if (itemId == base or itemId:match("^(.+)@[%a]+$") == base) and not seen[base] then
					seen[base] = true
					local key = if Crops.byId[base] then `crop.{base}` else `fish.{base}`
					table.insert(names, Locale.t(key))
				end
			end
		end
	end
	if orders then
		for _, entry in orders.daily or {} do
			check(entry)
		end
		check(orders.weekly)
	end
	return table.concat(names, ", ")
end

-- Everything this NPC would buy from the bag right now.
local function sellableIds(npc: Npcs.Npc, snapshot: any): { string }
	local ids = {}
	for itemId in snapshot.items do
		local info = Items.info(itemId)
		if info and Trade.buyPrice(npc, info) then
			table.insert(ids, itemId)
		end
	end
	return Items.sortIds(ids)
end

local function cartTotals(): (number, number)
	local count, total = 0, 0
	for _, line in cart do
		count += line.qty
		total += line.qty * line.unit
	end
	return count, total
end

addToCart = function(itemId: string, kind: string, id: string, name: string, unit: number, qty: number)
	local line = cart[itemId]
	if line then
		line.qty = math.min(line.qty + qty, Shop.MAX_AMOUNT)
	else
		cart[itemId] = { kind = kind, id = id, name = name, unit = unit, qty = qty }
		table.insert(cartOrder, itemId)
	end
	render()
end

local function clearCart()
	table.clear(cart)
	table.clear(cartOrder)
end

local function payCart()
	local npcId = currentNpc
	if not npcId then
		return
	end
	local count, total = cartTotals()
	if count == 0 then
		return
	end
	local lines = {}
	local send = {}
	for _, itemId in cartOrder do
		local line = cart[itemId]
		if line then
			table.insert(lines, `{line.qty} x {line.name}`)
			table.insert(send, line)
		end
	end
	UiKit.confirm({
		title = Locale.t("shop.cart_title"),
		body = table.concat(lines, "\n"),
		totalText = koin(total),
		totalRed = total > money(),
		canConfirm = total <= money(),
		onConfirm = function()
			clearCart()
			render()
			task.spawn(function()
				for _, line in send do
					Net.Send("ShopBuy", npcId, line.kind, line.id, line.qty)
					task.wait(0.2) -- one request at a time: the server re-checks money after each
				end
			end)
		end,
	})
end

local function renderBuy(npc: Npcs.Npc, snapshot: any, nextOrder: () -> number)
	local npcId = npc.id
	local sells = npc.sells
	local items = snapshot.items
	local playerLevel = level()
	local list = panel.list
	local anything = false

	-- Seeds (Pak Udin). Bibit Unggul DIHAPUS (Bab 29).
	local function seedSection(headerKey: string, itemPrefix: string, kind: string)
		UiKit.header(list, Locale.t(headerKey), nextOrder())
		for _, crop in Crops.list do
			if crop.varian then
				continue -- Bibit Varian HANYA di Gerobak Kaget (Bab 13.1), bukan Pak Udin
			end
			if crop.unlockLevel <= playerLevel + 5 then -- show only the next few locked crops
				anything = true
				local unlocked = playerLevel >= crop.unlockLevel
				local itemId = itemPrefix .. crop.id
				local unit = Trade.seedPrice(crop)
				local name = Locale.t(`crop.{crop.id}`)
				UiKit.tradeRow(list, nextOrder(), {
					name = name,
					sub = `{Locale.t("shop.unit_price", { price = koin(unit) })}  ·  {Locale.t("ui.owned", { n = items[itemId] or 0 })}`,
					thumbKey = itemId,
					placeholderIcon = "bibit",
					unitPrice = unit,
					maxQty = if unlocked then Shop.MAX_AMOUNT else 0,
					pickQty = true,
					qty = qtyBuy[itemId],
					money = money(),
					actionText = Locale.t("shop.add"),
					disabledText = Locale.t("ui.locked", { level = crop.unlockLevel }),
					onQty = function(n)
						qtyBuy[itemId] = n
					end,
					onAction = function(n)
						confirmBuy(npcId, kind, crop.id, name, unit, n)
					end,
				})
			end
		end
	end
	if sells.seeds then
		seedSection("shop.section.seeds", "seed_", "seed")
	end

	-- Fish (Kak Fajar)
	if sells.fish then
		UiKit.header(list, Locale.t("shop.section.fish"), nextOrder())
		for _, fish in FishConfig.list do
			if Npcs.FISH_FOR_SALE[fish.rarity] then
				anything = true
				local itemId = `{fish.id}@S`
				local unit = Trade.fishPrice(fish.sellPrice)
				local name = Locale.t(`fish.{fish.id}`)
				UiKit.tradeRow(list, nextOrder(), {
					name = name,
					sub = `{Locale.t("shop.unit_price", { price = koin(unit) })}  ·  {Locale.t("ui.owned", { n = items[itemId] or 0 })}`,
					thumbKey = itemId,
					placeholderIcon = "ikan",
					unitPrice = unit,
					maxQty = Shop.MAX_AMOUNT,
					pickQty = true,
					qty = qtyBuy[itemId],
					money = money(),
					actionText = Locale.t("shop.add"),
					onQty = function(n)
						qtyBuy[itemId] = n
					end,
					onAction = function(n)
						confirmBuy(npcId, "fish", fish.id, name, unit, n)
					end,
				})
			end
		end
	end

	-- Alat Kebun (Bab 17.5): Koin + bahan (bahan dari Nambang, P2-1); locked until its level.
	if sells.tools then
		UiKit.header(list, Locale.t("shop.section.tools"), nextOrder())
		for toolId, tool in Farm.TOOLS do
			anything = true
			local name = Locale.t(`tool.{toolId}`)
			if snapshot.tools and snapshot.tools[toolId] == true then
				UiKit.row(list, nextOrder(), name, Locale.t("tool.owned"), nil, false)
			else
				local unlocked = playerLevel >= tool.unlockLevel
				UiKit.tradeRow(list, nextOrder(), {
					name = name,
					sub = matsText(tool.mats),
					thumbKey = toolId,
					placeholderIcon = "pancing",
					accent = UiKit.CAT.tool,
					unitPrice = tool.price,
					maxQty = if unlocked then 1 else 0,
					pickQty = false,
					money = money(),
					actionText = Locale.t("ui.buy"),
					disabledText = Locale.t("ui.locked", { level = tool.unlockLevel }),
					onAction = function()
						confirmBuy(npcId, "tool", toolId, name, tool.price, nil)
					end,
				})
			end
		end
	end

	-- Rods and bait (Kak Fajar)
	if sells.rods then
		UiKit.header(list, Locale.t("shop.section.rods"), nextOrder())
		for _, rod in Fishing.rodList do
			anything = true
			local name = Locale.t(`rod.{rod.id}`)
			if snapshot.ownedRods[rod.id] == true then
				local equipped = snapshot.rod == rod.id
				UiKit.tradeRow(list, nextOrder(), {
					name = name,
					thumbKey = rod.id,
					placeholderIcon = "pancing",
						accent = UiKit.CAT.tool,
					maxQty = if equipped then 0 else 1,
					pickQty = false,
					actionText = Locale.t("ui.equip"),
					disabledText = Locale.t("ui.equipped"),
					onAction = function()
						Net.Send("ShopEquipRod", rod.id)
					end,
				})
			else
				local unlocked = playerLevel >= rod.unlockLevel
				UiKit.tradeRow(list, nextOrder(), {
					name = `{name} ({rod.box}%)`,
					sub = matsText(rod.mats),
					thumbKey = rod.id,
					placeholderIcon = "pancing",
						accent = UiKit.CAT.tool,
					unitPrice = rod.price,
					maxQty = if unlocked then 1 else 0,
					pickQty = false,
					money = money(),
					actionText = Locale.t("ui.buy"),
					disabledText = Locale.t("ui.locked", { level = rod.unlockLevel }),
					onAction = function()
						confirmBuy(npcId, "rod", rod.id, name, rod.price, nil)
					end,
				})
			end
		end
	end
	-- Umpan (Bab 6.3): 4 umpan, Udang Kecil Lv 6.
	if sells.bait then
		UiKit.header(list, Locale.t("shop.section.bait"), nextOrder())
		for _, bait in Fishing.BAITS do
			anything = true
			local baitId = bait.id
			local name = Locale.t(`item.{baitId}`)
			local unlocked = bait.unlockLevel == nil or playerLevel >= bait.unlockLevel
			UiKit.tradeRow(list, nextOrder(), {
				name = name,
				sub = `{Locale.t("shop.unit_price", { price = koin(bait.price) })}  ·  {Locale.t("ui.owned", { n = items[baitId] or 0 })}`,
				thumbKey = baitId,
				placeholderIcon = "pancing",
							accent = UiKit.CAT.tool,
				unitPrice = bait.price,
				maxQty = if unlocked then Shop.MAX_AMOUNT else 0,
				pickQty = true,
				qty = qtyBuy[baitId],
				money = money(),
				actionText = Locale.t("shop.add"),
				disabledText = bait.unlockLevel and Locale.t("ui.locked", { level = bait.unlockLevel }) or nil,
				onQty = function(n)
					qtyBuy[baitId] = n
				end,
				onAction = function(n)
					confirmBuy(npcId, "bait", baitId, name, bait.price, n)
				end,
			})
		end
	end

	-- Toko Bunga (Pak Udin, P2-7): tukar Bunga dengan dekor langka / bibit varian.
	if sells.bunga then
		UiKit.header(list, Locale.t("shop.section.bunga"), nextOrder())
		for _, good in Shop.BUNGA_GOODS do
			anything = true
			local name = if good.kind == "decor" then Locale.t(`decor.{good.id}`) else Locale.t(`crop.{good.id:match("^seed_(.+)$") or good.id}`)
			UiKit.tradeRow(list, nextOrder(), {
				name = name,
				sub = Locale.t("reward.bunga", { n = Locale.formatNumber(good.bunga) }),
				thumbKey = good.id,
				placeholderIcon = "tas",
				accent = UiKit.CAT.tool,
				unitPrice = good.bunga,
				maxQty = 1,
				pickQty = false,
				money = bunga(),
				actionText = Locale.t("ui.buy"),
				onAction = function()
					Net.Send("BungaBuy", good.id)
				end,
			})
		end
	end

	-- Bahan masak (Pak Udin): Garam 10 Koin (Bab 9.2).
	if sells.supplies then
		UiKit.header(list, Locale.t("shop.section.supplies"), nextOrder())
		for supplyId, supply in Shop.SUPPLIES do
			anything = true
			local name = Locale.t(`item.{supplyId}`)
			UiKit.tradeRow(list, nextOrder(), {
				name = name,
				sub = `{Locale.t("shop.unit_price", { price = koin(supply.price) })}  ·  {Locale.t("ui.owned", { n = items[supplyId] or 0 })}`,
				thumbKey = supplyId,
				placeholderIcon = "pancing",
				accent = UiKit.CAT.tool,
				unitPrice = supply.price,
				maxQty = Shop.MAX_AMOUNT,
				pickQty = true,
				qty = qtyBuy[supplyId],
				money = money(),
				actionText = Locale.t("shop.add"),
				onQty = function(n)
					qtyBuy[supplyId] = n
				end,
				onAction = function(n)
					confirmBuy(npcId, "supply", supplyId, name, supply.price, n)
				end,
			})
		end
	end

	-- Upgrades (Pak Udin)
	if sells.upgrades then
		UiKit.header(list, Locale.t("shop.section.upgrades"), nextOrder())
		-- R3 17.7: one card per upgrade, its tiers as progress dots, and a buy button with the next tier's price.
		for _, upgradeId in Shop.UPGRADE_ORDER do
			anything = true
			local config = Shop.UPGRADES[upgradeId]
			local upgradeTier, detail = upgradeInfo(upgradeId, snapshot)
			local cost = config.costs[upgradeTier + 1]
			local name = Locale.t(`upgrade.{upgradeId}`)
			local unlocked = playerLevel >= config.unlockLevel
			local onClick: (() -> ())? = nil
			local buttonText = Locale.t("ui.max")
			local price = Locale.t("ui.max")
			if cost then
				local unit: number = cost
				price = koin(unit)
				buttonText = if unlocked then Locale.t("ui.buy") else Locale.t("ui.locked", { level = config.unlockLevel })
				onClick = function()
					confirmBuy(npcId, "upgrade", upgradeId, name, unit, nil)
				end
			end
			UiKit.productCard(list, nextOrder(), {
				title = name,
				sub = detail,
				price = price,
				buttonText = buttonText,
				enabled = cost ~= nil and unlocked,
				onClick = onClick,
				progress = { count = #config.costs, filled = upgradeTier },
				thumbKey = `upgrade_{upgradeId}`,
				placeholderIcon = UPGRADE_ICON[upgradeId],
			})
		end
	end

	if not anything then
		UiKit.header(list, Locale.t("shop.empty_buy"), nextOrder())
	end
end

local function renderSell(npc: Npcs.Npc, snapshot: any, nextOrder: () -> number)
	local npcId = npc.id
	local list = panel.list
	if npc.buys.crop then
		-- The percentage comes from the NPC's own config (Pak Udin 100%, Bang Jali 90%), never a fixed text.
		local pct = math.floor(npc.buys.crop * 100 + 0.5)
		UiKit.header(list, Locale.t("sell.overflow_info", { pct = pct }), nextOrder())
	end
	local ids = sellableIds(npc, snapshot)
	for _, itemId in ids do
		local info = Items.info(itemId) :: Items.ItemInfo
		local unit = Trade.buyPrice(npc, info) :: number
		local count = snapshot.items[itemId]
		local name = Items.displayName(info)
		local maxQty = count
		local sub = `{Locale.t("shop.unit_price", { price = koin(unit) })}  ·  {Locale.t("ui.owned", { n = count })}`
		local disabledText: string? = nil
		maxQty = math.min(maxQty, Shop.MAX_AMOUNT)
		UiKit.tradeRow(list, nextOrder(), {
			name = name,
			sub = sub,
			thumbKey = itemId,
			placeholderIcon = if info.kind == "fish" then "ikan" elseif info.kind == "crop" then "bibit" else "pancing",
			accent = if info.kind == "fish" then UiKit.CAT.fish elseif info.kind == "crop" then UiKit.CAT.crop else UiKit.CAT.tool,
			unitPrice = unit,
			maxQty = maxQty,
			pickQty = true,
			qty = qtySell[itemId],
			money = nil,
			actionText = Locale.t("ui.sell"),
			disabledText = disabledText,
			onQty = function(n)
				qtySell[itemId] = n
			end,
			onAction = function(n)
				Net.Send("Sell", npcId, itemId, n)
			end,
		})
	end
	if #ids == 0 then
		UiKit.header(list, Locale.t("shop.sell_none"), nextOrder())
	end
end

render = function()
	if not panel.gui.Enabled or not currentNpc then
		return
	end
	local npc = Npcs.byId[currentNpc]
	local snapshot = State.current :: any
	UiKit.clear(panel.list)
	if not npc or not snapshot then
		return
	end
	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end

	panel.title.Text = Locale.t(`npc.{npc.id}`)
	local canBuy = next(npc.sells) ~= nil
	local canSell = next(npc.buys) ~= nil

	-- Tabs only when the NPC does both; a one-sided NPC shows just that list.
	if not canBuy then
		tab = "sell"
	elseif not canSell then
		tab = "buy"
	end
	local showTabs = canBuy and canSell
	tabs.frame.Visible = showTabs
	tabs.select(tab)
	local top = if showTabs then LIST_TOP_TABS else LIST_TOP_PLAIN
	panel.list.Position = UDim2.fromOffset(0, top)
	panel.list.Size = UDim2.new(1, 0, 1, -(top + FOOTER_H + 4))

	-- The board (rattan) sits under the list; the list is inset on it.
	boardHolder.Position = UDim2.fromOffset(0, top)
	boardHolder.Size = UDim2.new(1, 0, 1, -(top + FOOTER_H + 4))
	if boardHolder:FindFirstChild("Board") then
		UiKit.inset(panel.list, 10, top + 10, 10, FOOTER_H + 4 + 10)
	end

	local cartCount, cartTotal = cartTotals()
	local inCart = tab == "buy" and cartCount > 0
	if inCart then
		panel.footerLabel.Text = `{Locale.t("shop.cart", { n = cartCount })}  ·  {koin(cartTotal)}`
	else
		panel.footerLabel.Text = Locale.t("shop.you_have", { price = koin(money()) })
	end
	panel.footerLabel.Position = UDim2.fromOffset(if inCart and basketIcon then 36 else 0, 0)
	if basketIcon then
		basketIcon.Visible = inCart
	end
	payButton.Visible = inCart
	clearButton.Visible = inCart
	payButton.Active = cartTotal <= money()
	sellAllButton.Visible = canSell and tab == "sell" and #sellableIds(npc, snapshot) > 0

	if tab == "sell" then
		renderSell(npc, snapshot, nextOrder)
	else
		renderBuy(npc, snapshot, nextOrder)
	end
end

local function onSellAll()
	local npc = if currentNpc then Npcs.byId[currentNpc] else nil
	local snapshot = State.current :: any
	if not npc or not snapshot then
		return
	end
	local ids = sellableIds(npc, snapshot)
	if #ids == 0 then
		return
	end
	local total, kinds = 0, 0
	for _, itemId in ids do
		local info = Items.info(itemId) :: Items.ItemInfo
		local unit = Trade.buyPrice(npc, info) :: number
		local count = snapshot.items[itemId]
		if count > 0 then
			total += unit * count
			kinds += 1
		end
	end
	if kinds == 0 then
		return
	end
	local npcId = npc.id
	-- Stage 1: one tap sells. A confirm only appears when an open order still needs one of these items.
	local needed = neededByOrders(snapshot, ids)
	if needed == "" then
		Net.Send("Sell", npcId, "all")
		return
	end
	local body = Locale.t("confirm.sell_all_body", { n = kinds }) .. "\n" .. Locale.t("confirm.sell_all_orders", { items = needed })
	UiKit.confirm({
		title = Locale.t("confirm.sell_all_title"),
		body = body,
		totalText = koin(total),
		onConfirm = function()
			Net.Send("Sell", npcId, "all")
		end,
	})
end

-- wantTab: forced tab ("sell" for the Jual Pertama beat, Bab 16.4). Otherwise the tab is picked from what is sellable here.
-- Bug 4: true while this NPC's shop is closed (Bang Jali, bang_jali_1..N, until jual_bang_jali is open). The server checks the same gate.
function ShopController.Gated(npcId: string): boolean
	return typeof(npcId) == "string" and string.sub(npcId, 1, 9) == "bang_jali" and not FeatureClient.IsOpen("jual_bang_jali")
end

function ShopController.Open(npcId: string, wantTab: string?)
	if ShopController.Gated(npcId) then
		return
	end
	currentNpc = npcId
	clearCart()
	table.clear(qtyBuy)
	table.clear(qtySell)
	-- Start where the player most likely wants to be: selling when there is something to sell here, else buying.
	local npc = Npcs.byId[npcId]
	local snapshot = State.current :: any
	tab = "buy"
	if npc and snapshot and next(npc.buys) ~= nil and #sellableIds(npc, snapshot) > 0 then
		tab = "sell"
	end
	if wantTab == "buy" or wantTab == "sell" then
		tab = wantTab
	end
	panel.gui.Enabled = true
	render()
end

function ShopController.Close()
	currentNpc = nil
	clearCart()
	UiKit.closeConfirm()
	panel.gui.Enabled = false
end

-- The NPC whose shop is open (the dialogue controller closes it when you walk away).
function ShopController.CurrentNpc(): string?
	return if panel.gui.Enabled then currentNpc else nil
end

function ShopController.Init()
	panel = UiKit.v2Panel("ShopPanel", Locale.t("ui.shop"), ShopController.Close)
	local body = panel.list.Parent :: Instance
	panel.footer.Size = UDim2.new(1, 0, 0, FOOTER_H)
	panel.footerLabel.Size = UDim2.new(0.55, 0, 1, 0)
	panel.footerLabel.TextSize = UiKit.TEXT_BODY

	tabs = UiKit.tabRow(body, {
		{ id = "buy", text = Locale.t("shop.tab.buy") },
		{ id = "sell", text = Locale.t("shop.tab.sell") },
	}, "buy", function(id)
		tab = id
		render()
	end)
	tabs.frame.Visible = false

	boardHolder = Instance.new("Frame")
	boardHolder.Name = "BoardHolder"
	boardHolder.BackgroundTransparency = 1
	boardHolder.Parent = body
	UiKit.board(boardHolder, UiAssets.V2.PANEL_RATTAN, 0.2)
	panel.list.Parent = body
	panel.list.ZIndex = 2

	local basket = UiAssets.V2.BASKET_ICON :: UiAssets.Picture
	if basket.image ~= "" then
		local icon = Instance.new("ImageLabel")
		icon.Name = "Basket"
		icon.BackgroundTransparency = 1
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.fromOffset(0, FOOTER_H / 2)
		icon.Size = UDim2.fromOffset(30, 30 / basket.aspect)
		icon.Image = basket.image
		icon.Visible = false
		icon.Parent = panel.footer
		basketIcon = icon
	end
	local pay = UiKit.cta(panel.footer, "Pay", Locale.t("shop.pay"), "green")
	payButton = pay.button
	payButton.AnchorPoint = Vector2.new(1, 0.5)
	payButton.Position = UDim2.fromScale(1, 0.5)
	payButton.Size = UDim2.new(0.22, 0, 0, UiKit.TOUCH_CTA)
	payButton.Visible = false
	payButton.Activated:Connect(payCart)
	local clear = UiKit.cta(panel.footer, "ClearCart", Locale.t("shop.cart_clear"), "cream")
	clearButton = clear.button
	clearButton.AnchorPoint = Vector2.new(1, 0.5)
	clearButton.Position = UDim2.fromScale(0.76, 0.5)
	clearButton.Size = UDim2.new(0.2, 0, 0, UiKit.TOUCH_CTA)
	clearButton.Visible = false
	clearButton.Activated:Connect(function()
		clearCart()
		render()
	end)

	local sellAll = UiKit.cta(panel.footer, "SellAll", Locale.t("ui.sell_all"), "terra")
	sellAllButton = sellAll.button
	sellAllButton.AnchorPoint = Vector2.new(1, 0.5)
	sellAllButton.Position = UDim2.fromScale(1, 0.5)
	sellAllButton.Size = UDim2.new(0.4, 0, 0, UiKit.TOUCH_CTA)
	sellAllButton.Visible = false
	sellAllButton.Activated:Connect(onSellAll)
end

function ShopController.Start()
	State.Changed:Connect(render)
	player:GetAttributeChangedSignal("Koin"):Connect(render)
	player:GetAttributeChangedSignal("Level"):Connect(render)
end

return ShopController
