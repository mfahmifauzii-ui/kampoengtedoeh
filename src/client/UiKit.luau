--!strict
-- The shared UI look: a warm village feel (bamboo, rattan, parchment) to match the map, built for phones first.
-- Every controller builds its panels through this file, so the whole game restyles from here.
--
-- Two modes, chosen per element by Config/UiAssets:
--   * IMAGE: the ForgeGUI kit (panel / button / icons) once its ids are filled in.
--   * FLAT: the same look drawn with plain Frames (parchment + bamboo stroke), used until the images are uploaded.
-- Mobile rules: touch targets are at least 44 px, rows 56 px, text at least 13 px, and every ScreenGui gets a UIScale
-- (UiKit.autoScale) that grows the UI on big screens but never shrinks it below phone size.

local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Locale = require(ReplicatedStorage.Shared.Locale)
local Sfx = require(ReplicatedStorage.Shared.Sfx)
local UiAssets = require(ReplicatedStorage.Shared.Config.UiAssets)

local UiKit = {}

-- GUI doc Bab 4.5: one table for every DisplayOrder. Controllers use these names, not raw numbers.
-- Panels still use 0 here until the Q-4 layer pass moves them to PANEL (40).
UiKit.LAYER = {
	WORLD = -1,
	ACTION = 10,
	HUD = 20,
	GUIDE = 30,
	PANEL = 40,
	COACH = 50,
	TOAST = 60,
	BANNER = 80,
	MODAL = 100,
	DIALOG = 120,
	FADE = 150,
	-- Added in Q-4 layer closure (Lampiran D #29): layers the GUI table does not name yet, each used by one file.
	WORLD_BACK = -2, -- GuideUI: under the world marks (WORLD -1), so the guide rings sit below land marks
	CUTSCENE = 110, -- T1Cutscene cover: above the HUD and the panels, below the dialog box (DIALOG 120)
	MENU = 200, -- start menu (GUI table "Menu awal 200+"): covers everything, including the HUD
	MENU_PANEL = 210, -- start-menu panel, above the start menu's own screen
	COVER = 250, -- loading / fade cover of the start menu, above the start menu panel
}

-- Every ScreenGui made by UiKit.panel, so other UI can ask "is a panel open?" (B-2 like button).
local panelGuis: { ScreenGui } = {}
-- GUI v2 bottom nav (K-175): HUD button name -> what that button does. Filled by UiKit.hudButton and UiKit.setNavAction.
local navActions: { [string]: () -> () } = {}
function UiKit.anyPanelOpen(): boolean
	for _, gui in panelGuis do
		if gui.Enabled then
			return true
		end
	end
	return false
end

-- Palette ------------------------------------------------------------------------------------
UiKit.BG = Color3.fromRGB(250, 240, 214) -- parchment: panels and chips
UiKit.ROW = Color3.fromRGB(255, 251, 240) -- list rows (cards)
UiKit.HEADER = Color3.fromRGB(96, 142, 62) -- sheet header band (leaf green)
UiKit.HEADER_DARK = Color3.fromRGB(62, 100, 38)
UiKit.FOOTER = Color3.fromRGB(240, 226, 190)
UiKit.TEXT = Color3.fromRGB(80, 52, 32) -- dark brown ink
UiKit.BUTTON = Color3.fromRGB(112, 160, 70) -- leaf green: the main action
UiKit.BUTTON_MUTED = Color3.fromRGB(206, 196, 176) -- tan: secondary / inactive
UiKit.BAMBOO = Color3.fromRGB(214, 164, 64)
UiKit.BAMBOO_DARK = Color3.fromRGB(150, 104, 40)
UiKit.TERRACOTTA = Color3.fromRGB(196, 100, 64)
UiKit.RED = Color3.fromRGB(200, 64, 52) -- "Batal" in every modal, and a total the player cannot afford
UiKit.RED_TEXT = Color3.fromRGB(196, 44, 36) -- red numbers on parchment
UiKit.CREAM = Color3.fromRGB(255, 248, 232)
UiKit.DARK = Color3.fromRGB(66, 46, 30) -- dark bamboo brown: floating menus, hints and tooltips (cream text on it)

UiKit.FONT = Enum.Font.FredokaOne -- headings, buttons, numbers
UiKit.FONT_BODY = Enum.Font.FredokaOne
UiKit.FONT_REGULAR = Enum.Font.BuilderSans -- descriptions: Regular weight, titles stay FONT

-- GUI doc 4.1 colours (UI-1): colours that were written inline before. Use these, not Color3.fromRGB, in controllers.
UiKit.GOLD = Color3.fromRGB(255, 226, 120) -- ring tutorial, highlight, ready to claim
UiKit.GOLD_DEEP = Color3.fromRGB(240, 196, 92) -- coin numbers
UiKit.SHADE = Color3.fromRGB(30, 20, 10) -- panel backdrop, shadows
UiKit.INK_DARK = Color3.fromRGB(48, 32, 20) -- text on light cream
UiKit.LOCKED = Color3.fromRGB(150, 150, 150) -- locked node / slot
UiKit.WATER = Color3.fromRGB(46, 104, 128) -- fishing and pond elements

-- GUI doc 4.2 text sizes (one font, FredokaOne). Sizes 9 and 11 are banned; 13, 15, 17, 19, 20, 22 map to the nearest token.
UiKit.TEXT_DISPLAY = 36 -- banner titles, big numbers
UiKit.TEXT_TITLE = 21 -- panel ribbon title
UiKit.TEXT_HEADING = 18 -- section titles, large card names
UiKit.TEXT_BODY = 16 -- list rows, buttons
UiKit.TEXT_SMALL = 14 -- dialog text, descriptions
UiKit.TEXT_CAPTION = 12 -- sub-text, small labels (the lower limit)

-- GUI doc 4.3 radii (px). R_ROUND is "full round": any value at least half the shape's side.
UiKit.R_SM = 8 -- chips, badges
UiKit.R_MD = 14 -- buttons, cards, grid cells
UiKit.R_LG = 20 -- flat panels, large boxes
UiKit.R_ROUND = 999 -- plates, avatars, nodes

-- GUI doc 4.4 touch targets (UI-1). Tiers, not one global size:
--   TOUCH_CTA 40: the single main action on a screen (Panen Semua, Tingkatkan, Ambil Semua)
--   TOUCH 32: the standard tier: buttons in rows and cards, Next, dialog choices, tabs, steppers
--   TOUCH_ROW 32: one tappable row (quest tracker row, list row tap area)
--   TOUCH_MIN 24: the floor for small links and close icons (never smaller)
--   TOUCH_HUD 50: HUD pills that were already 50 (dock text buttons, column items); GUI doc 4.4 keeps HUD buttons as they are
UiKit.TOUCH = 32
UiKit.TOUCH_CTA = 40
UiKit.TOUCH_ROW = 32
UiKit.TOUCH_MIN = 24
UiKit.TOUCH_HUD = 50
UiKit.ROW_HEIGHT = 54
UiKit.ROW_ALT = Color3.fromRGB(246, 236, 210) -- the second cream of the zebra (rows alternate ROW / ROW_ALT)
-- Category colours (docs/UIUX_Spec.md): each kind of thing has ONE colour, used as the card's left stripe and badges.
UiKit.CAT = {
	crop = Color3.fromRGB(96, 150, 70), -- plants, seeds
	fish = Color3.fromRGB(60, 140, 176), -- fish, water
	tool = Color3.fromRGB(196, 100, 60), -- rods, upgrades, bait
	decor = Color3.fromRGB(158, 92, 120), -- decor, blueprints
	gold = Color3.fromRGB(240, 196, 92), -- money
}

local PANEL = UiAssets.PANEL
local BUTTON = UiAssets.BUTTON
local RIBBON = UiAssets.RIBBON
local CARD = UiAssets.CARD
local CHIP = UiAssets.CHIP
local PLATE = UiAssets.PLATE
local CLOSE = UiAssets.CLOSE

local function corner(parent: Instance, radius: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

-- Icons ------------------------------------------------------------------------------------

function UiKit.iconId(key: string): string
	return UiAssets.ICONS[key] or ""
end

-- An icon as an ImageLabel (nil while its id is not uploaded).
-- A few sheet-cut icons carry a sliver of the neighbouring sprite on their right edge: show only the first N pixels.
local ICON_CROP: { [string]: number } = { tas = 230, hias = 230 }

-- The quest "!" badge picture (K-175): drawn over a text label that already holds the flat "!" pill. Empty id = the pill stays.
function UiKit.markPicture(label: GuiObject)
	local id = UiKit.iconId("seru")
	if id == "" then
		return
	end
	label.BackgroundTransparency = 1
	label.Text = ""
	local image = Instance.new("ImageLabel")
	image.Name = "Picture"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.ScaleType = Enum.ScaleType.Fit
	image.Image = id
	image.Parent = label
end

function UiKit.icon(parent: Instance, key: string, size: number): ImageLabel?
	local id = UiKit.iconId(key)
	if id == "" then
		return nil
	end
	local image = Instance.new("ImageLabel")
	image.Name = `Icon_{key}`
	image.BackgroundTransparency = 1
	image.Image = id
	image.Size = UDim2.fromOffset(size, size)
	image.ScaleType = Enum.ScaleType.Fit
	local crop = ICON_CROP[key]
	if crop then
		image.ImageRectOffset = Vector2.zero
		image.ImageRectSize = Vector2.new(crop, 256)
	end
	image.Parent = parent
	return image
end

-- Surfaces ---------------------------------------------------------------------------------

-- Runs `callback` once the image has LOADED. IsLoaded's changed-signal does not fire reliably (and images inside a
-- disabled ScreenGui do not load until it is shown), so poll lightly until the image is loaded or destroyed.
local cached: { [string]: boolean } = {} -- skin ids the preload below fetched successfully

local function whenLoaded(image: ImageLabel, callback: () -> ())
	-- A cached skin applies at once. Waiting for IsLoaded on every rebuild (panels re-render on each tap) made ALL the
	-- buttons flash their flat fallback for a moment whenever one of them was pressed.
	if image.IsLoaded or cached[image.Image] then
		callback()
		return
	end
	task.spawn(function()
		-- One frame at a time, not 0.2 s: a rebuilt button shows its flat fallback (green-edged, no words) until this
		-- returns, and 0.2 s of that was the flash on every tab tap.
		while image.Parent and not image.IsLoaded do
			task.wait()
		end
		if image.Parent then
			callback()
		end
	end)
end

-- Warm the cache so the skins are ready the moment a panel opens.
task.spawn(function()
	local warm = {}
	-- The v2 pictures too (K-175): a screen built from them shows at once instead of flashing its flat look first.
	local v2 = UiAssets.V2
	for _, id in { PANEL.image, BUTTON.image, RIBBON.image, CARD.image, CHIP.image, PLATE.image, CLOSE.image,
		v2.SHELL.image, v2.DETAIL.image, v2.CTA_TERRA.image, v2.CTA_GREEN.image, v2.CTA_CREAM.image, v2.TAB.image,
		v2.HUD_PLAYER_CARD.image, v2.HUD_CHIP.image, v2.HUD_ROUND.image, v2.HUD_ROUND_ACTIVE.image, v2.HUD_XP_TRACK.image,
		v2.HUD_BADGE_DOT.image, v2.HUD_QUEST_CARD.image, v2.HUD_QUEST_HEADER.image,
		v2.TAB_ACTIVE.image, v2.NAV.image, v2.ITEM_CELL.image, v2.LIST_CARD.image, v2.STAT_BOX.image, v2.CLOSE.image,
		UiAssets.ICONS.acara, UiAssets.ICONS.skill, UiAssets.ICONS.seru } do
		if id ~= "" then
			local image = Instance.new("ImageLabel")
			image.Image = id
			table.insert(warm, image)
		end
	end
	pcall(function()
		ContentProvider:PreloadAsync(warm)
	end)
	for _, image in warm do
		local ok, status = pcall(function()
			return ContentProvider:GetAssetFetchStatus(image.Image)
		end)
		if ok and status == Enum.AssetFetchStatus.Success then
			cached[image.Image] = true
		end
	end
end)

-- Puts a ForgeGUI image behind a GuiObject's content (ZIndex 0, 9-sliced unless `fit`). Returns nil while the asset id is
-- empty. `onLoaded` runs once the image really loaded: that is where the caller hides its flat fallback.
local function attachSkin(target: GuiObject, def: UiAssets.Skin, onLoaded: (() -> ())?, fit: boolean?): ImageLabel?
	if def.image == "" then
		return nil
	end
	local skin = Instance.new("ImageLabel")
	skin.Name = "Skin"
	skin.BackgroundTransparency = 1
	skin.Size = UDim2.fromScale(1, 1)
	skin.ZIndex = 0
	skin.Image = def.image
	if def.tint then
		skin.ImageColor3 = def.tint
	end
	if fit then
		skin.ScaleType = Enum.ScaleType.Fit
	else
		skin.ScaleType = Enum.ScaleType.Slice
		skin.SliceCenter = def.slice
		skin.SliceScale = def.sliceScale
	end
	skin.Parent = target
	if onLoaded then
		whenLoaded(skin, onLoaded)
	end
	return skin
end

-- Gives a Frame/TextButton the panel look: the bamboo frame image, or a parchment card with a bamboo border.
local function skinPanel(frame: GuiObject)
	-- Flat look first (parchment + bamboo border); the image goes on top and, once it has actually LOADED, replaces
	-- it. An image that is still in Roblox moderation or fails to load therefore never leaves an invisible panel.
	frame.BackgroundColor3 = UiKit.BG
	corner(frame, 16)
	local border = stroke(frame, UiKit.BAMBOO, 4)
	if PANEL.image ~= "" then
		local skin = Instance.new("ImageLabel")
		skin.Name = "Skin"
		skin.BackgroundTransparency = 1
		skin.Size = UDim2.fromScale(1, 1)
		skin.ZIndex = 0
		skin.Image = PANEL.image
		skin.ScaleType = Enum.ScaleType.Slice
		skin.SliceCenter = PANEL.slice
		skin.SliceScale = PANEL.sliceScale
		skin.Parent = frame
		whenLoaded(skin, function()
			frame.BackgroundTransparency = 1
			border.Enabled = false
			local round = frame:FindFirstChildOfClass("UICorner")
			if round then
				round:Destroy()
			end
		end)
	end
end

-- Maps a requested button color to a tint for the golden bamboo image (multiplied, so it can only darken).
local function imageTint(color: Color3): Color3
	if color == UiKit.BUTTON then
		return Color3.new(1, 1, 1)
	elseif color == UiKit.BUTTON_MUTED then
		return Color3.fromRGB(238, 230, 216) -- barely darker than the gold: it multiplies, so anything stronger turns brown
	elseif color == UiKit.TERRACOTTA then
		return Color3.fromRGB(255, 176, 150)
	elseif color == UiKit.RED then
		return Color3.fromRGB(255, 112, 100) -- multiplies the golden plank into a clear red
	end
	return Color3.new(1, 1, 1)
end

function UiKit.button(parent: Instance, name: string, text: string, color: Color3?): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.Font = UiKit.FONT
	button.TextSize = UiKit.TEXT_HEADING -- was 19: nearest token (GUI doc 4.2)
	button.AutoButtonColor = true
	button.Selectable = false -- no Roblox selection outline (the green frame) after a tap; this is a touch game
	button.Size = UDim2.fromOffset(120, UiKit.TOUCH)
	button.Parent = parent
	button.Activated:Connect(function()
		Sfx.play("ui_click", nil, 0.05) -- every UiKit button clicks (SoundBank role, muted by Atur > Efek suara)
	end)

	-- Flat look first; the bamboo image goes on top and takes over once it has LOADED (see skinPanel).
	-- Consumers keep changing BackgroundColor3 to show state, so the image tint mirrors it.
	local base = color or UiKit.BUTTON
	local flatText = if base == UiKit.BUTTON or base == UiKit.TERRACOTTA or base == UiKit.RED then UiKit.CREAM else Color3.fromRGB(120, 104, 80)
	button.BackgroundColor3 = base
	button.TextColor3 = flatText
	corner(button, 14)
	local border = stroke(button, Color3.fromRGB(base.R * 255 * 0.62, base.G * 255 * 0.62, base.B * 255 * 0.62), 2.5)
	local shade = Instance.new("UIGradient") -- light top, darker bottom: reads as a raised key
	shade.Rotation = 90
	shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 205))
	shade.Parent = button
	button.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	button.TextStrokeTransparency = if flatText == UiKit.CREAM then 0.75 else 1
	if BUTTON.image ~= "" then
		local skin = Instance.new("ImageLabel")
		skin.Name = "Skin"
		skin.BackgroundTransparency = 1
		skin.Size = UDim2.fromScale(1, 1)
		skin.ZIndex = 0
		skin.Image = BUTTON.image
		skin.ScaleType = Enum.ScaleType.Slice
		skin.SliceCenter = BUTTON.slice
		skin.SliceScale = BUTTON.sliceScale
		skin.ImageColor3 = imageTint(base)
		skin.Parent = button
		whenLoaded(skin, function()
			button.BackgroundTransparency = 1
			button.TextColor3 = UiKit.TEXT
			-- The button's own words stay hidden from now on: the Caption draws them. Its brightness is kept in the attribute
			-- "WantTT", so a later TextTransparency write (select, row) cannot leave a ghost copy of the text showing.
			button.TextStrokeTransparency = 1
			button:SetAttribute("WantTT", button.TextTransparency)
			button.TextTransparency = 1
			button.AutoButtonColor = false
			border.Enabled = false
			shade.Enabled = false
			-- The skin now covers the button's own text, so show it on an overlay label that mirrors the button.
			local overlay = Instance.new("TextLabel")
			overlay.Name = "Caption"
			overlay.BackgroundTransparency = 1
			overlay.Size = UDim2.fromScale(1, 1)
			overlay.ZIndex = 2
			-- Cream letters with a dark outline: readable on the golden plank AND on its darkened (inactive) tint.
			overlay.TextColor3 = UiKit.CREAM
			overlay.TextStrokeColor3 = Color3.fromRGB(70, 40, 14)
			overlay.TextStrokeTransparency = 0.1
			overlay.TextWrapped = true
			overlay.Parent = button
			local function mirror()
				overlay.Text = button.Text
				overlay.Font = button.Font
				overlay.TextSize = button.TextSize
					overlay.TextYAlignment = button.TextYAlignment
				-- Inactive buttons (TextTransparency 0.45, set by UiKit.row) stay readable, only a little dimmer.
				-- Dimmed buttons (inactive tab, disabled Kirim) use solid dark brown words, not faded cream: cream at 55 %
				-- on the muted plank read as a ghost. No outline on them. Active buttons keep cream words with the outline.
				local dimmed = (button:GetAttribute("WantTT") or 0) > 0
				overlay.TextTransparency = 0
				overlay.TextColor3 = if dimmed then Color3.fromRGB(92, 64, 34) else UiKit.CREAM
				overlay.TextStrokeTransparency = if dimmed then 1 else 0.1
			end
			mirror()
			for _, property in { "Text", "Font", "TextSize", "TextYAlignment" } do
				button:GetPropertyChangedSignal(property):Connect(mirror)
			end
			button:GetPropertyChangedSignal("TextTransparency"):Connect(function()
				if button.TextTransparency ~= 1 then
					button:SetAttribute("WantTT", button.TextTransparency)
					button.TextTransparency = 1
				end
				mirror()
			end)
		end)
		button:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			skin.ImageColor3 = imageTint(button.BackgroundColor3)
		end)
	end
	return button
end

-- Panels -----------------------------------------------------------------------------------

export type Panel = {
	gui: ScreenGui,
	title: TextLabel,
	list: ScrollingFrame,
	footer: Frame,
	footerLabel: TextLabel,
}

-- Removes a panel that is no longer needed (Quest Log closes this way): it is not kept as an invisible instance.
-- Bug 7: one central hide / restore for the rest of the GUI while a banner shows (BannerController). Counter-based: two
-- banners that overlap keep the GUI hidden until the LAST one ends. Only the ScreenGuis that were ON are turned off, and only
-- those are turned back on, so a GUI that was already off stays off. A GUI created during the hide is not touched.
local hideCount = 0
local hiddenByUs: { [ScreenGui]: boolean } = {}

