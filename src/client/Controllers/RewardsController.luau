--!strict
-- "Hadiah" panel (HUD "RewardButton"), GUI doc 6.1. GUI v2 (K-175, U4): one shell with four tabs, nothing mixed:
--   Login Harian : Login Mingguan (Bab 15.1): 7 day cards and one Klaim button.
--   Peti Main    : playtime chests (Bab 15.2): a row of chest cards with countdown and one Buka button.
--   Musim        : Season Pass (Bab 19) as two horizontal tracks: Gratis (F2P) and Premium. Premium is locked while
--                  Rewards.SEASON.PREMIUM_OPEN is false: shown as locked, no purchase.
--   Koleksi      : Peti Bunga (Bab 15.3), Title (Bab 15.4), and the Album milestone claims (BookController).
-- Presentation only. Every claim is the same Net.Send as before (PlaytimeClaim, LoginClaim, PetiOpen, SeasonClaim,
-- SeasonPremium, BookClaim); the server decides what is ready and grants it.
-- The panel is built when it opens and destroyed when it closes (UiKit.closePanel): no instance stays behind.
-- The HUD button is the only entry.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Progression = require(ReplicatedStorage.Shared.Config.Progression)
local UiAssets = require(ReplicatedStorage.Shared.Config.UiAssets)
local Rewards = require(ReplicatedStorage.Shared.Config.Rewards)
local Locale = require(ReplicatedStorage.Shared.Locale)
local Net = require(ReplicatedStorage.Shared.Modules.Net)
local State = require(script.Parent.Parent.State)
local UiKit = require(script.Parent.Parent.UiKit)
local BookController = require(script.Parent.BookController)

local player = Players.LocalPlayer

local RewardsController = {}

local shell: UiKit.Shell? = nil -- the open panel, nil while closed
local list: ScrollingFrame? = nil -- its scrolling body
local tabBar: UiKit.TabRow? = nil
local tabKey = "" -- which tab set the bar was built for (rebuilt only when it changes)
local button: GuiButton? = nil
local render: () -> () -- declared up here: the tab bar's taps call it before its body is read
local tab: string = "login" -- "login" | "chests" | "season" | "collection" (K-123)

