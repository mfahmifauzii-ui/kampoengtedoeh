--!strict
-- Robux store (HUD "StoreButton" / placeholder "Toko"). Opens ONLY when the player taps it:
-- no popups, no timers, no fake urgency. Prices come from Roblox when the ids are set,
-- otherwise the draft price from config is shown.
-- GUI v2 (K-175): shell with tabs (Paket, Bunga, Hias) and a product row per item.
-- Hias = the decor pass and Langsung Panen (instant grow). Id 0 = "Belum tersedia" and never prompted.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Monetization = require(ReplicatedStorage.Shared.Config.Monetization)
local Locale = require(ReplicatedStorage.Shared.Locale)
local UiAssets = require(ReplicatedStorage.Shared.Config.UiAssets)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local State = require(script.Parent.Parent.State)
local UiKit = require(script.Parent.Parent.UiKit)

local StoreController = {}

local TABS = {
	{ id = "passes", text = "store.tab.passes" },
	{ id = "bunga", text = "store.tab.bunga" },
	{ id = "hias", text = "store.tab.hias" },
}
local ICON_OF = { passes = "bintang", bunga = "bunga", hias = "toko" }

local shell: UiKit.Shell
local list: ScrollingFrame
local tabs: UiKit.TabRow
local selected = "passes"
local livePrices: { [string]: number } = {} -- "pass:<id>" / "product:<id>" -> Robux

local function price(kind: string, id: number, draft: number): string
	local live = livePrices[`{kind}:{id}`]
	return Locale.t("store.price", { n = live or draft })
end

local function fetchPrices()
	for _, pass in Monetization.PASSES do
		if pass.id > 0 then
			local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, pass.id, Enum.InfoType.GamePass)
			if ok and info and info.PriceInRobux then
				livePrices[`pass:{pass.id}`] = info.PriceInRobux
			end
		end
	end
	for _, product in Monetization.PRODUCTS do
		if product.id > 0 then
			local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, product.id, Enum.InfoType.Product)
			if ok and info and info.PriceInRobux then
				livePrices[`product:{product.id}`] = info.PriceInRobux
			end
		end
	end
end

local function render()
	if not shell.gui.Enabled then
		return
	end
	UiKit.clear(list)
	tabs.select(selected)
	local snapshot = State.current :: any
	local passes = snapshot and snapshot.passes or {}
	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end

	for _, pass in Monetization.PASSES do
		if selected == "passes" then
			local owned = passes[pass.key] == true
			local def = pass
			UiKit.storeRow(list, nextOrder(), {
				icon = ICON_OF.passes,
				title = Locale.t(`store.pass.{pass.key}`),
				sub = Locale.t(`store.pass.{pass.key}.desc`),
				price = if owned then "" else price("pass", pass.id, pass.priceDraft),
				buttonText = if owned then Locale.t("store.owned") elseif pass.id > 0 then Locale.t("ui.buy") else Locale.t("store.hint_unavailable"),
				enabled = pass.id > 0 and not owned,
				onClick = function()
					Net.Send("StoreBuy", "pass", def.key)
				end,
			})
		end
	end

	for _, product in Monetization.PRODUCTS do
		local inTab = if product.kind == "bunga" then selected == "bunga"
			else selected == "hias"
		if inTab then
			local def = product
			UiKit.storeRow(list, nextOrder(), {
				title = Locale.t(`store.product.{product.kind}`, { n = Locale.formatNumber(product.amount) }),
				icon = ICON_OF[selected],
				price = price("product", product.id, product.priceDraft),
				buttonText = if product.id > 0 then Locale.t("ui.buy") else Locale.t("store.hint_unavailable"),
				enabled = product.id > 0,
				onClick = function()
					Net.Send("StoreBuy", "product", def.key)
				end,
			})
		end
	end
	if order == 0 then
		-- An empty tab says so, on a warm card (plain text would sink into the rattan).
		UiKit.listCard(list, 1, { title = Locale.t("store.hint_unavailable") }, function() end)
	end
end

function StoreController.Render()
	render()
end

function StoreController.Open()
	shell.gui.Enabled = true
	render()
end

function StoreController.Close()
	shell.gui.Enabled = false
end

function StoreController.Init()
	shell = UiKit.shell("StorePanel", Locale.t("ui.robux_store"), "toko", StoreController.Close)
	local defs = {}
	for _, def in TABS do
		table.insert(defs, { id = def.id, text = Locale.t(def.text) })
	end
	tabs = UiKit.tabRow(shell.body, defs, selected, function(id)
		selected = id
		render()
	end)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Position = UDim2.fromOffset(0, UiKit.TOUCH + 8)
	content.Size = UDim2.new(1, 0, 1, -(UiKit.TOUCH + 8))
	content.Parent = shell.body
	UiKit.board(content, UiAssets.V2.PANEL_RATTAN, 0.2)
	list = UiKit.scroll(content, "List")
	UiKit.inset(list, 14, 14, 14, 14)
end

function StoreController.Start()
	State.Changed:Connect(render)
	task.spawn(fetchPrices)
	task.spawn(UiKit.hudButton, "StoreButton", Locale.t("ui.robux_store"), 6, function()
		if shell.gui.Enabled then
			StoreController.Close()
		else
			StoreController.Open()
		end
	end)
end

return StoreController
