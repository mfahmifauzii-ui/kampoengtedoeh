--!strict
-- Client side of fishing: bobber, "waiting" status, the reel mini-game, and your pond's
-- fish counter. The server decides everything that matters; this is presentation + input.
--
-- REEL MINI-GAME (calm, can't fail): a fish marker drifts along a bar. Hold "Tarik!"
-- (or Space / click-hold) to slide the catch zone right; release to let it drift left.
-- Score = share of time the fish was inside the zone -> size S / M / L / Jumbo.
--
-- UI: ScreenGui "FishingUI" > Frame "Status" (waiting, Batal) and Frame "Reel" (track, zone, fish, progress, "Pull") in the bamboo style.

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local FishingTutorial = require(ReplicatedStorage.Shared.Modules.FishingTutorial)
local Bobber = require(ReplicatedStorage.Shared.Modules.Bobber)
local BobberVisuals = require(script.Parent.Parent.BobberVisuals)
local FishCatchFx = require(script.Parent.Parent.FishCatchFx)
local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local UiAssets = require(ReplicatedStorage.Shared.Config.UiAssets)
local UiKit = require(script.Parent.Parent.UiKit)
local PlayerLock = require(script.Parent.Parent.PlayerLock)
local State = require(script.Parent.Parent.State)
local AksiSlot = require(script.Parent.Parent.AksiSlot)
local TweenService = game:GetService("TweenService")

-- The context strip (HUD map): one place for the fishing status panel and the bait chip, centred, above the bottom dock.
local function stripPosition(): UDim2
	return UDim2.new(0.5, 0, 1, -UiKit.hudStripBottomGap())
end
local FeatureClient = require(script.Parent.Parent.FeatureClient)

local REEL_ACTION = "FishingReel"
local ZONE_WIDTH = 0.3 -- fallback only; the server's width (FishState "bite") is used
local serverZoneWidth: number? = nil
local ZONE_SPEED = 0.9 -- bar widths per second, moving RIGHT (holding): owner says this speed is right
local ZONE_SPEED_LEFT = 0.55 -- moving LEFT (released): slower, owner 2026-11-22
local FILL_GAIN = 0.28 -- progress per second inside the box (was 0.15): the catch fills faster
local FILL_DRAIN = 0.06 -- progress lost per second outside the box (was 0.10): a short miss is forgiven
local ASSIST_FISH_SPEED = 0.85 -- Mode Bantu (K-168): ikan 15% lebih lambat; kotak +10% dihitung server

local function assistOn(): boolean
	local snap = State.current :: any
	return snap ~= nil and snap.settings ~= nil and snap.settings.assist == true
end

-- Getar gamepad saat tarik berhasil (K-170). Roblox tidak punya getar untuk layar sentuh.
local function rumble()
	local snap = State.current :: any
	if not (snap and snap.settings and snap.settings.haptic ~= false) then
		return
	end
	pcall(function()
		local haptic = game:GetService("HapticService")
		if haptic:IsMotorSupported(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small) then
			haptic:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, 0.6)
			task.delay(0.25, function()
				haptic:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, 0)
			end)
		end
	end)
end

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui

local FishingController = {}

local gui: ScreenGui
local statusFrame: Frame
local statusLabel: TextLabel
local reelFrame: Frame
local zone: Frame
local marker: Frame
local progressFill: Frame
local bobber: Part?
local holding = false
local reeling = false
local tarikButton: TextButton? = nil -- C2 (K-55): the pull control, in the Tombol Aksi slot (its own control, not the cast button)

-- UI ------------------------------------------------------------------------------

local function darkBox(frame: GuiObject, radius: number)
	frame.BackgroundColor3 = UiKit.DARK
	frame.BackgroundTransparency = 0.06
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, radius)
	round.Parent = frame
	local border = Instance.new("UIStroke")
	border.Color = UiKit.BAMBOO
	border.Thickness = 3
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Parent = frame
end