function UiKit.hideOthers(keep: ScreenGui?)
	hideCount += 1
	if hideCount > 1 then
		return
	end
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	for _, child in playerGui:GetChildren() do
		if child:IsA("ScreenGui") and child ~= keep and child.Enabled then
			hiddenByUs[child] = true
			child.Enabled = false
		end
	end
end

function UiKit.restoreOthers()
	if hideCount == 0 then
		return
	end
	hideCount -= 1
	if hideCount > 0 then
		return
	end
	for gui in hiddenByUs do
		if gui.Parent and not gui.Enabled then
			gui.Enabled = true
		end
	end
	table.clear(hiddenByUs)
end

function UiKit.closePanel(gui: ScreenGui)
	for index, other in panelGuis do
		if other == gui then
			table.remove(panelGuis, index)
			break
		end
	end
	gui:Destroy()
end

function UiKit.panel(name: string, titleText: string, onClose: () -> ()): Panel
	local gui = Instance.new("ScreenGui")
	table.insert(panelGuis, gui)
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.DisplayOrder = UiKit.LAYER.PANEL -- above the HUD (20), below the coachmark, banner and dialog
	gui.Enabled = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- Dim backdrop: tapping outside the panel closes it (easy one-handed exit on phones).
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.BackgroundColor3 = Color3.fromRGB(30, 20, 10)
	backdrop.BackgroundTransparency = 0.4
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.Parent = gui
	-- Only the X button closes a panel: a tap on the dim area does nothing (it still blocks the world behind).

	-- The ForgeGUI bamboo frame (9-slice), centered, with the green title ribbon hung over its top edge and a round
	-- close badge on its top-right corner. Content insets leave room for the frame's ~34 px border.
	local frame = Instance.new("Frame")
	frame.Name = "Panel"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.new(0.88, 0, 0.86, 0)
	frame.Active = true -- swallow taps so they do not reach the backdrop
	frame.Parent = gui
	skinPanel(frame)

	local sizeLimit = Instance.new("UISizeConstraint")
	sizeLimit.MaxSize = Vector2.new(600, 400)
	sizeLimit.Parent = frame

	-- Title ribbon. Flat green pill until the ribbon image has loaded.
	local ribbon = Instance.new("Frame")
	ribbon.Name = "Ribbon"
	ribbon.AnchorPoint = Vector2.new(0.5, 0)
	ribbon.Position = UDim2.new(0.5, 0, 0, -12)
	ribbon.Size = UDim2.new(0.5, 0, 0, 44)
	ribbon.BackgroundColor3 = UiKit.HEADER
	ribbon.ZIndex = 2
	ribbon.Parent = frame
	corner(ribbon, 14)
	local ribbonStroke = stroke(ribbon, UiKit.HEADER_DARK, 3)
	local ribbonLimit = Instance.new("UISizeConstraint")
	ribbonLimit.MinSize = Vector2.new(190, 0)
	ribbonLimit.MaxSize = Vector2.new(320, 56)
	ribbonLimit.Parent = ribbon
	attachSkin(ribbon, RIBBON, function()
		ribbon.BackgroundTransparency = 1
		ribbonStroke.Enabled = false
		local round = ribbon:FindFirstChildOfClass("UICorner")
		if round then
			round:Destroy()
		end
	end)

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.fromScale(0.5, 0.5)
	title.Size = UDim2.new(1, -90, 1, -10)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextColor3 = UiKit.CREAM
	title.Font = UiKit.FONT
	title.TextSize = 21
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = titleText
	title.ZIndex = 3
	title.TextStrokeColor3 = UiKit.HEADER_DARK
	title.TextStrokeTransparency = 0.2
	title.Parent = ribbon

	-- Round close badge: the ForgeGUI close image once loaded, else the flat/bamboo button below it.
	local close = UiKit.button(frame, "Close", "X", UiKit.TERRACOTTA)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -6, 0, -10)
	close.Size = UDim2.fromOffset(44, 44)
	close.TextSize = 20
	close.ZIndex = 4
	close.Activated:Connect(onClose)
	local closeSkin = attachSkin(close, CLOSE, nil, true)
	if closeSkin then
		closeSkin.ZIndex = 5
		whenLoaded(closeSkin, function()
			-- Hide the flat button and its plank skin/caption: the badge image replaces them all.
			close.BackgroundTransparency = 1
			close.TextTransparency = 1
			for _, child in close:GetChildren() do
				if (child:IsA("ImageLabel") and child ~= closeSkin) or (child:IsA("TextLabel") and child.Name == "Caption") then
					(child :: GuiObject).Visible = false
				elseif child:IsA("UIStroke") or child:IsA("UIGradient") then
					(child :: any).Enabled = false
				end
			end
		end)
	end

	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(26, 40)
	list.Size = UDim2.new(1, -52, 1, -(40 + 22 + 38))
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 4
	list.ScrollBarImageColor3 = UiKit.BAMBOO_DARK
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ElasticBehavior = Enum.ElasticBehavior.Always
	list.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 14) -- Bug 8: the last row (Peti 5) clears the footer line when the list is scrolled to its end
	padding.PaddingRight = UDim.new(0, 6)
	padding.Parent = list
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 5)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	local footer = Instance.new("Frame")
	footer.Name = "Footer"
	footer.BackgroundTransparency = 1
	footer.AnchorPoint = Vector2.new(0, 1)
	footer.Position = UDim2.new(0, 28, 1, -20)
	footer.Size = UDim2.new(1, -56, 0, 34)
	footer.Parent = frame

	local footerLabel = Instance.new("TextLabel")
	footerLabel.Name = "Info"
	footerLabel.Text = "" -- (a new TextLabel says "Label": it showed in the corner of every panel)
	footerLabel.BackgroundTransparency = 1
	footerLabel.Size = UDim2.new(0.55, 0, 1, 0)
	footerLabel.TextXAlignment = Enum.TextXAlignment.Left
	footerLabel.TextColor3 = UiKit.TEXT
	footerLabel.Font = UiKit.FONT
	footerLabel.TextSize = 14
	footerLabel.TextWrapped = true
	footerLabel.Parent = footer

	-- Slide up from the bottom whenever the panel is shown.
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if gui.Enabled then
			frame.Position = UDim2.fromScale(0.5, 1.4)
			TweenService:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.52) }):Play()
		end
	end)

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return { gui = gui, title = title, list = list, footer = footer, footerLabel = footerLabel }
end

function UiKit.clear(list: ScrollingFrame)
	for _, child in list:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Section header: bold green text.
function UiKit.header(list: ScrollingFrame, text: string, order: number)
	local label = Instance.new("TextLabel")
	label.LayoutOrder = order
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 24)
	label.AutomaticSize = Enum.AutomaticSize.Y -- a long line wraps and grows instead of being cut off
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = UiKit.HEADER_DARK
	label.Font = UiKit.FONT
	label.TextSize = 16
	label.TextWrapped = true
	label.Text = text
	label.Parent = list
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.Parent = label
end

-- A row card: two-line text on the left and an optional action button on the right.
-- enabled = false greys the button out and ignores taps.
-- extraText / onExtra add a second button to the left of the main one (e.g. "Tawar" next to "Jual").
function UiKit.row(list: ScrollingFrame, order: number, text: string, subText: string?, buttonText: string?, enabled: boolean?, onClick: (() -> ())?, extraText: string?, onExtra: (() -> ())?, accent: Color3?): Frame
	local row = Instance.new("Frame")
	row.LayoutOrder = order
	row.BackgroundColor3 = UiKit.ROW
	row.BorderSizePixel = 0
	row.Size = UDim2.new(1, 0, 0, UiKit.ROW_HEIGHT)
	row.Parent = list
	corner(row, UiKit.R_MD)
	local rowEdge = stroke(row, Color3.fromRGB(222, 200, 154), 2)
	attachSkin(row, UiAssets.V2.LIST_CARD, function()
		row.BackgroundTransparency = 1
		rowEdge.Enabled = false
	end)
	local rowStripe = Instance.new("Frame")
	rowStripe.Name = "Stripe"
	rowStripe.BackgroundColor3 = accent or UiKit.BAMBOO
	rowStripe.BorderSizePixel = 0
	rowStripe.Position = UDim2.fromOffset(6, 5)
	rowStripe.Size = UDim2.new(0, 11, 1, -10)
	rowStripe.ZIndex = 2
	rowStripe.Parent = row
	corner(rowStripe, 5)

	local hasButton = buttonText ~= nil
	local textInset = (if hasButton then 108 else 24) + (if extraText then 84 else 0)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(32, if subText then 7 else 0)
	label.Size = UDim2.new(1, -textInset - 16, 0, if subText then 22 else UiKit.ROW_HEIGHT)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = if subText then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center
	label.TextColor3 = UiKit.TEXT
	label.Font = UiKit.FONT
	label.TextSize = 16
	label.TextWrapped = false
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = text
	label.Parent = row

	if subText then
		local sub = label:Clone()
		sub.Position = UDim2.fromOffset(32, 30)
		sub.Size = UDim2.new(1, -textInset - 16, 0, 18)
		sub.Font = UiKit.FONT_BODY
		sub.TextSize = 12
		sub.TextColor3 = Color3.fromRGB(128, 100, 66)
		sub.Text = subText
		sub.Parent = row
	end

	if buttonText then
		local isEnabled = enabled ~= false
		-- v2 pill: green while it can be tapped, faded cream when it cannot (readable, just quiet).
		local action = UiKit.cta(row, "Action", buttonText, if isEnabled then "green" else "cream")
		local button = action.button
		button.AnchorPoint = Vector2.new(1, 0.5)
		button.Position = UDim2.new(1, -8, 0.5, 0)
		button.Size = UDim2.fromOffset(88, 36)
		action.setEnabled(isEnabled)
		if onClick then
			button.Activated:Connect(function()
				if isEnabled then
					onClick()
				end
			end)
		end
	end
	if extraText then
		local other = UiKit.cta(row, "Extra", extraText, "terra")
		local extra = other.button
		extra.AnchorPoint = Vector2.new(1, 0.5)
		extra.Position = UDim2.new(1, -104, 0.5, 0)
		extra.Size = UDim2.fromOffset(76, 36)
		if onExtra then
			extra.Activated:Connect(onExtra)
		end
	end
	return row
end

-- The coloured stripe on a card's left edge (the card's category, see UiKit.CAT).
function UiKit.accentStripe(card: GuiObject, color: Color3)
	local stripe = Instance.new("Frame")
	stripe.Name = "Accent"
	stripe.BackgroundColor3 = color
	stripe.BorderSizePixel = 0
	stripe.AnchorPoint = Vector2.new(0, 0.5)
	stripe.Position = UDim2.new(0, 5, 0.5, 0)
	stripe.Size = UDim2.new(0, 5, 1, -14)
	stripe.ZIndex = 2
	stripe.Parent = card
	corner(stripe, 3)
end

-- Price: a small dark pill with the coin and the amount in gold (the same look as the HUD's Koin). Red when it cannot be paid.
function UiKit.priceChip(parent: Instance, amountText: string, red: boolean?): Frame
	local chip = Instance.new("Frame")
	chip.Name = "PriceChip"
	chip.BackgroundColor3 = UiKit.DARK
	chip.Size = UDim2.fromOffset(0, 24)
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Parent = parent
	corner(chip, 12)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, 3)
	layout.Parent = chip
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 7), UDim.new(0, 8)
	pad.Parent = chip
	local coin = UiKit.icon(chip, "koin", 16)
	if coin then
		coin.LayoutOrder = 1
	end
	local label = Instance.new("TextLabel")
	label.LayoutOrder = 2
	label.BackgroundTransparency = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromOffset(0, 24)
	label.Font = UiKit.FONT
	label.TextSize = 14
	label.TextColor3 = if red then Color3.fromRGB(255, 130, 116) else UiKit.CAT.gold
	label.Text = amountText
	label.Parent = chip
	return chip
end

-- On/off switch (GUI v2): leaf green with "ON" and the knob on the right, tan with "OFF" and the knob on the left. The knob is a
-- cream disc with a bamboo ring. 66 x 34 px (a finger-sized target). Tapping flips it and runs onToggle(newValue).
local SWITCH_W, SWITCH_H, KNOB = 66, 34, 26
function UiKit.switch(parent: Instance, on: boolean, onToggle: (value: boolean) -> ()): TextButton
	local track = Instance.new("TextButton")
	track.Name = "Switch"
	track.Text = ""
	track.AutoButtonColor = false
	track.Selectable = false
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.Position = UDim2.new(1, -10, 0.5, 0)
	track.Size = UDim2.fromOffset(SWITCH_W, SWITCH_H)
	track.Parent = parent
	corner(track, SWITCH_H / 2)
	local edge = stroke(track, UiKit.HEADER_DARK, 2)
	local word = Instance.new("TextLabel")
	word.Name = "State"
	word.BackgroundTransparency = 1
	word.Font = UiKit.FONT
	word.TextSize = UiKit.TEXT_CAPTION
	word.Size = UDim2.new(1, -KNOB - 12, 1, 0)
	word.Parent = track
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Size = UDim2.fromOffset(KNOB, KNOB)
	knob.BackgroundColor3 = UiKit.CREAM
	knob.ZIndex = 2
	knob.Parent = track
	corner(knob, KNOB / 2)
	stroke(knob, UiKit.BAMBOO, 2)
	local function paint(animate: boolean)
		track.BackgroundColor3 = if on then UiKit.LEAF else Color3.fromRGB(206, 192, 164)
		edge.Color = if on then UiKit.HEADER_DARK else Color3.fromRGB(150, 128, 96)
		word.Text = if on then "ON" else "OFF"
		word.TextColor3 = if on then UiKit.CREAM else UiKit.TEXT
		word.Position = if on then UDim2.fromOffset(8, 0) else UDim2.fromOffset(KNOB + 4, 0)
		local goal = if on then UDim2.new(1, -KNOB - 4, 0.5, 0) else UDim2.new(0, 4, 0.5, 0)
		if animate then
			TweenService:Create(knob, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = goal }):Play()
		else
			knob.Position = goal
		end
	end
	paint(false)
	track.Activated:Connect(function()
		on = not on
		paint(true)
		onToggle(on)
	end)
	return track
end

export type Slider = { frame: CanvasGroup, setEnabled: (enabled: boolean) -> () }

