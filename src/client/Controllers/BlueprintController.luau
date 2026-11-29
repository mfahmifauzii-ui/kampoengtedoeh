--!strict
-- Panel Blueprint (GDD 8.7, R2.6, K-39, K-162). Tombol HUD "Blueprint" (menu slot 3) membuka panel.
-- Semua aturan ada di BlueprintService (server). Panel hanya menampilkan hasil dan memanggil remote.
-- Nama sudah difilter TextService di server (R10.6), jadi ditampilkan apa adanya.
--
-- Ghost (R2.6): "Pasang" menaruh bayangan setiap dekor blueprint yang belum ada di lahan. Ketuk bayangan
-- = kirim DecorPlace (server yang cek bahan dan sel). Bayangan hilang setelah dekor muncul di lahan.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Decor = require(ReplicatedStorage.Shared.Config.Decor)
local DecorGrid = require(ReplicatedStorage.Shared.Modules.DecorGrid)
local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local UiKit = require(script.Parent.Parent.UiKit)
local DecorController = require(script.Parent.DecorController)

local player = Players.LocalPlayer

local BlueprintController = {}

type SlotInfo = { slot: number, name: string, n: number }
type Item = { id: string, x: number, z: number, r: number }

local MAX_SLOTS = 6
local GHOST_FOLDER = "BlueprintGhosts"
local panel: UiKit.Panel? = nil
local slots: { SlotInfo } = {}
local sendSlot: number? = nil -- slot yang sedang dipilih untuk dikirim

local function say(text: string)
	if panel then
		panel.footerLabel.Text = text
	end
end

-- Hasil remote (string) -> teks Locale. Hasil lain dianggap slot tidak valid.
local function resText(result: any): string
	if typeof(result) == "string" and Locale.has(`blueprint.res.{result}`) then
		return Locale.t(`blueprint.res.{result}`)
	end
	return Locale.t("blueprint.res.slot")
end

local render

local function refresh()
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.Invoke("BlueprintList")
		end)
		slots = if ok and typeof(result) == "table" then result :: { SlotInfo } else {}
		render()
	end)
end

-- call = pemanggilan remote; hasil string dipetakan ke pesan. Jalan di thread sendiri (Net.Invoke boleh menunggu).
local function runAction(call: () -> any)
	task.spawn(function()
		local ok, result = pcall(call)
		say(if ok then resText(result) else Locale.t("blueprint.res.slot"))
		refresh()
	end)
end

-- ---------------------------------------------------------------- ghost

local function key(id: string, x: number, z: number, r: number): string
	return `{id}:{x}:{z}:{r}`
end

local function ghostFolder(plot: Model): Folder
	local folder = plot:FindFirstChild(GHOST_FOLDER)
	if folder and folder:IsA("Folder") then
		return folder
	end
	local new = Instance.new("Folder")
	new.Name = GHOST_FOLDER
	new.Parent = plot
	return new
end

-- Bayangan satu dekor. Ketuk = minta server pasang; kalau dekor muncul di lahan, bayangan dibuang.
local function buildGhost(plot: Model, folder: Folder, item: Item, def: Decor.Item)
	local origin = plot.PrimaryPart :: BasePart
	local model = DecorGrid.build(def)
	model.Name = `Ghost_{item.id}`
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Transparency = math.max(part.Transparency, 0.5)
			part.CanCollide = false
			part.CanTouch = false
			part.Anchored = true
		end
	end
	model:PivotTo(origin.CFrame * DecorGrid.localCFrame(def, item.x, item.z, item.r, origin.Size.Y / 2))
	model.Parent = folder

	local anchor = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	if not anchor then
		model:Destroy()
		return
	end
	local detector = Instance.new("ClickDetector")
	detector.Parent = anchor
	detector.MouseClick:Connect(function()
		Net.Send("DecorPlace", item.id, item.x, item.z, item.r)
		task.delay(0.8, function()
			if not model.Parent then
				return
			end
			for _, entry in DecorController.PlacedEntries(plot) do
				if entry.id == item.id and entry.x == item.x and entry.z == item.z and entry.r == item.r then
					model:Destroy()
					return
				end
			end
		end)
	end)
end

local function showGhosts(slot: number)
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.Invoke("BlueprintGet", slot)
		end)
		if not ok or typeof(result) ~= "table" then
			say(resText(if ok then result else nil))
			return
		end
		local plot = DecorController.MyPlot()
		if not plot then
			say(Locale.t("blueprint.ghost_no_plot"))
			return
		end
		local folder = ghostFolder(plot)
		folder:ClearAllChildren()

		-- Dekor yang sudah ada di lahan tidak dibuatkan bayangan (dihitung per kunci, satu-satu).
		local have: { [string]: number } = {}
		for _, entry in DecorController.PlacedEntries(plot) do
			local k = key(entry.id, entry.x, entry.z, entry.r)
			have[k] = (have[k] or 0) + 1
		end
		local shown = 0
		for _, item in result :: { Item } do
			local k = key(item.id, item.x, item.z, item.r)
			if (have[k] or 0) > 0 then
				have[k] -= 1
			else
				local def = Decor.byId[item.id]
				if def then
					buildGhost(plot, folder, item, def)
					shown += 1
				end
			end
		end
		say(if shown == 0 then Locale.t("blueprint.ghost_none") else Locale.t("blueprint.ghost_hint", { n = shown }))
		if panel then
			panel.gui.Enabled = false
		end
	end)