local function label(parent: Instance, text: string, size: number, color: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextSize = size
	l.TextColor3 = color or UiKit.CREAM
	l.Text = text
	l.Parent = parent
	return l
end

-- Two small bamboo-brown cards at the bottom centre: STATUS (waiting / bite, with Batal) and REEL (the mini-game). Only one is
-- visible at a time. The reel bar is a wide, thick track so the fish and the zone read at a glance on a phone.
local function buildUi()
	gui = Instance.new("ScreenGui")
	gui.Name = "FishingUI"
	gui.ResetOnSpawn = false

	statusFrame = Instance.new("Frame")
	statusFrame.Name = "Status"
	statusFrame.AnchorPoint = Vector2.new(0.5, 1)
	statusFrame.Position = stripPosition()
	statusFrame.Size = UDim2.fromOffset(196, UiKit.HUD.STRIP_H)
	statusFrame.Visible = false
	statusFrame.Parent = gui
	UiKit.parchmentBox(statusFrame) -- GUI 4.2: cream style, its own fixed bottom-strip slot (not a toast; never in the stack)

	local rodIcon = UiKit.icon(statusFrame, "pancing", 24)
	if rodIcon then
		rodIcon.Position = UDim2.fromOffset(8, 6)
	end
	statusLabel = label(statusFrame, "", 13, UiKit.TEXT)
	-- The text wraps inside the panel, between the rod icon (x 8..32) and the Batal button on the right (64 px + 8 px margin).
	statusLabel.Position = UDim2.fromOffset(38, 6)
	statusLabel.Size = UDim2.new(1, -118, 1, -12)
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.TextYAlignment = Enum.TextYAlignment.Center
	statusLabel.TextWrapped = true

	-- B-4: Batal button on the right of the fishing status (cancels the fishing; the server then sends the idle state).
	-- A labelled standard-tier button (32 px tall, 64 px wide): not a clipped icon.
	local cancel = UiKit.button(statusFrame, "Cancel", Locale.t("fish.cancel"), UiKit.BUTTON_MUTED)
	cancel.AnchorPoint = Vector2.new(1, 0.5)
	cancel.Position = UDim2.new(1, -8, 0.5, 0)
	cancel.Size = UDim2.fromOffset(64, UiKit.TOUCH)
	cancel.TextSize = UiKit.TEXT_BODY
	cancel.Activated:Connect(function()
		Net.Send("FishCancel")
	end)

	reelFrame = Instance.new("Frame")
	reelFrame.Name = "Reel"
	reelFrame.AnchorPoint = Vector2.new(0.5, 1)
	reelFrame.Position = UDim2.new(0.5, 0, 1, -92)
	reelFrame.Size = UDim2.fromOffset(260, 76) -- track and progress only: the pull button lives in the Tombol Aksi slot (C2, K-55), compact so it does not cover the player
	reelFrame.Visible = false
	reelFrame.Parent = gui
	darkBox(reelFrame, 18)
	-- The water board (teak frame, bamboo rim, teal water) replaces the dark box once its picture exists.
	if UiKit.board(reelFrame, UiAssets.V2.PANEL_WATER, 0.05) then
		reelFrame.BackgroundTransparency = 1
		for _, child in reelFrame:GetChildren() do
			if child:IsA("UIStroke") or child:IsA("UICorner") then
				child:Destroy()
			end
		end
	end

	-- The bamboo frame's hollow is x 3.3 .. 96.8 %, y 13.7 .. 86.3 % of the picture: the water track sits exactly inside it,
	-- so no blue shows outside the bamboo.
	local holder = Instance.new("Frame")
	holder.Name = "TrackHolder"
	holder.Position = UDim2.fromOffset(14, 10)
	holder.Size = UDim2.new(1, -28, 0, 34)
	holder.BackgroundTransparency = 1
	holder.Parent = reelFrame
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.fromScale(0.033, 0.137)
	track.Size = UDim2.fromScale(0.935, 0.726)
	track.BackgroundColor3 = Color3.fromRGB(46, 104, 128) -- water
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.Parent = holder
	-- The bamboo frame of the Loading bar (UiAssets.LOADING_BAR, the same picture as the loading screen), drawn over the track.
	local trackFrame = Instance.new("ImageLabel")
	trackFrame.Name = "BambooFrame"
	trackFrame.BackgroundTransparency = 1
	trackFrame.Size = UDim2.fromScale(1, 1)
	trackFrame.Image = UiAssets.LOADING_BAR.image
	trackFrame.ScaleType = Enum.ScaleType.Stretch
	trackFrame.ZIndex = 6
	trackFrame.Parent = holder

	zone = Instance.new("Frame")
	zone.Name = "Zone"
	zone.Size = UDim2.fromScale(ZONE_WIDTH, 1)
	zone.BackgroundColor3 = Color3.fromRGB(120, 204, 96) -- the green catch zone
	zone.BackgroundTransparency = 0.15
	zone.Parent = track
	local zoneRound = Instance.new("UICorner")
	zoneRound.CornerRadius = UDim.new(0, 10)
	zoneRound.Parent = zone
	-- Glossy like the loading bar: a light-to-deep green gradient and a soft white sheen over the top half.
	local zoneShade = Instance.new("UIGradient")
	zoneShade.Rotation = 90
	zoneShade.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 236, 150)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 204, 96)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(64, 136, 50)),
	})
	zoneShade.Parent = zone
	local zoneGloss = Instance.new("Frame")
	zoneGloss.Name = "Gloss"
	zoneGloss.Size = UDim2.fromScale(1, 0.5)
	zoneGloss.BackgroundColor3 = Color3.new(1, 1, 1)
	zoneGloss.BackgroundTransparency = 0.35
	zoneGloss.BorderSizePixel = 0
	zoneGloss.Parent = zone
	local zoneGlossRound = Instance.new("UICorner")
	zoneGlossRound.CornerRadius = UDim.new(0, 10)
	zoneGlossRound.Parent = zoneGloss
	local zoneGlossFade = Instance.new("UIGradient")
	zoneGlossFade.Rotation = 90
	zoneGlossFade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	zoneGlossFade.Parent = zoneGloss

	marker = Instance.new("Frame")
	marker.Name = "Fish"
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Size = UDim2.fromOffset(22, 22)
	marker.Position = UDim2.fromScale(0.5, 0.5)
	marker.BackgroundTransparency = 1
	marker.Parent = track
	local fishIcon = UiKit.icon(marker, "ikan", 22)
	if fishIcon then
		fishIcon.Position = UDim2.fromScale(0, 0)
	else
		marker.BackgroundTransparency = 0
		marker.BackgroundColor3 = Color3.fromRGB(255, 226, 120)
		local fishRound = Instance.new("UICorner")
		fishRound.CornerRadius = UDim.new(1, 0)
		fishRound.Parent = marker
	end

	local progress = Instance.new("Frame")
	progress.Name = "Progress"
	progress.Position = UDim2.fromOffset(14, 52)
	progress.Size = UDim2.new(1, -28, 0, 8)
	progress.BackgroundColor3 = Color3.fromRGB(40, 28, 18)
	progress.Parent = reelFrame
	local progressRound = Instance.new("UICorner")
	progressRound.CornerRadius = UDim.new(1, 0)
	progressRound.Parent = progress

	progressFill = Instance.new("Frame")
	progressFill.Size = UDim2.fromScale(0, 1)
	progressFill.BackgroundColor3 = UiKit.BAMBOO -- the bamboo gold as before, now glossy
	progressFill.BorderSizePixel = 0
	progressFill.ClipsDescendants = true
	progressFill.Parent = progress
	local progressShade = Instance.new("UIGradient")
	progressShade.Rotation = 90
	progressShade.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(242, 208, 120)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(214, 164, 64)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 104, 40)),
	})
	progressShade.Parent = progressFill
	local progressGloss = Instance.new("Frame")
	progressGloss.Name = "Gloss"
	progressGloss.Size = UDim2.fromScale(1, 0.5)
	progressGloss.BackgroundColor3 = Color3.new(1, 1, 1)
	progressGloss.BackgroundTransparency = 0.35
	progressGloss.BorderSizePixel = 0
	progressGloss.Parent = progressFill
	local glossFade = Instance.new("UIGradient")
	glossFade.Rotation = 90
	glossFade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	glossFade.Parent = progressGloss
	local fillRound = Instance.new("UICorner")
	fillRound.CornerRadius = UDim.new(1, 0)
	fillRound.Parent = progressFill

	gui.Parent = playerGui