-- Volume slider (GUI v2): a groove with a leaf-green fill, the round knob, and the value as a percent on the right. The row it
-- sits in gives the width. `onChange` runs while dragging, `onCommit` once when the finger / mouse is let go. setEnabled(false)
-- fades it and ignores input (a switch that is OFF turns its slider off).
function UiKit.slider(parent: Instance, value: number, onChange: (number) -> (), onCommit: (number) -> ()): Slider
	local holder = Instance.new("CanvasGroup")
	holder.Name = "Slider"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(0.5, 0, 0, 44)
	holder.Parent = parent
	local percent = Instance.new("TextLabel")
	percent.Name = "Percent"
	percent.BackgroundTransparency = 1
	percent.AnchorPoint = Vector2.new(1, 0.5)
	percent.Position = UDim2.fromScale(1, 0.5)
	percent.Size = UDim2.fromOffset(44, 24)
	percent.Font = UiKit.FONT
	percent.TextSize = UiKit.TEXT_SMALL
	percent.TextColor3 = UiKit.INK_DARK
	percent.TextXAlignment = Enum.TextXAlignment.Right
	percent.Parent = holder
	-- The groove keeps 16 px free on both ends so the knob never leaves the holder (a CanvasGroup clips).
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, 16, 0.5, 0)
	track.Size = UDim2.new(1, -44 - 8 - 32, 0, 14)
	track.BackgroundColor3 = Color3.fromRGB(214, 196, 160)
	track.Parent = holder
	corner(track, 7)
	local groove = attachSkin(track, UiAssets.V2.PROGRESS_TRACK, function()
		track.BackgroundTransparency = 1
	end)
	if groove then
		groove.ZIndex = 1
	end
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BackgroundColor3 = UiKit.LEAF
	fill.BorderSizePixel = 0
	fill.ZIndex = 2
	fill.Parent = track
	corner(fill, 7)
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(28, 28)
	knob.BackgroundColor3 = UiKit.CREAM
	knob.ZIndex = 4
	knob.Parent = track
	corner(knob, 14)
	local ring = stroke(knob, UiKit.BAMBOO, 2.5)
	local knobPicture = attachSkin(knob, UiAssets.V2.KNOB :: any, function()
		knob.BackgroundTransparency = 1
		ring.Enabled = false
	end, true)
	if knobPicture then
		knobPicture.ZIndex = 5
	end
	local hit = Instance.new("TextButton") -- a 44 px tall touch target along the whole groove
	hit.Name = "Hit"
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.BackgroundTransparency = 1
	hit.AnchorPoint = Vector2.new(0, 0.5)
	hit.Position = UDim2.new(0, 0, 0.5, 0)
	hit.Size = UDim2.new(1, 0, 0, 44)
	hit.ZIndex = 6
	hit.Parent = track
	local current = math.clamp(value, 0, 1)
	local function show()
		fill.Size = UDim2.fromScale(current, 1)
		knob.Position = UDim2.fromScale(current, 0.5)
		percent.Text = `{math.floor(current * 100 + 0.5)}%`
	end
	show()
	local dragging = false
	local function setFrom(x: number)
		current = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		show()
		onChange(current)
	end
	hit.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFrom(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFrom(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			onCommit(current)
		end
	end)
	local function setEnabled(enabled: boolean)
		holder.GroupTransparency = if enabled then 0 else 0.55
		hit.Active = enabled
		hit.Visible = enabled
		if not enabled then
			dragging = false
		end
	end
	return { frame = holder, setEnabled = setEnabled }
end

-- A grid of cells inside a panel list (the bag, the collection): `columns` cells per row, each cell `cellHeight` tall.
function UiKit.grid(list: ScrollingFrame, order: number, columns: number, cellHeight: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = "Grid"
	frame.LayoutOrder = order
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = list
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(1 / columns, -6, 0, cellHeight)
	layout.CellPadding = UDim2.fromOffset(6, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	return frame
end

export type Cell = {
	name: string,
	sub: string?, -- small line under the name
	badge: string?, -- count in the top-right corner ("x3")
	accent: Color3?,
	cropId: string?, -- show this crop's 3D model as the picture
	thumbKey: string?, -- K-122: the item id; when set, the picture resolves THUMBS > icon > model > initial (UiKit.itemPicture)
	icon: string?, -- else this icon key
	price: string?, -- shown as a price chip
	onClick: (() -> ())?,
}

-- One grid cell: coloured top edge, picture, name, count badge, optional price chip.
function UiKit.cell(grid: Instance, order: number, def: Cell): TextButton
	local cell = Instance.new("TextButton")
	cell.Name = "Cell"
	cell.LayoutOrder = order
	cell.Text = ""
	cell.AutoButtonColor = false
	cell.BackgroundColor3 = if order % 2 == 0 then UiKit.ROW_ALT else UiKit.ROW
	cell.Parent = grid
	corner(cell, 10)
	stroke(cell, Color3.fromRGB(222, 200, 154), 1.5)
	local top = Instance.new("Frame")
	top.Name = "Accent"
	top.BackgroundColor3 = def.accent or UiKit.BAMBOO
	top.BorderSizePixel = 0
	top.Position = UDim2.fromOffset(8, 0)
	top.Size = UDim2.new(1, -16, 0, 4)
	top.Parent = cell
	corner(top, 2)

	local picture = Instance.new("Frame")
	picture.Name = "Picture"
	picture.BackgroundTransparency = 1
	picture.AnchorPoint = Vector2.new(0.5, 0)
	picture.Position = UDim2.new(0.5, 0, 0, 7)
	picture.Size = UDim2.fromOffset(46, 46)
	picture.Parent = cell
	if def.thumbKey then
		-- K-122: bag cells resolve their picture by item id (THUMBS, icon, model, initial; GUI 4.12).
		UiKit.itemPicture(picture, def.thumbKey, def.icon, def.cropId, def.name)
	elseif not (def.cropId and UiKit.modelView(picture, def.cropId)) then
		local icon = UiKit.icon(picture, def.icon or "bibit", 40)
		if icon then
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
		end
	end

	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Position = UDim2.fromOffset(4, 54)
	name.Size = UDim2.new(1, -8, 0, 16)
	name.Font = UiKit.FONT
	name.TextSize = 13
	name.TextColor3 = UiKit.TEXT
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.Text = def.name
	name.Parent = cell

	if def.badge then
		local badge = Instance.new("TextLabel")
		badge.Name = "Badge"
		badge.AnchorPoint = Vector2.new(1, 0)
		badge.Position = UDim2.new(1, -5, 0, 8)
		badge.Size = UDim2.fromOffset(0, 18)
		badge.AutomaticSize = Enum.AutomaticSize.X
		badge.BackgroundColor3 = def.accent or UiKit.BAMBOO
		badge.Font = UiKit.FONT
		badge.TextSize = 12
		badge.TextColor3 = UiKit.CREAM
		badge.Text = def.badge
		badge.ZIndex = 3
		badge.Parent = cell
		corner(badge, 9)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6)
		pad.Parent = badge
	end
	if def.price then
		local chip = UiKit.priceChip(cell, def.price)
		chip.AnchorPoint = Vector2.new(0.5, 1)
		chip.Position = UDim2.new(0.5, 0, 1, -4)
	elseif def.sub then
		local sub = name:Clone()
		sub.Position = UDim2.fromOffset(4, 70)
		sub.Size = UDim2.new(1, -8, 0, 14)
		sub.Font = UiKit.FONT_BODY
		sub.TextSize = 11
		sub.TextColor3 = Color3.fromRGB(128, 100, 66)
		sub.Text = def.sub
		sub.Parent = cell
	end
	if def.onClick then
		cell.Activated:Connect(def.onClick)
	end
	return cell
end

-- A crop's own 3D model in a ViewportFrame (ReplicatedStorage.CropModels.<id>, the same model that grows on the bed). Returns
-- false when there is no such model.
function UiKit.modelView(parent: Instance, cropId: string): boolean
	local models = ReplicatedStorage:FindFirstChild("CropModels")
	local template = models and models:FindFirstChild(cropId)
	if not template or not template:IsA("Model") then
		return false
	end
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Model"
	viewport.BackgroundTransparency = 1
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.Ambient = Color3.fromRGB(176, 172, 160)
	viewport.LightColor = Color3.fromRGB(255, 244, 222)
	viewport.LightDirection = Vector3.new(-0.6, -1.2, -0.7)
	viewport.Parent = parent
	local model = template:Clone()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
		end
	end
	model.Parent = viewport
	local boxCFrame, boxSize = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	viewport.CurrentCamera = camera
	camera.Parent = viewport
	local distance = (boxSize.Magnitude / 2) / math.tan(math.rad(15)) * 1.02
	camera.CFrame = CFrame.lookAt(boxCFrame.Position + Vector3.new(0.42, 0.3, 1).Unit * distance, boxCFrame.Position)
	return true
end

-- K-122 (GUI 4.12): the picture of one item in a bag cell or a flying token. Order: the item's own picture
-- (UiAssets.THUMBS[key]), else the category icon (UiAssets.ICONS[icon]), else the item's 3D model (cropId), else the
-- first letter of its name (last resort only). Fills `parent`; the icon is `iconSize` px and centred.
function UiKit.itemPicture(parent: Instance, key: string, icon: string?, cropId: string?, name: string, iconSize: number?)
	local real = UiAssets.THUMBS[key]
	if real and real ~= "" then
		local image = Instance.new("ImageLabel")
		image.Name = "Picture"
		image.BackgroundTransparency = 1
		image.Size = UDim2.fromScale(1, 1)
		image.ScaleType = Enum.ScaleType.Fit
		image.Image = real
		image.Parent = parent
		return
	end
	local picture = if icon then UiKit.icon(parent, icon, iconSize or 40) else nil
	if picture then
		picture.AnchorPoint = Vector2.new(0.5, 0.5)
		picture.Position = UDim2.fromScale(0.5, 0.5)
		return
	end
	if cropId and UiKit.modelView(parent, cropId) then
		return
	end
	local letter = Instance.new("TextLabel")
	letter.Name = "Initial"
	letter.BackgroundTransparency = 1
	letter.Size = UDim2.fromScale(1, 1)
	letter.Font = UiKit.FONT
	letter.TextSize = 16
	letter.TextColor3 = UiKit.TEXT
	letter.Text = name:match(utf8.charpattern) or "?"
	letter.Parent = parent
end

-- Tabs, number picker, item picture, trade row, confirm modal --------------------------------------

-- Greys a button out (or brings it back). Works before and after its image skin has loaded.
local function setButtonEnabled(button: TextButton, enabled: boolean)
	button.BackgroundColor3 = if enabled then UiKit.BUTTON else UiKit.BUTTON_MUTED
	button.AutoButtonColor = enabled and BUTTON.image == ""
	button.TextTransparency = if enabled then 0 else 0.45
	local plank = button:FindFirstChild("Skin")
	if plank and plank:IsA("ImageLabel") then
		plank.ImageTransparency = if enabled then 0 else 0.45
	end
	local shade = button:FindFirstChildOfClass("UIGradient")
	if shade then
		shade.Enabled = enabled
	end
end

export type Tabs = { frame: Frame, buttons: { [string]: TextButton }, select: (id: string) -> () }

-- A row of tab buttons filling the width. The selected tab is green, the others tan. `onSelect(id)` runs on a tap.
function UiKit.tabs(parent: Instance, defs: { { id: string, text: string } }, selected: string, onSelect: (id: string) -> ()): Tabs
	local frame = Instance.new("Frame")
	frame.Name = "Tabs"
	frame.BackgroundTransparency = 1
	-- Bug 8: the tab row needs a height. Without one the tab buttons (scaled to the frame) collapsed to a few pixels, and their
	-- text showed as a tiny unreadable line above the section title (Acara, Hadiah). 32 px = the standard touch tier.
	frame.Size = UDim2.new(1, 0, 0, UiKit.TOUCH)
	frame.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame

	local buttons: { [string]: TextButton } = {}
	-- The chosen tab is the bright plank; the others are clearly darker and dimmer (the plain muted tint is too close to tell).
	local function select(id: string)
		for tabId, button in buttons do
			local on = tabId == id
			button.BackgroundColor3 = if on then UiKit.BUTTON else UiKit.BUTTON_MUTED
			local plank = button:FindFirstChild("Skin")
			if plank and plank:IsA("ImageLabel") then
				plank.ImageColor3 = if on then Color3.new(1, 1, 1) else Color3.fromRGB(168, 150, 120)
			end
			button.TextTransparency = if on then 0 else 0.25
		end
	end
	for order, def in defs do
		local button = UiKit.button(frame, `Tab_{def.id}`, def.text, if def.id == selected then UiKit.BUTTON else UiKit.BUTTON_MUTED)
		button.LayoutOrder = order
		button.Size = UDim2.new(1 / #defs, -8 * (#defs - 1) / #defs, 1, 0)
		button.TextSize = UiKit.TEXT_BODY
		button.Activated:Connect(function()
			select(def.id)
			onSelect(def.id)
		end)
		buttons[def.id] = button
	end
	select(selected)
	return { frame = frame, buttons = buttons, select = select }
end

-- Number picker: [ - ] 3 [ + ]. Holding a button repeats. `onChange(n)` runs after every change; the picker keeps its own
-- value, so a caller only has to update what depends on it (a total), not rebuild the panel.
function UiKit.stepper(parent: Instance, value: number, minValue: number, maxValue: number, onChange: (n: number) -> ()): Frame
	local frame = Instance.new("Frame")
	frame.Name = "Stepper"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(92, 32)
	frame.Parent = parent

	local current = math.clamp(value, minValue, maxValue)
	local label = Instance.new("TextLabel")
	label.Name = "Value"
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.new(1, -64, 1, 0)
	label.TextColor3 = UiKit.TEXT
	label.Font = UiKit.FONT
	label.TextSize = 16
	label.Text = tostring(current)
	label.Parent = frame

	local function set(n: number)
		n = math.clamp(n, minValue, maxValue)
		if n ~= current then
			current = n
			label.Text = tostring(n)
			onChange(n)
		end
	end

	local function make(name: string, text: string, delta: number, anchorX: number)
		local button = UiKit.button(frame, name, text, UiKit.BUTTON_MUTED)
		button.AnchorPoint = Vector2.new(anchorX, 0.5)
		button.Position = UDim2.new(anchorX, 0, 0.5, 0)
		button.Size = UDim2.fromOffset(32, 32)
		button.TextSize = 20
		local token = 0
		button.MouseButton1Down:Connect(function()
			token += 1
			local mine = token
			set(current + delta)
			task.spawn(function()
				task.wait(0.4)
				while token == mine and frame.Parent do
					set(current + delta)
					task.wait(0.07)
				end
			end)
		end)
		local function release()
			token += 1
		end
		button.MouseButton1Up:Connect(release)
		button.MouseLeave:Connect(release)
	end
	make("Minus", "-", -1, 0)
	make("Plus", "+", 1, 1)
	return frame
end

-- Item picture slot: the card frame with a transparent picture inside. The picture is UiAssets.THUMBS[key] once the model's
-- image exists; until then a dimmed icon (`placeholderIcon`, an icon key) stands in, so the layout never changes later.
function UiKit.thumb(parent: Instance, size: number, thumbKey: string?, placeholderIcon: string?): Frame
	local slot = Instance.new("Frame")
	slot.Name = "Thumb"
	slot.BackgroundColor3 = Color3.fromRGB(240, 226, 190)
	slot.Size = UDim2.fromOffset(size, size)
	slot.Parent = parent
	corner(slot, 10)
	stroke(slot, Color3.fromRGB(214, 190, 140), 1.5)

	local picture = Instance.new("Frame")
	picture.Name = "Picture"
	picture.BackgroundTransparency = 1
	picture.AnchorPoint = Vector2.new(0.5, 0.5)
	picture.Position = UDim2.fromScale(0.5, 0.5)
	picture.Size = UDim2.new(1, -6, 1, -6)
	picture.ZIndex = 2
	picture.Parent = slot
	-- A harvested crop (key "kangkung") or its seed ("seed_kangkung") shows the crop's own 3D model; else the picture / an icon.
	local cropId = if thumbKey then thumbKey:gsub("^seed_", "") else nil
	if cropId and UiKit.modelView(picture, cropId) then
		return slot
	end
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.ScaleType = Enum.ScaleType.Fit
	local real = if thumbKey then UiAssets.THUMBS[thumbKey] else nil
	if real and real ~= "" then
		image.Image = real
	else
		image.Image = UiKit.iconId(placeholderIcon or "")
	end
	image.Parent = picture
	return slot
end

export type TradeRow = {
	name: string,
	sub: string?,
	thumbKey: string?,
	placeholderIcon: string?,
	unitPrice: number?, -- Koin for ONE unit; nil = no price shown (e.g. "Pakai" a rod you own)
	maxQty: number, -- 0 = nothing to pick, the row is inactive
	pickQty: boolean, -- show the number picker
	qty: number?, -- starting quantity (kept by the caller across rebuilds)
	money: number?, -- the player's Koin: a total above it turns red and blocks the button (buying). nil = selling
	actionText: string,
	disabledText: string?, -- shown on the button when maxQty is 0 (e.g. "Lv 3", "Kuota habis")
	onQty: ((n: number) -> ())?,
	onAction: (qty: number) -> (),
	accent: Color3?, -- the category stripe (UiKit.CAT)
}

-- One shop row: picture slot, name + detail, number picker, total, action button. The total is red when the player cannot
-- pay it. Picking a number only updates the row's own total and button (no rebuild, so holding + keeps repeating).
function UiKit.tradeRow(list: ScrollingFrame, order: number, def: TradeRow): Frame
	local row = Instance.new("Frame")
	row.Name = "TradeRow"
	row.LayoutOrder = order
	row.BackgroundColor3 = UiKit.ROW
	row.Size = UDim2.new(1, 0, 0, 62)
	row.Parent = list
	-- The same warm card as the list cards: paper picture, bamboo edge, and a colour stripe that covers the picture's pale block.
	corner(row, UiKit.R_MD)
	local rowEdge = stroke(row, Color3.fromRGB(222, 200, 154), 2)
	attachSkin(row, UiAssets.V2.LIST_CARD, function()
		row.BackgroundTransparency = 1
		rowEdge.Enabled = false
	end)
	local rowStripe = Instance.new("Frame")
	rowStripe.Name = "Stripe"
	rowStripe.BackgroundColor3 = def.accent or UiKit.BAMBOO
	rowStripe.BorderSizePixel = 0
	rowStripe.Position = UDim2.fromOffset(6, 5)
	rowStripe.Size = UDim2.new(0, 11, 1, -10)
	rowStripe.ZIndex = 2
	rowStripe.Parent = row
	corner(rowStripe, 5)

	local thumb = UiKit.thumb(row, 46, def.thumbKey, def.placeholderIcon)
	thumb.AnchorPoint = Vector2.new(0, 0.5)
	thumb.Position = UDim2.new(0, 28, 0.5, 0)
	thumb.ZIndex = 2

	-- Columns, right to left: action button | price chip | stepper. Name + detail take the rest.
	local RIGHT = 8 + 76 + 6 + 74 + 6 + (if def.pickQty and def.maxQty > 1 then 92 + 6 else 0)
	local label = Instance.new("TextLabel")
	label.Name = "Name"
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(86, 9)
	label.Size = UDim2.new(1, -86 - RIGHT, 0, 20)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextColor3 = UiKit.TEXT
	label.Font = UiKit.FONT
	label.TextSize = 15
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = def.name
	label.ZIndex = 2
	label.Parent = row
	if def.sub then
		local sub = label:Clone()
		sub.Name = "Sub"
		sub.Position = UDim2.fromOffset(86, 32)
		sub.Size = UDim2.new(1, -86 - RIGHT, 0, 22)
		sub.Font = UiKit.FONT_REGULAR
		sub.TextSize = 12
		sub.TextWrapped = true
		sub.TextColor3 = Color3.fromRGB(110, 82, 50)
		sub.Text = def.sub
		sub.Parent = row
	end

	local active = def.maxQty >= 1
	local qty = math.clamp(def.qty or 1, 1, math.max(def.maxQty, 1))

	local action = UiKit.button(row, "Action", if active then def.actionText else (def.disabledText or def.actionText), UiKit.BUTTON)
	action.AnchorPoint = Vector2.new(1, 0.5)
	action.Position = UDim2.new(1, -8, 0.5, 0)
	action.Size = UDim2.fromOffset(76, 36)
	action.TextSize = if not active and #(def.disabledText or "") > 6 then 11 else 15 -- "Kuota habis" must fit the button
	action.TextWrapped = true

	local priceHolder = Instance.new("Frame")
	priceHolder.Name = "Total"
	priceHolder.BackgroundTransparency = 1
	priceHolder.AnchorPoint = Vector2.new(1, 0.5)
	priceHolder.Position = UDim2.new(1, -8 - 76 - 6, 0.5, 0)
	priceHolder.Size = UDim2.fromOffset(74, 26)
	priceHolder.Parent = row

	local function refresh()
		local sum = if def.unitPrice then def.unitPrice * qty else nil
		local short = sum ~= nil and def.money ~= nil and sum > def.money
		priceHolder:ClearAllChildren()
		if sum and (active or def.money ~= nil) then -- selling: no total on a row you cannot sell from
			local chip = UiKit.priceChip(priceHolder, Locale.formatNumber(sum), short)
			chip.AnchorPoint = Vector2.new(1, 0.5)
			chip.Position = UDim2.fromScale(1, 0.5)
		end
		setButtonEnabled(action, active and not short)
	end
	refresh()

	if active and def.pickQty and def.maxQty > 1 then
		local stepper = UiKit.stepper(row, qty, 1, def.maxQty, function(n)
			qty = n
			refresh()
			if def.onQty then
				def.onQty(n)
			end
		end)
		stepper.AnchorPoint = Vector2.new(1, 0.5)
		stepper.Position = UDim2.new(1, -8 - 76 - 6 - 74 - 6, 0.5, 0)
	end

	action.Activated:Connect(function()
		local sum = if def.unitPrice then def.unitPrice * qty else 0
		if active and not (def.money ~= nil and sum > def.money) then
			def.onAction(qty)
		end
	end)
	return row
end

-- Confirm modal (the ONE modal look for the whole game): dim backdrop, a bamboo panel, title, text, an optional total and two
-- buttons: Batal on the LEFT (red), Setuju on the RIGHT (green). Tapping outside the panel is Batal.
export type Confirm = {
	title: string,
	body: string?,
	totalText: string?, -- e.g. "1.500 Koin"
	totalRed: boolean?, -- the player cannot pay it
	confirmText: string?, -- default "Setuju"
	cancelText: string?, -- default "Batal" (left, red; the tutorial welcome uses "Lewati")
	confirmColor: Color3?, -- the right button's colour (default gold); the tutorial welcome uses solid green "Mulai"
	cancelMuted: boolean?, -- true = the left button is the secondary one: outlined, grey, smaller (tutorial "Lewati")
	canConfirm: boolean?, -- false greys Setuju out
	onConfirm: () -> (),
	onCancel: (() -> ())?,
	noCancel: boolean?, -- true = only the confirm button; a tap outside does nothing (the tutorial welcome uses it: no Lewati)
}

local confirmGui: ScreenGui? = nil
local confirmLimit: UISizeConstraint? = nil -- the box stays within 86% x 86% of the screen (UIUX_Spec)
local confirmParts: { title: TextLabel, body: TextLabel, totalRow: Frame, totalValue: TextLabel, no: TextButton, yes: TextButton }? = nil
local confirmCurrent: Confirm? = nil

function UiKit.closeConfirm()
	confirmCurrent = nil
	if confirmGui then
		confirmGui.Enabled = false
	end
end

local function buildConfirm()
	local gui = Instance.new("ScreenGui")
	gui.Name = "ConfirmModal"
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = UiKit.LAYER.MODAL -- above every panel
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local function cancel()
		local current = confirmCurrent
		if current and current.noCancel then
			return -- the modal only closes through its confirm button
		end
		UiKit.closeConfirm()
		if current and current.onCancel then
			current.onCancel()
		end
	end

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.BackgroundColor3 = Color3.fromRGB(30, 20, 10)
	backdrop.BackgroundTransparency = 0.45
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.Parent = gui
	-- Only the Batal / Setuju buttons answer a confirm: a tap outside does nothing.

	local box = Instance.new("Frame")
	box.Name = "Box"
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(400, 0)
	box.AutomaticSize = Enum.AutomaticSize.Y
	box.Active = true -- taps on the box must not reach the backdrop
	box.Parent = gui
	skinPanel(box)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(460, 480)
	limit.Parent = box
	confirmLimit = limit

	-- The content sits in its own frame: the panel skin is a child of `box`, and a layout on `box` itself would line the
	-- skin up like one more row.
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Size = UDim2.new(1, 0, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.ZIndex = 2
	content.Parent = box
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 42), UDim.new(0, 40)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 44), UDim.new(0, 44)
	pad.Parent = content
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = content

	local function text(name: string, order: number, font: Enum.Font, size: number, color: Color3): TextLabel
		local label = Instance.new("TextLabel")
		label.Name = name
		label.LayoutOrder = order
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.TextWrapped = true
		label.TextColor3 = color
		label.Font = font
		label.TextSize = size
		label.Parent = content
		return label
	end
	local title = text("Title", 1, UiKit.FONT, 26, UiKit.TEXT)
	local body = text("Body", 2, UiKit.FONT_BODY, 16, UiKit.TEXT)

	local totalRow = Instance.new("Frame")
	totalRow.Name = "TotalRow"
	totalRow.LayoutOrder = 3
	totalRow.BackgroundTransparency = 1
	totalRow.Size = UDim2.new(1, 0, 0, 38)
	totalRow.Parent = content
	local totalLabel = Instance.new("TextLabel")
	totalLabel.BackgroundTransparency = 1
	totalLabel.Size = UDim2.fromScale(0.4, 1)
	totalLabel.TextXAlignment = Enum.TextXAlignment.Left
	totalLabel.TextColor3 = Color3.fromRGB(128, 100, 66)
	totalLabel.Font = UiKit.FONT
	totalLabel.TextSize = 18
	totalLabel.Text = Locale.t("confirm.total")
	totalLabel.Parent = totalRow
	local totalValue = Instance.new("TextLabel")
	totalValue.Name = "Value"
	totalValue.BackgroundTransparency = 1
	totalValue.AnchorPoint = Vector2.new(1, 0)
	totalValue.Position = UDim2.fromScale(1, 0)
	totalValue.Size = UDim2.fromScale(0.6, 1)
	totalValue.TextXAlignment = Enum.TextXAlignment.Right
	totalValue.Font = UiKit.FONT
	totalValue.TextSize = 28
	totalValue.Parent = totalRow

	-- Batal (left, red) and Setuju (right, green): the same on every modal.
	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.LayoutOrder = 4
	buttons.BackgroundTransparency = 1
	buttons.Size = UDim2.new(1, 0, 0, 56)
	buttons.Parent = content
	local no = UiKit.button(buttons, "Cancel", Locale.t("confirm.no"), UiKit.RED)
	no.Position = UDim2.fromScale(0, 0)
	no.Size = UDim2.new(0.5, -6, 1, 0)
	no.TextSize = 22
	no.Activated:Connect(cancel)
	local yes = UiKit.button(buttons, "Confirm", Locale.t("confirm.yes"), UiKit.BUTTON)
	yes.AnchorPoint = Vector2.new(1, 0)
	yes.Position = UDim2.fromScale(1, 0)
	yes.Size = UDim2.new(0.5, -6, 1, 0)
	yes.TextSize = 22
	yes.Activated:Connect(function()
		local current = confirmCurrent
		if current and current.canConfirm ~= false then
			UiKit.closeConfirm()
			current.onConfirm()
		end
	end)

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	confirmGui = gui
	confirmParts = { title = title, body = body, totalRow = totalRow, totalValue = totalValue, no = no, yes = yes }
end

-- Shows the modal, or refreshes it when it is already open (a caller may call this again when the Koin changes).
function UiKit.confirm(opts: Confirm)
	if not confirmGui or not confirmParts then
		buildConfirm()
	end
	local parts = confirmParts :: any
	confirmCurrent = opts
	parts.title.Text = opts.title
	parts.body.Text = opts.body or ""
	parts.body.Visible = opts.body ~= nil
	parts.totalRow.Visible = opts.totalText ~= nil
	parts.totalValue.Text = opts.totalText or ""
	parts.totalValue.TextColor3 = if opts.totalRed then UiKit.RED_TEXT else UiKit.TEXT
	parts.no.Text = opts.cancelText or Locale.t("confirm.no")
	parts.yes.Text = opts.confirmText or Locale.t("confirm.yes")
	-- Primary / secondary: the main action is the solid one; a muted secondary is smaller and outlined.
	local muted = opts.cancelMuted == true
	-- The bamboo skin (gold) is shown for the standard buttons; a styled button hides it and shows its own flat colour.
	-- Every call sets the state again, so a styled modal never leaks its look into the next one.
	local function styleButton(button: TextButton, solid: Color3?, muted: boolean)
		local skin = button:FindFirstChild("Skin")
		local border = button:FindFirstChildOfClass("UIStroke")
		if skin and skin:IsA("ImageLabel") then
			skin.Visible = solid == nil and not muted
		end
		if solid then
			button.BackgroundTransparency = 0
			button.BackgroundColor3 = solid
		elseif muted then
			button.BackgroundTransparency = 0
			button.BackgroundColor3 = Color3.fromRGB(246, 238, 220) -- light cream, quieter than gold
		elseif skin then
			button.BackgroundTransparency = 1 -- the skin is the look
		end
		if border then
			border.Color = if muted then Color3.fromRGB(150, 140, 120) else border.Color
			border.Thickness = if muted then 2 else border.Thickness
		end
		if muted then
			-- No shadow behind the text: the secondary label is plain, one copy, not a doubled look.
			button.TextStrokeTransparency = 1
			button.TextTransparency = 0
		end
	end
	styleButton(parts.no, nil, muted)
	if muted then
		parts.no.BackgroundColor3 = Color3.fromRGB(246, 238, 220)
		parts.no.TextColor3 = UiKit.TEXT
	elseif not muted then
		parts.no.BackgroundColor3 = UiKit.RED
	end
	parts.no.Visible = opts.noCancel ~= true
	parts.no.Size = if muted then UDim2.new(0.36, -6, 1, 0) else UDim2.new(0.5, -6, 1, 0)
	parts.no.TextSize = if muted then 16 else 22
	setButtonEnabled(parts.yes, opts.canConfirm ~= false) -- enabled colour first (it resets BackgroundColor3)
	styleButton(parts.yes, opts.confirmColor, false) -- then the requested colour (Hapus Petak = brick red) wins
	parts.yes.Size = if opts.noCancel then UDim2.new(1, -12, 1, 0) elseif muted then UDim2.new(0.64, -6, 1, 0) else UDim2.new(0.5, -6, 1, 0)
	-- Fit the current screen (rotation included): max 86% of the width and 86% of the height, never the fixed 480.
	if confirmLimit then
		local view = (Workspace.CurrentCamera :: Camera).ViewportSize
		confirmLimit.MaxSize = Vector2.new(math.min(460, view.X * 0.86), view.Y * 0.86)
	end
	;(confirmGui :: ScreenGui).Enabled = true
end

function UiKit.confirmOpen(): boolean
	return confirmGui ~= nil and confirmGui.Enabled
end

-- HUD: stat chips and the menu bar --------------------------------------------------------------

-- A rounded chip with an icon on the left and a value label (the returned TextLabel).
-- An empty capsule with the bamboo look (the ForgeGUI chip image, flat fallback). Parent your own content to it.
-- v2 plate for HUD chips, the player card and toasts: warm paper with a soft top-to-bottom shade and a bamboo edge. Drawn in code,
-- so it needs no picture to load and looks the same at any size.
local function v2Plate(frame: GuiObject, radius: number, skin: UiAssets.Skin?)
	frame.BackgroundColor3 = UiKit.PAPER
	frame.BackgroundTransparency = 0
	corner(frame, radius)
	local edge = stroke(frame, UiKit.BAMBOO, 2.5)
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	shade.Color = ColorSequence.new(Color3.fromRGB(255, 250, 236), Color3.fromRGB(240, 224, 186))
	shade.Parent = frame
	-- The picture (owner's bamboo plank) replaces the flat plate once it has loaded.
	if skin then
		attachSkin(frame, skin, function()
			frame.BackgroundTransparency = 1
			edge.Enabled = false
			shade.Enabled = false
		end)
	end
end

-- Public: a v2 plate (flat paper first, then the given plank picture) behind any frame, e.g. the quest tracker rows.
function UiKit.v2Backing(frame: GuiObject, radius: number, skin: UiAssets.Skin?)
	v2Plate(frame, radius, skin)
end

function UiKit.pill(parent: Instance, name: string, width: number, height: number, skin: UiAssets.Skin?): Frame
	local chip = Instance.new("Frame")
	chip.Name = name
	chip.Size = UDim2.fromOffset(width, height)
	chip.Parent = parent
	v2Plate(chip, math.min(UiKit.R_LG, height / 2), skin or UiAssets.V2.HUD_CHIP)
	return chip
end

-- Parchment chip for info lines (tutorial hint, feedback toast): the SAME chip as UiKit.pill (rounded ends, the parchment
-- skin image), with a flat parchment + bamboo border until the image has loaded. Use it on any existing frame.
-- F-2: ONE toast anchor for every toast (level up, unlocks, rewards, quest, errors). Top centre, under the currency bar
-- (CurrencyBar in the HUD) with a fixed gap, at most TOAST_WIDTH_SHARE of the screen wide, between the quest tracker (left)
-- and the right menu column, so it never covers either. Chips stack downwards. The anchor respects the device safe area
-- because the HUD ScreenGui uses DeviceSafeInsets.
-- HUD layout map (GUI fix batch): the ONE place for HUD margins and zones. Pixels. Zones that touch a screen edge are
-- fixed (UiKit.hudStripBottomGap). Other HUD code reads these names; it does not repeat the numbers.
--   top centre   : CurrencyBar (top), then the toast anchor (TOAST_GAP below the bar)
--   left column  : quest tracker, 200 px wide, top-left in the red box over the Kebun sign (QuestController, owner 2026-11-25)
--   right column : menu items, MENU_W wide, MENU_TOP from the top, MARGIN from the right edge
--   bottom centre: dock row (landscape only, K-167)
--   context strip: ABOVE the bottom dock with a gap of one dock button (DOCK_H), STRIP_H tall, centred: fishing status, bait chip
UiKit.HUD = {
	MARGIN = 12, -- from the screen edge (left tracker, right column)
	GAP = 8, -- between two HUD elements
	CURRENCY_H = 42, -- top-centre currency bar (HudController)
	TRACKER_W = 200, -- left column width (QuestController)
	CURRENCY_TOP = 6, -- top of the currency bar (HudController: Position y = 6)
	MENU_TOP = 8, -- right column top
	MENU_W = 50, -- right column item size
	DOCK_H = 58, -- dock plate (bottom row / right column)
	DOCK_BOTTOM = 10, -- dock margin from the bottom (landscape row)
	STRIP_H = 54, -- context strip height (fishing status panel, bait chip)
}

-- Top row aligned with Roblox's own top bar: the Koin/Bunga chips and the menu button are centred on the same line as the
-- Roblox icons (the middle of GuiService's top inset), converted to HUD design px.
function UiKit.alignTop(hud: Instance)
	local inset = GuiService:GetGuiInset().Y
	local screenGui = hud:FindFirstAncestorOfClass("ScreenGui") or hud
	local scaler = screenGui:FindFirstChild("KT_Scale")
	local scale = if scaler and scaler:IsA("UIScale") and scaler.Scale > 0 then scaler.Scale else 1
	local centre = inset / 2 / scale
	UiKit.HUD.CURRENCY_TOP = math.max(2, centre - 23)
	UiKit.HUD.MENU_TOP = math.max(2, centre - UiKit.HUD.MENU_W / 2)
	local bar = hud:FindFirstChild("CurrencyBar")
	if bar and bar:IsA("GuiObject") then
		bar.Position = UDim2.new(0.5, 0, 0, UiKit.HUD.CURRENCY_TOP)
	end
	local menu = hud:FindFirstChild("MenuBar")
	if menu and menu:IsA("GuiObject") then
		menu.Position = UDim2.new(1, -8, 0, UiKit.HUD.MENU_TOP)
	end
end

-- K-116 (owner 2026-11-24): the ONE Aksi slot. Every Aksi-owning control (Pancing, Tarik, Bubu, Pukul, Kelola, Kolam, Masak /
-- Pasang Tungku) is placed here, so AksiSlot's winner appears exactly where the last one did: 84 px, bottom right, 200 px above
-- the bottom edge (above the Jump button; the spot Pukul and Masak already used). The bait chip and the fishing status stay above the dock.
-- GUI 0 (LOCKED, owner 2026-11-24): the slot's CENTRE sits at 0,80 / 0,67 of the screen (the old Pancing spot).
UiKit.AKSI = { SIZE = 84, X = 0.8, Y = 0.67 }

-- ML-style arc (owner 2026-11-28): up to 3 Aksi buttons. Slot 1 is the primary (closest, or the tracked quest's object):
-- full size at the original spot. Slots 2 and 3 are smaller and fan up-left toward the middle of the screen, away from the
-- Jump button (bottom right) and the dock. With one target in range the layout is identical to before.
-- dx/dy are pixels added to the slot's scale position, so they scale with the HUD's KT_Scale like everything else.
-- The arc (owner 2026-11-28): slot 1 is the primary at the old AksiButton spot, in the middle of the diagonal.
-- Slot 2 sits up and to the right of it, slot 3 sits down and to the left, so 3 -> 1 -> 2 reads as one diagonal
-- line running up-right. Sizes shrink as they fan out; slot 3 stays clear of the dock and the Jump button.
UiKit.AKSI_SLOTS = {
	{ size = 84, dx = 0, dy = 0 },      -- slot 1: primary, exactly where the old AksiButton sat
	{ size = 64, dx = 55, dy = -75 },   -- slot 2: up and to the right
	{ size = 64, dx = -55, dy = 75 },   -- slot 3: down and to the left
}

function UiKit.placeAksi(button: GuiObject, slot: number?)
	local index = math.clamp(slot or 1, 1, #UiKit.AKSI_SLOTS)
	local def = UiKit.AKSI_SLOTS[index]
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.new(UiKit.AKSI.X, def.dx, UiKit.AKSI.Y, def.dy)
	button.Size = UDim2.fromOffset(def.size, def.size)
	-- The primary sits on top; the fan-behind buttons never steal its taps.
	button.ZIndex = if index == 1 then 5 else 4
end

-- The distance from the screen bottom to the bottom edge of the context strip: above the dock row (one dock button of gap).
function UiKit.hudStripBottomGap(): number
	return UiKit.HUD.DOCK_BOTTOM + UiKit.HUD.DOCK_H + UiKit.HUD.DOCK_H
end

UiKit.TOAST_GAP = 8 -- px: under the currency bar, and between stacked chips
UiKit.TOAST_MAX_VISIBLE = 2 -- chips on screen at once (TB: max 2); more wait in HudController queue
UiKit.TOAST_WIDTH_SHARE = 0.5 -- at most half the screen wide
UiKit.TOAST_LEFT = UiKit.HUD.MARGIN + UiKit.HUD.TRACKER_W + UiKit.HUD.GAP -- right of the quest tracker
UiKit.TOAST_RIGHT = UiKit.HUD.MENU_W + UiKit.HUD.MARGIN + UiKit.HUD.GAP -- left of the right menu column

-- B-2: ONE toast component for every feature (level up, unlock, reward, quest, errors, collection, fishing).
-- Anchor: exactly centred on the screen (X scale 0.5), below the currency bar (read from the bar, not hard-coded), and never
-- wider than the room between the quest tracker and the right menu column.
-- Chips stack downwards, newest at the bottom, at most TOAST_MAX_VISIBLE on screen (HudController queues the rest). Each chip
-- fades in and out (CanvasGroup GroupTransparency, TOAST_FADE).
UiKit.TOAST_FADE = 0.25 -- seconds: fade in and out of one chip (UI motion, Lampiran D #48)
UiKit.TOAST_PAD_TOP = 12 -- px (A3, K-53): gap between the Koin/Bunga bar or a Bubble Instruksi and the toast stack
-- Things the toast stack keeps clear of: { ScreenGui name, descendant name }. GuideUI "Hint" = Bubble Instruksi (K-40);
-- CoachTop "Bubble" = the coachmark bubble.
UiKit.TOAST_AVOID = {} -- T0: no separate hint bar left to keep clear of (GuideUI Hint removed); the stack has one fixed place
UiKit.TOAST_PAD_X = 14 -- px: inside a chip, left and right
UiKit.TOAST_PAD_Y = 8 -- px: inside a chip, top and bottom
UiKit.TOAST_MIN_H = 40 -- px: the smallest chip (one line)
local toastOrder = 0

-- The toast width for a viewport: centred, at most TOAST_WIDTH_SHARE of the screen, and no wider than the room between the
-- quest tracker and the menu column. Used by the anchor and by the chip's text measure, so both agree.
function UiKit.toastWidth(viewWidth: number): number
	local half = viewWidth / 2 - math.max(UiKit.TOAST_LEFT, UiKit.TOAST_RIGHT)
	return math.min(viewWidth * UiKit.TOAST_WIDTH_SHARE, 2 * half)
end

function UiKit.toastStack(screenGui: ScreenGui): Frame
	local existing = screenGui:FindFirstChild("ToastStack")
	if existing and existing:IsA("Frame") then
		return existing
	end
	local stack = Instance.new("Frame")
	stack.Name = "ToastStack"
	stack.BackgroundTransparency = 1
	stack.AnchorPoint = Vector2.new(0.5, 0)
	stack.AutomaticSize = Enum.AutomaticSize.Y
	stack.ZIndex = 6
	stack.Parent = screenGui
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, UiKit.TOAST_GAP)
	layout.Parent = stack
	local connection = game:GetService("RunService").Heartbeat:Connect(function()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local view = camera.ViewportSize
		-- A3 (playtest): the toast sits BELOW the Koin/Bunga bar (CurrencyBar, offset 6 px, HUD.CURRENCY_H tall) with
		-- TOAST_PAD_TOP px between them. The old lookup was not recursive and read AbsolutePosition in mixed spaces, so the
		-- stack could land at the very top. Offsets only (the same space as the bar), then the Bubble Instruksi below.
		local top = UiKit.HUD.CURRENCY_TOP + UiKit.HUD.CURRENCY_H + UiKit.TOAST_PAD_TOP
		local hudScale = screenGui:FindFirstChildOfClass("UIScale")
		local scale = if hudScale then hudScale.Scale else 1
		local playerGui = screenGui.Parent
		for _, pair in UiKit.TOAST_AVOID do
			local other = if playerGui then playerGui:FindFirstChild(pair[1]) else nil
			local el = if other and other:IsA("ScreenGui") and other.Enabled then other:FindFirstChild(pair[2], true) else nil
			if el and el:IsA("GuiObject") and el.Visible and el.AbsoluteSize.Y > 0 then
				local inset = if other.IgnoreGuiInset then 0 else game:GetService("GuiService"):GetGuiInset().Y
				local bottom = (el.AbsolutePosition.Y + el.AbsoluteSize.Y + inset) / scale
				top = math.max(top, bottom + UiKit.TOAST_PAD_TOP)
			end
		end
		-- Room between the tracker's right edge (TOAST_LEFT) and the menu column (TOAST_RIGHT), centred on the screen.
		local width = UiKit.toastWidth(view.X)
		stack.Position = UDim2.new(0.5, 0, 0, top)
		stack.Size = UDim2.fromOffset(width, 0)
	end)
	stack.Destroying:Connect(function()
		connection:Disconnect()
	end)
	return stack
end

-- Toast kinds (GUI 4.2): "transient" (default, auto-hides), "pinned" (never evicted or auto-dismissed, sits above the
-- transient chips; see HudController.SetPinned), "dismissible" (same style plus an "Ok" button, see onOk).
-- opts.instant: no fade-in (used when a pinned chip is re-rendered with new numbers). opts.onOk: adds the Ok button.
UiKit.TOAST_OK_W = 56 -- px: the Ok button width
UiKit.TOAST_OK_H = UiKit.TOUCH + 2 * UiKit.TOAST_PAD_Y -- px: the Ok button is the standard TOUCH height (GUI 3.4, owner); the chip keeps its padding around it
function UiKit.toastChip(stack: Frame, text: string, opts: { instant: boolean?, onOk: (() -> ())? }?): CanvasGroup
	local chip = Instance.new("CanvasGroup")
	chip.Name = "Toast"
	chip.GroupTransparency = if opts and opts.instant then 0 else 1 -- fades in unless instant
	chip.Size = UDim2.new(1, 0, 0, UiKit.TOAST_MIN_H)
	chip.ZIndex = 6
	toastOrder += 1
	chip.LayoutOrder = -toastOrder -- TB: newest at the top, under the Koin/Bunga bar
	chip.Parent = stack
	UiKit.parchmentBox(chip)
	local okW = if opts and opts.onOk then UiKit.TOAST_OK_W else 0
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(UiKit.TOAST_PAD_X, UiKit.TOAST_PAD_Y)
	label.Size = UDim2.new(1, -2 * UiKit.TOAST_PAD_X - okW, 1, -2 * UiKit.TOAST_PAD_Y)
	label.Font = UiKit.FONT
	label.TextSize = UiKit.TEXT_SMALL
	label.TextColor3 = UiKit.INK_DARK
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Text = text
	label.ZIndex = 7
	label.Parent = chip
	-- Height from the text: measure at the chip's real text width (the stack width is set by the anchor each frame).
	local camera = workspace.CurrentCamera
	local viewWidth = if camera then camera.ViewportSize.X else 800
	local width = UiKit.toastWidth(viewWidth)
	local textWidth = math.max(1, width - 2 * UiKit.TOAST_PAD_X - okW)
	local ok, measured = pcall(function()
		return game:GetService("TextService"):GetTextSize(text, UiKit.TEXT_SMALL, Enum.Font.FredokaOne, Vector2.new(textWidth, 1000))
	end)
	local textHeight = if ok then (measured :: Vector2).Y else UiKit.TEXT_SMALL
	chip.Size = UDim2.new(1, 0, 0, math.max(if okW > 0 then UiKit.TOAST_OK_H else UiKit.TOAST_MIN_H, textHeight + 2 * UiKit.TOAST_PAD_Y))
	if opts and opts.onOk then
		-- The standard UiKit button (same look and click as every panel button); only its place and width are the toast's.
		local button = UiKit.button(chip, "Ok", "Ok")
		button.AnchorPoint = Vector2.new(1, 0.5)
		button.Position = UDim2.new(1, -UiKit.TOAST_PAD_X, 0.5, 0)
		button.Size = UDim2.fromOffset(UiKit.TOAST_OK_W - UiKit.TOAST_PAD_X, UiKit.TOUCH)
		button.ZIndex = 8
		button.Activated:Connect(function()
			opts.onOk()
		end)
	end
	if not (opts and opts.instant) then
		TweenService:Create(chip, TweenInfo.new(UiKit.TOAST_FADE), { GroupTransparency = 0 }):Play() -- fade in
	end
	return chip
end

-- Fades a toast chip out, then removes it and calls onDone (HudController frees a slot and shows the next one).
function UiKit.toastFadeOut(chip: CanvasGroup, onDone: () -> ())
	local tween = TweenService:Create(chip, TweenInfo.new(UiKit.TOAST_FADE), { GroupTransparency = 1 })
	tween.Completed:Connect(function()
		chip:Destroy()
		onDone()
	end)
	tween:Play()
end

function UiKit.parchmentBox(frame: GuiObject, _radius: number?)
	v2Plate(frame, UiKit.R_MD, UiAssets.V2.HUD_CHIP)
end
-- Parchment box for info lines (tutorial hint, feedback toast): cream parchment, bamboo border, dark brown ink.

function UiKit.chip(parent: Instance, name: string, iconKey: string?, width: number, height: number?): TextLabel
	local chipHeight = height or 52
	local chip = UiKit.pill(parent, `{name}Chip`, width, chipHeight)

	local hasIcon = iconKey ~= nil and UiKit.iconId(iconKey) ~= ""
	if hasIcon then
		-- No tile behind the icon: the coin / flower sit straight on the plank.
		local icon = UiKit.icon(chip, iconKey :: string, chipHeight - 12)
		if icon then
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 14, 0.5, 0)
			icon.ZIndex = 3
		end
	end

	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(if hasIcon then chipHeight + 10 else 16, 0) -- a gap between the icon and the number
	label.Size = UDim2.new(1, if hasIcon then -(chipHeight + 22) else -32, 1, 0)
	label.ZIndex = 2
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = UiKit.INK_DARK
	label.Font = UiKit.FONT
	label.TextSize = if chipHeight < 48 then 16 else 18
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = chip
	return label
end

local MENU_ICON = {
	BagButton = "tas",
	DecorButton = "hias",
	QuestButton = "pesanan", -- Quest Log: the scroll (the old Pesanan icon), not the star of Hadiah (owner 2026-11-24 butir 5)
	BookButton = "koleksi",
	SettingsButton = "atur",
	StoreButton = "toko",
	SocialButton = "warga",
	GarapButton = "garap",
	KolamButton = "kolam",
	RewardButton = "bintang", -- Hadiah (kalender + peti main)
	-- D-39 placeholders: the icon appears once UiAssets.ICONS.acara / .skill has an id (K-175: from ForgeGUI); until then the pill is text.
	AcaraButton = "acara",
	PapanButton = "papan",
	BlueprintButton = "cetak",
	SkillButton = "skill",
}

-- Where each button lives (thumb-friendly layout, no captions: the icons speak, a tooltip names them on hover):
--   DOCK = the things you use all the time: a row at the bottom center, between the thumbstick and the jump button.
--          Big (58 px) round icon buttons.
--   everything else = a vertical column at the top right (Warga, Toko, Atur, Koleksi). On phones it collapses behind a
--   round menu button and slides open downward.
-- GUI 0 (LOCKED): the dock has five buttons (Garap, Hias, Kolam, Tas, Quest). Kolam shows only when the pond feature is open
-- (PondController.tileWanted) and opens the Kolam panel (K-115). It also opens from the Aksi slot near the pond.
local DOCK_ORDER = { GarapButton = 1, DecorButton = 2, KolamButton = 3, BagButton = 4, QuestButton = 5 }
local MENU_SIZE = UiKit.HUD.MENU_W -- round button size in the top-right column (HUD map)

-- Calls `callback` now and whenever the screen size changes (rotation, window resize). It follows the CURRENT camera:
-- Roblox may swap Workspace.CurrentCamera (respawn, cutscenes), and a connection to the old one would go silent.
local function onViewportChanged(callback: () -> ())
	local connection: RBXScriptConnection? = nil
	local function bind()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		local camera = Workspace.CurrentCamera
		if camera then
			connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(callback)
		end
		callback()
	end
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bind)
	bind()
end

-- A phone or tablet (touch) gets the collapsible menu. Testing on a PC: player:SetAttribute("CompactHud", true).
local function isCompact(): boolean
	return UserInputService.TouchEnabled or Players.LocalPlayer:GetAttribute("CompactHud") == true
end

-- The game is landscape only (K-167): the dock is a row at the bottom centre.
local function relayoutDock(bar: Frame, layout: UIListLayout)
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -UiKit.HUD.DOCK_BOTTOM)
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
end

local function dockOf(hud: Instance): Frame
	local existing = hud:FindFirstChild("DockBar")
	if existing and existing:IsA("Frame") then
		return existing
	end
	local bar = Instance.new("Frame")
	bar.Name = "DockBar"
	bar.BackgroundTransparency = 1
	bar.AutomaticSize = Enum.AutomaticSize.XY
	bar.Size = UDim2.new(0, 0, 0, 0)
	bar.Parent = hud

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 11) -- GUI 0: dock gap 8 screen px (8 / scale 0.75), phones and desktop alike
	layout.Parent = bar

	onViewportChanged(function()
		relayoutDock(bar, layout)
	end)
	return bar
end

-- A round bamboo plate (the ForgeGUI plate image, flat fallback) that fills its parent, with an optional icon.
local function makePlate(parent: GuiObject, size: number, iconKey: string?): Frame
	local plate = Instance.new("Frame")
	plate.Name = "Plate"
	plate.BackgroundColor3 = UiKit.BG
	plate.Size = UDim2.fromScale(1, 1)
	plate.Parent = parent
	corner(plate, size / 2)
	local plateBorder = stroke(plate, UiKit.BAMBOO, 3)
	attachSkin(plate, UiAssets.V2.HUD_ROUND :: any, function()
		plate.BackgroundTransparency = 1
		plateBorder.Enabled = false
		local round = plate:FindFirstChildOfClass("UICorner")
		if round then
			round:Destroy()
		end
	end, true)
	if iconKey then
		-- The v2 plate has a thick bamboo ring: the icon sits in the paper disc (≈ 62 % of the plate).
		local icon = UiKit.icon(plate, iconKey, math.floor(size * 0.62))
		if icon then
			icon.ZIndex = 3
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
		end
	end
	return plate
end

-- The round bamboo plate every round button uses (parchment + bamboo ring, ForgeGUI plate image). Public so floating
-- buttons (e.g. the land "+") look like the rest of the HUD. `parent` should be a button sized `size` square.
function UiKit.plate(parent: GuiObject, size: number, iconKey: string?): Frame
	return makePlate(parent, size, iconKey)
end

-- Hover tooltip (mouse only): a small dark label next to the button, named by its "TipText" attribute.
local function tipOf(hud: Instance): TextLabel
	local existing = hud:FindFirstChild("HudTip")
	if existing and existing:IsA("TextLabel") then
		return existing
	end
	local tip = Instance.new("TextLabel")
	tip.Name = "HudTip"
	tip.BackgroundColor3 = UiKit.DARK
	tip.BackgroundTransparency = 0.1
	tip.AutomaticSize = Enum.AutomaticSize.XY
	tip.Size = UDim2.fromOffset(0, 0)
	tip.TextColor3 = UiKit.CREAM
	tip.Font = UiKit.FONT
	tip.TextSize = 15
	tip.Visible = false
	tip.ZIndex = 50
	tip.Parent = hud
	corner(tip, 10)
	stroke(tip, UiKit.BAMBOO, 2)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
	pad.Parent = tip
	return tip
end

-- Shows `text` next to `anchor` (left of it, or above it for the bottom dock). Positions are in screen fractions, so
-- the HUD's UIScale does not matter. Used by the menu buttons and the buff icons.
function UiKit.showTip(hud: Instance, anchor: GuiObject, text: string, above: boolean)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local view = camera.ViewportSize
	local tip = tipOf(hud)
	tip.Text = text
	local topLeft, size = anchor.AbsolutePosition, anchor.AbsoluteSize
	if above then
		if topLeft.X + size.X / 2 < view.X * 0.3 then
			-- Near the left edge (the player card): line the tip's left edge up with the icon so it never runs off screen.
			tip.AnchorPoint = Vector2.new(0, 1)
			tip.Position = UDim2.fromScale(math.max(topLeft.X, 8) / view.X, (topLeft.Y - 6) / view.Y)
		else
			tip.AnchorPoint = Vector2.new(0.5, 1)
			tip.Position = UDim2.fromScale((topLeft.X + size.X / 2) / view.X, (topLeft.Y - 6) / view.Y)
		end
	else
		tip.AnchorPoint = Vector2.new(1, 0.5)
		tip.Position = UDim2.fromScale((topLeft.X - 8) / view.X, (topLeft.Y + size.Y / 2) / view.Y)
	end
	tip.Visible = true
end

function UiKit.hideTip(hud: Instance)
	local tip = hud:FindFirstChild("HudTip")
	if tip and tip:IsA("TextLabel") then
		tip.Visible = false
	end
end

-- Menu buttons have no hover tooltip any more (only the buff icons show a tip, on click); kept so callers stay as they are.
local function attachTip(_hud: Instance, _button: GuiButton, _above: boolean) end

-- Names a menu button (shown as a tooltip on hover; the buttons carry no captions).
function UiKit.setMenuLabel(button: GuiButton, text: string)
	button:SetAttribute("TipText", text)
	if button:IsA("TextButton") and button.Text ~= "" then
		button.Text = text
	end
	local caption = button:FindFirstChild("Caption")
	if caption and caption:IsA("TextLabel") then
		caption.Text = text
	end
end

-- Marks a menu button as "on" (a green ring), e.g. the Garap button while Garap mode is open.
function UiKit.setMenuActive(button: GuiButton, active: boolean)
	local ring = button:FindFirstChild("ActiveRing", true) -- it lives inside the plate
	if ring and ring:IsA("GuiObject") then
		ring.Visible = active
	end
end

-- Fades a group of GUI objects (and everything inside them) in or out, remembering each one's own transparency.
-- show = true: they start invisible and fade up to where they were; show = false: they fade out, then onDone runs.
local fadeOrig: { [Instance]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any
local fadeTicket: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local FADE_PROPS: { [string]: { string } } = {
	Frame = { "BackgroundTransparency" },
	TextButton = { "BackgroundTransparency", "TextTransparency" },
	TextLabel = { "BackgroundTransparency", "TextTransparency" },
	ImageLabel = { "BackgroundTransparency", "ImageTransparency" },
	ImageButton = { "BackgroundTransparency", "ImageTransparency" },
	ScrollingFrame = { "BackgroundTransparency" },
	UIStroke = { "Transparency" },
}

function UiKit.fade(roots: { Instance }, show: boolean, onDone: (() -> ())?)
	local ticket = os.clock()
	local targets: { Instance } = {}
	for _, root in roots do
		fadeTicket[root] = ticket
		table.insert(targets, root)
		for _, d in root:GetDescendants() do
			table.insert(targets, d)
		end
	end
	local info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, inst in targets do
		local props = FADE_PROPS[inst.ClassName]
		if props then
			local memo = fadeOrig[inst]
			if not memo then
				memo = {}
				for _, prop in props do
					local value = (inst :: any)[prop]
					if prop == "ImageTransparency" and value > 0.95 then
						value = 0 -- a picture caught while faded out (a fast double tap) must come back fully
					end
					memo[prop] = value
				end
				fadeOrig[inst] = memo
			end
			local goal: { [string]: number } = {}
			for _, prop in props do
				if show then
					(inst :: any)[prop] = 1
					goal[prop] = memo[prop]
				else
					goal[prop] = 1
				end
			end
			TweenService:Create(inst, info, goal):Play()
		end
	end
	task.delay(0.22, function()
		if fadeTicket[roots[1]] ~= ticket then
			return
		end
		if show then
			-- Whatever the tweens did, end exactly on the remembered look.
			for _, inst in targets do
				local memo = fadeOrig[inst]
				local props = FADE_PROPS[inst.ClassName]
				if memo and props then
					for _, prop in props do
						(inst :: any)[prop] = memo[prop]
					end
				end
			end
		end
		if onDone then
			onDone()
		end
	end)
end

-- The top-right column: [menu toggle] + the clipped "Items" frame that slides open downward on phones.
local menuState: { setExpanded: ((on: boolean, animate: boolean) -> ())? } = { setExpanded = nil }

local function menuItemsOf(hud: Instance): Frame
	local existing = hud:FindFirstChild("MenuBar")
	if existing then
		return hud:FindFirstChild("Items") :: Frame -- K-125: the grid is a sibling of the toggle, not its child
	end
	local menu = Instance.new("Frame")
	menu.Name = "MenuBar"
	menu.BackgroundTransparency = 1
	menu.AnchorPoint = Vector2.new(1, 0)
	menu.Position = UDim2.new(1, -8, 0, 8)
	menu.AutomaticSize = Enum.AutomaticSize.XY
	menu.Size = UDim2.fromOffset(MENU_SIZE, 0)
	menu.Parent = hud
	local menuLayout = Instance.new("UIListLayout")
	menuLayout.SortOrder = Enum.SortOrder.LayoutOrder
	menuLayout.Padding = UDim.new(0, 8)
	menuLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	menuLayout.Parent = menu

	-- Round menu button with a hamburger (three bars) that turns a quarter when open.
	local toggle = Instance.new("TextButton")
	toggle.Name = "MenuToggle"
	toggle.Text = ""
	toggle.AutoButtonColor = false
	toggle.BackgroundTransparency = 1
	toggle.Size = UDim2.fromOffset(MENU_SIZE, MENU_SIZE)
	toggle.LayoutOrder = -1000
	toggle.Parent = menu
	local plate = makePlate(toggle, MENU_SIZE, nil)
	local bars = Instance.new("Frame")
	bars.Name = "Bars"
	bars.BackgroundTransparency = 1
	bars.AnchorPoint = Vector2.new(0.5, 0.5)
	bars.Position = UDim2.fromScale(0.5, 0.5)
	bars.Size = UDim2.fromOffset(22, 18)
	bars.ZIndex = 2
	bars.Parent = plate
	for i = 0, 2 do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = UiKit.TEXT
		bar.BorderSizePixel = 0
		bar.Position = UDim2.fromOffset(0, i * 7)
		bar.Size = UDim2.fromOffset(22, 4)
		bar.ZIndex = 3
		bar.Parent = bars
		corner(bar, 2)
	end
	toggle:SetAttribute("TipText", Locale.t("ui.menu"))
	attachTip(hud, toggle, false)

	-- K-125 (GUI 4.0): the nine tiles are a grid (not a column) so they fit the screen. The grid is a sibling of the toggle,
	-- placed by placeItems below: 5 x 2 at the top, left of the toggle (landscape only, K-167). A UIScale keeps the 50 px tile
	-- (MENU_SIZE) and shrinks the whole grid to 40 / 36 px tiles. Tiles stay MENU_SIZE (50 HUD px = 37.5 px on screen with the HUD scale 0.75).
	local items = Instance.new("ScrollingFrame")
	items.Name = "Items"
	items.BackgroundTransparency = 1
	items.BorderSizePixel = 0
	items.AnchorPoint = Vector2.new(1, 0)
	items.ScrollBarThickness = 0 -- owner 2026-11-24: no scrollbar on the ≡ grid
	items.ScrollBarImageTransparency = 1 -- a 0-thick bar still drew a thin white line at the grid's right edge
	items.ScrollingDirection = Enum.ScrollingDirection.Y
	items.AutomaticCanvasSize = Enum.AutomaticSize.Y
	items.CanvasSize = UDim2.new()
	items.Parent = hud
	local itemsLayout = Instance.new("UIGridLayout")
	itemsLayout.CellSize = UDim2.fromOffset(MENU_SIZE, MENU_SIZE)
	itemsLayout.CellPadding = UDim2.fromOffset(UiKit.HUD.GAP, UiKit.HUD.GAP)
	itemsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	itemsLayout.FillDirection = Enum.FillDirection.Horizontal
	itemsLayout.FillDirectionMaxCells = 5
	itemsLayout.Parent = items

	-- A short last row hugs the right edge (like the toggle): blank cells are put in front of that row's first item. Items keep
	-- their own order (BaseOrder = the LayoutOrder they were made with); this pass renumbers visible ones and the blanks.
	local seq = 0
	local relayoutQueued = false
	local function relayout()
		relayoutQueued = false
		local shown: { GuiObject } = {}
		for _, child in items:GetChildren() do
			if child:IsA("GuiButton") and child.Visible then
				table.insert(shown, child)
			elseif child.Name == "Blank" then
				child:Destroy()
			end
		end
		table.sort(shown, function(a, b)
			local ao, bo = a:GetAttribute("BaseOrder") :: number, b:GetAttribute("BaseOrder") :: number
			if ao ~= bo then
				return ao < bo
			end
			return (a:GetAttribute("Seq") :: number) < (b:GetAttribute("Seq") :: number)
		end)
		local columns = itemsLayout.FillDirectionMaxCells
		local count = #shown
		local blanks = (columns - count % columns) % columns
		local lastRowStart = count - (count % columns) + 1
		local order = 0
		for index, item in shown do
			if index == lastRowStart and blanks > 0 then
				for _ = 1, blanks do
					order += 1
					local blank = Instance.new("Frame")
					blank.Name = "Blank"
					blank.BackgroundTransparency = 1
					blank.LayoutOrder = order
					blank.Parent = items
				end
			end
			order += 1
			item.LayoutOrder = order
		end
	end
	items.ChildAdded:Connect(function(child)
		if child:IsA("GuiButton") then
			seq += 1
			child:SetAttribute("BaseOrder", child.LayoutOrder)
			child:SetAttribute("Seq", seq)
			child:GetPropertyChangedSignal("Visible"):Connect(function()
				if not relayoutQueued then
					relayoutQueued = true
					task.defer(relayout)
				end
			end)
		end
		if not relayoutQueued and child.Name ~= "Blank" then
			relayoutQueued = true
			task.defer(relayout)
		end
	end)

	local function placeItems()
		-- Landscape only (K-167): top, left of the toggle, clear of the Aksi slot (84 px, 200 px from the bottom)
		UiKit.alignTop(hud)
		items.Position = UDim2.new(1, -(UiKit.HUD.GAP + MENU_SIZE + UiKit.HUD.GAP), 0, UiKit.HUD.MENU_TOP)
		itemsLayout.FillDirectionMaxCells = 5
		items.Size = UDim2.fromOffset(5 * MENU_SIZE + 4 * UiKit.HUD.GAP, 2 * MENU_SIZE + UiKit.HUD.GAP)
	end
	onViewportChanged(placeItems)

	local expanded = true
	local function setExpanded(on: boolean, animate: boolean)
		expanded = on
		TweenService:Create(bars, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = if on then 90 else 0 }):Play()
		if not animate then
			items.Visible = on
			return
		end
		local rest = items.Position
		if on then
			items.Visible = true
			items.Position = rest + UDim2.fromOffset(40, 0)
			TweenService:Create(items, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = rest }):Play()
			UiKit.fade({ items }, true, nil)
		else
			TweenService:Create(items, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = rest + UDim2.fromOffset(40, 0) }):Play()
			UiKit.fade({ items }, false, function()
				if not expanded then
					items.Visible = false
					items.Position = rest
				end
			end)
		end
	end
	menuState.setExpanded = setExpanded
	toggle.Activated:Connect(function()
		setExpanded(not expanded, true)
	end)

	local function refreshCompact()
		local compact = isCompact()
		toggle.Visible = compact
		setExpanded(not compact, false)
	end
	refreshCompact()
	Players.LocalPlayer:GetAttributeChangedSignal("CompactHud"):Connect(refreshCompact)
	return items
