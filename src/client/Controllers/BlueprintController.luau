--!strict
-- Panel Blueprint (GDD 8.7, R2.6, K-39, K-162). Tombol HUD "Blueprint" (menu slot 3) membuka panel.
-- Semua aturan ada di BlueprintService (server). Panel hanya menampilkan hasil dan memanggil remote.
-- Nama dan kode dari pemain lain ditampilkan apa adanya (belum difilter TextService, R10.6).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local UiKit = require(script.Parent.Parent.UiKit)

local player = Players.LocalPlayer

local BlueprintController = {}

type SlotInfo = { slot: number, name: string, n: number }

local MAX_SLOTS = 6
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
			UiKit.row(list, nextOrder(), label, sub, Locale.t("blueprint.share"), true, function()
				runAction(function()
					return Net.Invoke("BlueprintShare", slot)
				end)
			end, Locale.t("blueprint.send"), function()
				sendSlot = slot
				render()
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
		refresh()
	end
end

function BlueprintController.Init()
	panel = UiKit.panel("BlueprintPanel", Locale.t("blueprint.title"), function()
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