end

-- Bobber --------------------------------------------------------------------------

-- B-5 (2026-11-22): joran dan pelampung pancing sungguhan digambar SERVER (Workspace.FishingVisuals) untuk semua pemain.
-- Klien menggambar sendiri hanya saat pancing tutorial Kak Fajar (salinan lokal, langkah mancing).
local function tutorialFishing(): boolean
	local snap = State.current :: any
	return FishingTutorial.isActive(snap and snap.guide)
end

local function removeBobber()
	if bobber then
		bobber:Destroy()
		bobber = nil
	end
end

local function placeBobber(spot: BasePart)
	removeBobber()
	local part = Instance.new("Part")
	part.Name = "Bobber"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.one * 0.8
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Color = Color3.fromRGB(196, 92, 72)
	part.Position = Bobber.landing(spot) -- K-108: on the water, never the bank
	part.Parent = Workspace
	bobber = part
end

-- Gelembung emas di pelampung (Bab 6.5 Firasat, P2-4-fix): pity >= 75% + dekat Kak Fajar.
-- Tanpa angka pity di UI; warna kembali normal saat sesi selesai (showIdle hapus bobber).
local function gildBobber()
	if bobber then
		bobber.Color = Color3.fromRGB(255, 206, 92)
	end
end

-- States --------------------------------------------------------------------------

