-- Acara Berulang panel (HUD "AcaraButton"): Gerobak Kaget, Pasar Malam, Pesanan Tamu,
-- Kerja Bakti + Kalender (Bab 13, P2-6). Semua angka baca dari server snapshot;
-- daftar slot Gerobak deterministik (Config/Repeat) jadi klien sepakat tanpa sinkronisasi.
-- Tombol hanya kirim request; harga, stok, dan level dicek ulang di server.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Crops = require(ReplicatedStorage.Shared.Config.Crops)
local Decor = require(ReplicatedStorage.Shared.Config.Decor)
local FishConfig = require(ReplicatedStorage.Shared.Config.Fish)
local Ranch = require(ReplicatedStorage.Shared.Config.Ranch)
local Repeat = require(ReplicatedStorage.Shared.Config.Repeat)
local Locale = require(ReplicatedStorage.Shared.Locale)
local UiAssets = require(ReplicatedStorage.Shared.Config.UiAssets)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local State = require(script.Parent.Parent.State)
local FeatureClient = require(script.Parent.Parent.FeatureClient)
local UiKit = require(script.Parent.Parent.UiKit)
local AksiSlot = require(script.Parent.Parent.AksiSlot)

local player = Players.LocalPlayer

local RepeatController = {}

local panel: UiKit.Panel
local button: GuiButton? = nil
local tab = "gerobak" -- "gerobak" | "pasar" | "tamu" | "acara"

local function koin(): number
	local value = player:GetAttribute("Koin")
	return if typeof(value) == "number" then value else 0
end

local function bunga(): number
	local value = player:GetAttribute("Bunga")
	return if typeof(value) == "number" then value else 0
end

-- Nama + harga slot Gerobak (cerminan gerobakPrice server; server yang memutuskan).
local function slotName(slot: any): string
	if slot.kind == "seed" then
		return Locale.t(`crop.{slot.id:match("^seed_(.+)$") or slot.id}`)
	elseif slot.kind == "hewan" then
		return Locale.t(`hewan.{slot.id}`)
	elseif slot.kind == "decor" or slot.kind == "rare" then
		return Locale.t(`decor.{slot.id}`)
	end
	return Locale.t(`item.{slot.id}`)
end

local function slotPrice(slot: any): (number, string)
	if slot.kind == "seed" then
		local crop = Crops.byId[slot.id:match("^seed_(.+)$") or ""]
		if crop then
			return math.floor(crop.seedPrice * Repeat.GEROBAK.SEED_PRICE_MULT + 0.5), "koin"
		end
		return 0, "koin"
	elseif slot.kind == "hewan" then
		local varian = Ranch.VARIAN[slot.id]
		if varian then
			return varian.price, "koin"
		end
		return 0, "koin"
	elseif slot.kind == "decor" or slot.kind == "rare" then
		local def = Decor.byId[slot.id]
		if def then
			return def.price, def.currency
		end
		return 0, "koin"
	end
	return slot.price or 0, "koin"
end

local function moneyText(price: number, currency: string): string
	if currency == "bunga" then
		return Locale.t("reward.bunga", { n = Locale.formatNumber(price) })
	end
	return Locale.t("reward.koin", { n = Locale.formatNumber(price) })
end

local function renderGerobak(list: ScrollingFrame, order: number, snapshot: any): number
	UiKit.header(list, Locale.t("gerobak.title"), order)
	order += 1
	local info = snapshot.gerobak
	if not info or not info.slots then
		return order
	end
	for _, slot in info.slots do
		local bought = 0
		if info.bought and typeof(info.bought[slot.slot]) == "number" then
			bought = info.bought[slot.slot]
		end
		local price, currency = slotPrice(slot)
		local name = slotName(slot)
		if not slot.stocked then
			UiKit.row(list, order, name, Locale.t("gerobak.empty"), Locale.t("gerobak.buy"), false)
		else
			local left = Repeat.GEROBAK.MAX_PER_SLOT - bought
			local afford = if currency == "bunga" then bunga() >= price else koin() >= price
			local sub = `{moneyText(price, currency)} A· {Locale.t("gerobak.sold", { bought = bought })}`
			UiKit.row(list, order, name, sub, Locale.t("gerobak.buy"), left > 0 and afford and price > 0, function()
				Net.Send("GerobakBuy", slot.slot)
			end)
		end
		order += 1
	end
	UiKit.header(list, Locale.t("gerobak.wait"), order)
	return order + 1
