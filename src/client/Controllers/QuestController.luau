--!strict
-- Quest tracker, Quest Log and the direction arrow (GUI 6.8, GUI 4.5, Quest 03 bab 9; owner playtest 2026-11-24, butir 2-7).
--   Tracker (left column, top-left in the red box over the Kebun sign, owner 2026-11-25): the rows of State.quests.tracked, in tracked order, at most 3 (+ the Surat row
--     while a letter is due). A quest row reads: its step (Berjalan), "Siap diserahkan ke <pemberi>" (ready) or "Temui <pemberi>"
--     (offered). Harian and Mingguan slot rows show only while tracked. A tap opens the Quest Log on that quest's tab.
--   Quest Log: one panel, tabs Main · Side · Harian · Pesanan. Pesanan is the order list (OrdersController.Fill).
--     Every quest row has Track / Lepas (max 3 tracked) and Tunjukkan (points the arrow at its target for a few seconds).
--   Direction trail: one target at a time. Tracking draws a trail of chevrons ON THE GROUND from the player to the target
--     (Pathfinding, with a straight line as fallback). The target is the giver (ready, offered) or the step's `target` (Config/Quests).
-- UI contract (keep the names): ScreenGui "QuestUI" (DisplayOrder = UiKit.LAYER.HUD) > Frame "Tracker"; rows are named by
-- their quest id (or h:/w: slot key) and have TextLabel "Title" and "Step". The ground trail is the Workspace folder "QuestPath".
-- The server owns quest state (QuestService); this file only reads State.current.quests and sends QuestTrack / QuestTurnIn.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local Quests = require(ReplicatedStorage.Shared.Config.Quests)
local Npcs = require(ReplicatedStorage.Shared.Config.Npcs)
local State = require(script.Parent.Parent.State)
local FeatureClient = require(script.Parent.Parent.FeatureClient)
local UiKit = require(script.Parent.Parent.UiKit)
local UiAssets = require(ReplicatedStorage.Shared.Config.UiAssets)
local QuestOfferController = require(script.Parent.QuestOfferController)
local OrdersController = require(script.Parent.OrdersController)
local AksiSlot = require(script.Parent.Parent.AksiSlot)

local player = Players.LocalPlayer

local QuestController = {}

local MAX_HEIGHT_PX = 200 -- top limit in px (stops above the Craft button)
local MAX_ROWS = 3 -- GUI 4: three rows, then "+N lagi"
local MAX_HEIGHT_SCREEN = 0.25 -- top limit as a share of the screen height (Update owner 2026-11-22, Task 5)
local KOLAM_QUEST = "kolam_pertama" -- hidden for the whole of T1b (v7.4 Bab 16.5), back when MQ4 opens the pond
local KB_QUEST = "side_kerjabakti" -- Kerja Bakti: shown only while the event runs (Workspace KBActive)

local tracker: Frame
local trackerBack: Frame? = nil -- the ONE paper background; a sibling, because a picture inside `tracker` would join its list layout
local trackerHeader: Frame? = nil -- v2 header above the rows (title + chevron)
local trackerTitle: TextLabel? = nil
local trackerCollapsed = false -- the chevron hides the rows; the header stays
local HEADER_H = 30 -- design px
local logPanel: any = nil -- the open Quest Log (UiKit.panel), nil while closed
local logTab: string = "main"
local arrowTarget: (() -> Vector3?)? = nil -- where the arrow points now (nil = no arrow)
local guideTarget: Vector3? = nil -- the tutorial's goal, set by GuideController; drawn on the same ground trail (QuestPath)
local refresh: () -> ()

-- ---------------------------------------------------------------------------------------------------------------------
-- Shared rules
-- ---------------------------------------------------------------------------------------------------------------------

local function snapshot(): any
	return State.current :: any
end

-- Kerja Bakti runs only while the event is on (Workspace KBActive).
local function kbRunning(): boolean
	return Workspace:GetAttribute("KBActive") == true
end

-- Playtest 7: no quest UI (tracker, log, arrows) until the tutorial is finished or skipped.
local function tutorialDone(snap: any): boolean
	local guide = snap and snap.guide
	return guide ~= nil and (guide.done.t1b_kolam == true or guide.skipped.t1b_kolam == true)
end

local function kolamCardWanted(snap: any): boolean
	local step = snap and snap.guide and snap.guide.step
	return not (step and step.id == "t1b_kolam")
end

local function levelNow(): number
	local level = player:GetAttribute("Level")
	return if typeof(level) == "number" then level else 1
end

-- bang_jali_1 .. bang_jali_8 are ONE giver: drop the number after the last underscore.
local function giverOf(npcId: string): string
	return string.match(npcId, "^(.-)_%d+$") or npcId
end

-- The place a quest points to, by name (an NPC id, a Config step target, or KB_QUEST for the trash spot). nil = none.
--   ready / offered -> its giver (talk to them); active -> the current step's `target`, if the step has one.
local function nameOfTarget(questId: string, snap: any): string?
	local quest = Quests.byId[questId]
	if not quest or not snap or not snap.quests then
		return nil
	end
	local quests = snap.quests
	if quests.ready and quests.ready[questId] == true then
		return quest.giver
	end
	if quests.active and quests.active[questId] then
		if questId == KB_QUEST then
			return if kbRunning() then KB_QUEST else nil
		end
		local progress = quests.active[questId]
		local step = quest.steps[progress.step]
		return if step then step.target else nil
	end
	if not quests.done[questId] and table.find(QuestOfferController.Offers(), questId) then
		return quest.giver
	end
	return nil
end

-- Where a quest's arrow goes, as a function (NPCs move). nil when the quest has no place to point at.
local function targetOfQuest(questId: string, snap: any): (() -> Vector3?)?
	local name = nameOfTarget(questId, snap)
	if not name then
		return nil
	end
	return function(): Vector3?
		return QuestController.PositionOf(name)
	end
end


-- R5.8d: tempat dunia untuk langkah tanpa objek. Objek pemain ada di lahannya (folder di Plot); objek Map dicari dari nama.
local function positionOfNode(node: Instance?): Vector3?
	if not node then
		return nil
	end
	if node:IsA("BasePart") then
		return node.Position
	end
	if node:IsA("Model") then
		return node:GetPivot().Position
	end
	return nil
end

local function myRootPosition(): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else nil
end

