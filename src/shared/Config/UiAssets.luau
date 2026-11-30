--!strict
-- ForgeGUI kit (assets/gui/*.png) as Roblox image ids. Upload the PNGs (Studio > Asset Manager > Bulk Import, or
-- Creator Hub > Assets > Image), copy each id here as "rbxassetid://<id>". An empty string = not uploaded yet: the UI
-- then draws the same look with flat parts (see client/UiKit), so nothing breaks while ids are missing.
--
-- Files and what they are:
--   panel.png  1024 x 569  bamboo frame + rattan corners + parchment center  (9-slice: PANEL.slice)
--   button.png 1024 x 307  golden bamboo plank button with rattan ends       (9-slice: BUTTON.slice; tinted in code)
--   icon_<name>.png 256 x 256 transparent icons

export type Skin = { image: string, slice: Rect, sliceScale: number, tint: Color3? } -- tint multiplies the picture (warms the near-white paper)
local PAPER_TINT = Color3.fromRGB(250, 237, 214)
local HUD_TINT = Color3.fromRGB(242, 226, 194) -- the HUD plates sit on the bright world: warmer than the shell
export type Picture = { image: string, aspect: number, tint: Color3? } -- a plain picture (not 9-sliced), aspect = width / height

return {
	-- Coachmark hole corner (assets/gui/coach_corner.png, 256 x 256: a black corner with a quarter-circle cut-out). Empty = the
	-- hole stays square, as before.
	-- 2D head-and-shoulders portrait per NPC (assets/portraits/<npc>.png, circle with transparent corners), drawn like the
	-- player's own photo. Keyed by the NPC model name. Bang Jali is one portrait for every Bang Jali on the map.
	-- Image = the Texture id of each uploaded Decal (the Decal id itself does not render as an Image).
	PORTRAIT_IMAGES = {
		mak_sari = "rbxassetid://96449478759279",
		pak_udin = "rbxassetid://127316328668016",
		kak_fajar = "rbxassetid://94820077841893",
		pak_amran = "rbxassetid://101959981771860",
		bang_jali_1 = "rbxassetid://130689703059417",
		bang_jali_2 = "rbxassetid://130689703059417",
		bang_jali_3 = "rbxassetid://130689703059417",
		bang_jali_4 = "rbxassetid://130689703059417",
		bang_jali_5 = "rbxassetid://130689703059417",
		bang_jali_6 = "rbxassetid://130689703059417",
		bang_jali_7 = "rbxassetid://130689703059417",
		bang_jali_8 = "rbxassetid://130689703059417",
	} :: { [string]: string },
	COACH_CORNER = { image = "rbxassetid://127913048754516" },-- Image (Texture) of Decal 94914653634111; the Decal id itself does not render as an Image

	-- K-175 background pass: the old panel, plank button, card and close badge now use the v2 pieces (V2 below).
	-- Rollback = the v1 ids: panel 96943091231295 (slice 145,145,879,424, 0.22), button 131104053141394 (70,40,698,190, 0.22),
	-- card 126654733622214 (80,60,944,185, 0.17), close 107235699931445.
	PANEL = { -- v2 shell (1024 x 586)
		image = "rbxassetid://110269788014059",
		slice = Rect.new(130, 146, 894, 456),
		sliceScale = 0.3,
	} :: Skin,

	BUTTON = { -- v2 golden plank (1024 x 286): tinted in code as before
		image = "rbxassetid://77566758733189",
		slice = Rect.new(72, 72, 952, 214),
		sliceScale = 0.17,
	} :: Skin,

	-- v2 pieces (assets/gui/ready/*.png). An empty id would make UiKit draw the flat look instead.
	RIBBON = { -- green title ribbon (768 x 144), hung over the panel's top edge; the tails are the slice's left/right
		image = "rbxassetid://137179097497084",
		slice = Rect.new(140, 40, 628, 104),
		sliceScale = 0.42,
	} :: Skin,

	CARD = { -- v2 list card (1024 x 294): thin bamboo border, parchment center
		image = "rbxassetid://138167147600294",
		slice = Rect.new(53, 53, 971, 241),
		sliceScale = 0.19,
	} :: Skin,

	CHIP = { -- HUD capsule (768 x 200)
		image = "rbxassetid://74349249580321",
		slice = Rect.new(110, 60, 658, 140),
		sliceScale = 0.22,
	} :: Skin,

	-- Loading screen / Play screen (assets/gui/ready, uploaded 16 Nov 2026).
	LOGO = { -- "Kampoeng Tedoeh" bamboo letters on the brown plank, leaves (logo v2, transparent, 1024 x 541)
		image = "rbxassetid://74663602008475",
		aspect = 1024 / 541,
	} :: Picture,
	-- Loading screen background: the town from above (assets/gui/ready/loading_bg_map.jpg, 2000 x 1125). Empty until it is
	-- uploaded (Studio > Asset Manager > Bulk Import, then copy the id here). While empty, the loading screen shows the blurred
	-- orbit camera as before. It is removed when the Play screen appears.
	LOADING_BG = {
		image = "rbxassetid://130043072685288", -- uploaded 16 Nov via Open Cloud (moderation: Reviewing at upload time)
		aspect = 2000 / 1125,
	} :: Picture,
	LOADING_BAR = { -- empty bamboo frame of the loading bar (1024 x 226, transparent hollow). The green fill sits behind it:
		-- the hollow is x 3.3 % .. 96.8 %, y 13.7 % .. 86.3 % of the picture.
		image = "rbxassetid://137316042779728",
		aspect = 1024 / 226,
	} :: Picture,

	PLATE = { image = "rbxassetid://86005759010163", slice = Rect.new(0, 0, 0, 0), sliceScale = 1 } :: Skin, -- round menu plate (256), drawn Fit
	CLOSE = { image = "rbxassetid://114846649864769", slice = Rect.new(0, 0, 0, 0), sliceScale = 1 } :: Skin, -- v2 terracotta X block, drawn Fit

	-- Item pictures for the shop rows (UiKit.thumb): transparent PNGs of the crop / fish / rod models, keyed by item id
	-- ("kangkung", "seed_kangkung", "nila@S", "bambu"...) or by crop id. Empty until the models exist: the row then shows the
	-- dimmed placeholder icon instead. Fill an id here and every row of that item swaps its picture, nothing else to touch.
	THUMBS = {
		kangkung = "rbxassetid://100767153705481", -- transparent PNG of the crop bundle (assets/models/thumbs/kangkung.png)
		["wader_cakul@S"] = "rbxassetid://84946461737450", -- wader cakul, all four sizes share one picture
		["wader_cakul@M"] = "rbxassetid://84946461737450",
		["wader_cakul@L"] = "rbxassetid://84946461737450",
		["wader_cakul@Jumbo"] = "rbxassetid://84946461737450",
		sawi = "rbxassetid://75172578876286", -- Tripo 3.0 sawi thumbnail (assets/models/thumbs/sawi.png)
		labu_siam = "rbxassetid://126869747857553",
		bawang_merah = "rbxassetid://125482834830457",
		kopi = "rbxassetid://78402883210632",
		ubi_jalar = "rbxassetid://131241507478300",
	} :: { [string]: string },

	-- GUI v2 kit (K-175, docs/dev/UIKit_v2_Plan.md): ForgeGUI, trimmed by tools/gui_v2_prepare.py into
	-- assets/gui/v2/ready (slices from ready/slices.json). Empty id = UiKit draws the flat fallback.
	-- sliceScale = on-screen border px / source inset px. Neutral pieces (ITEM_CELL, LIST_CARD stripe, STAT_BOX stripe)
	-- are meant to be tinted by ImageColor3.
	V2 = {
		SHELL = { image = "rbxassetid://110269788014059", slice = Rect.new(130, 146, 894, 456), sliceScale = 0.3, tint = PAPER_TINT } :: Skin, -- 1024 x 586, header band in the top row (44 px on screen)
		DETAIL = { image = "rbxassetid://123396829549795", slice = Rect.new(111, 151, 640, 913), sliceScale = 0.16, tint = PAPER_TINT } :: Skin, -- 751 x 1024
		CTA_TERRA = { image = "rbxassetid://117422105007644", slice = Rect.new(95, 95, 929, 180), sliceScale = 0.16 } :: Skin, -- 1024 x 275, main action
		CTA_GREEN = { image = "rbxassetid://110727524141880", slice = Rect.new(100, 100, 924, 195), sliceScale = 0.16 } :: Skin, -- 1024 x 295, claim / done
		CTA_CREAM = { image = "rbxassetid://112413573017641", slice = Rect.new(100, 100, 924, 238), sliceScale = 0.16, tint = PAPER_TINT } :: Skin, -- 1024 x 338, secondary
		TAB = { image = "rbxassetid://135750312078977", slice = Rect.new(95, 95, 929, 181), sliceScale = 0.14, tint = PAPER_TINT } :: Skin, -- 1024 x 276
		TAB_ACTIVE = { image = "rbxassetid://122202778420425", slice = Rect.new(100, 100, 924, 214), sliceScale = 0.13 } :: Skin, -- 1024 x 314
		NAV = { image = "rbxassetid://77566758733189", slice = Rect.new(72, 72, 952, 214), sliceScale = 0.17 } :: Skin, -- 1024 x 286, bottom nav plank
		ITEM_CELL = { image = "rbxassetid://113932115793133", slice = Rect.new(130, 130, 829, 846), sliceScale = 0.09, tint = PAPER_TINT } :: Skin, -- 959 x 976, border tinted by rarity
		LIST_CARD = { image = "rbxassetid://138167147600294", slice = Rect.new(100, 53, 971, 241), sliceScale = 0.19, tint = PAPER_TINT } :: Skin, -- 1024 x 294, left stripe tinted
		STAT_BOX = { image = "rbxassetid://90420981232815", slice = Rect.new(179, 179, 845, 217), sliceScale = 0.09, tint = PAPER_TINT } :: Skin, -- 1024 x 396, left stripe tinted
		DAY_CARD = { image = "rbxassetid://114589093327231", slice = Rect.new(191, 191, 547, 833), sliceScale = 0.16, tint = PAPER_TINT } :: Skin, -- 738 x 1024, header strip on top
		CATEGORY_CARD = { image = "rbxassetid://89319277399113", slice = Rect.new(124, 124, 828, 159), sliceScale = 0.16, tint = PAPER_TINT } :: Skin, -- 1024 x 283
		PROGRESS_TRACK = { image = "rbxassetid://132169960797231", slice = Rect.new(54, 54, 970, 124), sliceScale = 0.11 } :: Skin, -- 1024 x 178, fill drawn in code
		CLOSE = { image = "rbxassetid://114846649864769", aspect = 784 / 815 } :: Picture, -- terracotta X block, drawn Fit
		KNOB = { image = "rbxassetid://113013981160246", aspect = 594 / 614 } :: Picture, -- slider knob, drawn Fit
		HUD_PLAYER_CARD = { image = "rbxassetid://73128105392150", slice = Rect.new(107, 107, 917, 301), sliceScale = 0.18, tint = HUD_TINT } :: Skin, -- 1024 x 408, player card plank
		HUD_CHIP = { image = "rbxassetid://86700592619523", slice = Rect.new(180, 134, 844, 203), sliceScale = 0.14, tint = HUD_TINT } :: Skin, -- 1024 x 337, Koin/Bunga pill and toast
		HUD_ROUND = { image = "rbxassetid://137183168172957", aspect = 1024 / 1010, tint = HUD_TINT } :: Picture, -- empty round button plate, drawn Fit
		HUD_ROUND_ACTIVE = { image = "rbxassetid://76588961510440", aspect = 1024 / 1009 } :: Picture, -- same plate, terracotta disc (pressed / chosen)
		HUD_XP_TRACK = { image = "rbxassetid://104135098568146", slice = Rect.new(60, 40, 964, 61), sliceScale = 0.12 } :: Skin, -- 1024 x 101, empty groove; the fill is drawn in code
		HUD_BADGE_DOT = { image = "rbxassetid://80384564628406", aspect = 697 / 700 } :: Picture, -- red notification dot
		HUD_QUEST_CARD = { image = "rbxassetid://77398404008113", slice = Rect.new(125, 125, 899, 309), sliceScale = 0.12, tint = HUD_TINT } :: Skin, -- 1024 x 434, quest row; left strip stays in the left slice
		HUD_QUEST_HEADER = { image = "rbxassetid://112769115112418", slice = Rect.new(130, 55, 974, 123), sliceScale = 0.14, tint = HUD_TINT } :: Skin, -- 1024 x 178, tracker header, bamboo bundle on the left end
		-- Layout pieces (Meta AI round 1, 2026-11-29; assets/gui/v2/ready/layout_*.png). Empty id = not published yet.
		FISH_METER = { image = "rbxassetid://120123404338489", aspect = 396 / 1024 } :: Picture, -- vertical teal meter, bamboo rails (not wired: the reel bar is horizontal)
		REEL_ICON = { image = "rbxassetid://106150296359890", aspect = 1024 / 918 } :: Picture, -- bamboo fishing reel with crank, for the Tarik button
		BITE_BUBBLE = { image = "rbxassetid://107395255168391", aspect = 921 / 1024 } :: Picture, -- "!" speech bubble with splashes
		PRODUCT_CARD = { image = "rbxassetid://75691003872691", aspect = 700 / 1024 } :: Picture, -- shop card with picture frame and hanging price tag
		CART_PANEL = { image = "rbxassetid://138328220887766", aspect = 356 / 1024 } :: Picture, -- shop basket column
		BASKET_ICON = { image = "rbxassetid://82285172133138", aspect = 859 / 824 } :: Picture, -- rattan basket with vegetables
		STEPPER = { image = "rbxassetid://96836949160680", slice = Rect.new(120, 60, 904, 158), sliceScale = 0.2 } :: Skin, -- 1024 x 218, - number + pill
		CHOICE_PLANK = { image = "rbxassetid://103359735615298", slice = Rect.new(80, 40, 944, 116), sliceScale = 0.25 } :: Skin, -- 1024 x 156, dialog answer with leaf arrow
		PANEL_WATER = { image = "rbxassetid://83685276364737", slice = Rect.new(150, 150, 874, 547), sliceScale = 0.25 } :: Skin, -- 1024 x 697, fishing panel
		PANEL_RATTAN = { image = "rbxassetid://92993743574398", slice = Rect.new(140, 120, 884, 434), sliceScale = 0.25 } :: Skin, -- 1024 x 554, shop panel
		PANEL_SCROLL = { image = "rbxassetid://118225794864971", slice = Rect.new(160, 90, 864, 353), sliceScale = 0.25 } :: Skin, -- 1024 x 443, quest scroll
		DIALOG_BOX = { image = "rbxassetid://103896472526907", slice = Rect.new(100, 100, 924, 138), sliceScale = 0.17 } :: Skin, -- 1024 x 238, plain dialog box (round 2)
		NAME_PLATE = { image = "rbxassetid://115847689816758", slice = Rect.new(140, 140, 884, 255), sliceScale = 0.1 } :: Skin, -- 1024 x 395, wooden name plate
		PENNANT = { image = "rbxassetid://112227496747214", aspect = 1024 / 348 } :: Picture, -- red pennant tab hanging from a bamboo rod
		TAB_FOLDER = { image = "rbxassetid://90630620655591", slice = Rect.new(120, 120, 904, 280), sliceScale = 0.1 } :: Skin, -- 1024 x 400, inactive folder tab (not wired yet)
		PANEL_FESTIVAL = { image = "rbxassetid://107457941130865", slice = Rect.new(150, 150, 874, 397), sliceScale = 0.25 } :: Skin, -- 1024 x 547, event panel (not wired yet)
		BUNTING = { image = "rbxassetid://116678290985959", aspect = 618 / 154 } :: Picture, -- one repeat of the flag string, tiled along the festival board (not stretched)
	},

	ICONS = {
		koin = "rbxassetid://101824585231368", -- gold coin (Koin)
		bunga = "rbxassetid://90836865320846", -- frangipani (Bunga)
		bintang = "rbxassetid://134712616101726", -- star (level)
		hati = "rbxassetid://79367834392412", -- heart (likes)
		tas = "rbxassetid://80416344488435", -- rattan backpack (Tas)
		toko = "rbxassetid://103505311440410", -- market stall (Toko / store)
		pesanan = "rbxassetid://75505775146460", -- scroll with ribbon (Pesanan)
		koleksi = "rbxassetid://89497146008393", -- open book (Koleksi)
		hias = "rbxassetid://72035103405556", -- bench + plant (Hias)
		garap = "rbxassetid://91497454790525", -- hoe + shovel (Garap)
		warga = "rbxassetid://78674819082714", -- two villagers (Warga / social)
		atur = "rbxassetid://78453068752330", -- wooden gear (Atur / settings)
		ikan = "rbxassetid://114859572668416", -- fish
		pancing = "rbxassetid://133616022513657", -- fishing rod
		bibit = "rbxassetid://85277378514415", -- seed packet
		kolam = "rbxassetid://123008103858779", -- pond with a drop
		siram = "rbxassetid://128270474264694", -- watering can (ForgeGUI, 15 Nov 2026): the "Siram" pill over a dry bed
		panen = "rbxassetid://72510453002470", -- harvest basket (ForgeGUI, 15 Nov 2026): the "Panen!" pill over a ripe bed
		-- K-175 (Meta prompts, docs/dev/GUI_Prompts_Meta.md; ForgeGUI publish 2026-11-29). Shown on the matching HUD pill.
		acara = "rbxassetid://111102261951295", -- village event calendar (menu AcaraButton)
		skill = "rbxassetid://97630381088152", -- skill tree (menu SkillButton)
		seru = "rbxassetid://83666510447647", -- quest "!" badge (QuestOfferController, QuestController via UiKit.markPicture)
		peti = "rbxassetid://91475768220110", -- Meta round 3 (2026-11-29)
		bingkisan = "rbxassetid://111014193682139", -- Meta round 3 (2026-11-29)
		gembok = "rbxassetid://140523849157377", -- Meta round 3 (2026-11-29)
		pin = "rbxassetid://134109720853596", -- Meta round 3 (2026-11-29)
		olahan = "rbxassetid://127492860297309", -- Meta round 3 (2026-11-29)
		bahan = "rbxassetid://114699600823068", -- Meta round 3 (2026-11-29)
		alat = "rbxassetid://127813228812082", -- Meta round 3 (2026-11-29)
		umpan = "rbxassetid://113432700356316",
		papan = "rbxassetid://131427616744913",
		cetak = "rbxassetid://131367540937918",
		centang = "rbxassetid://102498495789081", -- round check badge (finished entries)
		jam_pasir = "rbxassetid://76480780237348",
		keranjang_ok = "rbxassetid://79079718353332", -- basket with a check: purchase done
		-- Skill tree node pictures (K-35; Meta AI, ForgeGUI publish 2026-11-30). Key = skill id.
		bibit_hemat = "rbxassetid://83771909210905",
		firasat = "rbxassetid://76720051763836",
		ikan_besar = "rbxassetid://130730086339778",
		joran_kuat = "rbxassetid://95386031483567",
		kayu_kuat = "rbxassetid://112011973353611",
		koki_cepat = "rbxassetid://115412798252081",
		mata_kualitas = "rbxassetid://102489170740198",
		panen_raya = "rbxassetid://79445432258580",
		rasa_prima = "rbxassetid://103154866471702",
		susu_melimpah = "rbxassetid://81144119489321",
		tangan_hijau = "rbxassetid://98039653979046",
		telur_cepat = "rbxassetid://86164528544317",
		tempat_pakan_besar = "rbxassetid://84237069320819",
		tetangga_baik = "rbxassetid://102346638537211",
		tukang_cepat = "rbxassetid://126019939135519",
		umpan_hemat = "rbxassetid://139412065399955",
	} :: { [string]: string },
}
