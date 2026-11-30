--!strict
-- Skill Tree panel (UI-4, GUI doc Bab 6.2 and the approved mockup Bab 10; Skill Tree Bab 3). Opened from the HUD (SkillButton).
--   Six branches side by side (Bertani, Mancing, Ternak, Tukang, Masak, Sosial). In each branch the Root is at the bottom,
--   the Cabang in the middle, and the Capstone at the top; lines join the tiers and light up once a node has a level.
--   Tap a node: the drawer shows the skill, its effect, its requirement or breakpoint, its cost (1 SP + Koin 1.000 x level berikutnya, K-12) and the
--   Tingkatkan button. The server decides every purchase: SkillBuy returns the reason ("ok" / "max" / "locked" / "noSP" /
--   "noKoin"), and the drawer shows it. The client only reflects the snapshot.
-- The panel is built on open and destroyed on close (UiKit.closePanel): no instance stays behind.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Locale = require(ReplicatedStorage.Shared.Locale)
local UiAssets = require(ReplicatedStorage.Shared.Config.UiAssets)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local State = require(script.Parent.Parent.State)
local UiKit = require(script.Parent.Parent.UiKit)
local FeatureClient = require(script.Parent.Parent.FeatureClient)

local player = Players.LocalPlayer

local SkillController = {}

local panel: any = nil -- the open panel (UiKit.panel), nil while closed
local selected: string? = nil -- the skill in the drawer
local message: string? = nil -- a Locale key shown in the drawer (server reason, or the requirement of a locked node)
local scrollX = 0 -- where the player left the tree (kept across re-renders)

-- Layout. Node = UiKit.TOUCH_CTA (40 px, GUI 6.2). The tree fills the height it is given: tiers sit at fixed FRACTIONS of
-- the tree area, so a taller panel spreads them out and nothing is cut at the edge (ring and + badge reach past the node).
local NODE = UiKit.TOUCH_CTA
local COL_W = 112 -- Bertani and Mancing hold two nodes side by side, so a column is never narrower than this
local COL_GAP = 8
local HEAD_H = 26
local CHIPS_H = 26
local DETAIL_H = 112 -- the fixed detail strip at the bottom (K-56: Tingkatkan always visible)
local TIER_Y = { [1] = 0.8, [2] = 0.5, [3] = 0.2 } -- node centres as a fraction of the tree area's height

-- Where each skill sits in its branch: tier 1 = Root (bottom), 2 = Cabang (middle), 3 = Capstone (top).
-- side: "c" = centre, "a" = left of centre, "b" = right of centre (Bertani and Mancing have two Cabang nodes).
type Slot = { id: string, tier: number, side: string }
local LAYOUT: { [string]: { Slot } } = {
	bertani = {
		{ id = "tangan_hijau", tier = 1, side = "c" },
		{ id = "bibit_hemat", tier = 2, side = "a" },
		{ id = "mata_kualitas", tier = 2, side = "b" },
		{ id = "panen_raya", tier = 3, side = "c" },
	},
	mancing = {
		{ id = "joran_kuat", tier = 1, side = "c" },
		{ id = "umpan_hemat", tier = 2, side = "a" },
		{ id = "firasat", tier = 2, side = "b" },
		{ id = "ikan_besar", tier = 3, side = "c" },
	},
	ternak = {
		{ id = "tempat_pakan_besar", tier = 1, side = "c" },
		{ id = "telur_cepat", tier = 2, side = "c" },
		{ id = "susu_melimpah", tier = 3, side = "c" },
	},
	tukang = {
		{ id = "kayu_kuat", tier = 1, side = "c" },
		{ id = "tukang_cepat", tier = 2, side = "c" },
	},
	masak = {
		{ id = "koki_cepat", tier = 1, side = "c" },
		{ id = "rasa_prima", tier = 2, side = "c" },
	},
	sosial = {
		{ id = "tetangga_baik", tier = 2, side = "c" },
	},
}

-- Server reasons (SkillService.buy) and the matching Locale key.
local REASON_KEY: { [string]: string } = {
	max = "skill.maxed",
	locked = "skill.locked",
	noSP = "skill.need_sp",
	noKoin = "skill.need_koin",
}

local function spBalance(): number
	local value = player:GetAttribute("SP")
	return if typeof(value) == "number" then value else 0
end

local function koinBalance(): number
	local value = player:GetAttribute("Koin")
	return if typeof(value) == "number" then value else 0
end