-- B-4: from the bite-wait until the fishing ends, the player cannot walk or jump (humanoid-only lock: camera stays free).
-- Every end path calls holdForFishing(false): idle (caught, escaped, cancelled), the X button, a panel opening, death.
local releaseFishingHold: (() -> ())? = nil
local function holdForFishing(on: boolean)
	if on then
		if not releaseFishingHold then
			releaseFishingHold = PlayerLock.Acquire("fishing", true)
		end
	elseif releaseFishingHold then
		local release = releaseFishingHold
		releaseFishingHold = nil
		release()
	end
end

local function showIdle()
	player:SetAttribute("FishingActive", nil) -- Plan 3.6: dialog and coachmark come back
	holdForFishing(false)
	reeling = false
	holding = false
	statusFrame.Visible = false
	reelFrame.Visible = false
	removeBobber()
end

local function runReel()
	reeling = true
	statusFrame.Visible = false
	reelFrame.Visible = true
	if tarikButton then
		tarikButton.Visible = true -- C2: Tarik takes the Aksi slot while the reel runs
	end
	if bobber then
		bobber.Position -= Vector3.new(0, 0.4, 0) -- dip
	end

	local zoneW = serverZoneWidth or ZONE_WIDTH -- D-38: the server sends the box width with the bite
	zone.Size = UDim2.fromScale(zoneW, 1)
	-- Mini-game Tarik (Bab 6.2, P2-5-fix): progress mulai 30%. Ikan di kotak +15%/detik,
	-- di luar -10%/detik. 100% = dapat (skor = porsi waktu di kotak, untuk ukuran).
	-- 0% = lepas, umpan hilang, tanpa hukuman lain. Skor 0 = server anggap lepas.
	local elapsed, inZone, zoneX = 0, 0, 0.35
	local progress = 0.3
	local phase = math.random() * math.pi * 2
	local fishT = 0 -- waktu gerak ikan; Mode Bantu memperlambatnya lewat fishSpeed
	local fishSpeed = if assistOn() then ASSIST_FISH_SPEED else 1

	local connection: RBXScriptConnection? = nil
	local function finish(score: number)
		if connection then
			connection:Disconnect()
		end
		ContextActionService:UnbindAction(REEL_ACTION)
		reeling = false
		if tarikButton then
			tarikButton.Visible = false
		end
		if score > 0 then
			rumble()
		end
		Net.Send("FishReel", score)
	end

	-- Space / gamepad A reel instead of jumping while the mini-game runs.
	ContextActionService:BindActionAtPriority(REEL_ACTION, function(_, inputState)
		holding = inputState == Enum.UserInputState.Begin
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)

	connection = RunService.RenderStepped:Connect(function(dt)
		if not reeling then
			connection:Disconnect()
			ContextActionService:UnbindAction(REEL_ACTION)
			return
		end
		elapsed += dt
		fishT += dt * fishSpeed
		local fishX = 0.5 + 0.35 * math.sin(fishT * 1.6 + phase) + 0.08 * math.sin(fishT * 4.1)
		zoneX = math.clamp(zoneX + (if holding then ZONE_SPEED else -ZONE_SPEED_LEFT) * dt, 0, 1 - zoneW)
		local inside = fishX >= zoneX and fishX <= zoneX + zoneW
		if inside then
			inZone += dt
			progress = math.min(progress + FILL_GAIN * dt, 1)
		else
			progress = math.max(progress - FILL_DRAIN * dt, 0)
		end

		marker.Position = UDim2.fromScale(fishX, 0.5)
		zone.Position = UDim2.fromScale(zoneX, 0)
		progressFill.Size = UDim2.fromScale(progress, 1)

		if progress >= 1 then
			finish(if elapsed > 0 then math.clamp(inZone / elapsed, 0, 1) else 1)
		elseif progress <= 0 then
			finish(0) -- lepas: server anggap skor 0 = ikan lepas
		end
	end)