-- Child of `folder` named `childName` that is closest to the player (nil if none).
local function nearestChild(folder: Instance?, childName: string): Vector3?
	if not folder then
		return nil
	end
	local here = myRootPosition()
	local best: Vector3? = nil
	local bestDistance = math.huge
	for _, child in folder:GetChildren() do
		if child.Name == childName then
			local at = positionOfNode(child)
			if at then
				local d = if here then (at - here).Magnitude else 0
				if d < bestDistance then
					best, bestDistance = at, d
				end
			end
		end
	end
	return best
end

local function firstChildPosition(folder: Instance?): Vector3?
	if not folder then
		return nil
	end
	for _, child in folder:GetChildren() do
		local at = positionOfNode(child)
		if at then
			return at
		end
	end
	-- Kandang dan Warung disimpan di folder di dalam folder (Kandang_ayam, Stall): ambil bagian pertama di dalamnya.
	for _, d in folder:GetDescendants() do
		if d:IsA("BasePart") then
			return d.Position
		end
	end
	return nil
end

local function ownPlot(): Model?
	local plotName = player:GetAttribute("PlotName")
	local plots = Workspace:FindFirstChild("Plots")
	local plot = if typeof(plotName) == "string" and plots then plots:FindFirstChild(plotName) else nil
	return if plot and plot:IsA("Model") then plot else nil
end

-- Dekor (Config/Decor id) yang sudah dipasang di lahan pemain.
local function ownDecor(itemId: string): Vector3?
	local plot = ownPlot()
	local folder = if plot then plot:FindFirstChild("Decor") else nil
	if not folder then
		return nil
	end
	for _, model in folder:GetChildren() do
		if model:GetAttribute("ItemId") == itemId then
			return positionOfNode(model)
		end
	end
	return nil
end

-- Tempat dunia tanpa objek (R5.8d). nil = bukan nama tempat ini.
local function placePosition(name: string): Vector3?
	local plot = ownPlot()
	if name == "hutan" then
		local map = Workspace:FindFirstChild("Map")
		return nearestChild(map and map:FindFirstChild("Nature"), "Pohon")
	elseif name == "sungai" or name == "empang" then
		-- Kanal Barat = Spot_sungai, Kanal Timur = Spot_empang (K-22, K-23)
		local fishing = Workspace:FindFirstChild("Fishing")
		return if fishing then positionOfNode(fishing:FindFirstChild("Spot_" .. name, true)) else nil
	elseif name == "Meja Crafting" then
		-- K-166: meja craft ada di lahan pemain sendiri (MiningService)
		return positionOfNode(if plot then plot:FindFirstChild(name) else nil)
	elseif name == "kolam" then
		return firstChildPosition(if plot then plot:FindFirstChild("Ponds") else nil)
	elseif name == "kandang" then
		return firstChildPosition(if plot then plot:FindFirstChild("Ranch") else nil)
	elseif name == "petak" then
		return firstChildPosition(if plot then plot:FindFirstChild("Farm") else nil)
	elseif name == "warung" then
		return firstChildPosition(if plot then plot:FindFirstChild("Warung") else nil)
	elseif name == "sumur" then
		return ownDecor("sumur_tua")
	elseif name == "bubu" then
		return firstChildPosition(Workspace:FindFirstChild("BubuMarkers"))
	end
	return nil
end

-- The position of an NPC (its Head) or a named world object, nil while it is not in the world.
function QuestController.PositionOf(name: string): Vector3?
	local place = placePosition(name)
	if place then
		return place
	end
	local folder = Workspace:FindFirstChild("Npcs")
	if folder then
		for _, model in folder:GetChildren() do
			if model:IsA("Model") and giverOf(model.Name) == name then
				local head = model:FindFirstChild("Head")
				if head and head:IsA("BasePart") then
					return head.Position
				end
			end
		end
	end
	if name == "lahan" then
		-- K-103: the player's own plot (PlotService sets the PlotName attribute); its Origin is the lahan's centre.
		local plotName = player:GetAttribute("PlotName")
		local plots = Workspace:FindFirstChild("Plots")
		local plot = if typeof(plotName) == "string" and plots then plots:FindFirstChild(plotName) else nil
		local origin = if plot then plot:FindFirstChild("Origin") else nil
		return if origin and origin:IsA("BasePart") then origin.Position else nil
	end
	if name == KB_QUEST then
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local best: Vector3? = nil
		local bestDistance = math.huge
		for _, descendant in Workspace:GetDescendants() do
			if descendant.Name == "Sampah" and descendant:IsA("BasePart") then
				local here = if root and root:IsA("BasePart") then (descendant.Position - root.Position).Magnitude else 0
				if here < bestDistance then
					best, bestDistance = descendant.Position, here
				end
			end
		end
		return best
	end
	local found = Workspace:FindFirstChild(name, true)
	if found and found:IsA("BasePart") then
		return found.Position
	end
	if found and found:IsA("Model") then
		return found:GetPivot().Position
	end
	return nil
end

-- Status of one quest for the log and the tracker.
type Status = "active" | "ready" | "offer" | "done" | "later"

local function statusOf(quest: Quests.Quest, snap: any, offered: { [string]: boolean }): Status?
	local quests = snap and snap.quests
	if not quests then
		return nil
	end
	if quests.active[quest.id] then
		return "active"
	end
	if quests.ready and quests.ready[quest.id] == true then
		return "ready"
	end
	if quests.done[quest.id] == true then
		return "done"
	end
	if offered[quest.id] then
		return "offer"
	end
	if quest.kind == "main" and quest.blocked == nil and quest.auto ~= true and levelNow() < quest.unlockLevel then
		return "later"
	end
	return nil
end

-- One line under the quest's title for its status.
local function subOf(quest: Quests.Quest, status: Status, snap: any): string
	local giver = Locale.t(`npc.{quest.giver}`)
	if status == "active" then
		local progress = snap.quests.active[quest.id]
		local step = quest.steps[progress.step]
		if not step then
			return ""
		end
		local text = Locale.t(`quest.{quest.id}.s{progress.step}`, { n = step.count })
		if step.count > 1 then
			text ..= ` ({progress.count}/{step.count})`
		end
		return text
	elseif status == "ready" then
		return Locale.t("quest.ready_to", { npc = giver })
	elseif status == "offer" then
		return Locale.t("quest.offer_to", { npc = giver })
	elseif status == "done" then
		return Locale.t("banner.done")
	end
	return `Lv {quest.unlockLevel}`
end

local function offeredSet(): { [string]: boolean }
	local set: { [string]: boolean } = {}
	for _, id in QuestOfferController.Offers() do
		set[id] = true
	end
	return set
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Tracking (Track / Lepas) and the Quest Log
-- ---------------------------------------------------------------------------------------------------------------------