end

local function pasarItemName(itemId: string): string
	local fishId = itemId:match("^fish:(.+)$")
	if fishId then
		return Locale.t(`fish.{fishId}`)
	end
	return Locale.t(`crop.{itemId}`)
end

-- Lempar Gelang (K-174, R3.8): bar bolak-balik dengan zona Koin 0–0.6 | Bahan 0.6–0.9 | Bunga 0.9–1.
-- Tap atau Spasi/tombol A berhenti. Posisi berhenti dikirim ke server; server yang menghitung zona dan hadiah.
-- Bar dibangun ulang saat panel render, tapi posisi (t) disimpan di gelang supaya tidak lompat.
local gelang: any = { t = 0, locked = 0, reset = false, enabled = false, bar = nil, marker = nil, zones = {} }

local ZONE_LOOK = {
	{ name = "koin", from = 0, to = Repeat.PASAR.GELANG_EDGE_KOIN, color = Color3.fromRGB(220, 180, 80) },
	{ name = "bahan", from = Repeat.PASAR.GELANG_EDGE_KOIN, to = Repeat.PASAR.GELANG_EDGE_BAHAN, color = Color3.fromRGB(120, 180, 90) },
	{ name = "bunga", from = Repeat.PASAR.GELANG_EDGE_BAHAN, to = 1, color = Color3.fromRGB(220, 120, 160) },
}

-- Posisi penanda 0..1 dari waktu: satu siklus = kiri ke kanan lalu balik.
local function barPos(t: number): number
	local frac = (t / Repeat.PASAR.GELANG_CYCLE) % 1
	return if frac < 0.5 then frac * 2 else (1 - frac) * 2
end

local function gelangStop()
	if not gelang.enabled or not gelang.bar or not gelang.bar.Parent or os.clock() < gelang.locked then
		return
	end
	local pos = barPos(gelang.t)
	gelang.locked = os.clock() + Repeat.PASAR.GELANG_ANIM
	gelang.reset = true
	gelang.enabled = false
	Net.Send("GelangThrow", pos)
	-- Zona yang kena menyala, dan lingkaran terbang dari penanda ke tengah zona (0,5 dtk).
	local hit: any = nil
	for _, look in ZONE_LOOK do
		if pos >= look.from and (pos < look.to or look.to == 1) then
			hit = look
		end
	end
	if hit and gelang.zones[hit.name] then
		local zone = gelang.zones[hit.name]
		zone.BackgroundTransparency = 0
		task.delay(Repeat.PASAR.GELANG_ANIM, function()
			if zone.Parent then
				zone.BackgroundTransparency = 0.55
			end
		end)
	end
	local bar = gelang.bar
	local circle = Instance.new("Frame")
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Size = UDim2.fromOffset(14, 14)
	circle.Position = UDim2.fromScale(pos, 0.5)
	circle.BackgroundColor3 = Color3.fromRGB(255, 214, 92)
	circle.ZIndex = 5
	circle.Parent = bar
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = circle
	local centre = if hit then (hit.from + hit.to) / 2 else pos
	if hit and hit.to == 1 then
		centre = (hit.from + 1) / 2
	end
	game:GetService("TweenService"):Create(circle, TweenInfo.new(Repeat.PASAR.GELANG_ANIM), {
		Position = UDim2.fromScale(centre, 0.5),
		BackgroundTransparency = 1,
	}):Play()
	task.delay(Repeat.PASAR.GELANG_ANIM, function()
		circle:Destroy()
	end)
end