end

-- Adds/places a HUD button by name (your designed one if it exists, else a round icon button in the dock or the top-right
-- column). No captions: `text` becomes the hover tooltip. Flat pills (until the icon loads) show only the text.
function UiKit.menuItem(hud: Instance, name: string, text: string, slot: number): GuiButton?
	local button = hud:FindFirstChild(name, true)
	if not button then
		local iconKey = MENU_ICON[name]
		local dock = DOCK_ORDER[name] ~= nil
		local hasIcon = iconKey ~= nil and UiKit.iconId(iconKey) ~= ""
		local plateSize = if dock then 58 else MENU_SIZE
		local item = Instance.new("TextButton")
		item.Name = name
		item.Text = ""
		item.AutoButtonColor = false
		item.LayoutOrder = if dock then DOCK_ORDER[name] else -slot
		item.Parent = if dock then dockOf(hud) else menuItemsOf(hud)
		if hasIcon then
			item.BackgroundTransparency = 1
			item.Size = UDim2.fromOffset(plateSize, plateSize)
			local plate = makePlate(item, plateSize, iconKey)
			local active = Instance.new("Frame")
			active.Name = "ActiveRing"
			active.BackgroundTransparency = 1
			active.Size = UDim2.fromScale(1, 1)
			active.ZIndex = 2
			active.Visible = false
			active.Parent = plate
			-- Chosen / open: the terracotta plate (same size as the empty one) sits under the icon.
			local chosen = Instance.new("ImageLabel")
			chosen.Name = "Chosen"
			chosen.BackgroundTransparency = 1
			chosen.Size = UDim2.fromScale(1, 1)
			chosen.ScaleType = Enum.ScaleType.Fit
			chosen.Image = UiAssets.V2.HUD_ROUND_ACTIVE.image
			chosen.Parent = active
		else
			-- The column is MENU_SIZE wide: a text button in it must not be wider, or its edge hides under the round buttons
			-- (owner 2026-11-22: "Acara", "Skill", "Dapur" were cut). Dock text buttons keep their own width.
			item.Size = if dock then UDim2.fromOffset(90, UiKit.TOUCH_HUD) else UDim2.fromOffset(MENU_SIZE, UiKit.TOUCH_HUD)
			v2Plate(item, 14, UiAssets.V2.HUD_CHIP) -- text-only menu items wear the same bamboo plank as the chips
			-- The words are a child label: a picture child would otherwise paint over the button's own text.
			local caption = Instance.new("TextLabel")
			caption.Name = "Caption"
			caption.BackgroundTransparency = 1
			caption.Size = UDim2.fromScale(1, 1)
			caption.Font = UiKit.FONT
			caption.TextSize = 14
			caption.TextColor3 = UiKit.INK_DARK
			caption.TextWrapped = true
			caption.Text = text
			caption.ZIndex = 3
			caption.Parent = item
		end
		item:SetAttribute("TipText", text)
		attachTip(hud, item, dock)
		if not dock then
			-- On phones the column folds away again after you pick something.
			item.Activated:Connect(function()
				Sfx.play("ui_click", nil, 0.05)
				if isCompact() and menuState.setExpanded then
					menuState.setExpanded(false, true)
				end
			end)
		end
		button = item
	end
	return if button:IsA("GuiButton") then button else nil