local function playerLevel(): number
	local value = player:GetAttribute("Level")
	return if typeof(value) == "number" then value else 1
end

local function levelsNow(): { [string]: number }
	local snapshot = State.current :: any
	return if snapshot and snapshot.skills then snapshot.skills else {}
end

-- The state of one node: "maxed", "locked" (with the missing requirement), "noSP", "noKoin", or "buyable".
local function nodeState(def: Skills.SkillDef, levels: { [string]: number }): (string, Skills.Missing?)
	local lv = levels[def.id] or 0
	if lv >= def.maxLevel then
		return "maxed", nil
	end
	local missing = Skills.missing(def, levels, playerLevel())
	if missing then
		return "locked", missing
	end
	if spBalance() < Skills.SP_PER_LEVEL then
		return "noSP", nil
	end
	if koinBalance() < Skills.koinForLevel(lv + 1) then
		return "noKoin", nil
	end
	return "buyable", nil
end

local function requirementText(missing: Skills.Missing): string
	if missing.kind == "level" then
		return Locale.t("skill.req_level", { n = missing.level })
	elseif missing.kind == "skill" then
		return Locale.t("skill.req_skill", { skill = Locale.t(`skill.{missing.id}`), n = missing.lv })
	elseif missing.kind == "any" then
		return Locale.t("skill.req_any", {
			a = Locale.t(`skill.{missing.a.id}`),
			na = missing.a.lv,
			b = Locale.t(`skill.{missing.b.id}`),
			nb = missing.b.lv,
		})
	end
	return Locale.t("skill.req_total", { n = missing.n })
end

-- Centre x of a slot inside its column (column is COL_W wide).
local function slotX(slot: Slot): number
	local cx = COL_W / 2
	return if slot.side == "a" then cx - NODE + 10 elseif slot.side == "b" then cx + NODE - 10 else cx
end

local ROAD_LIT = UiKit.HEADER
local ROAD_UNLIT = Color3.fromRGB(176, 150, 104) -- bamboo brown, readable on the scroll

-- A road piece: `x` px from the left, `y` a fraction of the tree area's height, `w` px wide, `h` a fraction tall.
local function road(area: Frame, x: number, y: number, w: number, h: number, lit: boolean)
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = if lit then ROAD_LIT else ROAD_UNLIT
	frame.Position = UDim2.new(0, x, y, 0)
	frame.Size = UDim2.new(0, w, h, 0)
	frame.ZIndex = 1
	frame.Parent = area
end

local function vroad(area: Frame, x: number, y1: number, y2: number, lit: boolean)
	road(area, x - 2, math.min(y1, y2), 4, math.abs(y2 - y1), lit)
end

-- Joins tier t (lower) and tier t+1 (upper) of one branch: a bar between them, with a line from each node.
local function connectTiers(area: Frame, slots: { Slot }, lower: number, levels: { [string]: number })
	local lowers, uppers = {}, {}
	for _, slot in slots do
		if slot.tier == lower then
			table.insert(lowers, slot)
		elseif slot.tier == lower + 1 then
			table.insert(uppers, slot)
		end
	end
	if #lowers == 0 or #uppers == 0 then
		return
	end
	local lowerY, upperY = TIER_Y[lower], TIER_Y[lower + 1]
	local mid = (lowerY + upperY) / 2
	local minX, maxX = math.huge, -math.huge
	local lit = false
	for _, slot in lowers do
		local x = slotX(slot)
		minX, maxX = math.min(minX, x), math.max(maxX, x)
		vroad(area, x, lowerY, mid, true)
		if (levels[slot.id] or 0) > 0 then
			lit = true
		end
	end
	for _, slot in uppers do
		local x = slotX(slot)
		minX, maxX = math.min(minX, x), math.max(maxX, x)
		vroad(area, x, mid, upperY, (levels[slot.id] or 0) > 0)
	end
	local bar = Instance.new("Frame")
	bar.BorderSizePixel = 0
	bar.BackgroundColor3 = if lit then ROAD_LIT else ROAD_UNLIT
	bar.Position = UDim2.new(0, minX - 2, mid, -2)
	bar.Size = UDim2.fromOffset(maxX - minX + 4, 4)
	bar.ZIndex = 1
	bar.Parent = area
end