-- Season track layout (GUI doc 6.1): node 64 x 64; a milestone day (a reward with Bunga) is larger.
-- The doc does not give the milestone size; NODE_MILESTONE is a layout choice (Lampiran D #34).
local NODE = 64
local NODE_MILESTONE = 80
local NODE_GAP = 8 -- GUI doc 4.3 spacing step
local TRACK_HEIGHT = NODE_MILESTONE + 8

-- Scroll position of each track, so a re-render keeps where the player scrolled.
local scrollMemory: { [string]: number } = {}

local function seconds(): number
	local value = player:GetAttribute("PlaytimeSec")
	if typeof(value) == "number" then
		return value
	end
	local snapshot = State.current :: any
	return if snapshot and snapshot.playtime then snapshot.playtime.seconds else 0
end

-- "+50 Koin, +1 Bunga" style text for a reward table.
local function rewardText(reward: Progression.Reward): string
	local parts: { string } = {}
	if reward.koin then
		table.insert(parts, Locale.t("reward.koin", { n = Locale.formatNumber(reward.koin) }))
	end
	if reward.bunga then
		table.insert(parts, Locale.t("reward.bunga", { n = reward.bunga }))
	end
	if reward.items then
		for itemId, amount in reward.items do
			table.insert(parts, `{amount} {Locale.t(`item.{itemId}`)}`)
		end
	end
	return table.concat(parts, ", ")
end

-- The big picture on a reward card: coins win over flowers, items get none.
local function rewardIcon(reward: Progression.Reward): string?
	return if reward.koin then "koin" elseif reward.bunga then "bunga" else nil
end

-- "m:ss" for a number of seconds (the countdown on the next chest).
local function clock(total: number): string
	local t = math.max(0, math.ceil(total))
	return `{t // 60}:{string.format("%02d", t % 60)}`
end

-- Peti Main ------------------------------------------------------------------------------------

-- Only the next chest in order can be opened (server: PlaytimeClaim decides).
local CHEST_COLUMNS = 5 -- one card per chest in Config/Progression
local CHEST_CELL_HEIGHT = 136

local function renderChests(order: () -> number, snapshot: any)
	local playtime = snapshot.playtime or { seconds = 0, claimed = 0 }
	local claimed = playtime.claimed or 0
	local played = seconds()
	local chests = Progression.PLAYTIME.CHESTS
	local nextIndex = claimed + 1
	local grid = UiKit.grid(list :: ScrollingFrame, order(), CHEST_COLUMNS, CHEST_CELL_HEIGHT)
	for index, chest in chests do
		local need = chest.minutes * 60
		local state = if index <= claimed then "claimed" elseif index == nextIndex then "today" else "wait"
		local status = if index <= claimed then Locale.t("rewards.chest_done")
			elseif index == nextIndex and played >= need then Locale.t("rewards.chest_ready")
			elseif index == nextIndex then Locale.t("rewards.chest_countdown", { t = clock(need - played) })
			else Locale.t("rewards.chest_later")
		UiKit.rewardDay(grid, index, {
			title = Locale.t("rewards.chest", { n = index }),
			body = rewardText(chest.reward),
			icon = "peti", -- the chest picture; what is inside is the reward line under it
			status = status,
			state = state,
			countdown = index == nextIndex and played < need,
			progress = if index <= claimed then 1 else math.clamp(played / need, 0, 1),
		})
	end

	local next = chests[nextIndex]
	local ready = next ~= nil and played >= next.minutes * 60
	local text = if next == nil then Locale.t("rewards.chests_all")
		elseif ready then Locale.t("rewards.chest_open_n", { n = nextIndex })
		else Locale.t("rewards.chest_wait_btn", { t = clock(next.minutes * 60 - played) })
	local open = UiKit.cta(list :: ScrollingFrame, "ChestOpen", text, "terra")
	open.button.LayoutOrder = order()
	open.setEnabled(ready)
	open.button.Activated:Connect(function()
		if ready then
			Net.Send("PlaytimeClaim", nextIndex)
		end
	end)
end

-- Login Harian ---------------------------------------------------------------------------------

local function loginReady(rewards: any): number
	local count = 0
	for index in Rewards.LOGIN do
		if index <= rewards.login.days and rewards.login.claimed[tostring(index)] ~= true then
			count += 1
		end
	end
	return count
end

-- 7 day cards (4 per row), the newest reached day highlighted, and one large Klaim button. The button claims the
-- earliest reached day that is not claimed yet (LoginClaim; the server decides).
local LOGIN_COLUMNS = 4
local LOGIN_CELL_HEIGHT = 128

local function renderLogin(order: () -> number, rewards: any)
	local days = rewards.login.days or 0
	local target: number? = nil
	local grid = UiKit.grid(list :: ScrollingFrame, order(), LOGIN_COLUMNS, LOGIN_CELL_HEIGHT)
	for index, reward in Rewards.LOGIN do
		local claimed = rewards.login.claimed[tostring(index)] == true
		local reached = index <= days
		if reached and not claimed and target == nil then
			target = index
		end
		local state = if claimed then "claimed" elseif index == days then "today" elseif reached then "reached" else "wait"
		local status = if claimed then Locale.t("rewards.claimed")
			elseif state == "today" then Locale.t("rewards.login_today")
			elseif state == "reached" then Locale.t("rewards.claim")
			else Locale.t("rewards.login_wait")
		UiKit.rewardDay(grid, index, {
			title = Locale.t("rewards.login_day", { n = index }),
			body = rewardText(reward),
			icon = rewardIcon(reward),
			status = status,
			state = state,
		})
	end

	local text = if target then Locale.t("rewards.claim_day", { n = target })
		elseif days >= #Rewards.LOGIN then Locale.t("rewards.login_all")
		else Locale.t("rewards.login_none")
	local claim = UiKit.cta(list :: ScrollingFrame, "LoginClaim", text, "terra")
	claim.button.LayoutOrder = order()
	claim.setEnabled(target ~= nil)
	local chosen = target
	claim.button.Activated:Connect(function()
		if chosen then
			Net.Send("LoginClaim", chosen)
		end
	end)
end

-- Koleksi: Peti Bunga, Title ---------------------------------------------------------------------

local function renderPeti(order: () -> number, rewards: any)
	UiKit.sectionTitle(list :: ScrollingFrame, order(), Locale.t("rewards.peti"))
	local peti = rewards.peti or 0
	local card = UiKit.listCard(list :: ScrollingFrame, order(), {
		title = if peti > 0 then Locale.t("rewards.peti_count", { n = peti }) else Locale.t("rewards.peti_none"),
		sub = Locale.t("rewards.peti_each", { n = Rewards.PETI_BUNGA }),
		selected = peti > 0,
	}, function() end)
	local open = UiKit.cta(card, "PetiOpen", Locale.t("rewards.peti_open"), "terra")
	open.button.AnchorPoint = Vector2.new(1, 0.5)
	open.button.Position = UDim2.new(1, -10, 0.5, 0)
	open.button.Size = UDim2.fromOffset(92, UiKit.TOUCH)
	open.setEnabled(peti > 0)
	open.button.Activated:Connect(function()
		if peti > 0 then
			Net.Send("PetiOpen")
		end
	end)
end

local function renderTitles(order: () -> number, titles: any)
	UiKit.sectionTitle(list :: ScrollingFrame, order(), Locale.t("rewards.titles"))
	for _, title in Rewards.TITLES do
		local got = titles and titles[title.id] == true
		UiKit.listCard(list :: ScrollingFrame, order(), {
			title = Locale.t(`title.{title.id}`),
			sub = Locale.t("rewards.title_how") .. "  ·  " .. (if got then Locale.t("rewards.title_got") else Locale.t("rewards.title_no")),
			selected = got,
		}, function() end)
	end
end

-- Musim: Season Pass tracks -------------------------------------------------------------------

-- One day node: a 64 px square (larger on a milestone day). Ready = gold and tappable (SeasonClaim); claimed = green with
-- "Sudah"; not reached yet or locked = grey, no tap.
local function seasonNode(parent: Instance, track: Rewards.Track, day: number, today: number, claimed: boolean, locked: boolean)
	local reward = Rewards.seasonReward(track, day)
	local size = if reward.bunga ~= nil then NODE_MILESTONE else NODE
	local ready = not locked and not claimed and day <= today

	local node = Instance.new("TextButton")
	node.Name = `{track}_{day}`
	node.LayoutOrder = day
	node.Size = UDim2.fromOffset(size, size)
	node.Text = ""
	node.AutoButtonColor = false
	node.Active = ready
	node.BackgroundColor3 = if claimed then UiKit.HEADER elseif ready then UiKit.GOLD elseif locked then UiKit.LOCKED else UiKit.ROW
	node.Parent = parent
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, UiKit.R_MD)
	round.Parent = node

	local dayLabel = Instance.new("TextLabel")
	dayLabel.Name = "Day"
	dayLabel.BackgroundTransparency = 1
	dayLabel.Position = UDim2.fromScale(0, 0.06)
	dayLabel.Size = UDim2.fromScale(1, 0.4)
	dayLabel.Font = UiKit.FONT
	dayLabel.TextSize = UiKit.TEXT_BODY
	dayLabel.TextColor3 = if claimed then UiKit.CREAM else UiKit.TEXT
	dayLabel.Text = Locale.t("rewards.season_day", { n = day })
	dayLabel.Parent = node

	local rewardLabel = Instance.new("TextLabel")
	rewardLabel.Name = "Reward"
	rewardLabel.BackgroundTransparency = 1
	rewardLabel.Size = UDim2.new(1, -4, 0.52, -4)
	rewardLabel.Position = UDim2.new(0, 2, 0.45, 0)
	rewardLabel.Font = UiKit.FONT
	rewardLabel.TextSize = UiKit.TEXT_CAPTION
	rewardLabel.TextWrapped = true
	rewardLabel.TextColor3 = if claimed then UiKit.CREAM else UiKit.TEXT
	rewardLabel.Text = if claimed then Locale.t("rewards.claimed") else rewardText(reward)
	rewardLabel.Parent = node

	if ready then
		node.Activated:Connect(function()
			Net.Send("SeasonClaim", track, day)
		end)
	end