-- Bar satu baris di daftar Pasar Malam. enabled = masih ada lemparan.
local function gelangBar(list: ScrollingFrame, order: number, enabled: boolean)
	local bar = Instance.new("Frame")
	bar.Name = "GelangBar"
	bar.LayoutOrder = order
	bar.Size = UDim2.new(1, -28, 0, 44)
	bar.BackgroundColor3 = Color3.fromRGB(70, 50, 30)
	bar.ClipsDescendants = true
	bar.Parent = list
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 8)
	round.Parent = bar
	gelang.zones = {}
	for _, look in ZONE_LOOK do
		local zone = Instance.new("Frame")
		zone.Name = look.name
		zone.Position = UDim2.fromScale(look.from, 0)
		zone.Size = UDim2.fromScale(look.to - look.from, 1)
		zone.BackgroundColor3 = look.color
		zone.BackgroundTransparency = 0.55
		zone.BorderSizePixel = 0
		zone.Parent = bar
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = UiKit.FONT
		label.TextSize = 12
		label.TextColor3 = UiKit.TEXT
		label.Text = Locale.t(`pasar.zona.{look.name}`)
		label.Parent = zone
		gelang.zones[look.name] = zone
	end
	local marker = Instance.new("Frame")
	marker.Name = "Penanda"
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Size = UDim2.new(0, 4, 1, 6)
	marker.Position = UDim2.fromScale(barPos(gelang.t), 0.5)
	marker.BackgroundColor3 = Color3.new(1, 1, 1)
	marker.ZIndex = 3
	marker.Parent = bar
	local tap = Instance.new("TextButton")
	tap.Text = ""
	tap.BackgroundTransparency = 1
	tap.Size = UDim2.fromScale(1, 1)
	tap.ZIndex = 4
	tap.Active = enabled
	tap.Visible = enabled
	tap.Parent = bar
	tap.Activated:Connect(gelangStop)
	gelang.bar = bar
	gelang.marker = marker
	gelang.canThrow = enabled
	gelang.enabled = enabled and not gelang.reset and os.clock() >= gelang.locked
end

-- Jalan tiap frame: bar bergerak kalau boleh lempar, lalu reset setelah animasi lemparan selesai (Q13).
local function gelangTick(dt: number)
	local bar, marker = gelang.bar, gelang.marker
	if not bar or not marker or not bar.Parent then
		return
	end
	if os.clock() >= gelang.locked and gelang.reset then
		gelang.reset = false
		gelang.t = 0
		gelang.enabled = gelang.canThrow == true
	end
	if gelang.enabled then
		gelang.t += dt
	end
	marker.Position = UDim2.fromScale(barPos(gelang.t), 0.5)
end

local function renderPasar(list: ScrollingFrame, order: number, snapshot: any): number
	UiKit.header(list, Locale.t("pasar.title"), order)
	order += 1
	local info = snapshot.pasar
	if not info or info.item == "" then
		UiKit.row(list, order, Locale.t("pasar.not_night"), nil, nil, false)
		return order + 1
	end
	local base = 0
	local crop = Crops.byId[info.item]
	if crop then
		base = crop.sellPrice
	else
		local fish = FishConfig.byId[info.item:match("^fish:(.+)$") or ""]
		if fish then
			base = fish.sellPrice
		end
	end
	local price = math.floor(base * Repeat.PASAR.BUY_MULT + 0.5)
	local title = `{Locale.t(`npc.{info.trader}`)}: {pasarItemName(info.item)}`
	UiKit.row(list, order, title, `{moneyText(price, "koin")} (+50%) · {info.sold}/{Repeat.PASAR.MAX_PER_NIGHT}`, Locale.t("pasar.jual"), info.sold < Repeat.PASAR.MAX_PER_NIGHT, function()
		Net.Send("PasarJual", 1)
	end, Locale.t("pasar.jual_semua"), function()
		Net.Send("PasarJual", 999)
	end)
	order += 1
	local throwsLeft = Repeat.PASAR.GELANG_PER_NIGHT - (info.throws or 0)
	-- A7 (K-53): judul + sisa di baris atas, bar di bawahnya. Hadiah masuk tas, toast yang bicara.
	UiKit.row(list, order, Locale.t("pasar.lempar_title"), Locale.t("pasar.lempar_left", { n = math.max(throwsLeft, 0) }), nil, false)
	gelangBar(list, order + 1, throwsLeft > 0)
	return order + 2
end

