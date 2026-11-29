--!strict
-- Default save for a NEW player (version 73, 03_Quest_Naskah.md Q-1; docs/01_GDD_Kampoeng_Tedoeh_v8.4.md Bab 28). ProfileStore:Reconcile()
-- adds missing keys. No migration code: the game is unreleased, a changed shape means a new DATA_STAGE in DataService.

local Economy = require(script.Parent.Economy)
local Types = require(script.Parent.Parent.Types)

local template: Types.PlayerData = {
	version = 78, -- K-163: buffSaung (old saves get { id = nil, endsAt = 0 }); R2.6 blueprints = 77
	-- C1 (K-55): fishing.equippedBait (old saves get "")
	-- B-3: pond.list[].stock (no migration: an old entry without stock is read as empty)
	features = {}, -- Q-2: diisi QuestService.syncFeatures (no migration; old saves get {} then quest progress fills it)

	koin = Economy.START_KOIN,
	bunga = Economy.START_BUNGA,
	xp = 0,
	level = 1,
	sp = 0, -- Skill Point: 1 per Level Player (Bab 4.2), spent on Skill (Bab 4.5)
	-- CABANG DIHAPUS total (P2-4, Bab 4.5): Bertani/Mancing/Beternak/Tukang Lv 0-10 diganti 16 skill.
	skill = {}, -- [skillId] = level 0..5 (Bab 4.5)

	stats = {
		firstJoin = 0,
		lastLogin = 0,
		sessions = 0,
	},

	-- [itemId] = count. Starting seeds are NOT here: a template default is refilled by profile:Reconcile() on every login
	-- whenever the count reached 0 (the key is removed at 0), which gave 6 free seeds each login. DataService gives them once.
	inventory = {},
	upgrades = { pond = 0 }, -- tier per upgrade (Config/Shop UPGRADES, Modules/Upgrades)

	farm = {
		tiles = {}, -- tilled soil tiles { uid, cx, cz, crop?... }; a new player tills their own (Garap)
		nextUid = 1,
	},

	fishing = {
		-- New accounts start WITHOUT a rod (Plan v3.1 3A, Opsi B): Kak Fajar gives the Joran Bambu (Terima Hadiah).
		-- Old accounts keep the rod they already have: this default only fills keys that are missing.
		rod = "", -- equipped rod id ("" = none). This IS equippedRod (K-55).
		equippedBait = "", -- C1 (K-55): bait in use ("" = automatic: the first bait the player has, BAITS order)
		ownedRods = {},
		pity = {}, -- [fishId] = lemparan cocok sejak Legenda terakhir (Bab 6.5, P2-4)
	},

	tools = {}, -- owned farm tools (Config/Farm TOOLS: gembor/sabit/sepatu/kapak), bought with Koin + bahan

	pond = {
		list = {},-- { PondEntry } ponds the player built
		nextUid = 1,
		kakekUnlocked = false, -- Kolam Kakek pulih (MQ4/Bundel Kakek P2-7). PondBuild butuh ini.
		freeBuilds = 0, -- token kolam gratis (Bundel Empang, Bab 14.6)
	},

	ranch = {
		kandang = {}, -- [hewanId] = { tier, cx, cz, animals } (Config/Ranch)
		moodUntil = 0, -- os.time akhir Mood Hujan, 0 = tidak aktif
	},

	dapur = {
		tier = 0, -- 0 = belum bangun, 1/2/3 (Config/Dapur TIERS)
		slots = {}, -- array 1..3 (false = kosong): DataStore aman tanpa hole
		spot = nil, -- sel bangunan (auto-place saat bangun)
	},

	warung = {
		item = nil, -- { id, count } pajangan (1 jenis olahan + jumlah)
		spot = nil, -- sel bangunan (auto-place saat bangun)
		nextVisit = 0,
		soldLogin = 0, -- penjualan offline login ini (max 5)
	},

	gerobak = {
		restock = 0,
		bought = {}, -- [slot] = unit terbeli restock ini (max 3/slot)
	},
	pasar = {
		night = 0,
		item = "",
		trader = "",
		sold = 0,
		throws = 0,
	},
	tamu = {
		event = "",
		items = {},
		done = false,
	},
	kb = {
		day = "",
		count = 0, -- Kerja Bakti berhadiah hari ini (max 4)
	},
	discountUntil = 0, -- os.time akhir Diskon Warga (P2-6); 0 = tidak aktif

	buff = { id = nil, endsAt = 0 }, -- 1 buff aktif (makan olahan; timer real-time)
	buffSaung = { id = nil, endsAt = 0 }, -- Istirahat Sejenak (K-163): slot sendiri, efek beda dari Olahan

	mining = {
		nodes = {}, -- [nodeId] = { hits, readyAt }: sisa pukulan + waktu respawn per-player (Config/Mining)
	},

	blueprints = { slots = {}, extra = 0 }, -- R2.6 (GDD 8.7): desain dekor tersimpan
	decor = {
		placed = {}, -- { {uid, id, x, z, r} } grid cells on the owner's plot
		stock = {}, -- [itemId] = count owned but not placed
		nextUid = 1,
	},

	orders = {
		day = "", -- WIB day key of the current daily set
		daily = {}, -- { OrderEntry }
		rerollsUsed = 0,
		rerolled = {}, -- [orderUid] = true: order harian yang sudah di-reroll hari ini (max 1x)
		week = "",
		weekly = {}, -- OrderEntry, or {} when none yet
		nextUid = 1,
	},

	quests = {
		active = {}, -- [questId] = { step = 1, count = 0 } (see Config/Quests)
		done = {}, -- [questId] = true
		ready = {}, -- [questId] = true: semua tugas selesai, menunggu diserahkan ke pemberi (K-93)
		tracked = {}, -- Track di Quest Log (maks 3): id quest, "h:<kind>", "w:<kind>"
		trackInit = false, -- K-111: the one-time tracking of quests that were running before `tracked` existed
		daily ={ day = "", kind = "", progress = 0, claimed = false }, -- legacy (satu tugas); Agenda sekarang pakai `agenda`
		agenda = { day = "", tasks = {} }, -- R2.2 (GDD 14.5): 5 tugas per hari, semua aktif; { id, progress, claimed }
		harian = { day = "", slots = {} }, -- Quest Harian 3/hari (P2-7)
		mingguan = { week = "", slots = {} }, -- Quest Mingguan 3/minggu (P2-7), reset Senin 05:00 WIB
	},
	bubu = { list = {}, nextUid = 1 }, -- R2.1 (GDD 6.6): { uid, kind, spot, placedAt } per Bubu in the river
	surat = { lastDay = "", logins = 0, progress = 0, done = {} }, -- Surat Kakek 30 (Bab 14.3): 1/hari login
	bundel = { sumur_day = "" }, -- Bundel Kakek (Bab 14.6): [id] = { given, done } + sumur_day

	playtime = { day = "", seconds = 0, claimed = 0 }, -- Hadiah playtime: active seconds today, chests opened today (Config/Progression PLAYTIME)

	-- Hadiah mingguan (Config/Rewards, Bab 15 & 19). claimed / f2p / premiumClaimed use string keys "1".."30".
	rewards = {
		login = { week = "", days = 0, lastDay = "", claimed = {} }, -- Login Mingguan: hari login minggu ini (max 7)
		peti = 0, -- Peti Bunga belum dibuka
		titlePeti = {}, -- [titleId] = true: Peti Bunga untuk title ini sudah diberikan
		season = { id = "", premium = false, f2p = {}, premiumClaimed = {} },
	},

	skins = {}, -- kosmetik yang dimiliki, mis. gembor_emas (K-62)
	aquarium = {}, -- K-171: ikan di Akuarium (maks 8), isi = entri sungai "{fish}@{size}"
	book = {
		ladang = {}, -- ["{crop}:{biasa|bagus|prima}"] = true
		sungai = {}, -- ["{fish}@{S|M|L|Jumbo}"] = true
		kandang = {}, -- [id] = true
		rumah = {}, -- [id] = true
		dapur = {}, -- ["{resep}:{biasa|bagus|prima}"] = true
		varian = {}, -- [id] = true
		claimed = {}, -- [milestoneId or "cat:<category>"] = true
	},

	titles = {}, -- [titleId] = true

	land = {
		chunks = {}, -- bought 32 x 32 blocks of the plot, "ix,iz" keys (Modules/Land); the start land is always owned
	},
	plotSlot = 0, -- last plot number (PlotService tries to give it back)

	social = {
		likes = 0, -- likes received on your plot (all time)
		milestones = {}, -- [likesThreshold as string] = true
		likedEver = {}, -- [ownerUserId] = true: 1x per lahan selamanya (P2-5)
		weekly = { week = "", count = 0 }, -- likes diterima minggu ini (Galeri Kampung)
		likesGiven = { day = "", count = 0 }, -- +20 Koin max 10 like berhadiah/hari
		helpGiven = { day = "", plots = {} }, -- max 5 lahan/hari (6 dengan Tetangga Baik)
		helpRecv = { day = "", siram = false, panen = false }, -- 1 Siram + 1 Panen/lahan/hari
		gifts = { day = "", sent = 0 }, -- kirim hadiah max 3/hari
	},

	settings = { music = true, ambient = true, sfx = true, gerobak = true, reduceMotion = false, musicVol = 1, sfxVol = 1, ambientVol = 1, uiVol = 1, quality = 2, assist = false, lowFx = false, haptic = true }, -- volumes are a share (0..1) of Audio.VOLUME; quality 1 Rendah, 2 Sedang, 3 Tinggi; gerobak = toast Gerobak Kaget (P2-6); reduceMotion = Kurangi gerak (K-121); assist = Mode Bantu (K-168); lowFx = Efek rendah (K-169); haptic = Getar gamepad (K-170)

	passes = {}, -- [passKey] = true; cache of confirmed game pass ownership (fallback if API is down)
	onboarding = {}, -- [stepNumber] = true (analytics funnel, logged once)
	-- sells: sale trips done (Config/Onboarding TRIES), the old guide stops after that many.
	-- Tutorial engine (Config/Onboarding TUTORIALS, server/TutorialService): step = the running tutorial {id, n = steps done},
	-- done/skipped = [tutorialId] = true, fastLeft = plantings still on the fast tutorial timer (-1 = not decided yet:
	-- TutorialService sets 6 for a brand-new save and 0 for an old one on load).
	-- hasMet = [npcId] = true once the player has had the first talk with that NPC (Fase 2: sapaan, then the choices).
	guide = { sells = 0, harvests = 0, step = { id = "", n = 0 }, done = {}, skipped = {}, fastLeft = -1, hasMet = {}, rodGift = false, fishingUnlocked = false, fishCaught = false, kolamUnlocked = false, decorUnlocked = false, saleCutscene = false },
	purchaseIdCache = {}, -- last N dev product PurchaseIds (ProfileStore pattern; prevents double-grant)
}

return template