local function isTracked(key: string, snap: any): boolean
	return snap ~= nil and snap.quests ~= nil and snap.quests.tracked ~= nil and table.find(snap.quests.tracked, key) ~= nil
end

local function setTracked(key: string, on: boolean)
	Net.Send("QuestTrack", key, on)
end

local function closeLog()
	if logPanel then
		local gui = logPanel.gui
		logPanel = nil
		UiKit.closePanel(gui)
	end
end

-- K-113 (owner 2026-11-24 butir 9): "Cari" closes the log and plays ONE ping over the quest's target: a "!" that bobs up and
-- down 3 times, then fades. No tracker change, no arrow. Track / Lepas is the persistent one.
local PING_BOB = 3
local PING_HALF_SECONDS = 0.25
local PING_FADE_SECONDS = 0.5

local function ping(name: string)
	local at = QuestController.PositionOf(name)
	if not at then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Name = "CariAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.2
	anchor.CFrame = CFrame.new(at)
	anchor.Parent = Workspace
	Debris:AddItem(anchor, PING_BOB * PING_HALF_SECONDS * 2 + PING_FADE_SECONDS + 1) -- a lifetime, whatever happens
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(26, 30)
	billboard.StudsOffset = Vector3.new(0, 3.6, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 200
	billboard.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(240, 218, 172)
	label.Text = "!"
	UiKit.markPicture(label)
	label.TextColor3 = Color3.fromRGB(214, 164, 64)
	label.Font = UiKit.FONT
	label.TextScaled = true
	label.Parent = billboard
	Instance.new("UICorner").Parent = label
	task.spawn(function()
		for _ = 1, PING_BOB do
			TweenService:Create(billboard, TweenInfo.new(PING_HALF_SECONDS), { StudsOffset = Vector3.new(0, 4.6, 0) }):Play()
			task.wait(PING_HALF_SECONDS)
			TweenService:Create(billboard, TweenInfo.new(PING_HALF_SECONDS), { StudsOffset = Vector3.new(0, 3.6, 0) }):Play()
			task.wait(PING_HALF_SECONDS)
		end
		TweenService:Create(label, TweenInfo.new(PING_FADE_SECONDS), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		task.wait(PING_FADE_SECONDS)
		anchor:Destroy()
	end)
end

local function pointAt(key: string)
	closeLog()
	local name = nameOfTarget(key, State.current)
	if name then
		ping(name)
	end
end

-- Rows of one Log tab. Each row: title, sub, track key (nil = no Track button), point key (nil = no Tunjukkan).
type LogRow = { title: string, sub: string, key: string?, point: boolean }
type LogSection = { heading: string, rows: { LogRow } }

local function questRows(kind: string, snap: any): { LogSection }
	local offered = offeredSet()
	local running: { LogRow } = {}
	local offers: { LogRow } = {}
	local done: { LogRow } = {}
	local later: { LogRow } = {}
	for _, quest in Quests.list do
		if quest.kind == kind and quest.blocked == nil and (quest.id ~= KB_QUEST or kbRunning()) and (quest.id ~= KOLAM_QUEST or kolamCardWanted(snap)) then
			local status = statusOf(quest, snap, offered)
			local row: LogRow = {
				title = Locale.t(`quest.{quest.id}.title`),
				sub = if status then subOf(quest, status, snap) else "",
				key = quest.id,
				point = targetOfQuest(quest.id, snap) ~= nil,
			}
			if status == "active" or status == "ready" then
				table.insert(running, row)
			elseif status == "offer" then
				table.insert(offers, row)
			elseif status == "done" then
				row.key = nil
				row.point = false
				table.insert(done, row)
			elseif status == "later" then
				row.title = "???"
				row.key = nil
				row.point = false
				table.insert(later, row)
			end
		end
	end
	local sections: { LogSection } = {}
	if #running > 0 then
		table.insert(sections, { heading = Locale.t("quest.log.active"), rows = running })
	end
	if #offers > 0 then
		table.insert(sections, { heading = Locale.t("quest.log.offered"), rows = offers })
	end
	if #done > 0 then
		table.insert(sections, { heading = Locale.t("banner.done"), rows = done })
	end
	if kind == "main" and #later > 0 then
		table.insert(sections, { heading = Locale.t("quest.log.next"), rows = later })
	end
	return sections
end

-- Harian and Mingguan slots that are still open, as Log rows (key "h:<kind>" / "w:<kind>").
local function slotRows(label: string, slots: any, pool: { any }, keyPrefix: string): { LogRow }
	local rows: { LogRow } = {}
	if typeof(slots) ~= "table" then
		return rows
	end
	for _, slot in slots do
		if not slot.claimed then
			for _, def in pool do
				if def.id == slot.kind then
					table.insert(rows, {
						title = Locale.t(`{label}.title`),
						sub = `{Locale.t(`{label}.{def.id}`)}  {slot.progress}/{def.count}`,
						key = `{keyPrefix}:{def.id}`,
						point = false,
					})
				end
			end
		end
	end
	return rows
end

-- The tab bar is built once per open panel and kept: a tap only selects a tab and rebuilds the body below it. Rebuilding
-- the bar too made every tap flash (new buttons, skin not loaded yet) and drew Roblox's selection outline on the new button.
-- GUI v2 (K-175, U4): the Quest Log on the shell. Tabs on top; the rows of the tab on the left; the selected quest's
-- detail (Track / Lepas, Cari) on the right. Rows are keyed by quest id, "h:<kind>" / "w:<kind>", or the title for "???".
local logBar: UiKit.TabRow? = nil
local selectedRow: string? = nil

local function rowId(row: LogRow): string
	return row.key or ("t:" .. row.title)
end

local function showDetail(row: LogRow?, hint: string)
	local host = logPanel.detail
	for _, child in host:GetChildren() do
		child:Destroy()
	end
	if not row then
		UiKit.detailPane(host, nil, hint)
		return
	end
	local key = row.key
	local tracked = key ~= nil and isTracked(key, snapshot())
	local def: UiKit.DetailDef = {
		title = row.title,
		chip = Locale.t(`quest.log.tab_{logTab}`),
		text = row.sub,
	}
	if key then
		def.cta = {
			text = if tracked then Locale.t("quest.untrack") else Locale.t("quest.track"),
			kind = if tracked then "cream" else "terra",
			onClick = function()
				setTracked(key, not tracked)
			end,
		}
	end
	if key and row.point then
		def.extra = {
			text = Locale.t("quest.point"),
			icon = "pin",
			kind = "cream",
			onClick = function()
				pointAt(key)
			end,
		}
	end
	UiKit.detailPane(host, def)
end

local function renderLog()
	if not logPanel then
		return
	end
	local list = logPanel.list
	UiKit.clear(list)
	if logBar then
		logBar.select(logTab)
	end
	local snap = snapshot()
	local order = 1
	if logTab == "pesanan" then
		local def = OrdersController.Fill(list, order, selectedRow, function(uid: string)
			selectedRow = uid
			renderLog()
		end)
		local host = logPanel.detail
		for _, child in host:GetChildren() do
			child:Destroy()
		end
		UiKit.detailPane(host, def, Locale.t("quest.log.pick_order"))
		return
	end
	local sections: { LogSection }
	if logTab == "harian" then
		local quests = snap and snap.quests
		sections = {}
		local harian = slotRows("quest_harian", quests and quests.harian and quests.harian.slots, Quests.HARIAN, "h")
		local mingguan = slotRows("quest_mingguan", quests and quests.mingguan and quests.mingguan.slots, Quests.MINGGUAN, "w")
		if #harian > 0 then
			table.insert(sections, { heading = Locale.t("quest.log.tab_harian"), rows = harian })
		end
		if #mingguan > 0 then
			table.insert(sections, { heading = Locale.t("quest.log.tab_mingguan"), rows = mingguan })
		end
	else
		sections = questRows(logTab, snap)
	end
	-- The selected row: the one the player tapped, else the first row (so the detail is never empty while rows exist).
	local all: { LogRow } = {}
	for _, section in sections do
		for _, row in section.rows do
			table.insert(all, row)
		end
	end
	local chosen: LogRow? = nil
	for _, row in all do
		if rowId(row) == selectedRow then
			chosen = row
		end
	end
	if not chosen then
		chosen = all[1]
		selectedRow = if chosen then rowId(chosen) else nil
	end
	if #sections == 0 then
		UiKit.sectionTitle(list, order, "—")
		showDetail(nil, Locale.t("quest.log.pick"))
		return
	end
	for _, section in sections do
		UiKit.sectionTitle(list, order, section.heading)
		order += 1
		for _, row in section.rows do
			local id = rowId(row)
			UiKit.listCard(list, order, { title = row.title, sub = row.sub, selected = id == selectedRow }, function()
				selectedRow = id
				renderLog()
			end)
			order += 1
		end
	end
	showDetail(chosen, Locale.t("quest.log.pick"))
end

-- The Log is built once per open: the shell, its tabs, and a left list / right detail split.
local function buildLog()
	local shell = UiKit.shell("QuestLog", Locale.t("ui.quest"), "quest", closeLog)
	logBar = UiKit.tabRow(shell.body, {
		{ id = "main", text = Locale.t("quest.log.tab_main") },
		{ id = "side", text = Locale.t("quest.log.tab_side") },
		{ id = "harian", text = Locale.t("quest.log.tab_harian") },
		{ id = "pesanan", text = Locale.t("quest.log.tab_pesanan") },
	}, logTab, function(id: string)
		logTab = id
		selectedRow = nil
		renderLog()
	end)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Position = UDim2.fromOffset(0, UiKit.TOUCH + 8)
	content.Size = UDim2.new(1, 0, 1, -(UiKit.TOUCH + 8))
	content.Parent = shell.body
	-- The unrolled scroll behind the list and the detail; its rolled ends need room, so the split sits inside it.
	local inner = content
	if UiKit.board(content, UiAssets.V2.PANEL_SCROLL, 0.17) then
		inner = Instance.new("Frame")
		inner.Name = "Inner"
		inner.BackgroundTransparency = 1
		inner.Parent = content
		UiKit.inset(inner, 36, 14, 36, 14)
	end
	local left, right = UiKit.split(inner, 0.46)
	logPanel = { gui = shell.gui, list = UiKit.scroll(left, "List"), detail = right }
end

local function openLog(tab: string)
	logTab = tab
	if not logPanel then
		buildLog()
		logPanel.gui.Enabled = true
	end
	renderLog()
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Tracker
-- ---------------------------------------------------------------------------------------------------------------------

local function textLabel(name: string, order: number, size: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.TextWrapped = true
	label.LayoutOrder = order
	label.Font = UiKit.FONT
	label.TextSize = size
	label.TextColor3 = UiKit.TEXT
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

local TAP_HEIGHT = 28 -- design px: the row's height (title line + step line, see addRow)

-- One tracker row: a frame named `name`, title + step labels, and a tap that opens the log on `tab` (nil = no tap).
local function addRow(order: number, name: string, title: string, step: string, tab: string?): Frame
	local row = Instance.new("Frame")
	row.Name = name
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.Parent = tracker
	-- The rows share ONE background (the tracker itself); each row is only its text.
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Size = UDim2.new(1, 0, 0, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.Parent = row

	-- Title and step are placed by hand (no UIListLayout in the row): the tap is in the row too, and a list would stack it
	-- under the text, making every row about 60 px tall (the tracker overflowed and hid the rows).
	local titleLabel = textLabel("Title", 1, 13)
	titleLabel.Text = title
	titleLabel.Position = UDim2.fromOffset(0, 0)
	titleLabel.Parent = body
	local stepLabel = textLabel("Step", 2, 12)
	stepLabel.Text = step
	stepLabel.Font = UiKit.FONT_REGULAR -- only the title is bold
	stepLabel.Position = UDim2.fromOffset(0, 14)
	stepLabel.Parent = body

	if tab then
		local tap = Instance.new("TextButton")
		tap.Name = "Tap"
		tap.Text = ""
		tap.AutoButtonColor = false
		tap.BackgroundTransparency = 1
		-- Not fromScale(1, 1): a child that is as tall as its parent makes the row's AutomaticSize grow without end
		-- (the rows went 183 px each and fell out of the tracker). A fixed tap height keeps the row at its text height.
		tap.Size = UDim2.new(1, 0, 0, TAP_HEIGHT)
		tap.Position = UDim2.fromOffset(0, 0)
		tap.ZIndex = 1
		tap.Parent = body
		tap.Activated:Connect(function()
			openLog(tab)
		end)
	end
	return row
end

-- Surat Kakek row: the letter that is due. "Baca" reads it (Quest S2 counts the read).
local function addSuratRow(order: number, surat: any)
	local row = addRow(order, "surat", `{Locale.t("surat.title")} #{surat.n}`, `{surat.progress}/{surat.need}`, nil)
	local read = UiKit.button(row, "Baca", Locale.t("quest.read"), UiKit.BUTTON)
	read.AnchorPoint = Vector2.new(1, 0)
	read.Position = UDim2.new(1, 0, 0, 0)
	read.Size = UDim2.fromOffset(52, UiKit.TOUCH_MIN)
	read.TextSize = 12
	read.ZIndex = 3
	read.Activated:Connect(function()
		Net.Send("QuestReport", "surat_read")
	end)
end

-- Tracked rows in tracked order. A quest row for an open read step also gets "Baca".
local function buildRows(snap: any)
	local quests = snap and snap.quests
	if not quests then
		return
	end
	local offered = offeredSet()
	local order = 0
	local keys: { string } = {}
	for _, key in quests.tracked or {} do
		table.insert(keys, key)
	end
	-- K-111 (owner 2026-11-24 butir 7): a running Main quest is always shown, even if the tracked list has lost it.
	for _, quest in Quests.list do
		if quest.kind == "main" and quests.active[quest.id] ~= nil and not table.find(keys, quest.id) then
			table.insert(keys, 1, quest.id)
		end
	end
	for _, key in keys do
		local quest = Quests.byId[key]
		if quest then
			local status = statusOf(quest, snap, offered)
			local skip = status == nil or status == "done" or (quest.id == KB_QUEST and not kbRunning())
				or (quest.id == KOLAM_QUEST and not kolamCardWanted(snap))
			if not skip then
				order += 1
				local tab = if quest.kind == "main" then "main" else "side"
				local row = addRow(order, quest.id, Locale.t(`quest.{quest.id}.title`), subOf(quest, status :: Status, snap), tab)
				local progress = quests.active[quest.id]
				local step = if progress then quest.steps[progress.step] else nil
				if step and step.event == "surat_read" and status == "active" then
					-- Quest S2 (Surat Pertama): the step is the read itself, so the row has the explicit action.
					local read = UiKit.button(row, "Baca", Locale.t("quest.read"), UiKit.BUTTON)
					read.AnchorPoint = Vector2.new(1, 0)
					read.Position = UDim2.new(1, 0, 0, 0)
					read.Size = UDim2.fromOffset(52, UiKit.TOUCH_MIN)
					read.TextSize = 12
					read.ZIndex = 3
					read.Activated:Connect(function()
						Net.Send("QuestReport", "surat_read")
					end)
				end
			end
		else
			local label, slotKind = string.match(key, "^([hw]):(.+)$")
			if label then
				local slots = if label == "h" then quests.harian and quests.harian.slots else quests.mingguan and quests.mingguan.slots
				local pool = if label == "h" then Quests.HARIAN else Quests.MINGGUAN
				local prefix = if label == "h" then "quest_harian" else "quest_mingguan"
				for _, slot in slots or {} do
					for _, def in pool do
						if slot.kind == slotKind and def.id == slotKind and not slot.claimed then
							order += 1
							addRow(order, key, Locale.t(`{prefix}.title`), `{Locale.t(`{prefix}.{def.id}`)}  {slot.progress}/{def.count}`, "harian")
						end
					end
				end
			end
		end
	end
	local surat = quests.surat
	-- Surat row: while a letter is due and its feature is open (Q-2 gate "surat").
	if surat and surat.n > 0 and FeatureClient.IsOpen("surat") then
		addSuratRow(100, surat)
	end
end

-- Tracker place (owner 2026-11-25, screenshot): the tracker's top-left corner sits in the red box on the left, over the
-- Kebun sign. Fractions of the screen, so it lands in the same place on every screen size. Width UiKit.HUD.TRACKER_W; the
-- height is its rows, capped by MAX_HEIGHT. (This replaces the card-relative place of 2026-11-24, K-140.)
local TRACKER_LEFT = 0.015
local TRACKER_TOP_SHARE = 0.27

local function fitTracker()
	if not tracker then
		return
	end
	-- AbsolutePosition / AbsoluteSize / AbsoluteContentSize are screen px, but Position and Size are design px that the
	-- ScreenGui's KT_Scale multiplies on the way out. Convert the measured values to design px before mixing them.
	local screenGui = tracker:FindFirstAncestorOfClass("ScreenGui")
	local scaler = if screenGui then screenGui:FindFirstChild("KT_Scale") else nil
	local scale = if scaler and scaler:IsA("UIScale") and scaler.Scale > 0 then scaler.Scale else 1
	local content = tracker:FindFirstChildOfClass("UIListLayout")
	local height = if content then content.AbsoluteContentSize.Y / scale + 14 else 0
	local camera = Workspace.CurrentCamera
	local viewport = if camera then camera.ViewportSize.Y / scale else MAX_HEIGHT_PX / MAX_HEIGHT_SCREEN
	local limit = math.min(MAX_HEIGHT_PX, MAX_HEIGHT_SCREEN * viewport)
	tracker.AnchorPoint = Vector2.new(0, 0)
	tracker.Position = UDim2.new(TRACKER_LEFT, 0, TRACKER_TOP_SHARE, HEADER_H - 2)
	if trackerHeader then
		trackerHeader.Position = UDim2.fromScale(TRACKER_LEFT, TRACKER_TOP_SHARE)
	end
	tracker.Size = UDim2.fromOffset(UiKit.HUD.TRACKER_W, math.max(0, math.min(limit, height)))
	if trackerBack then
		trackerBack.Position = tracker.Position
		trackerBack.Size = tracker.Size
	end
end

-- Ground trail (owner 2026-11-24): tracking draws chevrons on the ground, one every PATH_STEP studs, from the player along the
-- walking route to the target, and they pulse toward it. The route comes from PathfindingService (a straight line if it fails).
-- It is rebuilt while the player walks or the target moves. Hidden the moment there is no target (Lepas, completion, removal)
-- and when the player is within PATH_HIDE_NEAR of it. All parts are client-only, in Workspace.QuestPath.
local PATH_STEP = 4.5 -- studs between two chevrons
local PATH_SKIP = 5 -- studs next to the player without a chevron
local PATH_MAX = 24 -- most chevrons drawn (the nearest ones)
local PATH_HIDE_NEAR = 9 -- studs from the target: the trail hides
local PATH_REDO_MOVED = 4 -- rebuild when the player walked this far from where the trail was built
local PATH_REDO_SECONDS = 3 -- ... or after this long (the route may change)
local PATH_MIN_GAP = 0.5 -- never rebuild more often than this
local PATH_COLOR = Color3.fromRGB(255, 214, 102)

-- One chevron = two thin neon bars in a V that points along the local -Z (look) direction.
local ARM_SIZE = Vector3.new(0.55, 0.12, 1.6)
local ARM_LEFT = CFrame.new(-0.5, 0, -0.45) * CFrame.Angles(0, math.rad(-45), 0)
local ARM_RIGHT = CFrame.new(0.5, 0, -0.45) * CFrame.Angles(0, math.rad(45), 0)

local pathFolder: Folder? = nil
local pathArrows: { { BasePart } } = {} -- each chevron: { left, right }
local pathOrigin: Vector3? = nil -- where the player stood when the trail was built
local pathGoal: Vector3? = nil -- the target the trail was built for
local pathBuilt = 0 -- os.clock() of that build
local pathBusy = false -- a ComputeAsync is running

local function getPathFolder(): Folder
	if pathFolder == nil or pathFolder.Parent == nil then
		local folder = Instance.new("Folder")
		folder.Name = "QuestPath"
		folder.Parent = Workspace
		pathFolder = folder
	end
	return pathFolder :: Folder
end

local function clearPath()
	for _, arrow in pathArrows do
		for _, part in arrow do
			part:Destroy()
		end
	end
	table.clear(pathArrows)
end

local function makeArm(folder: Folder): BasePart
	local part = Instance.new("Part")
	part.Name = "Chevron"
	part.Size = ARM_SIZE
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = PATH_COLOR
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = folder
	return part
end

-- The ground under `position` (ray from a little above it), ignoring the player, NPCs, water and the trail itself.
local function groundAt(position: Vector3, above: number, depth: number): (Vector3, Vector3)
	local ignore: { Instance } = { getPathFolder() }
	if player.Character then
		table.insert(ignore, player.Character)
	end
	local npcs = Workspace:FindFirstChild("Npcs")
	if npcs then
		table.insert(ignore, npcs)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true
	local hit = Workspace:Raycast(position + Vector3.new(0, above, 0), Vector3.new(0, -(above + depth), 0), params)
	if hit then
		return hit.Position, hit.Normal
	end
	return position, Vector3.yAxis
end

-- The walking route from `from` to `to` as a list of points (waypoints, or the straight line when pathfinding fails).
local function routePoints(from: Vector3, to: Vector3): { Vector3 }
	local points: { Vector3 } = {}
	local ok, waypoints = pcall(function()
		local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
		path:ComputeAsync(from, to)
		if path.Status == Enum.PathStatus.Success then
			return path:GetWaypoints()
		end
		return nil
	end)
	if ok and waypoints then
		for _, waypoint in waypoints :: { PathWaypoint } do
			table.insert(points, waypoint.Position)
		end
	end
	if #points < 2 then
		points = { from, to }
	end
	return points
end

-- Points every PATH_STEP studs along the route, starting PATH_SKIP from its start, stopping PATH_HIDE_NEAR before its end.
local function samplePoints(route: { Vector3 }): { Vector3 }
	local total = 0
	for index = 2, #route do
		total += (route[index] - route[index - 1]).Magnitude
	end
	local samples: { Vector3 } = {}
	local wanted = PATH_SKIP
	local walked = 0
	for index = 2, #route do
		local a, b = route[index - 1], route[index]
		local length = (b - a).Magnitude
		while wanted <= walked + length and #samples < PATH_MAX and wanted < total - PATH_HIDE_NEAR do
			local alpha = if length > 0 then (wanted - walked) / length else 0
			table.insert(samples, a:Lerp(b, alpha))
			wanted += PATH_STEP
		end
		walked += length
	end
	return samples
end

-- Lays the chevrons on the ground at `samples`, each one turned toward the next (the last keeps the one before).
local function layPath(samples: { Vector3 })
	local folder = getPathFolder()
	while #pathArrows > #samples do
		local arrow = table.remove(pathArrows) :: { BasePart }
		for _, part in arrow do
			part:Destroy()
		end
	end
	while #pathArrows < #samples do
		table.insert(pathArrows, { makeArm(folder), makeArm(folder) })
	end
	local ground: { Vector3 } = {}
	local normals: { Vector3 } = {}
	for index, point in samples do
		local hit, normal = groundAt(point, 4, 12)
		-- no ground found in reach: keep the route's own height
		ground[index] = if hit == point then point + Vector3.new(0, 0.1, 0) else hit + normal * 0.1
		normals[index] = normal
	end
	for index, arrow in pathArrows do
		local here = ground[index]
		local nextPoint = ground[index + 1]
		local forward: Vector3
		if nextPoint then
			forward = nextPoint - here
		elseif index > 1 then
			forward = here - ground[index - 1]
		else
			forward = Vector3.zAxis
		end
		local up = normals[index]
		forward = forward - up * forward:Dot(up)
		if forward.Magnitude < 0.01 then
			forward = Vector3.zAxis
		end
		local look = forward.Unit
		local base = CFrame.fromMatrix(here, look:Cross(up), up, -look)
		arrow[1].CFrame = base * ARM_LEFT
		arrow[2].CFrame = base * ARM_RIGHT
	end
end

local function rebuildPath(rootPosition: Vector3, goal: Vector3)
	pathBusy = true
	pathOrigin, pathGoal, pathBuilt = rootPosition, goal, os.clock()
	task.spawn(function()
		local goalGround = groundAt(goal, 2, 40)
		local from = groundAt(rootPosition, 2, 12)
		local samples = samplePoints(routePoints(from, goalGround))
		-- The tracking may have ended while the route was computing.
		if (arrowTarget ~= nil or guideTarget ~= nil) and pathGoal == goal then
			layPath(samples)
		end
		pathBusy = false
	end)
end

-- GuideController (tutorial) hands its goal here: the same QuestPath trail, drawn before any quest arrow. nil = none.
function QuestController.SetGuideTarget(point: Vector3?)
	guideTarget = point
end

-- Every frame: decides whether to rebuild, and pulses the chevrons toward the target (a wave from the player outward).
local function placeArrow()
	local menu = player:GetAttribute("KTMenu")
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	-- The tutorial's goal (GuideController) wins; otherwise the tracked quest's target, not while the menu is up.
	local world = if guideTarget then guideTarget elseif arrowTarget and menu ~= "loading" and menu ~= "play" then arrowTarget() else nil
	if not world or not root or not root:IsA("BasePart") then
		clearPath()
		pathOrigin, pathGoal = nil, nil
		return
	end
	local flat = Vector3.new(world.X - root.Position.X, 0, world.Z - root.Position.Z)
	if flat.Magnitude < PATH_HIDE_NEAR then
		clearPath()
		pathOrigin, pathGoal = nil, nil
		return
	end
	local now = os.clock()
	if not pathBusy and now - pathBuilt >= PATH_MIN_GAP then
		local origin = pathOrigin
		local goal = pathGoal
		local movedGoal = goal == nil or (goal - world).Magnitude > 3
		if goal ~= nil and (goal - world).Magnitude > 15 then
			clearPath() -- another target: no old trail while the new one is computed
		end
		if origin == nil or movedGoal or (root.Position - origin).Magnitude > PATH_REDO_MOVED or now - pathBuilt >= PATH_REDO_SECONDS then
			rebuildPath(root.Position, world)
		end
	end
	local phase = now * 5
	for index, arrow in pathArrows do
		-- Only a faint shimmer (0.05 to 0.15). A deep fade let the sand show through and the chevrons looked brown.
		local transparency = 0.05 + 0.1 * (0.5 + 0.5 * math.sin(phase - index * 0.7))
		for _, part in arrow do
			part.Transparency = transparency
		end
	end
end

-- K-110: the "!" over every tracked quest's NPC (the giver of an offer or a ready quest, or a step target that is an NPC).
-- Its own billboard on the NPC's head, 200 studs, gold "!" (as the offer marker). Removed with the tracking.
local trackMarkers: { [string]: BillboardGui } = {}
local wantedNpcs: { [string]: boolean } = {} -- the NPCs chooseArrow last wanted a "!" over (re-synced by the 0.5 s loop)

local function npcHeadNamed(name: string): BasePart?
	local folder = Workspace:FindFirstChild("Npcs")
	if folder then
		for _, model in folder:GetChildren() do
			if model:IsA("Model") and giverOf(model.Name) == name then
				local head = model:FindFirstChild("Head")
				if head and head:IsA("BasePart") then
					return head
				end
			end
		end
	end
	return nil
end

local function makeTrackMarker(head: BasePart): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TrackBang"
	billboard.Adornee = head
	billboard.Size = UDim2.fromOffset(26, 30)
	billboard.StudsOffset = Vector3.new(0, 3.6, 0)
	billboard.AlwaysOnTop = false
	billboard.MaxDistance = 200
	billboard.Parent = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(240, 218, 172)
	label.Text = "!"
	UiKit.markPicture(label)
	label.TextColor3 = Color3.fromRGB(214, 164, 64)
	label.Font = UiKit.FONT
	label.TextScaled = true
	label.Parent = billboard
	Instance.new("UICorner").Parent = label
	return billboard
end

local function syncTrackMarkers(wanted: { [string]: boolean })
	for name, gui in trackMarkers do
		local head = npcHeadNamed(name)
		if not wanted[name] or head == nil or gui.Adornee ~= head then
			gui:Destroy()
			trackMarkers[name] = nil
		end
	end
	for name in wanted do
		if trackMarkers[name] == nil then
			local head = npcHeadNamed(name)
			if head then
				trackMarkers[name] = makeTrackMarker(head)
			end
		end
	end
end

-- Chooses the arrow target: the "Tunjukkan" key while it runs, else the first tracked quest that has a place to point at.
-- Also sets the "!" markers: every tracked quest whose target is an NPC.
local function chooseArrow(snap: any)
	arrowTarget = nil
	local tracked: { string } = if snap and snap.quests then snap.quests.tracked else {}
	for _, key in tracked do
		local getter = targetOfQuest(key, snap)
		if getter then
			arrowTarget = getter
			break
		end
	end
	local wanted: { [string]: boolean } = {}
	for _, key in tracked do
		-- Only an active step's NPC: an offer's or a ready quest's giver already has the "!" of QuestOfferController.
		local name = nameOfTarget(key, snap)
		if name and Npcs.byId[name] and snap.quests.active[key] ~= nil then
			wanted[name] = true
		end
	end
	wantedNpcs = wanted
	syncTrackMarkers(wanted)
end

-- K-104: names the tracked quests point at: the Aksi slot breaks a tie in their favour.
local function trackedTargetNames(snap: any): { string }
	local names: { string } = {}
	for _, key in (snap and snap.quests and snap.quests.tracked) or {} do
		local name = nameOfTarget(key, snap)
		if name then
			table.insert(names, name)
		end
	end
	return names
end

function refresh()
	if not tracker then
		return
	end
	for _, child in tracker:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local snap = snapshot()
	if not tutorialDone(snap) then
		tracker.Visible = false
		if trackerBack then
			trackerBack.Visible = false
		end
		if trackerHeader then
			trackerHeader.Visible = false
		end
		if logPanel then
			closeLog() -- no quest UI during the tutorial
		end
		arrowTarget = nil
		return
	end
	-- 2026-11-23 owner video: a build error used to stop the tracker from showing. A pcall keeps the rest running.
	local built, buildError = pcall(buildRows, snap)
	if not built then
		warn(`[QuestController] tracker rows failed: {buildError}`)
	end
	-- GUI 4 (K-114): at most MAX_ROWS rows; the rest collapse into one "+N lagi" row. A tap on it opens the Quest Log.
	local rowFrames: { Frame } = {}
	for _, child in tracker:GetChildren() do
		if child:IsA("Frame") then
			table.insert(rowFrames, child)
		end
	end
	table.sort(rowFrames, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	if #rowFrames > MAX_ROWS then
		for index = MAX_ROWS + 1, #rowFrames do
			rowFrames[index]:Destroy()
		end
		local more = addRow(MAX_ROWS + 1, "more", Locale.t("quest.more", { n = #rowFrames - MAX_ROWS }), "", "main")
		more.Name = "more"
	end
	-- Readable without a panel: cream text with a dark outline on every label of the tracker.
	for _, label in tracker:GetDescendants() do
		if label:IsA("TextLabel") then
			label.TextColor3 = UiKit.INK_DARK -- ink on the paper card (v2), no outline needed
			label.TextStrokeTransparency = 1
		end
	end
	local hasRows = false
	for _, child in tracker:GetChildren() do
		if child:IsA("Frame") then
			hasRows = true
		end
	end
	tracker.Visible = hasRows and not trackerCollapsed
	if trackerBack then
		trackerBack.Visible = tracker.Visible
	end
	if trackerHeader then
		trackerHeader.Visible = hasRows
	end
	if trackerTitle then
		trackerTitle.Text = Locale.t("ui.quest")
	end
	chooseArrow(snap)
	AksiSlot.setTracked(trackedTargetNames(snap))
	if logPanel then
		renderLog()
	end
end

-- Buttons that open the Log: the dock button (where the Pesanan button used to be) and the player card.
local function syncButtons()
	local gui = player:FindFirstChild("PlayerGui")
	local hud = gui and gui:FindFirstChild("HUD")
	local dock = hud and hud:FindFirstChild("QuestButton", true)
	if dock and dock:IsA("GuiObject") then
		dock.Visible = tutorialDone(snapshot())
	end
end

function QuestController.Update()
	refresh()
end

function QuestController.Init()
	local gui = Instance.new("ScreenGui")
	gui.Name = "QuestUI"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = UiKit.LAYER.HUD -- GUI doc 4.5: quest tracker is a HUD layer (20)
	gui.IgnoreGuiInset = true

	tracker = Instance.new("Frame")
	tracker.Name = "Tracker"
	tracker.AnchorPoint = Vector2.new(0, 0) -- top-left corner: fitTracker places it (owner 2026-11-25)
	tracker.Size = UDim2.fromOffset(UiKit.HUD.TRACKER_W, 0)
	-- The height follows the rows (fitTracker) but never past maxHeight; the rest is clipped, so nothing draws over the buttons.
	tracker.AutomaticSize = Enum.AutomaticSize.None
	tracker.ClipsDescendants = true
	tracker.BackgroundColor3 = UiKit.BG
	tracker.BackgroundTransparency = 1 -- the paper is TrackerBack, behind
	tracker.Visible = false
	tracker.Parent = gui
	local back = Instance.new("Frame")
	back.Name = "TrackerBack"
	back.Visible = false
	back.ZIndex = 0
	back.Parent = gui
	UiKit.v2Backing(back, UiKit.R_SM, UiAssets.V2.HUD_QUEST_CARD) -- ONE paper background behind all rows
	trackerBack = back

	-- A zero-size frame at the ScreenGui's (0, 0): its AbsolutePosition is the origin fitTracker measures from.

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 7)
	padding.PaddingBottom = UDim.new(0, 7)
	padding.PaddingLeft = UDim.new(0, 18) -- the card picture's left strip is ~15 px; text starts after it
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = tracker

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = tracker
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitTracker)

	-- v2 header: bamboo plank with the title and a chevron that folds the rows away (and back).
	local header = Instance.new("Frame")
	header.Name = "TrackerHeader"
	header.BackgroundTransparency = 1
	header.Size = UDim2.fromOffset(UiKit.HUD.TRACKER_W, HEADER_H)
	header.Visible = false
	header.Parent = gui
	trackerHeader = header
	-- Its own frame, so folding can hide the plank and the title and leave only the chevron.
	local headerBack = Instance.new("Frame")
	headerBack.Name = "HeaderBack"
	headerBack.Size = UDim2.fromScale(1, 1)
	headerBack.ZIndex = 0
	headerBack.Parent = header
	UiKit.v2Backing(headerBack, UiKit.R_SM, UiAssets.V2.HUD_QUEST_HEADER)
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(24, 0)
	title.Size = UDim2.new(1, -62, 1, 0)
	title.Font = UiKit.FONT
	title.TextSize = UiKit.TEXT_BODY
	title.TextColor3 = UiKit.INK_DARK
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = Locale.t("ui.quest")
	title.Parent = header
	trackerTitle = title
	local chevron = Instance.new("TextButton")
	chevron.Name = "Chevron"
	chevron.Text = ""
	chevron.AutoButtonColor = false
	chevron.BackgroundTransparency = 1
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, -8, 0.5, 0)
	chevron.Size = UDim2.fromOffset(UiKit.TOUCH, UiKit.TOUCH) -- tap target; the round plate inside is smaller
	chevron.Parent = header
	local plate = UiKit.plate(chevron, 24, nil)
	plate.AnchorPoint = Vector2.new(0.5, 0.5)
	plate.Position = UDim2.fromScale(0.5, 0.5)
	plate.Size = UDim2.fromOffset(24, 24)
	local arrow = Instance.new("TextLabel")
	arrow.Name = "Arrow"
	arrow.BackgroundTransparency = 1
	arrow.Size = UDim2.fromScale(1, 1)
	arrow.Font = UiKit.FONT
	arrow.TextSize = 16
	arrow.TextColor3 = UiKit.INK_DARK
	arrow.Text = "<"
	arrow.ZIndex = 5
	arrow.Parent = plate
	chevron.Activated:Connect(function()
		local folding = not trackerCollapsed
		arrow.Text = if folding then ">" else "<"
		local parts: { Instance } = { headerBack, title }
		if tracker then
			table.insert(parts, tracker)
		end
		if trackerBack then
			table.insert(parts, trackerBack)
		end
		local function settle()
			trackerCollapsed = folding
			headerBack.Visible = not folding
			title.Visible = not folding
			-- Folded: only the chevron is left, at the tracker's left edge.
			chevron.AnchorPoint = Vector2.new(if folding then 0 else 1, 0.5)
			chevron.Position = UDim2.new(if folding then 0 else 1, if folding then 0 else -8, 0.5, 0)
			refresh()
		end
		if folding then
			UiKit.fade(parts, false, settle) -- fade the card away, then fold to the chevron
		else
			settle()
			parts = { headerBack, title }
			if tracker then
				table.insert(parts, tracker)
			end
			if trackerBack then
				table.insert(parts, trackerBack)
			end
			UiKit.fade(parts, true, nil)
		end
	end)

	gui.Parent = player:WaitForChild("PlayerGui")

	task.spawn(UiKit.hudButton, "QuestButton", Locale.t("ui.quest"), 3, function()
		if tutorialDone(snapshot()) then
			if logPanel then
				closeLog()
			else
				openLog(logTab)
			end
		end
	end)
end

function QuestController.Start()
	-- Max height follows the screen (25 % of the height): refit when the camera or its viewport changes.
	local function watchViewport()
		local camera = workspace.CurrentCamera
		if camera then
			camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitTracker)
			fitTracker()
		end
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchViewport)
	watchViewport()
	State.Changed:Connect(function()
		refresh()
		syncButtons()
	end)
	RunService.RenderStepped:Connect(placeArrow)
	refresh()
	syncButtons()
	-- Walking onto the land changes the kolam card, and an NPC or the Kerja Bakti event moves the arrow target: check a few
	-- times a second, rebuild only when the wanted set changes.
	task.spawn(function()
		local last: string? = nil
		while true do
			local snap = snapshot()
			local signature = `{tostring(kolamCardWanted(snap))}|{tostring(kbRunning())}`
			if signature ~= last then
				last = signature
				refresh()
			end
			syncButtons()
			syncTrackMarkers(wantedNpcs) -- NPC models stream in after tracking: the "!" follows them
			task.wait(0.5)
		end
	end)
end

return QuestController