local function buildNode(area: Frame, slot: Slot, levels: { [string]: number })
	local def = Skills.byId[slot.id]
	if not def then
		return
	end
	local state = nodeState(def, levels)
	local node = Instance.new("TextButton")
	node.Name = slot.id
	node.Text = ""
	node.AutoButtonColor = false
	node.BackgroundTransparency = 1 -- the round bamboo plate picture is the node
	node.AnchorPoint = Vector2.new(0.5, 0.5)
	node.Position = UDim2.new(0, slotX(slot), TIER_Y[slot.tier], 0)
	node.Size = UDim2.fromOffset(NODE, NODE)
	node.ZIndex = 3
	node.Parent = area
	local plate = Instance.new("ImageLabel")
	plate.Name = "Plate"
	plate.BackgroundTransparency = 1
	plate.Size = UDim2.fromScale(1, 1)
	plate.ScaleType = Enum.ScaleType.Fit
	plate.Image = (if state == "maxed" then UiAssets.V2.HUD_ROUND_ACTIVE else UiAssets.V2.HUD_ROUND).image
	plate.ImageTransparency = if state == "locked" then 0.55 elseif state == "buyable" or state == "maxed" then 0 else 0.25
	plate.ImageColor3 = if state == "locked" then Color3.fromRGB(170, 160, 150) else Color3.new(1, 1, 1)
	plate.ZIndex = 2
	plate.Parent = node
	-- A child draws over its parent's own text, so the level text is a label above the plate.
	local caption = Instance.new("TextLabel")
	caption.Name = "Level"
	caption.BackgroundTransparency = 1
	caption.Size = UDim2.fromScale(1, 1)
	caption.Font = UiKit.FONT
	caption.TextSize = UiKit.TEXT_CAPTION
	caption.TextColor3 = if state == "maxed" then UiKit.CREAM else UiKit.INK_DARK
	caption.Text = `{levels[slot.id] or 0}/{def.maxLevel}`
	caption.ZIndex = 5
	caption.Parent = node
	-- The skill's own picture (K-35) above a small level line; without a picture the "x/5" stays centred.
	local picture = UiKit.icon(node, slot.id, 24)
	if picture then
		picture.AnchorPoint = Vector2.new(0.5, 0)
		picture.Position = UDim2.new(0.5, 0, 0, 3)
		picture.ImageTransparency = if state == "locked" then 0.5 else 0
		picture.ZIndex = 4
		caption.TextSize = 10
		caption.TextYAlignment = Enum.TextYAlignment.Bottom
		caption.Size = UDim2.new(1, 0, 1, -2)
	end
	if selected == slot.id then
		-- The tapped node wears a terracotta ring: the detail strip is about this one.
		local ring = Instance.new("Frame")
		ring.Name = "Ring"
		ring.BackgroundTransparency = 1
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.Size = UDim2.new(1, 2, 1, 2)
		ring.ZIndex = 4
		ring.Parent = node
		local ringCorner = Instance.new("UICorner")
		ringCorner.CornerRadius = UDim.new(0.5, 0)
		ringCorner.Parent = ring
		local ringStroke = Instance.new("UIStroke")
		ringStroke.Color = UiKit.TERRA
		ringStroke.Thickness = 3
		ringStroke.Parent = ring
	end
	if state == "buyable" then
		-- "+" badge: this node can be raised right now (GUI 6.2).
		local badge = Instance.new("TextLabel")
		badge.Name = "Plus"
		badge.AnchorPoint = Vector2.new(1, 0)
		badge.Position = UDim2.new(1, 4, 0, -4)
		badge.Size = UDim2.fromOffset(18, 18)
		badge.BackgroundColor3 = UiKit.LEAF
		badge.Font = UiKit.FONT
		badge.TextSize = 16
		badge.TextColor3 = UiKit.CREAM
		badge.Text = "+"
		badge.ZIndex = 6
		badge.Parent = node
		local badgeCorner = Instance.new("UICorner")
		badgeCorner.CornerRadius = UDim.new(0.5, 0)
		badgeCorner.Parent = badge
	end
	node.Activated:Connect(function()
		selected = slot.id
		message = nil
		SkillController.Render()
	end)
end

