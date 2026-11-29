--!strict
-- Bag panel (view only). Selling happens at the NPCs (ShopController).
--
-- UI CONTRACT: a TextButton/ImageButton named "BagButton" anywhere in your HUD opens the bag.
-- If missing, a placeholder button is added to the HUD.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Modules.Items)
local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local State = require(script.Parent.Parent.State)
local UiKit = require(script.Parent.Parent.UiKit)

local player = Players.LocalPlayer

local InventoryController = {}

-- GUI v2 (K-175): shell with category tabs on top, item grid on the left, detail of the selected item on the right.
local shell: UiKit.Shell
local gridHost: ScrollingFrame
local detailHost: Frame
local selectedKey: string? = nil -- item id, "rod:<id>" or "skin:<id>" shown in the detail pane

local TABS = {
	{ id = "all", text = "Semua" },
	{ id = "seed", text = "Bibit" },
	{ id = "crop", text = "Panen" },
	{ id = "fish", text = "Ikan" },
	{ id = "olahan", text = "Olahan" }, -- K-33: urutan Semua · Bibit · Panen · Ikan · Olahan · Bahan · Umpan · Alat
	{ id = "bahan", text = "Bahan" },
	{ id = "bait", text = "Umpan" }, -- F-1: bait (Pelet, Cacing, Jangkrik, Udang Kecil) has its own tab
	{ id = "tool", text = "Alat" },
}
local selectedTab = "all"

-- Category of an item: seeds (bibit), crops (panen), fish, bait (umpan), everything else (tools).
local function categoryOf(itemId: string, info: any): string
	if itemId:match("^seed_") then
		return "seed"
	end
	if info.kind == "bait" then
		return "bait" -- F-1: bait is only under Umpan (and Semua)
	end
	if info.kind == "crop" or info.kind == "ternak" then
		return "crop" -- K-33: Panen memuat tanaman + telur + susu
	end
	if info.kind == "fish" then
		return "fish"
	end
	if info.kind == "olahan" then
		return "olahan"
	end
	if info.kind == "bahan" then
		return "bahan"
	end
	return "tool"
end

-- K-62: kosmetik yang dimiliki (Gembor Emas), tampil di Alat sebagai baris saja (visual alat dipegang menunggu R4.9).
local function ownedSkinIds(snapshot: any): { string }
	local list = {}
	for skinId, owned in snapshot.skins or {} do
		if owned == true and typeof(skinId) == "string" then
			table.insert(list, skinId)
		end
	end
	table.sort(list)
	return list
end

-- C1 (K-55): the rods the player owns (Alat). Sorted, so the list does not move around.
local function ownedRodIds(snapshot: any): { string }
	local list = {}
	for rodId, owned in snapshot.ownedRods or {} do
		if owned == true and typeof(rodId) == "string" then
			table.insert(list, rodId)
		end
	end
	table.sort(list)
	return list
end

local function tabText(id: string): string
	for _, tab in TABS do
		if tab.id == id then
			return tab.text
		end
	end
	return ""
end

-- One entry of the grid. key = item id, "rod:<id>" or "skin:<id>".
type Entry = { key: string, name: string, badge: string?, accent: Color3, icon: string, cropId: string?, thumbKey: string? }

local function entriesOf(snapshot: any): { Entry }
	local ids = {}
	for itemId in snapshot.items do
		table.insert(ids, itemId)
	end
	Items.sortIds(ids)
	local list: { Entry } = {}
	for _, itemId in ids do
		local info = Items.info(itemId)
		if info and (selectedTab == "all" or categoryOf(itemId, info) == selectedTab) then
			-- Icon by category, never a specific icon for another category. A harvest (Kualitas) uses its crop's model
			-- and the harvest icon; bait and anything without its own icon uses the generic bag icon (Tas).
			local isCrop = info.kind == "crop"
			local isFish = info.kind == "fish"
			local isSeed = info.kind == "seed"
			local variant = if isCrop then Items.cropVariant(itemId) else nil
			table.insert(list, {
				key = itemId,
				name = Items.displayName(info),
				badge = if info.kind == "bait" and snapshot.equippedBait == itemId then Locale.t("tas.dipakai") else `×{snapshot.items[itemId]}`,
				accent = if isFish then UiKit.CAT.fish elseif isCrop or isSeed then UiKit.CAT.crop else UiKit.CAT.tool,
				cropId = if isCrop then (if variant then variant.crop.id else itemId) elseif isSeed then (itemId:gsub("^seed_", "")) else nil,
				thumbKey = itemId, -- K-122: THUMBS by item id first (GUI 4.12)
				icon = if isFish then "ikan" elseif isSeed then "bibit" elseif isCrop then "panen" elseif info.kind == "olahan" then "olahan" elseif info.kind == "bahan" then "bahan" elseif info.kind == "bait" and UiKit.iconId("umpan") ~= "" then "umpan" else "tas",
			})
		end
	end
	if selectedTab == "all" or selectedTab == "tool" then
		-- K-62: kosmetik milik pemain (tanpa Pakai).
		for _, skinId in ownedSkinIds(snapshot) do
			table.insert(list, { key = `skin:{skinId}`, name = Locale.t(`skin.{skinId}`), badge = Locale.t("skin.badge"), accent = UiKit.CAT.tool, icon = "bintang" })
		end
		-- C1 (K-55): every owned rod is in Alat (and Semua); the equipped one shows "Dipakai".
		for _, rodId in ownedRodIds(snapshot) do
			table.insert(list, {
				key = `rod:{rodId}`,
				name = Locale.t(`rod.{rodId}`),
				badge = if snapshot.rod == rodId then Locale.t("tas.dipakai") else nil,
				accent = UiKit.CAT.tool,
				icon = "pancing",
			})
		end
	end
	return list