end

-- One horizontal track (Gratis or Premium): a title, then a scrolling row of day nodes. The track opens scrolled to
-- today (or to where the player left it).
local function seasonTrack(order: () -> number, track: Rewards.Track, title: string, locked: boolean, claimedMap: any, today: number)
	UiKit.sectionTitle(list :: ScrollingFrame, order(), title)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = `Track_{track}`
	scroll.LayoutOrder = order()
	scroll.Size = UDim2.new(1, -4, 0, TRACK_HEIGHT)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = list :: ScrollingFrame

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, NODE_GAP)
	layout.Parent = scroll
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, NODE_GAP)
	pad.PaddingRight = UDim.new(0, NODE_GAP)
	pad.Parent = scroll

	for day = 1, Rewards.SEASON.DAYS do
		seasonNode(scroll, track, day, today, claimedMap[tostring(day)] == true, locked)
	end

	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		scrollMemory[track] = scroll.CanvasPosition.X
	end)
	task.defer(function()
		if not scroll.Parent then
			return
		end
		local x = scrollMemory[track]
		if x == nil then
			x = math.max(0, (today - 1) * (NODE + NODE_GAP) - scroll.AbsoluteSize.X / 2 + NODE / 2)
		end
		scroll.CanvasPosition = Vector2.new(x, 0)
	end)