local function buildBranch(scroll: ScrollingFrame, index: number, cabang: string, levels: { [string]: number })
	local slots = LAYOUT[cabang] or {}
	local column = Instance.new("Frame")
	column.Name = `Branch_{cabang}`
	column.LayoutOrder = index
	column.BackgroundTransparency = 1
	column.Size = UDim2.new(0, COL_W, 1, 0)
	column.Parent = scroll

	-- Header: the branch name and its total levels (a display sum, not a branch level).
	local total, maxTotal = 0, 0
	for _, slot in slots do
		local def = Skills.byId[slot.id]
		if def then
			total += levels[slot.id] or 0
			maxTotal += def.maxLevel
		end
	end
	local head = Instance.new("TextLabel")
	head.Name = "Head"
	head.BackgroundTransparency = 1
	head.Size = UDim2.new(1, 0, 0, HEAD_H)
	head.Font = UiKit.FONT
	head.TextSize = UiKit.TEXT_SMALL
	head.TextColor3 = UiKit.INK_DARK
	head.Text = `{Locale.t(`skill.cabang.{cabang}`)} {total}/{maxTotal}`
	head.Parent = column

	-- The tree area under the header: tiers are fractions of its height. Lines first (drawn under), then nodes.
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Position = UDim2.fromOffset(0, HEAD_H)
	area.Size = UDim2.new(1, 0, 1, -HEAD_H)
	area.Parent = column
	for lower = 1, 2 do
		connectTiers(area, slots, lower, levels)
	end
	for _, slot in slots do
		buildNode(area, slot, levels)
	end
end

-- Why the selected skill cannot be raised now (or that it can): text and colour for the status line.
local function statusLine(state: string, missing: Skills.Missing?): (string, Color3)
	if message then
		return Locale.t(message), UiKit.RED_TEXT
	elseif missing then
		return requirementText(missing), UiKit.RED_TEXT
	elseif state == "maxed" then
		return Locale.t("skill.maxed"), UiKit.LEAF
	elseif state == "noSP" then
		return Locale.t("skill.need_sp"), UiKit.RED_TEXT
	elseif state == "noKoin" then
		return Locale.t("skill.need_koin"), UiKit.RED_TEXT
	end
	return Locale.t("skill.prereq_ok"), UiKit.LEAF
end

-- The detail strip (K-56, GUI 6.2): the skill's picture, name and level, effect, one status line, three stat boxes
-- (SP, Koin, Level; red when short) and the Tingkatkan button. Fixed height, always inside its frame.
local function buildDetail(parent: Frame, levels: { [string]: number })
	local id = selected
	local def = if id then Skills.byId[id] else nil
	if not id or not def then
		return
	end
	local lv = levels[id] or 0
	local state, missing = nodeState(def, levels)
	local cost = Skills.koinForLevel(lv + 1)

	local strip = Instance.new("Frame")
	strip.Name = "SkillBar"
	strip.AnchorPoint = Vector2.new(0, 1)
	strip.Position = UDim2.fromScale(0, 1)
	strip.Size = UDim2.new(1, 0, 0, DETAIL_H)
	strip.BackgroundColor3 = UiKit.PAPER_DEEP
	strip.ZIndex = 5
	strip.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, UiKit.R_MD)
	corner.Parent = strip
	local edge = Instance.new("UIStroke")
	edge.Color = Color3.fromRGB(222, 200, 154)
	edge.Thickness = 2
	edge.Parent = strip

	local tile = Instance.new("Frame")
	tile.Name = "Picture"
	tile.BackgroundColor3 = UiKit.CREAM
	tile.Position = UDim2.fromOffset(12, 12)
	tile.Size = UDim2.fromOffset(64, 64)
	tile.ZIndex = 6
	tile.Parent = strip
	local tileCorner = Instance.new("UICorner")
	tileCorner.CornerRadius = UDim.new(0, UiKit.R_MD)
	tileCorner.Parent = tile
	local tileEdge = Instance.new("UIStroke")
	tileEdge.Color = Color3.fromRGB(222, 200, 154)
	tileEdge.Thickness = 1.5
	tileEdge.Parent = tile
	local big = UiKit.icon(tile, id, 52)
	if big then
		big.AnchorPoint = Vector2.new(0.5, 0.5)
		big.Position = UDim2.fromScale(0.5, 0.5)
		big.ZIndex = 7
	end

	-- Text column between the picture and the button.
	local textLeft, buttonW = 88, 124
	local function label(name: string, y: number, height: number, text: string, size: number, color: Color3, regular: boolean)
		local l = Instance.new("TextLabel")
		l.Name = name
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromOffset(textLeft, y)
		l.Size = UDim2.new(1, -(textLeft + buttonW + 20), 0, height)
		l.Font = if regular then UiKit.FONT_REGULAR else UiKit.FONT
		l.TextSize = size
		l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.Text = text
		l.ZIndex = 6
		l.Parent = strip
	end
	label("Name", 8, 22, `{Locale.t(`skill.{id}`)}  ·  {Locale.t("skill.level", { n = lv, max = def.maxLevel })}`, UiKit.TEXT_HEADING, UiKit.INK_DARK, false)
	local effect = Locale.t(`skill.{id}.desc`)
	if def.breakpoint and lv < def.breakpoint then
		effect ..= "  ·  " .. Locale.t("skill.effect_from", { n = def.breakpoint })
	end
	label("Effect", 31, 16, effect, UiKit.TEXT_SMALL, UiKit.TEXT, true)
	local statusText, statusColor = statusLine(state, missing)
	label("Status", 48, 16, statusText, UiKit.TEXT_SMALL, statusColor, true)

	local row = Instance.new("Frame")
	row.Name = "Stats"
	row.BackgroundTransparency = 1
	row.Position = UDim2.fromOffset(textLeft, 68)
	row.Size = UDim2.new(1, -(textLeft + buttonW + 20), 0, 36)
	row.ZIndex = 6
	row.Parent = strip
	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.Padding = UDim.new(0, 6)
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Parent = row
	local stats = {
		{ Locale.t("skill.stat_sp"), tostring(Skills.SP_PER_LEVEL), if spBalance() >= Skills.SP_PER_LEVEL then UiKit.LEAF else UiKit.RED_TEXT },
		{ Locale.t("skill.stat_koin"), Locale.formatNumber(cost), if koinBalance() >= cost then UiKit.LEAF else UiKit.RED_TEXT },
		{ Locale.t("skill.stat_level"), `{lv}/{def.maxLevel}`, UiKit.BAMBOO },
	}
	for index, stat in stats do
		local box = UiKit.statBox(row, stat[1], stat[2], stat[3])
		box.LayoutOrder = index
		box.Size = UDim2.new(1 / 3, -4, 1, 0)
	end

	-- Tingkatkan: always visible on the right; enabled only when buyable.
	local buy = UiKit.cta(strip, "Tingkatkan", Locale.t("skill.tingkatkan"), "green")
	buy.button.AnchorPoint = Vector2.new(1, 0.5)
	buy.button.Position = UDim2.new(1, -12, 0.5, 0)
	buy.button.Size = UDim2.fromOffset(buttonW, UiKit.TOUCH_CTA)
	buy.button.ZIndex = 6
	buy.setEnabled(state == "buyable")
	buy.button.Activated:Connect(function()
		if state ~= "buyable" then
			return
		end
		task.spawn(function()
			local ok, result = pcall(Net.Invoke, "SkillBuy", id)
			if ok and typeof(result) == "string" then
				message = REASON_KEY[result] -- "ok" and "unknown" have no key: nothing to show
			end
			SkillController.Render()
		end)
	end)