end

-- The right-hand detail of the selected entry (GUI v2, K-175). Rods and bait get Pakai (C1, K-55); the rest says where it sells.
local function detailOf(snapshot: any, entry: Entry): UiKit.DetailDef
	local def: UiKit.DetailDef = {
		title = entry.name,
		chipColor = entry.accent,
		icon = entry.icon,
		cropId = entry.cropId,
		thumbKey = entry.thumbKey,
	}
	if string.sub(entry.key, 1, 4) == "rod:" then
		local rodId = string.sub(entry.key, 5)
		local using = snapshot.rod == rodId
		def.chip = tabText("tool")
		def.text = if using then Locale.t("tas.dipakai_now") else Locale.t("tas.pakai_hint")
		def.cta = {
			text = if using then Locale.t("tas.dipakai") else Locale.t("tas.pakai"),
			kind = if using then "green" else "terra",
			enabled = not using,
			onClick = function()
				Net.Send("ShopEquipRod", rodId)
			end,
		}
		return def
	end
	if string.sub(entry.key, 1, 5) == "skin:" then
		def.chip = tabText("tool")
		def.text = Locale.t("skin.badge")
		return def
	end
	local info = Items.info(entry.key)
	local count = snapshot.items[entry.key] or 0
	def.chip = tabText(categoryOf(entry.key, info))
	local price = info.sellPrice
	def.stats = {
		{ label = Locale.t("tas.jumlah"), value = `×{count}`, color = entry.accent },
		{ label = Locale.t("tas.harga"), value = if price then Locale.t("farm.buy_price", { n = Locale.formatNumber(price) }) else "-", color = UiKit.CAT.gold },
		{ label = Locale.t("tas.total"), value = if price then Locale.t("farm.buy_price", { n = Locale.formatNumber(price * count) }) else "-", color = UiKit.CAT.gold },
	}
	if info.kind == "bait" then
		local using = snapshot.equippedBait == entry.key
		def.text = if using then Locale.t("tas.dipakai_now") else Locale.t("tas.pakai_hint")
		def.cta = {
			text = if using then Locale.t("tas.dipakai") else Locale.t("tas.pakai"),
			kind = if using then "green" else "terra",
			enabled = not using,
			onClick = function()
				Net.Send("EquipBait", entry.key)
			end,
		}
	else
		def.text = Locale.t("tas.sell_hint")
	end
	return def
end

local function render()
	if not shell.gui.Enabled then
		return
	end
	local snapshot = State.current
	for _, child in gridHost:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for _, child in detailHost:GetChildren() do
		child:Destroy()
	end
	if not snapshot then
		return
	end
	local kinds = 0
	for _ in snapshot.items do
		kinds += 1
	end
	shell.meta.Text = Locale.t("tas.kinds", { n = kinds })

	local entries = entriesOf(snapshot)
	local selected: Entry? = nil
	for _, entry in entries do
		if entry.key == selectedKey then
			selected = entry
		end
	end
	if not selected then
		selected = entries[1]
		selectedKey = if selected then selected.key else nil
	end
	if #entries == 0 then
		UiKit.detailPane(detailHost, nil, Locale.t("ui.empty"))
		return
	end

	-- A grid, 4 per row (The Forge stash): name, picture (crops show their own 3D model), count badge in the category colour.
	local grid = UiKit.grid(gridHost, 1, 4, 96)
	for order, entry in entries do
		local cell = UiKit.itemCell(grid, order, {
			name = entry.name,
			badge = entry.badge,
			accent = entry.accent,
			thumbKey = entry.thumbKey,
			icon = entry.icon,
			cropId = entry.cropId,
			selected = entry.key == selectedKey,
		})
		cell.Activated:Connect(function()
			selectedKey = entry.key
			render()
		end)
	end
	UiKit.detailPane(detailHost, if selected then detailOf(snapshot, selected) else nil, Locale.t("tas.pick"))
end

function InventoryController.Open()
	shell.gui.Enabled = true
	render()
end

function InventoryController.Close()
	shell.gui.Enabled = false
end

local function hookBagButton()
	local playerGui = player:WaitForChild("PlayerGui")
	local hud = playerGui:WaitForChild("HUD", 5)
	if not hud then
		return
	end
	local function toggle()
		if shell.gui.Enabled then
			InventoryController.Close()
		else
			InventoryController.Open()
		end
	end
	UiKit.setNavAction("BagButton", toggle)
	local button = UiKit.menuItem(hud, "BagButton", Locale.t("ui.bag"), 1)
	if button then
		button.Activated:Connect(toggle)
	end
end

function InventoryController.Init()
	shell = UiKit.shell("InventoryPanel", Locale.t("ui.bag"), "tas", InventoryController.Close)
	local tabs = UiKit.tabRow(shell.body, TABS, selectedTab, function(id)
		selectedTab = id
		selectedKey = nil
		render()
	end)
	tabs.frame.Position = UDim2.fromOffset(0, 0)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Position = UDim2.fromOffset(0, UiKit.TOUCH + 8)
	content.Size = UDim2.new(1, 0, 1, -(UiKit.TOUCH + 8))
	content.Parent = shell.body
	local left, right = UiKit.split(content, 0.58)
	gridHost = UiKit.scroll(left, "Grid")
	detailHost = right
end

function InventoryController.Start()
	State.Changed:Connect(render)
	task.spawn(hookBagButton)
end

return InventoryController