local function renderTamu(list: ScrollingFrame, order: number, snapshot: any): number
	UiKit.header(list, Locale.t("tamu.title"), order)
	order += 1
	local info = snapshot.tamu
	if not info or info.event == "" or not info.items or next(info.items) == nil then
		UiKit.row(list, order, Locale.t("tamu.none"), nil, nil, false)
		return order + 1
	end
	UiKit.header(list, Locale.t("tamu.event_now", { event = Locale.t(`event.{info.event}`) }), order)
	order += 1
	local ready = true
	for itemId, need in info.items do
		local have = 0
		if snapshot.items and typeof(snapshot.items[itemId]) == "number" then
			have = snapshot.items[itemId]
		end
		if have < need then
			ready = false
		end
		UiKit.row(list, order, pasarItemName(itemId), `{have}/{need}`, nil, false)
		order += 1
	end
	UiKit.row(list, order, Locale.t("tamu.deliver"), nil, Locale.t("tamu.deliver"), ready and not info.done, function()
		Net.Send("TamuDeliver")
	end)
	return order + 1
end

local function renderAcara(list: ScrollingFrame, order: number, snapshot: any): number
	-- Item 6 (Quest butir 6): Kerja Bakti is listed only while the event runs; no "Tidak ada Kerja Bakti" row.
	local active = Workspace:GetAttribute("KBActive") == true
	if active then
		UiKit.header(list, Locale.t("kb.title"), order)
		order += 1
		local got = Workspace:GetAttribute("KBGot")
		local total = Workspace:GetAttribute("KBTotal")
		local progress = if typeof(got) == "number" and typeof(total) == "number" then ` ({got}/{total})` else ""
		UiKit.row(list, order, `{Locale.t("kb.active")}{progress}`, Locale.t("kb.how"), nil, false)
		order += 1
	end
	local untilTime = if snapshot and typeof(snapshot.discountUntil) == "number" then snapshot.discountUntil else 0
	if untilTime > os.time() then
		local left = math.ceil((untilTime - os.time()) / 60)
		UiKit.row(list, order, Locale.t("kb.discount_on"), `{left} mnt`, nil, false)
		order += 1
	end
	local nowEvent = Workspace:GetAttribute("EventAktif")
	for _, ev in Repeat.KALENDER do
		local mark = if nowEvent == ev.id then " [*]" else ""
		UiKit.row(list, order, `{Locale.t(`event.{ev.id}`)}{mark}`, `{ev.dayStart}/{ev.monthStart}-{ev.dayEnd}/{ev.monthEnd}`, nil, false)
		order += 1
	end
	return order
end

local function render()
	if not panel.gui.Enabled then
		return
	end
	UiKit.clear(panel.list)
	local snapshot = State.current :: any
	if not snapshot then
		return
	end
	local order = 1
	-- Q-2 gate "gerobak": the Gerobak tab is not built while closed (no tab, no greyed tab); Pasar opens instead.
	local gerobakOpen = FeatureClient.IsOpen("gerobak")
	if not gerobakOpen and tab == "gerobak" then
		tab = "pasar"
	end
	local tabs = {}
	if gerobakOpen then
		table.insert(tabs, { id = "gerobak", text = Locale.t("repeat.tab.gerobak") })
	end
	table.insert(tabs, { id = "pasar", text = Locale.t("repeat.tab.pasar") })
	table.insert(tabs, { id = "tamu", text = Locale.t("repeat.tab.tamu") })
	table.insert(tabs, { id = "acara", text = Locale.t("repeat.tab.acara") })
	local bar = UiKit.pennantTabs(panel.list, tabs, tab, function(id)
		tab = id
		render()
	end)
	bar.frame.LayoutOrder = order
	order += 1
	if tab == "pasar" then
		renderPasar(panel.list, order, snapshot)
	elseif tab == "tamu" then
		renderTamu(panel.list, order, snapshot)
	elseif tab == "acara" then
		renderAcara(panel.list, order, snapshot)
	else
		renderGerobak(panel.list, order, snapshot)
	end
end

-- E1 (K-57): the menu button is "Event" and shows only while a seasonal (calendar) event is active (EventAktif).
local function refreshEventButton()
	if button then
		(button :: GuiObject).Visible = (Workspace:GetAttribute("EventAktif") or "") ~= ""
	end
end