end

-- Pond counter (your own kolam) ---------------------------------------------------------

local function onPondAdded(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	if instance:GetAttribute("Owner") ~= player.UserId then
		-- Other players' ponds: hide their prompts locally.
		for _, child in instance:GetChildren() do
			if child:IsA("ProximityPrompt") then
				child.Enabled = false
			end
		end
	end
end

-- Mancing button (v6.2.3 A3, Bab 23.2 AKSI): a big button at the right edge while you stand within reach of a dock or a
-- pond of yours, once the fishing gift is taken. Before this, the only cast was a ProximityPrompt (4 studs): no button at all.
-- Named "AksiButton" so the tutorial can ring it (GuideController findHighlight). The server does the cast (FishCast).
local REACH = 10 -- studs from the player to a spot for the button to show (client hint only; the server checks CAST_DISTANCE)
local aksiGui: ScreenGui? = nil
local aksiButton: TextButton? = nil

-- F-3: the bait chip above the rod button. The server decides the bait and the count (snapshot.bait); this only renders.
local baitChip: Frame? = nil
local baitLabel: TextLabel? = nil
local baitScale: UIScale? = nil
local shownBait: { id: string, count: number }? = nil -- the bait the chip showed last (to see a -1)
local baitBlocked = false -- K-86: a bait spot (sungai, empang) with no bait in the Tas: the cast button is off

-- The "-1" that floats up from the chip and a short pulse, on every cast that used one bait.
local function pulseBait()
	if not baitChip or not baitScale then
		return
	end
	local pop = Instance.new("TextLabel")
	pop.AnchorPoint = Vector2.new(0.5, 1)
	pop.Position = UDim2.new(0.5, 0, 0, 0)
	pop.Size = UDim2.fromOffset(40, 22)
	pop.BackgroundTransparency = 1
	pop.Font = UiKit.FONT
	pop.TextSize = UiKit.TEXT_BODY
	pop.TextColor3 = UiKit.RED_TEXT
	pop.Text = "-1"
	pop.ZIndex = 6
	pop.Parent = baitChip
	local info = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(pop, info, { Position = UDim2.new(0.5, 0, 0, -26), TextTransparency = 1 }):Play()
	task.delay(0.6, function()
		pop:Destroy()
	end)
	baitScale.Scale = 1.12
	TweenService:Create(baitScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function renderBait()
	if not baitChip or not baitLabel then
		return
	end
	local snap = State.current :: any
	local bait = if snap then snap.bait else nil
	if bait then
		local name = Locale.t(`item.{bait.id}`)
		baitLabel.Text = `{name} x{bait.count}`
		if shownBait and shownBait.id == bait.id and bait.count < shownBait.count then
			pulseBait()
		end
		shownBait = { id = bait.id, count = bait.count }
	else
		shownBait = nil
		-- K-86: no bait is never a cast here (sungai, empang); the pointer to Kak Fajar's stall is the line.
		baitLabel.Text = Locale.t("fish.bait_out_pointer")
	end
	-- The chip width follows its text (measured), so a short line such as "Umpan habis" is never squeezed or clipped.
	local ok, measured = pcall(function()
		return game:GetService("TextService"):GetTextSize(baitLabel.Text, UiKit.TEXT_SMALL, UiKit.FONT, Vector2.new(400, 1000))
	end)
	local textWidth = if ok then (measured :: Vector2).X else 0
	if baitChip then
		local pad = 10 + 20 + 6 + 10 -- left pad, icon, gap, right pad
		baitChip.Size = UDim2.fromOffset(math.ceil(textWidth + pad), 30)
	end
end

local function makeBaitChip(parent: Instance)
	local chip = Instance.new("Frame")
	chip.Name = "BaitChip"
	chip.AnchorPoint = Vector2.new(0.5, 1)
	chip.Position = stripPosition() -- the context strip (HUD map), not beside the rod button
	chip.Size = UDim2.fromOffset(0, 30)
	chip.BackgroundColor3 = UiKit.BG -- solid parchment: the text is always readable, on any terrain
	chip.BackgroundTransparency = 0
	chip.Visible = false
	chip.ZIndex = 4
	chip.Parent = parent
	local chipRound = Instance.new("UICorner")
	chipRound.CornerRadius = UDim.new(0, UiKit.R_LG)
	chipRound.Parent = chip
	local chipEdge = Instance.new("UIStroke")
	chipEdge.Color = UiKit.BAMBOO
	chipEdge.Thickness = 2
	chipEdge.Parent = chip
	local scale = Instance.new("UIScale")
	scale.Parent = chip
	baitScale = scale
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = chip
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = chip
	-- Placeholder icon: no bait icon asset exists yet (Lampiran D #43).
	local icon = UiKit.icon(chip, "tas", 20)
	if icon then
		icon.LayoutOrder = 1
	end
	local baitText = Instance.new("TextLabel")
	baitText.Name = "Text"
	baitText.LayoutOrder = 2
	baitText.BackgroundTransparency = 1
	baitText.Size = UDim2.new(1, -36, 1, 0) -- the rest of the chip after the icon and the padding
	baitText.Font = UiKit.FONT
	baitText.TextSize = UiKit.TEXT_SMALL
	baitText.TextColor3 = UiKit.TEXT
	baitText.Parent = chip
	baitChip = chip
	baitLabel = baitText
end

local function buildAksi()
	aksiGui = Instance.new("ScreenGui")
	aksiGui.Name = "FishAksi"
	aksiGui.ResetOnSpawn = false
	aksiGui.DisplayOrder = UiKit.LAYER.ACTION
	aksiGui.Parent = player:WaitForChild("PlayerGui")

	-- Round, with the rod icon (owner, 2026-11-22: "button bulat pakai icon joran, posisi yang gue tandai"). Same bamboo
	-- frame and leaf-green fill as the other round buttons. Name kept: the tutorial rings "AksiButton".
	local button = Instance.new("TextButton")
	button.Name = "AksiButton"
	button.Text = ""
	button.AutoButtonColor = false
	UiKit.placeAksi(button) -- K-116: the one Aksi slot (was the circled spot of 2026-11-22; the slot is shared now)
	button.BackgroundTransparency = 1
	button.Visible = false
	button.Parent = aksiGui
	-- Same round plate as the other round buttons (HUD menu, dock): cream disc, bamboo ring, rod icon.
	UiKit.plate(button, 84, "pancing")
	-- C2 (K-55): Tarik is its own control in the same slot as Pancing. Hold it to pull (touch or mouse), shown only while
	-- the reel runs. Pancing (cast) and Tarik (pull) never share a handler.
	-- Owner video (2026-11-23): Tarik was an orange rounded box. It is the same round Aksi-slot control as Pancing now: the
	-- same 84 px plate and bamboo ring, with the "Tarik" word in its centre instead of the rod icon.
	local tarik = Instance.new("TextButton")
	tarik.Name = "TarikButton"
	tarik.Text = ""
	tarik.AutoButtonColor = false
	UiKit.placeAksi(tarik) -- K-116: the same slot as Pancing
	tarik.BackgroundTransparency = 1
	tarik.Visible = false
	tarik.Parent = aksiGui
	UiKit.plate(tarik, 84)
	local tarikWord = Instance.new("TextLabel")
	tarikWord.Name = "Label"
	tarikWord.BackgroundTransparency = 1
	tarikWord.Size = UDim2.fromScale(1, 1)
	tarikWord.Font = UiKit.FONT
	tarikWord.TextSize = 18
	tarikWord.TextColor3 = UiKit.CREAM
	tarikWord.Text = Locale.t("fish.reel_button")
	tarikWord.ZIndex = 5
	tarikWord.Parent = tarik
	local reel = UiAssets.V2.REEL_ICON :: UiAssets.Picture
	if reel.image ~= "" then
		-- The bamboo reel replaces the word; the word stays small under it so the button still says what it does.
		local picture = Instance.new("ImageLabel")
		picture.Name = "ReelIcon"
		picture.BackgroundTransparency = 1
		picture.AnchorPoint = Vector2.new(0.5, 0.5)
		picture.Position = UDim2.fromScale(0.5, 0.42)
		picture.Size = UDim2.fromOffset(46, 46 / reel.aspect)
		picture.Image = reel.image
		picture.ZIndex = 4
		picture.Parent = tarik
		tarikWord.AnchorPoint = Vector2.new(0.5, 1)
		tarikWord.Position = UDim2.new(0.5, 0, 1, -12)
		tarikWord.Size = UDim2.new(1, 0, 0, 14)
		tarikWord.TextSize = 12
		tarikWord.TextColor3 = UiKit.INK_DARK
	end
	tarik.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			holding = true
		end
	end)
	tarik.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			holding = false
		end
	end)
	tarikButton = tarik
	makeBaitChip(aksiGui)
	button.Activated:Connect(function()
		if baitBlocked then
			return -- K-86: no bait, no cast (the server refuses too)
		end
		Net.Send("FishCast")
	end)
	aksiButton = button
end

-- Q-2 gates per spot Location, the same map as FishService.SPOT_FEATURE (server). A spot whose feature is closed
-- gives no button: sungai = kanal_barat, empang = empang, kolam = kolam.
local SPOT_GATE: { [string]: string } = { sungai = "kanal_barat", empang = "empang", kolam = "kolam" }

-- The Location of the first open fishing spot in reach, or nil when there is none.
-- The nearest usable spot in reach: its location ("" when unnamed) and its distance. nil when none.
local function nearSpot(): (string?, number?)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil, nil
	end
	local best: string? = nil
	local bestDistance = math.huge
	for _, spot in CollectionService:GetTagged("FishingSpot") do
		if spot:IsA("BasePart") then
			local distance = (spot.Position - root.Position).Magnitude
			local loc = spot:GetAttribute("Location")
			local feature = if typeof(loc) == "string" then SPOT_GATE[loc] else nil
			if distance <= REACH and distance < bestDistance and (feature == nil or FeatureClient.IsOpen(feature)) then
				best = if typeof(loc) == "string" then loc else ""
				bestDistance = distance
			end
		end
	end
	if best == nil then
		return nil, nil
	end
	return best, bestDistance
end

-- K-104: the Aksi slot's probe for Pancing (only while the rod is given, not fishing, and a spot is in reach).
local function pancingProbe(): (number?, string?)
	local snap = State.current :: any
	local gifted = snap ~= nil and snap.guide ~= nil and snap.guide.rodGift == true
	if not gifted or player:GetAttribute("FishingActive") == true then
		return nil, nil
	end
	local _loc, distance = nearSpot()
	return distance, nil
end

AksiSlot.register("pancing", 1, pancingProbe, function(visible: boolean, slot: number?)
	if aksiButton then
		aksiButton.Visible = visible
		if visible then
			UiKit.placeAksi(aksiButton, slot)
		end
	end
end)

local function refreshAksi()
	if not aksiButton then
		return
	end
	local snap = State.current :: any
	local near = nearSpot()
	-- Visibility belongs to AksiSlot (K-104): aksiButton.Visible is set by its apply.
	-- K-86 (owner 2026-11-24): sungai and empang need a bait; the pond (kolam) does not. No bait = the button is off, and the
	-- bait chip says "Umpan habis, beli di Kak Fajar" (renderBait).
	baitBlocked = near ~= nil and near ~= "kolam" and snap ~= nil and snap.bait == nil
	aksiButton.Active = not baitBlocked
	if tarikButton then
		tarikButton.Visible = reeling -- C2: the pull control shows only while the reel runs
	end
	if baitChip then
		baitChip.Visible = aksiButton.Visible
		baitChip.Position = stripPosition()
	end
	if statusFrame then
		statusFrame.Position = stripPosition()
	end
end

-- The "!" bubble over the status card at the bite: a quick pop, then it fades.
local function showBiteBubble()
	local bubble = UiAssets.V2.BITE_BUBBLE :: UiAssets.Picture
	if bubble.image == "" then
		return
	end
	local old = gui:FindFirstChild("BiteBubble")
	if old then
		old:Destroy()
	end
	local pic = Instance.new("ImageLabel")
	pic.Name = "BiteBubble"
	pic.BackgroundTransparency = 1
	pic.AnchorPoint = Vector2.new(0.5, 1)
	pic.Position = statusFrame.Position + UDim2.fromOffset(0, -UiKit.HUD.STRIP_H - 6)
	pic.Size = UDim2.fromOffset(0, 0)
	pic.Image = bubble.image
	pic.Parent = gui
	local width = 52
	TweenService:Create(pic, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(width, width / bubble.aspect) }):Play()
	task.delay(1.4, function()
		TweenService:Create(pic, TweenInfo.new(0.3), { ImageTransparency = 1 }):Play()
		task.delay(0.35, function()
			pic:Destroy()
		end)
	end)