end

local function renderSeason(order: () -> number, rewards: any)
	local season = rewards.season
	local today = rewards.seasonDay or 1
	UiKit.sectionTitle(list :: ScrollingFrame, order(), Locale.t("rewards.season", { id = rewards.seasonId or "", day = today }))
	seasonTrack(order, "f2p", Locale.t("rewards.season_f2p"), false, season.f2p, today)

	-- Premium: locked while the track is not open (PREMIUM_OPEN). The purchase row shows only when it is open.
	local open = Rewards.SEASON.PREMIUM_OPEN == true
	local owned = season.premium == true
	local status = if owned then Locale.t("rewards.season_on") elseif open then Locale.t("rewards.season_buy", { n = Rewards.SEASON.PREMIUM_PRICE }) else Locale.t("rewards.season_soon")
	local card = UiKit.listCard(list :: ScrollingFrame, order(), {
		title = Locale.t("rewards.season_premium"),
		sub = Locale.t("rewards.season_premium_sub") .. "  ·  " .. status,
		selected = owned,
	}, function() end)
	if open and not owned then
		local buy = UiKit.cta(card, "SeasonPremium", status, "green")
		buy.button.AnchorPoint = Vector2.new(1, 0.5)
		buy.button.Position = UDim2.new(1, -10, 0.5, 0)
		buy.button.Size = UDim2.fromOffset(110, UiKit.TOUCH)
		buy.button.Activated:Connect(function()
			Net.Send("SeasonPremium")
		end)
	end
	seasonTrack(order, "premium", Locale.t("rewards.season_premium"), not owned or not open, season.premiumClaimed, today)
end

-- Panel ------------------------------------------------------------------------------------------

local function renderCollection(order: () -> number, snapshot: any, rewards: any)
	if rewards then
		renderPeti(order, rewards)
	end
	renderTitles(order, snapshot.titles)
	if snapshot.book then
		UiKit.sectionTitle(list :: ScrollingFrame, order(), Locale.t("rewards.album_milestone"))
		BookController.RenderClaims(list :: ScrollingFrame, order, snapshot.book)
	end
end