end

-- Same, and binds the tap. (Existing designed buttons are bound too.)
function UiKit.hudButton(name: string, text: string, slot: number, onClick: () -> ())
	navActions[name] = onClick
	local hud = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD", 5)
	if not hud then
		return
	end
	local button = UiKit.menuItem(hud, name, text, slot)
	if button then
		button.Activated:Connect(onClick)
	end
end

-- A small round close badge (the ForgeGUI close image, flat terracotta "X" until it loads) for floating menus.
function UiKit.closeBadge(parent: Instance, size: number, onClick: () -> ()): TextButton
	local close = UiKit.button(parent, "Close", "X", UiKit.TERRACOTTA)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, 8, 0, -8)
	close.Size = UDim2.fromOffset(size, size)
	close.TextSize = 18
	close.ZIndex = 6
	close.Activated:Connect(onClick)
	local closeSkin = attachSkin(close, CLOSE, nil, true)
	if closeSkin then
		closeSkin.ZIndex = 7
		whenLoaded(closeSkin, function()
			close.BackgroundTransparency = 1
			close.TextTransparency = 1
			for _, child in close:GetChildren() do
				if (child:IsA("ImageLabel") and child ~= closeSkin) or (child:IsA("TextLabel") and child.Name == "Caption") then
					(child :: GuiObject).Visible = false
				elseif child:IsA("UIStroke") or child:IsA("UIGradient") then
					(child :: any).Enabled = false
				end
			end
		end)
	end
	return close