end

local function chip(parent: Frame, order: number, text: string)
	local label = Instance.new("TextLabel")
	label.Name = `Chip{order}`
	label.LayoutOrder = order
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromOffset(0, 24)
	label.BackgroundColor3 = UiKit.PAPER_DEEP
	label.Font = UiKit.FONT
	label.TextSize = UiKit.TEXT_SMALL
	label.TextColor3 = UiKit.HEADER_DARK
	label.Text = text
	label.Parent = parent
	local labelCorner = Instance.new("UICorner")
	labelCorner.CornerRadius = UDim.new(0, 12)
	labelCorner.Parent = label
	local labelEdge = Instance.new("UIStroke")
	labelEdge.Color = Color3.fromRGB(222, 200, 154)
	labelEdge.Thickness = 1.5
	labelEdge.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = label
end

-- Everything is rebuilt from the snapshot: chips on top right, the tree filling the middle, the detail strip at the bottom.
function SkillController.Render()
	if not panel or not panel.gui.Enabled then
		return
	end
	local content: Frame = panel.content
	for _, child in content:GetChildren() do
		child:Destroy()
	end
	local levels = levelsNow()

	local chipRow = Instance.new("Frame")
	chipRow.Name = "Chips"
	chipRow.BackgroundTransparency = 1
	chipRow.Size = UDim2.new(1, 0, 0, CHIPS_H)
	chipRow.Parent = content
	local chipLayout = Instance.new("UIListLayout")
	chipLayout.FillDirection = Enum.FillDirection.Horizontal
	chipLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	chipLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	chipLayout.SortOrder = Enum.SortOrder.LayoutOrder
	chipLayout.Padding = UDim.new(0, 8)
	chipLayout.Parent = chipRow
	chip(chipRow, 1, Locale.t("skill.sp_chip", { n = spBalance() }))
	chip(chipRow, 2, Locale.t("skill.koin_chip", { n = Locale.formatNumber(koinBalance()) }))

	local hasDetail = selected ~= nil and Skills.byId[selected] ~= nil
	local bottom = if hasDetail then DETAIL_H + 8 else 0
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Tree"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(0, CHIPS_H + 2)
	scroll.Size = UDim2.new(1, 0, 1, -(CHIPS_H + 2 + bottom))
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.ScrollBarThickness = 0 -- never taller than its frame; it only scrolls sideways on a narrow phone
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.CanvasSize = UDim2.fromScale(0, 1)
	scroll.Parent = content
	local treeLayout = Instance.new("UIListLayout")
	treeLayout.FillDirection = Enum.FillDirection.Horizontal
	treeLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center -- a wide panel centres the tree; a narrow one scrolls
	treeLayout.SortOrder = Enum.SortOrder.LayoutOrder
	treeLayout.Padding = UDim.new(0, COL_GAP)
	treeLayout.Parent = scroll
	for index, cabang in Skills.CABANG_ORDER do
		buildBranch(scroll, index, cabang, levels)
	end
	-- A scale height inside a ScrollingFrame resolves against its canvas, not its window: give each column the window's
	-- own pixel height (now and whenever it changes) so the tiers sit inside the frame.
	local function fit()
		local height = scroll.AbsoluteSize.Y
		if height <= 0 then
			return
		end
		for _, column in scroll:GetChildren() do
			if column:IsA("Frame") then
				column.Size = UDim2.fromOffset(COL_W, height)
			end
		end
	end
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	scroll.CanvasPosition = Vector2.new(scrollX, 0)
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		scrollX = scroll.CanvasPosition.X
	end)

	buildDetail(content, levels)