-- The tab bar is rebuilt only when the set of tabs changes (a claim should not make every tab flash).
local function ensureTabs(sh: UiKit.Shell, defs: { { id: string, text: string } })
	local key = ""
	for _, def in defs do
		key ..= def.id .. ","
	end
	if key == tabKey then
		return
	end
	tabKey = key
	if tabBar then
		tabBar.frame:Destroy()
	end
	tabBar = UiKit.tabRow(sh.body, defs, tab, function(id: string)
		tab = id
		render()
	end)
	tabBar.frame.Position = UDim2.fromOffset(0, 0)
end

render = function()
	local sh, ls = shell, list
	if not sh or not ls then
		return
	end
	UiKit.clear(ls)
	local snapshot = State.current :: any
	if not snapshot then
		return
	end
	local rewards = snapshot.rewards

	-- Tabs: a tab with nothing to show is not drawn (Musim needs the season data from the server).
	local defs = {}
	if rewards then
		table.insert(defs, { id = "login", text = Locale.t("rewards.tab_login") })
	end
	table.insert(defs, { id = "chests", text = Locale.t("rewards.tab_chests") })
	if rewards then
		table.insert(defs, { id = "season", text = Locale.t("rewards.tab_season") })
	end
	table.insert(defs, { id = "collection", text = Locale.t("rewards.tab_collection") })
	local known = false
	for _, def in defs do
		if def.id == tab then
			known = true
		end
	end
	if not known then
		tab = defs[1].id
	end
	ensureTabs(sh, defs)
	if tabBar then
		tabBar.select(tab)
	end

	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end
	if tab == "login" and rewards then
		renderLogin(nextOrder, rewards)
	elseif tab == "season" and rewards then
		renderSeason(nextOrder, rewards)
	elseif tab == "collection" then
		renderCollection(nextOrder, snapshot, rewards)
	else
		renderChests(nextOrder, snapshot)
	end

	sh.meta.Text = Locale.t("rewards.played", { m = math.floor(seconds() / 60) })
end

local function closePanel()
	if shell then
		local gui = shell.gui
		shell = nil
		list = nil
		tabBar = nil
		tabKey = ""
		UiKit.closePanel(gui)
	end
end

local function openPanel()
	if shell then
		return
	end
	local sh = UiKit.shell("RewardsPanel", Locale.t("ui.rewards"), "hadiah", closePanel)
	shell = sh
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Position = UDim2.fromOffset(0, UiKit.TOUCH + 8)
	content.Size = UDim2.new(1, 0, 1, -(UiKit.TOUCH + 8))
	content.Parent = sh.body
	UiKit.board(content, UiAssets.V2.PANEL_FESTIVAL, 0.2)
	list = UiKit.scroll(content, "List")
	UiKit.inset(list, 16, 44, 16, 14)
	sh.gui.Enabled = true
	render()
end

-- The red dot on the button: something is ready (a peti, a login day, a peti of Bunga).
local function updateDot()
	if not button then
		return
	end
	local snapshot = State.current :: any
	local claimed = if snapshot and snapshot.playtime then snapshot.playtime.claimed or 0 else 0
	local next = Progression.PLAYTIME.CHESTS[claimed + 1]
	local ready = next ~= nil and seconds() >= next.minutes * 60
	local rewards = snapshot and snapshot.rewards
	if rewards then
		ready = ready or (rewards.peti or 0) > 0 or loginReady(rewards) > 0
	end
	UiKit.notifyDot(button :: GuiObject, if ready then 1 else 0)
end

function RewardsController.Start()
	State.Changed:Connect(function()
		render()
		updateDot()
	end)
	player:GetAttributeChangedSignal("PlaytimeSec"):Connect(function()
		render()
		updateDot()
	end)
	task.spawn(function()
		local hud = player:WaitForChild("PlayerGui"):WaitForChild("HUD", 5)
		if not hud then
			return
		end
		UiKit.setNavAction("RewardButton", openPanel) -- GUI v2 bottom nav (K-175)
		local item = UiKit.menuItem(hud, "RewardButton", Locale.t("ui.rewards"), 8)
		if item then
			button = item
			item.Activated:Connect(function()
				if shell then
					closePanel()
				else
					openPanel()
				end
			end)
		end
		updateDot()
	end)
end

return RewardsController
