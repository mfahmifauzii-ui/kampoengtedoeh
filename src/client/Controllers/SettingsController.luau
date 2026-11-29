--!strict
-- Atur (HUD "SettingsButton" / placeholder "Atur"). GUI v2 (K-175, U4): one shell with three tabs.
--   * Suara: music, nature sounds, SFX (on / off).
--   * Main: Gerobak toast, Kurangi gerak, Mode Bantu, Efek rendah, Getar gamepad.
--   * Panduan: every tutorial with its state; "Ulang" runs it again (no rewards).
-- Values are saved on the server and come back through the state snapshot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local GuideController = require(script.Parent.GuideController)
local State = require(script.Parent.Parent.State)
local UiKit = require(script.Parent.Parent.UiKit)

-- One row = one setting. `default` is what the server assumes when the key is missing.
type Item = { key: string, text: string, default: boolean }

local TABS = {
	{ id = "sound", text = "Suara" },
	{ id = "play", text = "Main" },
	{ id = "guide", text = "Panduan" },
}

local SOUND: { Item } = {
	{ key = "music", text = "settings.music", default = true },
	{ key = "ambient", text = "settings.ambient", default = true },
	{ key = "sfx", text = "settings.sfx", default = true },
}

local PLAY: { Item } = {
	{ key = "gerobak", text = "settings.gerobak", default = true },
	{ key = "reduceMotion", text = "settings.reduceMotion", default = false },
	{ key = "assist", text = "settings.assist", default = false },
	{ key = "lowFx", text = "settings.lowFx", default = false },
	{ key = "haptic", text = "settings.haptic", default = true },
}

local SettingsController = {}

local shell: UiKit.Shell
local list: ScrollingFrame
local selectedTab = "sound"

-- Atur > Panduan: each tutorial with its state and an "Ulang" button.
local function renderGuide()
	local entries = GuideController.List()
	if #entries == 0 then
		UiKit.sectionTitle(list, 1, Locale.t("tut.list_empty"))
		return
	end
	local busy = GuideController.IsRunning()
	for order, entry in entries do
		local card = UiKit.listCard(list, order, {
			title = Locale.t(entry.title),
			sub = Locale.t(`tut.state.{entry.state}`),
		}, function() end)
		local replay = UiKit.cta(card, "Replay", Locale.t("tut.replay"), "cream")
		replay.button.AnchorPoint = Vector2.new(1, 0.5)
		replay.button.Position = UDim2.new(1, -10, 0.5, 0)
		replay.button.Size = UDim2.fromOffset(92, UiKit.TOUCH)
		replay.setEnabled(not busy)
		replay.button.Activated:Connect(function()
			if not busy and GuideController.Replay(entry.id) then
				shell.gui.Enabled = false
			end
		end)
	end
end

local function render()
	if not shell.gui.Enabled then
		return
	end
	UiKit.clear(list)
	if selectedTab == "guide" then
		renderGuide()
		return
	end
	local snapshot = State.current :: any
	local settings = if snapshot then snapshot.settings or {} else {}
	local items = if selectedTab == "sound" then SOUND else PLAY
	for order, item in items do
		local value = settings[item.key]
		local on = if value == nil then item.default else value == true
		local card = UiKit.listCard(list, order, { title = Locale.t(item.text) }, function() end)
		local toggle = UiKit.switch(card, on, function(next: boolean)
			Net.Send("SettingsSet", item.key, next)
		end)
		toggle.AnchorPoint = Vector2.new(1, 0.5)
		toggle.Position = UDim2.new(1, -10, 0.5, 0)
	end
end

function SettingsController.Init()
	shell = UiKit.shell("SettingsPanel", Locale.t("ui.settings"), "atur", function()
		shell.gui.Enabled = false
	end)
	local tabs = UiKit.tabRow(shell.body, TABS, selectedTab, function(id: string)
		selectedTab = id
		render()
	end)
	tabs.frame.Position = UDim2.fromOffset(0, 0)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Position = UDim2.fromOffset(0, UiKit.TOUCH + 8)
	content.Size = UDim2.new(1, 0, 1, -(UiKit.TOUCH + 8))
	content.Parent = shell.body
	list = UiKit.scroll(content, "List")
	-- Build the rows whenever the panel opens, however it was opened.
	shell.gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if shell.gui.Enabled then
			render()
		end
	end)
end

function SettingsController.Start()
	State.Changed:Connect(render)
	GuideController.Changed:Connect(render)
	task.spawn(UiKit.hudButton, "SettingsButton", Locale.t("ui.settings"), 5, function()
		if shell.gui.Enabled then
			shell.gui.Enabled = false
		else
			shell.gui.Enabled = true
			render()
		end
	end)
end

return SettingsController