end

-- Foundation for the R3 screens (17.0): product card, progress dots, notification dot, reward popup ---------------

export type ProductDef = {
	progress: { count: number, filled: number }?, -- optional dots under the title (upgrade tiers)
	title: string,
	sub: string?,
	price: string?,
	buttonText: string,
	enabled: boolean?,
	onClick: (() -> ())?,
	thumbKey: string?,
	placeholderIcon: string?,
	accent: Color3?,
}

-- A shop card for one product: a thumb on the left, title + sub-line + price, and a buy button on the right. Same
-- bamboo card as the list rows. Returns the card so the caller can set LayoutOrder.
function UiKit.productCard(list: Instance, order: number, def: ProductDef): Frame
	local card = Instance.new("Frame")
	card.Name = `Product_{def.title}`
	card.LayoutOrder = order
	card.BackgroundColor3 = if order % 2 == 0 then UiKit.ROW_ALT else UiKit.ROW
	card.Size = UDim2.new(1, 0, 0, 64)
	card.Parent = list
	corner(card, 10)
	stroke(card, Color3.fromRGB(222, 200, 154), 1.5)
	UiKit.accentStripe(card, def.accent or UiKit.CAT.tool)

	local thumb = UiKit.thumb(card, 48, def.thumbKey, def.placeholderIcon)
	thumb.AnchorPoint = Vector2.new(0, 0.5)
	thumb.Position = UDim2.new(0, 16, 0.5, 0)

	local RIGHT = 8 + 92 + 6 + 84
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(72, 6)
	title.Size = UDim2.new(1, -72 - RIGHT, 0, 20)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = UiKit.TEXT
	title.Font = UiKit.FONT
	title.TextSize = 15
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = def.title
	title.Parent = card

	local sub = title:Clone()
	sub.Name = "Sub"
	sub.Position = UDim2.fromOffset(72, 27)
	sub.Size = UDim2.new(1, -72 - RIGHT, 0, 16)
	sub.Font = UiKit.FONT_BODY
	sub.TextSize = 11
	sub.TextColor3 = Color3.fromRGB(128, 100, 66)
	sub.Text = def.sub or ""
	sub.Parent = card

	if def.progress then
		local dots = UiKit.progressDots(card, def.progress.count, def.progress.filled, 9)
		dots.Position = UDim2.fromOffset(72, 46)
	end

	local isEnabled = def.enabled ~= false
	local button = UiKit.button(card, "Action", def.buttonText, if isEnabled then UiKit.BUTTON else UiKit.BUTTON_MUTED)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -8, 0.5, 0)
	button.Size = UDim2.fromOffset(84, 36)
	button.TextSize = if #def.buttonText > 7 then 12 else 15
	button.TextTransparency = if isEnabled then 0 else 0.45

	if def.price then
		local priceHolder = Instance.new("Frame")
		priceHolder.BackgroundTransparency = 1
		priceHolder.AnchorPoint = Vector2.new(1, 0.5)
		priceHolder.Position = UDim2.new(1, -8 - 84 - 6, 0.5, 0)
		priceHolder.Size = UDim2.fromOffset(92, 26)
		priceHolder.Parent = card
		local chip = UiKit.priceChip(priceHolder, def.price)
		chip.AnchorPoint = Vector2.new(1, 0.5)
		chip.Position = UDim2.fromScale(1, 0.5)
	end
	if def.onClick then
		local onClick = def.onClick
		button.Activated:Connect(function()
			if isEnabled then
				onClick()
			end
		end)
	end
	return card
end

-- A row of small dots: `filled` of `count` are green (done), the rest tan. Used for upgrade levels and reward progress.
function UiKit.progressDots(parent: Instance, count: number, filled: number, size: number?): Frame
	local dot = size or 14
	local gap = 6
	local frame = Instance.new("Frame")
	frame.Name = "Dots"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(count * dot + (count - 1) * gap, dot)
	frame.Parent = parent
	for i = 1, count do
		local on = i <= filled
		local d = Instance.new("Frame")
		d.Name = `Dot{i}`
		d.Position = UDim2.fromOffset((i - 1) * (dot + gap), 0)
		d.Size = UDim2.fromOffset(dot, dot)
		d.BackgroundColor3 = if on then UiKit.BUTTON else UiKit.BUTTON_MUTED
		d.Parent = frame
		corner(d, dot)
		stroke(d, if on then UiKit.HEADER_DARK else Color3.fromRGB(170, 150, 118), 2)
	end
	return frame
end

-- A red badge with a count on the top-right corner of `target` ("something new here"). Calling it again updates the
-- count; a count of 0 hides it. Returns the badge.
function UiKit.notifyDot(target: GuiObject, count: number): Frame
	local badge = target:FindFirstChild("NotifyDot") :: Frame?
	if not badge then
		badge = Instance.new("Frame")
		badge.Name = "NotifyDot"
		badge.AnchorPoint = Vector2.new(1, 0)
		badge.Position = UDim2.new(1, -2, 0, 2) -- Bug 9: fully inside the button; the menu column clips anything that sticks out
		badge.Size = UDim2.fromOffset(22, 22)
		badge.BackgroundColor3 = UiKit.RED
		badge.ZIndex = 8
		badge.Parent = target
		corner(badge, 11)
		local badgeEdge = stroke(badge, Color3.fromRGB(255, 240, 220), 2)
		attachSkin(badge, UiAssets.V2.HUD_BADGE_DOT :: any, function()
			badge.BackgroundTransparency = 1
			badgeEdge.Enabled = false
		end, true)
		local text = Instance.new("TextLabel")
		text.Name = "Count"
		text.BackgroundTransparency = 1
		text.Size = UDim2.fromScale(1, 1)
		text.Font = UiKit.FONT
		text.TextSize = 14
		text.TextColor3 = UiKit.CREAM
		text.ZIndex = 9
		text.Parent = badge
	end
	local shown = count > 0
	badge.Visible = shown
	local label = badge:FindFirstChild("Count") :: TextLabel?
	if label then
		label.Text = if count > 99 then "99+" else tostring(count)
	end
	return badge
end

-- A short reward toast in the middle of the screen: a cream chip with the text, floats up and goes (~1.7 s).
-- Fails quietly when there is no player GUI yet.
function UiKit.rewardPopup(text: string)
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	local gui = playerGui:FindFirstChild("RewardPopups")
	if not gui or not gui:IsA("ScreenGui") then
		gui = Instance.new("ScreenGui")
		gui.Name = "RewardPopups"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = UiKit.LAYER.TOAST -- reward popups (GUI doc 4.5: Toast & hadiah)
		gui.Parent = playerGui
	end
	local chip = UiKit.pill(gui :: ScreenGui, "Reward", 260, 56)
	chip.AnchorPoint = Vector2.new(0.5, 0.5)
	chip.Position = UDim2.fromScale(0.5, 0.42)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, -24, 1, 0)
	label.Position = UDim2.fromOffset(12, 0)
	label.ZIndex = 2
	label.Font = UiKit.FONT
	label.TextSize = 20
	label.TextColor3 = UiKit.TEXT
	label.Text = text
	label.Parent = chip
	local info = TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(chip, info, { Position = UDim2.fromScale(0.5, 0.34) }):Play()
	task.delay(1.7, function()
		chip:Destroy()
	end)
end

-- Responsive scale-------------------------------------------------------------------------------
-- Phones keep scale 1 (44 px targets are already comfortable); big screens scale the UI up so it doesn't look tiny.

local function currentScale(): number
	local camera = Workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	-- Small landscape phones (844x390, width < 900 or height < 450): the whole GUI at 0.75 so the land stays dominant.
	-- Dock icons 58 -> ~44 px, coin bar 42 -> ~32 px, menu buttons 50 -> ~38 px. Desktop and tablets keep the old rule.
	if view.X < 900 or view.Y < 450 then
		return 0.75
	end
	return math.clamp(view.Y / 560, 1, 1.35)
end

function UiKit.autoScale()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local scales: { UIScale } = {}

	local function attach(gui: Instance)
		-- Roblox's own touch controls (the thumbstick and the jump button) live in "TouchGui". Leave them alone:
		-- no UIScale, no ZIndex or safe-inset change, otherwise the jump button shrinks on a phone.
		if gui.Name == "TouchGui" then
			return
		end
		if gui:IsA("ScreenGui") then
			gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- skins (ZIndex 0) must sit above their parent but below its text overlay
			-- Every game button, now and later: no Roblox selection outline after a tap (this is a touch game).
			local function quiet(obj: Instance)
				if obj:IsA("GuiButton") then
					obj.Selectable = false
				end
			end
			for _, obj in gui:GetDescendants() do
				quiet(obj)
			end
			gui.DescendantAdded:Connect(quiet)
		end
		if gui:IsA("ScreenGui") then
			-- the phone's own safe area (notch, rounded corners): nothing is drawn under the cut-out
			gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		end
		if gui:IsA("ScreenGui") and not gui:FindFirstChild("KT_Scale") and gui:GetAttribute("NoScale") ~= true then
			local scale = Instance.new("UIScale")
			scale.Name = "KT_Scale"
			scale.Scale = currentScale()
			scale.Parent = gui
			table.insert(scales, scale)
		end
	end
	for _, gui in playerGui:GetChildren() do
		attach(gui)
	end
	playerGui.ChildAdded:Connect(attach)

	local function update()
		local value = currentScale()
		for _, scale in scales do
			scale.Scale = value
		end
	end
	onViewportChanged(update)
	GuiService:GetPropertyChangedSignal("MenuIsOpen"):Connect(update) -- cheap re-sync after Roblox menu / rotation
end

-- GUI v2 (K-175, docs/dev/UIKit_v2_Plan.md) ------------------------------------------------------------------------------
-- Cozy bamboo look on The Forge layout: one wide shell (header + X block, body, bottom nav), list or grid on the left and a
-- detail pane on the right. Every piece draws a flat look first and swaps to its ForgeGUI image once that image has loaded.

UiKit.PAPER = Color3.fromRGB(250, 240, 214) -- shell fill
UiKit.PAPER_DEEP = Color3.fromRGB(240, 226, 190) -- detail pane, stat boxes
UiKit.TERRA = Color3.fromRGB(196, 100, 64) -- main action, active tab, X block
UiKit.LEAF = Color3.fromRGB(112, 160, 70) -- claim, done, ON
UiKit.SKY = Color3.fromRGB(74, 140, 196) -- fish, water
UiKit.PLUM = Color3.fromRGB(140, 96, 180) -- rare
UiKit.SCRIM_ALPHA = 0.5 -- backdrop behind the shell
UiKit.SHELL_MAX = Vector2.new(800, 560) -- px before KT_Scale (GUI 5, Sheet Lebar)
UiKit.SHELL_HEADER = 44 -- header band of the shell image at its sliceScale
UiKit.NAV_HEIGHT = 36

local V2 = UiAssets.V2

-- The bottom nav (K-175). `button` = the HUD button whose action opens that screen; hidden while that button is hidden
-- (feature gates), so the nav never offers a screen the HUD does not.
UiKit.NAV = {
	{ id = "tas", button = "BagButton", text = "ui.bag", icon = "tas" },
	{ id = "koleksi", button = "BookButton", text = "ui.book", icon = "koleksi" },
	{ id = "quest", button = "QuestButton", text = "ui.quest", icon = "pesanan" },
	{ id = "hadiah", button = "RewardButton", text = "ui.rewards", icon = "bintang" },
	{ id = "toko", button = "StoreButton", text = "ui.robux_store", icon = "toko" },
	{ id = "atur", button = "SettingsButton", text = "ui.settings", icon = "atur" },
}

-- For HUD buttons bound with menuItem (not hudButton): tell the nav what the button does.
function UiKit.setNavAction(buttonName: string, action: () -> ())
	navActions[buttonName] = action
end

local function v2Text(parent: Instance, name: string, text: string, size: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Font = UiKit.FONT
	label.TextSize = size
	label.TextColor3 = color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = text
	label.ZIndex = 2
	label.Parent = parent
	return label
end

-- Press feedback: the button squeezes on touch-down and springs back on release or when the finger slides off.
local function pressable(button: GuiButton, squeeze: number?)
	local scale = Instance.new("UIScale")
	scale.Name = "Press"
	scale.Parent = button
	local down = squeeze or 0.94
	button.MouseButton1Down:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.06, Enum.EasingStyle.Quad), { Scale = down }):Play()
	end)
	local function release()
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	button.MouseButton1Up:Connect(release)
	button.MouseLeave:Connect(release)
end

local navSwitchAt = -10 -- os.clock() of the last nav tap: the shell that opens next skips its slide-in

-- Flat look first (fill + optional edge), the v2 image on top; once the image has loaded the flat look goes away.
local function v2Skin(target: GuiObject, def: UiAssets.Skin, flat: Color3, radius: number, edge: Color3?): ImageLabel?
	target.BackgroundColor3 = flat
	target.BorderSizePixel = 0
	corner(target, radius)
	local border = if edge then stroke(target, edge, 2) else nil
	return attachSkin(target, def, function()
		target.BackgroundTransparency = 1
		if border then
			border.Enabled = false
		end
	end)
end

local CTA_KIND = {
	terra = { skin = V2.CTA_TERRA, flat = UiKit.TERRA, text = UiKit.CREAM },
	green = { skin = V2.CTA_GREEN, flat = UiKit.LEAF, text = UiKit.CREAM },
	cream = { skin = V2.CTA_CREAM, flat = UiKit.CREAM, text = UiKit.INK_DARK },
}

export type Cta = { button: TextButton, setEnabled: (enabled: boolean) -> () }

-- A pill button: "terra" = the one main action, "green" = claim / done, "cream" = secondary.
function UiKit.cta(parent: Instance, name: string, text: string, kind: string?): Cta
	local look = CTA_KIND[kind or "terra"] or CTA_KIND.terra
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = ""
	button.AutoButtonColor = false
	button.Selectable = false
	button.Size = UDim2.new(1, 0, 0, UiKit.TOUCH_CTA)
	button.Parent = parent
	pressable(button, 0.95)
	local skin = v2Skin(button, look.skin, look.flat, UiKit.R_MD)
	local caption = v2Text(button, "Caption", text, UiKit.TEXT_BODY, look.text)
	caption.Size = UDim2.fromScale(1, 1)
	caption.TextXAlignment = Enum.TextXAlignment.Center
	caption.TextStrokeColor3 = Color3.fromRGB(70, 40, 14)
	caption.TextStrokeTransparency = if look.text == UiKit.CREAM then 0.4 else 1
	local enabled = true
	button.Activated:Connect(function()
		if enabled then
			Sfx.play("ui_click", nil, 0.05)
		end
	end)
	local function setEnabled(on: boolean)
		enabled = on
		button.Active = on
		local fade = if on then 0 else 0.45
		if skin then
			skin.ImageTransparency = fade
		end
		caption.TextTransparency = fade
	end
	return { button = button, setEnabled = setEnabled }
end

export type Shell = { gui: ScreenGui, frame: Frame, title: TextLabel, meta: TextLabel, body: Frame }