end

function FishingController.Init()
	buildUi()
	buildAksi()
end

function FishingController.Start()
	BobberVisuals.Start() -- K-108: every player's bobber lands on the water and is animated here
	State.Changed:Connect(renderBait)
	renderBait()
	Net.Listen("FishState", function(state: any, spot: any)
		if state == "waiting" and typeof(spot) == "Instance" and spot:IsA("BasePart") then
			reelFrame.Visible = false
			statusLabel.Text = Locale.t("fish.waiting")
			statusFrame.Visible = true
			player:SetAttribute("FishingActive", true) -- Plan 3.6: the fishing GUI is on top, the dialog steps aside
			holdForFishing(true) -- B-4: movement off until the fishing ends
			if tutorialFishing() then
				placeBobber(spot)
			end
		elseif state == "bite" then
			serverZoneWidth = if typeof(spot) == "number" then spot else nil
			statusLabel.Text = Locale.t("fish.bite")
			showBiteBubble()
			task.delay(0.4, runReel)
		elseif state == "idle" then
			showIdle()
		end
	end)
	Net.Listen("FishFirasat", function()
		gildBobber()
	end)
	Net.Listen("FishCatch", function(fishId: any, sizeId: any, spot: any)
		if typeof(fishId) == "string" and typeof(sizeId) == "string" and typeof(spot) == "Instance" and spot:IsA("BasePart") then
			FishCatchFx.Play(fishId, sizeId, spot)
		end
	end)

	-- Click-and-hold anywhere on screen also reels (desktop).
	UserInputService.InputBegan:Connect(function(input, processed)
		if reeling and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
			holding = true
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			holding = false
		end
	end)

	-- B-4: a panel opening ends the fishing (its lock goes with it); death and removal end it too.
	player.CharacterRemoving:Connect(function()
		if player:GetAttribute("FishingActive") == true then
			Net.Send("FishCancel")
		end
		holdForFishing(false)
	end)

	task.spawn(function()
		while true do
			refreshAksi()
			if player:GetAttribute("FishingActive") == true and UiKit.anyPanelOpen() then
				Net.Send("FishCancel")
				holdForFishing(false)
			end
			task.wait(0.25)
		end
	end)

	CollectionService:GetInstanceAddedSignal("Pond"):Connect(onPondAdded)
	for _, pond in CollectionService:GetTagged("Pond") do
		onPondAdded(pond)
	end
end

return FishingController