-- Titik merah: Kerja Bakti aktif atau Tamu menunggu diantar.
local function updateDot()
	if not button then
		return
	end
	local hot = Workspace:GetAttribute("KBActive") == true
	if not hot then
		local snapshot = State.current :: any
		local tamu = snapshot and snapshot.tamu
		hot = tamu ~= nil and tamu.event ~= "" and tamu.done ~= true and tamu.items ~= nil and next(tamu.items) ~= nil
	end
	UiKit.notifyDot(button :: GuiObject, if hot then 1 else 0)
end

function RepeatController.Init()
	panel = UiKit.v2Panel("RepeatPanel", Locale.t("ui.acara"), function()
		panel.gui.Enabled = false
	end, UiAssets.V2.PANEL_FESTIVAL)
end

-- R2.3 (Quest M1 step 3 "Lihat Gerobak Kaget"): the Gerobak tab shown while the panel is open is the event "gerobak_view".
-- The server counts it only while that step is active.
local function reportGerobakView()
	if panel.gui.Enabled and FeatureClient.IsOpen("gerobak") then
		Net.Send("QuestReport", "gerobak_view")
	end
end

-- K-118: gerobak placeholder di alun-alun (server: RepeatService.buildGerobakCart). Tombol "Lihat Gerobak" ada di satu
-- slot Aksi (AksiSlot, prioritas 7; posisi UiKit.placeAksi). Tekan = buka panel Acara tab Gerobak, sama dengan tab Acara.
local CART_TAG = "GerobakCart"
local CART_REACH = 10 -- studs
local cartButton: GuiObject? = nil

local function cartProbe(): (number?, string?)
	if not FeatureClient.IsOpen("gerobak") then
		return nil
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil
	end
	local best: number? = nil
	for _, cart in CollectionService:GetTagged(CART_TAG) do
		if cart:IsA("BasePart") then
			local distance = (cart.Position - root.Position).Magnitude
			if distance <= CART_REACH and (best == nil or distance < best) then
				best = distance
			end
		end
	end
	return best, "GerobakCart"
end

local function setupCart()
	local gui = Instance.new("ScreenGui")
	gui.Name = "GerobakCartUI"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = UiKit.LAYER.ACTION
	gui.Parent = player:WaitForChild("PlayerGui")
	local aksi = UiKit.button(gui, "GerobakAksiButton", Locale.t("gerobak.cart_action"), UiKit.BUTTON_MUTED)
	UiKit.placeAksi(aksi) -- the one Aksi slot (K-116)
	aksi.TextSize = 15
	aksi.Visible = false
	aksi.Activated:Connect(function()
		tab = "gerobak"
		panel.gui.Enabled = true
		render()
		reportGerobakView()
	end)
	cartButton = aksi
	AksiSlot.register("gerobak", 7, cartProbe, function(visible: boolean, slot: number?)
		if cartButton then
			cartButton.Visible = visible
			if visible then
				UiKit.placeAksi(cartButton, slot)
			end
		end
	end)
end

function RepeatController.Start()
	setupCart()
	-- Lempar Gelang: bar jalan tiap frame; Spasi / tombol A juga berhenti bar (K-174).
	game:GetService("RunService").RenderStepped:Connect(gelangTick)
	game:GetService("ContextActionService"):BindAction("GelangTap", function(_, inputState)
		if inputState ~= Enum.UserInputState.Begin or not gelang.enabled or not gelang.bar or not gelang.bar.Parent then
			return Enum.ContextActionResult.Pass
		end
		gelangStop()
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	State.Changed:Connect(function()
		render()
		updateDot()
	end)
	Workspace:GetAttributeChangedSignal("KBActive"):Connect(function()
		render()
		updateDot()
	end)
	Workspace:GetAttributeChangedSignal("EventAktif"):Connect(function()
		render()
		refreshEventButton()
	end)
	player:GetAttributeChangedSignal("Koin"):Connect(render)
	player:GetAttributeChangedSignal("Bunga"):Connect(render)
	task.spawn(function()
		local hud = player:WaitForChild("PlayerGui"):WaitForChild("HUD", 5)
		if not hud then
			return
		end
		local item = UiKit.menuItem(hud, "AcaraButton", Locale.t("ui.acara"), 9)
		if item then
			button = item
			refreshEventButton()
			item.Activated:Connect(function()
				panel.gui.Enabled = not panel.gui.Enabled
				render()
				reportGerobakView()
			end)
			updateDot()
		end
	end)
end

return RepeatController