end

local function closePanel()
	if panel then
		local gui = panel.gui
		panel = nil
		UiKit.closePanel(gui)
	end
end

local function openPanel()
	if panel then
		return
	end
	-- GUI v2 (K-175): the v2 shell (no bottom nav: Skill is not one of the six); the tree keeps its own layout inside the body.
	local sh = UiKit.shell("SkillPanel", Locale.t("skill.title"), nil, closePanel)
	local boardHost = Instance.new("Frame")
	boardHost.Name = "BoardHost"
	boardHost.BackgroundTransparency = 1
	boardHost.Size = UDim2.fromScale(1, 1)
	boardHost.Parent = sh.body
	UiKit.board(boardHost, UiAssets.V2.PANEL_SCROLL, 0.17) -- the scroll behind the tree
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Parent = sh.body
	UiKit.inset(content, 36, 12, 36, 12)
	panel = { gui = sh.gui, body = sh.body, content = content }
	if selected == nil or Skills.byId[selected] == nil then
		-- Open with a skill already chosen, so the detail strip is never an empty gap: the first one that can be raised.
		local levels = levelsNow()
		selected = nil
		for _, cabang in Skills.CABANG_ORDER do
			for _, slot in LAYOUT[cabang] or {} do
				local def = Skills.byId[slot.id]
				if def and selected == nil and nodeState(def, levels) == "buyable" then
					selected = slot.id
				end
			end
		end
		if selected == nil then
			selected = LAYOUT[Skills.CABANG_ORDER[1]][1].id
		end
	end
	sh.gui.Enabled = true
	SkillController.Render()
end

-- Opens the panel from code (QA scripts: the menu grid cannot be tapped by the Studio tools).
SkillController.Open = openPanel

function SkillController.Start()
	State.Changed:Connect(SkillController.Render)
	player:GetAttributeChangedSignal("SP"):Connect(SkillController.Render)
	player:GetAttributeChangedSignal("Koin"):Connect(SkillController.Render)
	player:GetAttributeChangedSignal("Level"):Connect(SkillController.Render)
	task.spawn(function()
		local hud = player:WaitForChild("PlayerGui"):WaitForChild("HUD", 5)
		if not hud then
			return
		end
		local item = UiKit.menuItem(hud, "SkillButton", Locale.t("skill.title"), 8)
		if item then
			-- D-39: closed (Player Lv < 2) = hidden, like every gated HUD button (FeatureClient.GateHud).
			FeatureClient.GateHud("SkillButton", "skill")
			item.Activated:Connect(function()
				if panel then
					closePanel()
				else
					openPanel()
				end
			end)
		end
	end)
end

return SkillController