-- The v2 panel: scrim, bamboo shell (≈75 % of the safe area, max SHELL_MAX), title + meta on the header band, X block,
-- body, and the bottom nav when `navId` names one of UiKit.NAV (that entry shows as active). Built once, shown with Enabled.
function UiKit.shell(name: string, titleText: string, navId: string?, onClose: () -> ()): Shell
	local gui = Instance.new("ScreenGui")
	table.insert(panelGuis, gui)
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.DisplayOrder = UiKit.LAYER.PANEL
	gui.Enabled = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.BackgroundColor3 = UiKit.SHADE
	backdrop.BackgroundTransparency = UiKit.SCRIM_ALPHA
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.Parent = gui
	-- Only the X button closes a panel: a tap on the dim area does nothing (it still blocks the world behind).

	local frame = Instance.new("Frame")
	frame.Name = "Shell"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Active = true
	frame.Parent = gui
	local pop = Instance.new("UIScale")
	pop.Name = "Pop"
	pop.Parent = frame
	v2Skin(frame, V2.SHELL, UiKit.PAPER, UiKit.R_LG, UiKit.BAMBOO)

	local title = v2Text(frame, "Title", titleText, UiKit.TEXT_TITLE, UiKit.INK_DARK)
	title.Position = UDim2.fromOffset(38, 8)
	title.Size = UDim2.new(0.5, -38, 0, 30)

	local meta = v2Text(frame, "Meta", "", UiKit.TEXT_SMALL, UiKit.BAMBOO_DARK)
	meta.AnchorPoint = Vector2.new(1, 0)
	meta.Position = UDim2.new(1, -70, 0, 8)
	meta.Size = UDim2.new(0.4, 0, 0, 30)
	meta.TextXAlignment = Enum.TextXAlignment.Right

	-- X block: the terracotta image (drawn Fit) once loaded; a flat terracotta square with an X until then.
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -14, 0, 4)
	close.Size = UDim2.fromOffset(UiKit.TOUCH + 4, UiKit.TOUCH + 4)
	close.AutoButtonColor = false
	close.Selectable = false
	close.BackgroundColor3 = UiKit.TERRA
	close.Font = UiKit.FONT
	close.TextSize = UiKit.TEXT_HEADING
	close.TextColor3 = UiKit.CREAM
	close.Text = "X"
	close.ZIndex = 3
	close.Parent = frame
	pressable(close, 0.9)
	corner(close, UiKit.R_SM)
	local closeImage = attachSkin(close, V2.CLOSE :: any, function()
		close.BackgroundTransparency = 1
		close.TextTransparency = 1
	end, true)
	if closeImage then
		closeImage.ZIndex = 4
	end
	close.Activated:Connect(function()
		Sfx.play("ui_click", nil, 0.05)
		onClose()
	end)

	local navHeight = if navId then UiKit.NAV_HEIGHT + 10 else 0
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(24, UiKit.SHELL_HEADER + 6)
	body.Size = UDim2.new(1, -48, 1, -(UiKit.SHELL_HEADER + 6 + navHeight + 22))
	body.Parent = frame

	if navId then
		local nav = Instance.new("Frame")
		nav.Name = "Nav"
		nav.BackgroundTransparency = 1
		nav.AnchorPoint = Vector2.new(0, 1)
		nav.Position = UDim2.new(0, 24, 1, -18)
		nav.Size = UDim2.new(1, -48, 0, UiKit.NAV_HEIGHT)
		nav.Parent = frame
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = nav
		local items: { [string]: TextButton } = {}
		for order, def in UiKit.NAV do
			local on = def.id == navId
			local item = Instance.new("TextButton")
			item.Name = `Nav_{def.id}`
			item.LayoutOrder = order
			item.Text = ""
			item.AutoButtonColor = false
			item.Selectable = false
			item.Size = UDim2.new(1 / #UiKit.NAV, -6, 1, 0)
			item.Parent = nav
			pressable(item, 0.93)
			v2Skin(item, if on then V2.TAB_ACTIVE else V2.NAV, if on then UiKit.TERRA else UiKit.BAMBOO, UiKit.R_MD)
			local icon = UiKit.icon(item, def.icon, 22)
			if icon then
				icon.AnchorPoint = Vector2.new(0, 0.5)
				icon.Position = UDim2.new(0, 8, 0.5, 0)
				icon.ZIndex = 2
			end
			local label = v2Text(item, "Label", Locale.t(def.text), UiKit.TEXT_SMALL, UiKit.CREAM)
			label.Position = UDim2.fromOffset(if icon then 32 else 8, 0)
			label.Size = UDim2.new(1, if icon then -38 else -16, 1, 0)
			label.TextXAlignment = if icon then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
			label.TextStrokeColor3 = Color3.fromRGB(70, 40, 14)
			label.TextStrokeTransparency = 0.3
			items[def.id] = item
			item.Activated:Connect(function()
				local action = navActions[def.button]
				if on or not action then
					return
				end
				Sfx.play("ui_click", nil, 0.05)
				navSwitchAt = os.clock()
				onClose()
				action()
			end)
		end
		-- Show only the screens the HUD offers right now (gates). Checked each time the shell opens.
		gui:GetPropertyChangedSignal("Enabled"):Connect(function()
			if not gui.Enabled then
				return
			end
			local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			local hud = playerGui and playerGui:FindFirstChild("HUD")
			for _, def in UiKit.NAV do
				local source = hud and hud:FindFirstChild(def.button, true)
				items[def.id].Visible = def.id == navId or (navActions[def.button] ~= nil and source ~= nil and (source :: GuiObject).Visible)
			end
		end)
	end

	-- Size from the safe area below the Roblox top bar (taps there go to Roblox, so nothing of ours may sit in that band),
	-- divided by KT_Scale so the shell fills the same share of the screen at any UI scale.
	local restY = 0.5
	local function layout()
		local scale = gui:FindFirstChild("KT_Scale")
		local s = if scale and scale:IsA("UIScale") then scale.Scale else 1
		local area = gui.AbsoluteSize
		local top = GuiService:GetGuiInset().Y
		local free = math.max(area.Y - top - 6, area.Y * 0.6)
		frame.Size = UDim2.fromOffset(math.min(UiKit.SHELL_MAX.X, area.X * 0.75 / s), math.min(UiKit.SHELL_MAX.Y, free / s))
		restY = if area.Y > 0 then (area.Y - free / 2 - 6) / area.Y else 0.5
		if frame.Position.Y.Scale < 1 then
			frame.Position = UDim2.fromScale(0.5, restY)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	gui.ChildAdded:Connect(function(child)
		if child:IsA("UIScale") then
			child:GetPropertyChangedSignal("Scale"):Connect(layout)
			layout()
		end
	end)

	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if gui.Enabled then
			layout()
			if os.clock() - navSwitchAt < 0.3 then
				-- Switching screens from the nav: stay in place, only a quick pop so it reads as one surface.
				frame.Position = UDim2.fromScale(0.5, restY)
				pop.Scale = 0.96
				TweenService:Create(pop, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			else
				pop.Scale = 1
				frame.Position = UDim2.fromScale(0.5, 1.4)
				TweenService:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, restY) }):Play()
			end
		end
	end)

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	layout()
	return { gui = gui, frame = frame, title = title, meta = meta, body = body }
end

export type TabRow = { frame: Frame, select: (id: string) -> () }

-- Tabs for v2 screens: cream pills, the chosen one terracotta with cream words. Equal widths across the row.
-- (paint, not select: a local named select shadows the builtin and trips selene's must_use.)
function UiKit.tabRow(parent: Instance, defs: { { id: string, text: string } }, selected: string, onSelect: (id: string) -> ()): TabRow
	local frame = Instance.new("Frame")
	frame.Name = "TabRow"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, UiKit.TOUCH)
	frame.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	-- Both tab pictures are built once; a tap only flips Visible. Swapping Image would wait for the new asset to load (a flicker).
	local parts: { [string]: { button: TextButton, skinOff: ImageLabel?, skinOn: ImageLabel?, label: TextLabel } } = {}
	local function paint(id: string)
		for tabId, part in parts do
			local on = tabId == id
			if part.skinOn then
				part.skinOn.Visible = on
			end
			if part.skinOff then
				part.skinOff.Visible = not on
			end
			part.button.BackgroundColor3 = if on then UiKit.TERRA else UiKit.CREAM
			part.label.TextColor3 = if on then UiKit.CREAM else UiKit.INK_DARK
			part.label.TextStrokeTransparency = if on then 0.4 else 1
		end
	end
	for order, def in defs do
		local button = Instance.new("TextButton")
		button.Name = `Tab_{def.id}`
		button.LayoutOrder = order
		button.Text = ""
		button.AutoButtonColor = false
		button.Selectable = false
		button.Size = UDim2.new(1 / #defs, -6 * (#defs - 1) / #defs, 1, 0)
		button.Parent = frame
		button.BackgroundColor3 = UiKit.CREAM
		pressable(button, 0.94)
		corner(button, UiKit.R_MD)
		local skinOff = attachSkin(button, V2.TAB, nil)
		local skinOn = attachSkin(button, V2.TAB_ACTIVE, nil)
		local label = v2Text(button, "Label", def.text, UiKit.TEXT_SMALL, UiKit.INK_DARK)
		label.Size = UDim2.fromScale(1, 1)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextStrokeColor3 = Color3.fromRGB(70, 40, 14)
		parts[def.id] = { button = button, skinOff = skinOff, skinOn = skinOn, label = label }
		button.Activated:Connect(function()
			Sfx.play("ui_click", nil, 0.05)
			paint(def.id)
			onSelect(def.id)
		end)
	end
	paint(selected)
	return { frame = frame, select = paint }
end

-- Text tabs (not buttons): words on the paper, a terracotta underline under the chosen one, a thin bamboo rule below the row.
function UiKit.textTabs(parent: Instance, defs: { { id: string, text: string } }, selected: string, onSelect: (id: string) -> ()): TabRow
	local frame = Instance.new("Frame")
	frame.Name = "TextTabs"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, UiKit.TOUCH + 4)
	frame.Parent = parent
	local rule = Instance.new("Frame")
	rule.Name = "Rule"
	rule.BackgroundColor3 = UiKit.BAMBOO
	rule.BorderSizePixel = 0
	rule.AnchorPoint = Vector2.new(0, 1)
	rule.Position = UDim2.fromScale(0, 1)
	rule.Size = UDim2.new(1, 0, 0, 2)
	rule.Parent = frame
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	local parts: { [string]: { label: TextLabel, mark: Frame } } = {}
	local function paint(id: string)
		for tabId, part in parts do
			local on = tabId == id
			part.mark.Visible = on
			part.label.TextColor3 = if on then UiKit.INK_DARK else UiKit.BAMBOO_DARK
		end
	end
	for order, def in defs do
		local button = Instance.new("TextButton")
		button.Name = `Tab_{def.id}`
		button.LayoutOrder = order
		button.Text = ""
		button.AutoButtonColor = false
		button.Selectable = false
		button.BackgroundTransparency = 1
		button.Size = UDim2.new(1 / #defs, 0, 1, 0)
		button.Parent = frame
		pressable(button, 0.96)
		local label = v2Text(button, "Label", def.text, UiKit.TEXT_BODY, UiKit.BAMBOO_DARK)
		label.Size = UDim2.new(1, 0, 1, -6)
		label.TextXAlignment = Enum.TextXAlignment.Center
		local mark = Instance.new("Frame")
		mark.Name = "Underline"
		mark.BackgroundColor3 = UiKit.TERRA
		mark.BorderSizePixel = 0
		mark.AnchorPoint = Vector2.new(0.5, 1)
		mark.Position = UDim2.fromScale(0.5, 1)
		mark.Size = UDim2.new(1, -16, 0, 4)
		mark.ZIndex = 3
		mark.Parent = button
		corner(mark, 2)
		parts[def.id] = { label = label, mark = mark }
		button.Activated:Connect(function()
			Sfx.play("ui_click", nil, 0.05)
			paint(def.id)
			onSelect(def.id)
		end)
	end
	paint(selected)
	return { frame = frame, select = paint }
end

-- Pennant tabs (Event): a red pennant hangs from a bamboo rod; the chosen one is full colour and lifted, the others dim.
function UiKit.pennantTabs(parent: Instance, defs: { { id: string, text: string } }, selected: string, onSelect: (id: string) -> ()): TabRow
	local pennant = UiAssets.V2.PENNANT :: UiAssets.Picture
	if pennant.image == "" then
		return UiKit.textTabs(parent, defs, selected, onSelect)
	end
	local height = UiKit.TOUCH + 20
	local frame = Instance.new("Frame")
	frame.Name = "PennantTabs"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, height + 4)
	frame.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = frame
	local parts: { [string]: { picture: ImageLabel, label: TextLabel } } = {}
	local function paint(id: string)
		for tabId, part in parts do
			local on = tabId == id
			part.picture.ImageTransparency = if on then 0 else 0.45
			part.picture.ImageColor3 = if on then Color3.new(1, 1, 1) else Color3.fromRGB(210, 190, 170)
						part.label.TextColor3 = if on then UiKit.CREAM else Color3.fromRGB(240, 226, 200)
		end
	end
	for order, def in defs do
		local button = Instance.new("TextButton")
		button.Name = `Tab_{def.id}`
		button.LayoutOrder = order
		button.Text = ""
		button.AutoButtonColor = false
		button.Selectable = false
		button.BackgroundTransparency = 1
		button.Size = UDim2.new(1 / #defs, -8 * (#defs - 1) / #defs, 0, height)
		button.Parent = frame
		pressable(button, 0.95)
		-- A holder with the picture's own proportions, centred in the tab, so the pennant is never stretched.
		local holder = Instance.new("Frame")
		holder.Name = "Holder"
		holder.BackgroundTransparency = 1
		holder.AnchorPoint = Vector2.new(0.5, 0)
		holder.Position = UDim2.fromScale(0.5, 0)
		holder.Size = UDim2.fromScale(1, 1)
		holder.Parent = button
		local ratio = Instance.new("UIAspectRatioConstraint")
		ratio.AspectRatio = pennant.aspect
		ratio.DominantAxis = Enum.DominantAxis.Height
		ratio.Parent = holder
		local picture = Instance.new("ImageLabel")
		picture.Name = "Pennant"
		picture.BackgroundTransparency = 1
		picture.Size = UDim2.fromScale(1, 1)
		picture.Image = pennant.image
		picture.ScaleType = Enum.ScaleType.Stretch
		picture.Parent = holder
		-- The cloth is the lower part, left of the swallowtail: the word sits there.
		local label = v2Text(holder, "Label", def.text, UiKit.TEXT_SMALL, UiKit.CREAM)
		label.AnchorPoint = Vector2.new(0, 0)
		label.Position = UDim2.fromScale(0.06, 0.34)
		label.Size = UDim2.fromScale(0.74, 0.6)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextStrokeColor3 = Color3.fromRGB(70, 20, 10)
		label.TextStrokeTransparency = 0.4
		label.ZIndex = 3
		parts[def.id] = { picture = picture, label = label }
		button.Activated:Connect(function()
			Sfx.play("ui_click", nil, 0.05)
			paint(def.id)
			onSelect(def.id)
		end)
	end
	paint(selected)
	return { frame = frame, select = paint }
end

-- Two columns (The Forge layout): list or grid on the left, detail on the right.
function UiKit.split(parent: Instance, leftShare: number): (Frame, Frame)
	local left = Instance.new("Frame")
	left.Name = "Left"
	left.BackgroundTransparency = 1
	left.Size = UDim2.new(leftShare, -6, 1, 0)
	left.Parent = parent
	local right = Instance.new("Frame")
	right.Name = "Right"
	right.BackgroundTransparency = 1
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(1 - leftShare, -6, 1, 0)
	right.Parent = parent
	return left, right
end

-- A vertical scroll area for a grid or list inside a v2 column.
-- A board picture (rattan, scroll, festival...) behind a list area, sliced at `scale` so its frame stays thin. The first
-- list or content frame you place on `parent` draws over it.
function UiKit.board(parent: Instance, def: UiAssets.Skin, scale: number?): ImageLabel?
	if def.image == "" then
		return nil
	end
	local copy: UiAssets.Skin = { image = def.image, slice = def.slice, sliceScale = scale or def.sliceScale, tint = def.tint }
	local image = attachSkin(parent :: GuiObject, copy)
	if image then
		image.Name = "Board"
		local bunting = UiAssets.V2.BUNTING :: UiAssets.Picture
		if def.image == UiAssets.V2.PANEL_FESTIVAL.image and bunting.image ~= "" then
			-- The flags are a tiled strip of their own: stretched with the board they went blurry and squashed.
			local strip = Instance.new("ImageLabel")
			strip.Name = "Bunting"
			strip.BackgroundTransparency = 1
			strip.Image = bunting.image
			strip.ScaleType = Enum.ScaleType.Tile
			strip.TileSize = UDim2.fromOffset(26 * bunting.aspect, 26)
			strip.Position = UDim2.fromOffset(14, 9)
			strip.Size = UDim2.new(1, -28, 0, 26)
			strip.ZIndex = 1
			strip.Parent = parent
		end
	end
	return image
end

-- Moves a list inside its parent by (left, top, right, bottom) pixels, so it sits on a board with room around it.
function UiKit.inset(list: GuiObject, left: number, top: number, right: number, bottom: number)
	list.Position = UDim2.fromOffset(left, top)
	list.Size = UDim2.new(1, -(left + right), 1, -(top + bottom))
end

function UiKit.scroll(parent: Instance, name: string): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Name = name
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Size = UDim2.fromScale(1, 1)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 4
	list.ScrollBarImageColor3 = UiKit.BAMBOO_DARK
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = parent
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingRight = UDim.new(0, 2), UDim.new(0, 8), UDim.new(0, 8)
	pad.Parent = list
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	return list
end

-- Drop-in for UiKit.panel on the v2 shell (no bottom nav): the same {gui, title, list, footer, footerLabel} table, so a screen
-- moves to the v2 look by changing one call. The footer line sits at the bottom of the shell body.
function UiKit.v2Panel(name: string, titleText: string, onClose: () -> (), board: UiAssets.Skin?): Panel
	local sh = UiKit.shell(name, titleText, nil, onClose)
	local footer = Instance.new("Frame")
	footer.Name = "Footer"
	footer.BackgroundTransparency = 1
	footer.AnchorPoint = Vector2.new(0, 1)
	footer.Position = UDim2.fromScale(0, 1)
	footer.Size = UDim2.new(1, 0, 0, 24)
	footer.Parent = sh.body
	local footerLabel = v2Text(footer, "Info", "", UiKit.TEXT_SMALL, UiKit.BAMBOO_DARK)
	footerLabel.Size = UDim2.fromScale(1, 1)
	footerLabel.TextWrapped = true
	local list = UiKit.scroll(sh.body, "List")
	list.Size = UDim2.new(1, 0, 1, -28)
	if board and board.image ~= "" then
		local holder = Instance.new("Frame")
		holder.Name = "BoardHolder"
		holder.ZIndex = 0 -- under the list, which was created before it
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.new(1, 0, 1, -28)
		holder.Parent = sh.body
		UiKit.board(holder, board, 0.2)
		UiKit.inset(list, 12, if board == UiAssets.V2.PANEL_FESTIVAL then 40 else 12, 12, 12)
	end
	return { gui = sh.gui, title = sh.title, list = list, footer = footer, footerLabel = footerLabel }
end

export type ItemCellDef = {
	name: string,
	badge: string?, -- "×3" bottom-right
	accent: Color3?, -- category / rarity: the badge colour
	thumbKey: string?,
	icon: string?,
	cropId: string?,
	selected: boolean?,
}

-- One bag-style cell (The Forge stash): name on top, picture in the middle, count badge bottom-right, terracotta ring when
-- selected.
function UiKit.itemCell(grid: Instance, order: number, def: ItemCellDef): TextButton
	local cell = Instance.new("TextButton")
	cell.Name = "ItemCell"
	cell.LayoutOrder = order
	cell.Text = ""
	cell.AutoButtonColor = false
	cell.Selectable = false
	cell.Parent = grid
	pressable(cell, 0.93)
	v2Skin(cell, V2.ITEM_CELL, UiKit.ROW, UiKit.R_MD, Color3.fromRGB(222, 200, 154))
	if def.selected then
		-- Its own frame: the cell already has a UIStroke (the flat edge), and an object shows only one.
		-- Warm tint + thick ring: readable at a glance on a phone, not just by the outline.
		local ring = Instance.new("Frame")
		ring.Name = "Selected"
		ring.BackgroundColor3 = UiKit.GOLD
		ring.BackgroundTransparency = 0.75
		ring.Position = UDim2.fromOffset(3, 3)
		ring.Size = UDim2.new(1, -6, 1, -6)
		ring.ZIndex = 1 -- under the name and picture: the wash tints the cell, it never covers the item
		ring.Parent = cell
		corner(ring, 10)
		stroke(ring, UiKit.TERRA, 3)
	end
	local name = v2Text(cell, "Name", def.name, UiKit.TEXT_CAPTION, UiKit.INK_DARK)
	name.Position = UDim2.fromOffset(8, 9)
	name.Size = UDim2.new(1, -16, 0, 14)
	name.TextXAlignment = Enum.TextXAlignment.Center
	local picture = Instance.new("Frame")
	picture.Name = "Picture"
	picture.BackgroundTransparency = 1
	picture.AnchorPoint = Vector2.new(0.5, 0.5)
	picture.Position = UDim2.new(0.5, 0, 0.5, 4)
	picture.Size = UDim2.fromScale(0.5, 0.5)
	picture.ZIndex = 2
	picture.Parent = cell
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.Parent = picture
	UiKit.itemPicture(picture, def.thumbKey or def.name, def.icon, def.cropId, def.name, 36)
	if def.badge then
		local badge = v2Text(cell, "Badge", def.badge, UiKit.TEXT_CAPTION, UiKit.CREAM)
		badge.AnchorPoint = Vector2.new(1, 1)
		badge.Position = UDim2.new(1, -6, 1, -6)
		badge.Size = UDim2.fromOffset(0, 18)
		badge.AutomaticSize = Enum.AutomaticSize.X
		badge.BackgroundTransparency = 0
		badge.BackgroundColor3 = def.accent or UiKit.BAMBOO_DARK
		badge.ZIndex = 3
		corner(badge, 9)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6)
		pad.Parent = badge
	end
	return cell