end

-- ---------------------------------------------------------------- panel

local function importRow(order: number)
	if not panel then
		return
	end
	local row = Instance.new("Frame")
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, UiKit.ROW_HEIGHT)
	row.BackgroundColor3 = UiKit.ROW
	row.Parent = panel.list

	local box = Instance.new("TextBox")
	box.PlaceholderText = Locale.t("blueprint.import_hint")
	box.Text = ""
	box.ClearTextOnFocus = false
	box.Size = UDim2.new(0.6, -12, 1, -10)
	box.Position = UDim2.fromOffset(8, 5)
	box.Font = UiKit.FONT
	box.TextSize = 16
	box.TextColor3 = UiKit.TEXT
	box.BackgroundColor3 = UiKit.CREAM
	box.Parent = row

	local button = UiKit.button(row, "ImportButton", Locale.t("blueprint.import_btn"), UiKit.BUTTON)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -8, 0.5, 0)
	button.Size = UDim2.new(0.3, 0, 0, UiKit.ROW_HEIGHT - 12)
	button.Activated:Connect(function()
		local code = box.Text
		task.spawn(function()
			local ok, result = pcall(function()
				return Net.Invoke("BlueprintImport", code)
			end)
			say(if ok then resText(result) else Locale.t("blueprint.res.slot"))
			if ok and result == "ok" then
				box.Text = ""
			end
			refresh()
		end)
	end)
end

render = function()
	if not panel then
		return
	end
	local list = panel.list
	UiKit.clear(list)
	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end

	UiKit.header(list, Locale.t("blueprint.title"), nextOrder())
	for _, info in slots do
		local filled = info.name ~= ""
		local label = if filled then info.name else Locale.t("blueprint.slot", { n = info.slot })
		local sub = if filled then Locale.t("blueprint.slot_info", { n = info.n }) else Locale.t("blueprint.slot_empty")
		local slot = info.slot
		if filled then
			UiKit.row(list, nextOrder(), label, sub, Locale.t("blueprint.place"), true, function()
				showGhosts(slot)
			end, Locale.t("blueprint.send"), function()
				sendSlot = slot
				render()
			end)
			UiKit.row(list, nextOrder(), Locale.t("blueprint.more"), nil, Locale.t("blueprint.share"), true, function()
				runAction(function()
					return Net.Invoke("BlueprintShare", slot)
				end)
			end, Locale.t("blueprint.delete"), function()
				runAction(function()
					return Net.Invoke("BlueprintDelete", slot)
				end)
			end)
		else
			UiKit.row(list, nextOrder(), label, sub, Locale.t("blueprint.save"), true, function()
				runAction(function()
					return Net.Invoke("BlueprintSave", slot, "")
				end)
			end)
		end
	end

	if #slots < MAX_SLOTS then
		UiKit.row(list, nextOrder(), Locale.t("blueprint.buy_label"), nil, Locale.t("blueprint.buy"), true, function()
			runAction(function()
				return Net.Invoke("BlueprintBuySlot")
			end)
		end)
	end

	UiKit.header(list, Locale.t("blueprint.import_title"), nextOrder())
	importRow(nextOrder())

	-- Kirim ke pemain di server ini: hanya saat satu slot dipilih.
	local chosen = sendSlot
	if chosen then
		UiKit.header(list, Locale.t("blueprint.send_title", { n = chosen }), nextOrder())
		local others = 0
		for _, other in Players:GetPlayers() do
			if other ~= player then
				others += 1
				local target = other
				UiKit.row(list, nextOrder(), target.DisplayName, nil, Locale.t("blueprint.send_to"), true, function()
					runAction(function()
						return Net.Invoke("BlueprintSend", chosen, target.UserId)
					end)
				end)
			end
		end
		if others == 0 then
			UiKit.row(list, nextOrder(), Locale.t("blueprint.nobody"), nil, nil, false)
		end
		UiKit.row(list, nextOrder(), "", nil, Locale.t("blueprint.cancel"), true, function()
			sendSlot = nil
			render()
		end)
	end
end

local function open()
	if not panel then
		return
	end
	local opening = not panel.gui.Enabled
	panel.gui.Enabled = opening
	if opening then
		sendSlot = nil
		say("")
		-- Membuka panel membersihkan bayangan yang belum dipasang.
		local plot = DecorController.MyPlot()
		local folder = if plot then plot:FindFirstChild(GHOST_FOLDER) else nil
		if folder then
			folder:ClearAllChildren()
		end
		refresh()
	end
end

function BlueprintController.Init()
	panel = UiKit.v2Panel("BlueprintPanel", Locale.t("blueprint.title"), function()
		if panel then
			panel.gui.Enabled = false
		end
	end)
end

function BlueprintController.Start()
	task.spawn(function()
		local hud = player:WaitForChild("PlayerGui"):WaitForChild("HUD", 5)
		if not hud then
			return
		end
		local item = UiKit.menuItem(hud, "BlueprintButton", Locale.t("blueprint.button"), 3)
		if item then
			item.Activated:Connect(open)
		end
	end)
end

return BlueprintController