end

-- A small labelled value (PROGRESS / FROM / TYPE boxes in The Forge): coloured stripe on the left, label above, value below.
function UiKit.statBox(parent: Instance, label: string, value: string, color: Color3?): Frame
	local box = Instance.new("Frame")
	box.Name = "StatBox"
	box.Parent = parent
	v2Skin(box, V2.STAT_BOX, UiKit.PAPER_DEEP, UiKit.R_SM)
	local stripe = Instance.new("Frame")
	stripe.Name = "Stripe"
	stripe.BorderSizePixel = 0
	stripe.BackgroundColor3 = color or UiKit.BAMBOO
	stripe.Position = UDim2.fromOffset(6, 6)
	stripe.Size = UDim2.new(0, 4, 1, -12)
	stripe.ZIndex = 2
	stripe.Parent = box
	corner(stripe, 2)
	local top = v2Text(box, "Label", label, UiKit.TEXT_CAPTION, UiKit.BAMBOO_DARK)
	top.Position = UDim2.fromOffset(16, 3)
	top.Size = UDim2.new(1, -20, 0.5, -2)
	local bottom = v2Text(box, "Value", value, UiKit.TEXT_SMALL, UiKit.INK_DARK)
	bottom.Position = UDim2.new(0, 16, 0.5, -1)
	bottom.Size = UDim2.new(1, -20, 0.5, -2)
	return box
end

-- A section heading inside a v2 list ("Aktif", "Tersedia").
function UiKit.sectionTitle(parent: Instance, order: number, text: string): TextLabel
	local label = v2Text(parent, "Section", text, UiKit.TEXT_SMALL, UiKit.BAMBOO_DARK)
	label.LayoutOrder = order
	label.Size = UDim2.new(1, -4, 0, 22)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

export type DayDef = {
	title: string, -- "Hari 3" / "Peti 2"
	body: string, -- the reward line
	status: string, -- "Diambil", "Hari ini", "Belum", a countdown...
	state: string, -- "claimed" | "today" | "reached" | "wait": the card's look
	progress: number?, -- 0..1: a bar under the body (playtime chests)
	countdown: boolean?, -- the status is a countdown: an hourglass icon
	icon: string?, -- UiKit.ICONS key drawn big in the middle ("koin", "bunga")
	onTap: (() -> ())?, -- set = the whole card is the claim button (no separate Klaim button)
}

-- One day / chest card of Hadiah: coloured title band (the state), big reward icon, reward line, status pill at the bottom.
-- Drawn in code (no card picture): the state colour has to read from across the panel.
local DAY_LOOK = {
	today = { band = UiKit.TERRA, fill = Color3.fromRGB(255, 240, 190), edge = UiKit.TERRA, pill = UiKit.TERRA, pillText = UiKit.CREAM },
	reached = { band = UiKit.GOLD_DEEP, fill = Color3.fromRGB(255, 246, 214), edge = UiKit.GOLD_DEEP, pill = UiKit.TERRA, pillText = UiKit.CREAM },
	claimed = { band = UiKit.LEAF, fill = Color3.fromRGB(226, 236, 200), edge = UiKit.LEAF, pill = UiKit.LEAF, pillText = UiKit.CREAM },
	wait = { band = UiKit.BAMBOO_DARK, fill = UiKit.ROW, edge = Color3.fromRGB(222, 200, 154), pill = Color3.fromRGB(226, 210, 174), pillText = UiKit.TEXT },
}

function UiKit.rewardDay(parent: Instance, order: number, def: DayDef): Frame
	local look = DAY_LOOK[def.state] or DAY_LOOK.wait
	local card = Instance.new("Frame")
	card.Name = "RewardDay"
	card.LayoutOrder = order
	card.ClipsDescendants = true
	card.Parent = parent
	-- The bamboo day card (gold header strip with leaves); a state ring shows only on the card to claim.
	v2Skin(card, V2.DAY_CARD, look.fill, UiKit.R_MD)
	if def.state == "today" or def.state == "reached" then
		local edge = stroke(card, look.edge, 3)
		if def.state == "today" then
			-- A slow glow on the card to claim today: the eye lands on it first.
			TweenService:Create(edge, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.7 }):Play()
		end
	end
	local title = v2Text(card, "Title", def.title, UiKit.TEXT_BODY, UiKit.INK_DARK)
	title.Size = UDim2.new(1, 0, 0, 28)
	title.TextXAlignment = Enum.TextXAlignment.Center
	local top = 31
	local icon = if def.icon then UiKit.icon(card, def.icon, if def.icon == "peti" then 38 else 30) else nil
	if icon then
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.new(0.5, 0, 0, top)
		icon.ImageTransparency = if def.state == "claimed" then 0.35 else 0
		top += if def.icon == "peti" then 38 else 32
	end
	local body = v2Text(card, "Reward", def.body, UiKit.TEXT_CAPTION, UiKit.INK_DARK)
	body.Position = UDim2.fromOffset(6, top)
	body.Size = UDim2.new(1, -12, 0, 30)
	body.TextSize = 11
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Center
	body.TextYAlignment = Enum.TextYAlignment.Top
	if def.progress then
		local track = Instance.new("Frame")
		track.Name = "Progress"
		track.BorderSizePixel = 0
		track.BackgroundColor3 = Color3.fromRGB(230, 214, 178)
		track.AnchorPoint = Vector2.new(0, 1)
		track.Position = UDim2.new(0, 16, 1, -38)
		track.Size = UDim2.new(1, -32, 0, 8)
		track.Parent = card
		corner(track, 4)
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BorderSizePixel = 0
		fill.BackgroundColor3 = UiKit.LEAF
		fill.Size = UDim2.fromScale(math.clamp(def.progress, 0, 1), 1)
		fill.Parent = track
		corner(fill, 4)
	end
	local pill = v2Text(card, "Status", def.status, UiKit.TEXT_CAPTION, look.pillText)
	pill.AnchorPoint = Vector2.new(0.5, 1)
	pill.Position = UDim2.new(0.5, 0, 1, -12)
	pill.Size = UDim2.new(0.78, 0, 0, 16)
	pill.TextSize = 11
	pill.BackgroundTransparency = 0
	pill.BackgroundColor3 = look.pill
	pill.TextXAlignment = Enum.TextXAlignment.Center
	corner(pill, 8)
	-- A tiny picture on the left of the pill says the state at a glance: lock = not yet, hourglass = counting down, basket = taken.
	local stateIcon = if def.state == "claimed" then "keranjang_ok" elseif def.state == "wait" then "gembok" elseif def.state == "today" and not def.progress then nil else nil
	if def.countdown then
		stateIcon = "jam_pasir"
	end
	if stateIcon then
		local mini = UiKit.icon(pill, stateIcon, 16)
		if mini then
			mini.AnchorPoint = Vector2.new(0, 0.5)
			mini.Position = UDim2.new(0, 2, 0.5, 0)
			mini.ZIndex = 3
		end
	end
	if def.onTap then
		local tap = Instance.new("TextButton")
		tap.Name = "Tap"
		tap.BackgroundTransparency = 1
		tap.Text = ""
		tap.AutoButtonColor = false
		tap.Size = UDim2.fromScale(1, 1)
		tap.ZIndex = 10
		tap.Parent = card
		tap.Activated:Connect(def.onTap)
	end
	return card
end

export type StoreRowDef = {
	title: string,
	sub: string?,
	price: string?, -- "R$ 49"; empty or nil = no price chip (already owned)
	buttonText: string,
	enabled: boolean?,
	icon: string?, -- UiKit.ICONS key
	onClick: (() -> ())?,
}

-- One product row of the v2 store: icon tile, title + description, price and a Beli button. Flat code-drawn card.
function UiKit.storeRow(parent: Instance, order: number, def: StoreRowDef): Frame
	local card = Instance.new("Frame")
	card.Name = `Product_{def.title}`
	card.LayoutOrder = order
	card.Size = UDim2.new(1, -4, 0, 72)
	card.BackgroundColor3 = UiKit.ROW
	card.BorderSizePixel = 0
	card.Parent = parent
	corner(card, UiKit.R_MD)
	local cardEdge = stroke(card, Color3.fromRGB(222, 200, 154), 2)
	attachSkin(card, UiAssets.V2.LIST_CARD, function()
		card.BackgroundTransparency = 1
		cardEdge.Enabled = false
	end)
	local cardStripe = Instance.new("Frame")
	cardStripe.Name = "Stripe"
	cardStripe.BackgroundColor3 = UiKit.BAMBOO
	cardStripe.BorderSizePixel = 0
	cardStripe.Position = UDim2.fromOffset(6, 5)
	cardStripe.Size = UDim2.new(0, 11, 1, -10)
	cardStripe.ZIndex = 2
	cardStripe.Parent = card
	corner(cardStripe, 5)
	local tile = Instance.new("Frame")
	tile.Name = "Tile"
	tile.AnchorPoint = Vector2.new(0, 0.5)
	tile.ZIndex = 2
	tile.Position = UDim2.new(0, 28, 0.5, 0)
	tile.Size = UDim2.fromOffset(52, 52)
	tile.BackgroundColor3 = UiKit.PAPER_DEEP
	tile.BorderSizePixel = 0
	tile.Parent = card
	corner(tile, UiKit.R_MD)
	local icon = if def.icon then UiKit.icon(tile, def.icon, 38) else nil
	if icon then
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
	end
	local right = 8 + 96 + 8 + 78
	local title = v2Text(card, "Title", def.title, UiKit.TEXT_BODY, UiKit.INK_DARK)
	title.Position = UDim2.fromOffset(90, 8)
	title.Size = UDim2.new(1, -90 - right, 0, 22)
	if not def.sub or def.sub == "" then
		title.Position = UDim2.fromOffset(90, 0)
		title.Size = UDim2.new(1, -90 - right, 1, 0)
	end
	if def.sub and def.sub ~= "" then
		local sub = v2Text(card, "Sub", def.sub, UiKit.TEXT_CAPTION, UiKit.TEXT)
		sub.Font = UiKit.FONT_REGULAR
		sub.Position = UDim2.fromOffset(90, 30)
		sub.Size = UDim2.new(1, -90 - right, 0, 34)
		sub.TextWrapped = true
		sub.TextTruncate = Enum.TextTruncate.AtEnd
		sub.TextYAlignment = Enum.TextYAlignment.Top
	end
	local enabled = def.enabled ~= false
	local action = UiKit.cta(card, "Action", def.buttonText, if enabled then "green" else "cream")
	action.button.AnchorPoint = Vector2.new(1, 0.5)
	action.button.Position = UDim2.new(1, -8, 0.5, 0)
	action.button.Size = UDim2.fromOffset(96, 36)
	action.setEnabled(enabled)
	if #def.buttonText > 8 then
		local caption = action.button:FindFirstChild("Caption") :: TextLabel?
		if caption then
			caption.TextSize = 12 -- "Belum tersedia" must fit the 96 px button
		end
	end
	if def.price and def.price ~= "" then
		local price = v2Text(card, "Price", def.price, UiKit.TEXT_BODY, UiKit.BAMBOO_DARK)
		price.AnchorPoint = Vector2.new(1, 0.5)
		price.Position = UDim2.new(1, -8 - 96 - 8, 0.5, 0)
		price.Size = UDim2.fromOffset(78, 24)
		price.TextXAlignment = Enum.TextXAlignment.Right
	end
	local onClick = def.onClick
	if onClick then
		action.button.Activated:Connect(function()
			if enabled then
				onClick()
			end
		end)
	end
	return card
end

export type ListCardDef = { title: string, sub: string?, selected: boolean?, accent: Color3? }

-- One row of a v2 list: cream card, coloured stripe on the left (terracotta when selected), title and a small sub line.
function UiKit.listCard(parent: Instance, order: number, def: ListCardDef, onTap: () -> ()): TextButton
	local card = Instance.new("TextButton")
	card.Name = "ListCard"
	card.LayoutOrder = order
	card.Text = ""
	card.AutoButtonColor = false
	card.Selectable = false
	card.Size = UDim2.new(1, -4, 0, 54)
	card.Parent = parent
	pressable(card, 0.97)
	v2Skin(card, V2.LIST_CARD, if def.selected then UiKit.PAPER_DEEP else UiKit.ROW, UiKit.R_MD, Color3.fromRGB(222, 200, 154))
	local stripe = Instance.new("Frame")
	stripe.Name = "Stripe"
	stripe.BorderSizePixel = 0
	stripe.BackgroundColor3 = if def.selected then UiKit.TERRA else (def.accent or UiKit.BAMBOO)
	-- The v2 list-card picture has a pale block on its left edge (x 6..17 on screen): the stripe covers it in full.
	stripe.Position = UDim2.fromOffset(6, 5)
	stripe.Size = UDim2.new(0, 11, 1, -10)
	stripe.ZIndex = 2
	stripe.Parent = card
	corner(stripe, 5)
	local title = v2Text(card, "Title", def.title, UiKit.TEXT_BODY, UiKit.INK_DARK)
	title.Position = UDim2.fromOffset(32, 6)
	title.Size = UDim2.new(1, -40, 0, 22)
	if not def.sub or def.sub == "" then
		-- No second line: the title sits in the middle of the card, not stuck to the top.
		title.Position = UDim2.fromOffset(32, 0)
		title.Size = UDim2.new(1, -40, 1, 0)
	end
	if def.sub and def.sub ~= "" then
		local sub = v2Text(card, "Sub", def.sub, UiKit.TEXT_CAPTION, UiKit.TEXT)
		sub.Font = UiKit.FONT_REGULAR
		sub.Position = UDim2.fromOffset(32, 28)
		sub.Size = UDim2.new(1, -40, 0, 18)
	end
	if def.sub == Locale.t("ui.done") then
		-- A finished entry wears the round check badge on its right edge.
		local badge = UiKit.icon(card, "centang", 24)
		if badge then
			badge.AnchorPoint = Vector2.new(1, 0.5)
			badge.Position = UDim2.new(1, -12, 0.5, 0)
			badge.ZIndex = 3
		end
	end
	card.Activated:Connect(function()
		Sfx.play("ui_click", nil, 0.05)
		onTap()
	end)
	return card
end

export type DetailDef = {
	title: string,
	chip: string?, -- small tag under the title (category, rarity)
	chipColor: Color3?,
	thumbKey: string?,
	icon: string?,
	cropId: string?,
	stats: { { label: string, value: string, color: Color3? } }?, -- up to 3 boxes in one row
	text: string?, -- description / hint
	cta: { text: string, kind: string?, enabled: boolean?, onClick: () -> () }?,
	extra: { text: string, kind: string?, icon: string?, onClick: () -> () }?, -- a second action beside `cta` (half width each)
}

-- The right-hand detail pane: picture + title + chip, a row of stat boxes, a description, and one action at the bottom.
-- `def == nil` shows `emptyText` in the middle instead.
function UiKit.detailPane(parent: Instance, def: DetailDef?, emptyText: string?): Frame
	local pane = Instance.new("Frame")
	pane.Name = "Detail"
	pane.Size = UDim2.fromScale(1, 1)
	pane.Parent = parent
	v2Skin(pane, V2.DETAIL, UiKit.PAPER_DEEP, UiKit.R_MD, UiKit.BAMBOO)
	local inner = Instance.new("Frame")
	inner.Name = "Inner"
	inner.BackgroundTransparency = 1
	inner.Position = UDim2.fromOffset(18, 16)
	inner.Size = UDim2.new(1, -36, 1, -32)
	inner.ZIndex = 2
	inner.Parent = pane
	if not def then
		local hint = v2Text(inner, "Empty", emptyText or "", UiKit.TEXT_SMALL, UiKit.BAMBOO_DARK)
		hint.Size = UDim2.fromScale(1, 1)
		hint.TextWrapped = true
		hint.TextXAlignment = Enum.TextXAlignment.Center
		return pane
	end
	local picture = Instance.new("Frame")
	picture.Name = "Picture"
	picture.BackgroundColor3 = UiKit.CREAM
	picture.Size = UDim2.fromOffset(64, 64)
	picture.ZIndex = 2
	picture.Parent = inner
	corner(picture, UiKit.R_MD)
	stroke(picture, Color3.fromRGB(222, 200, 154), 1.5)
	UiKit.itemPicture(picture, def.thumbKey or def.title, def.icon, def.cropId, def.title, 48)
	local title = v2Text(inner, "Title", def.title, UiKit.TEXT_HEADING, UiKit.INK_DARK)
	title.Position = UDim2.fromOffset(76, 4)
	title.Size = UDim2.new(1, -76, 0, 24)
	if def.chip then
		local chip = v2Text(inner, "Chip", def.chip, UiKit.TEXT_CAPTION, UiKit.CREAM)
		chip.Position = UDim2.fromOffset(76, 34)
		chip.Size = UDim2.fromOffset(0, 20)
		chip.AutomaticSize = Enum.AutomaticSize.X
		chip.BackgroundTransparency = 0
		chip.BackgroundColor3 = def.chipColor or UiKit.BAMBOO_DARK
		corner(chip, UiKit.R_SM)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
		pad.Parent = chip
	end
	local y = 74
	if def.stats and #def.stats > 0 then
		local row = Instance.new("Frame")
		row.Name = "Stats"
		row.BackgroundTransparency = 1
		row.Position = UDim2.fromOffset(0, y)
		row.Size = UDim2.new(1, 0, 0, 40)
		row.ZIndex = 2
		row.Parent = inner
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.Padding = UDim.new(0, 6)
		layout.Parent = row
		local count = math.min(#def.stats, 3)
		for index = 1, count do
			local stat = def.stats[index]
			local box = UiKit.statBox(row, stat.label, stat.value, stat.color)
			box.LayoutOrder = index
			box.Size = UDim2.new(1 / count, -6 * (count - 1) / count, 1, 0)
		end
		y += 48
	end
	local ctaHeight = if def.cta then UiKit.TOUCH_CTA + 8 else 0
	if def.text then
		local text = v2Text(inner, "Text", def.text, UiKit.TEXT_SMALL, UiKit.TEXT)
		text.Font = UiKit.FONT_REGULAR
		text.Position = UDim2.fromOffset(0, y)
		text.Size = UDim2.new(1, 0, 1, -(y + ctaHeight))
		text.TextWrapped = true
		text.TextTruncate = Enum.TextTruncate.None
		text.TextYAlignment = Enum.TextYAlignment.Top
	end
	if def.cta then
		local action = UiKit.cta(inner, "Action", def.cta.text, def.cta.kind)
		action.button.AnchorPoint = Vector2.new(0, 1)
		action.button.Position = UDim2.fromScale(0, 1)
		action.button.ZIndex = 2
		local enabled = def.cta.enabled ~= false
		action.setEnabled(enabled)
		local onClick = def.cta.onClick
		action.button.Activated:Connect(function()
			if enabled then
				onClick()
			end
		end)
		if def.extra then
			action.button.Size = UDim2.new(0.5, -4, 0, UiKit.TOUCH_CTA)
			local other = UiKit.cta(inner, "Extra", def.extra.text, def.extra.kind)
			other.button.AnchorPoint = Vector2.new(1, 1)
			other.button.Position = UDim2.fromScale(1, 1)
			other.button.Size = UDim2.new(0.5, -4, 0, UiKit.TOUCH_CTA)
			other.button.ZIndex = 2
			other.button.Activated:Connect(def.extra.onClick)
			if def.extra.icon then
				local mini = UiKit.icon(other.button, def.extra.icon, 20)
				if mini then
					mini.AnchorPoint = Vector2.new(0, 0.5)
					mini.Position = UDim2.new(0, 10, 0.5, 0)
					mini.ZIndex = 5
				end
			end
		end
	end
	return pane
end

return UiKit

