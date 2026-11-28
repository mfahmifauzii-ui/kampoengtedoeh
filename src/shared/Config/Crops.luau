--!strict
-- Tanaman rilis: 12 tanaman (docs/01_GDD_Kampoeng_Tedoeh_v8.4.md Bab 5.3, K-143, K-150, K-151). Tambah tanaman: satu entri di sini + locale "crop.<id>".
-- growSeconds = waktu nyata (lanjut walau offline, Bab 5.1). yield = hasil per panen. regrows = panen ulang tambahan.
-- seedPrice = bibit di Pak Udin (Bab 5.3 "Bibit"). sellPrice = Jual (Bab 5.3 "Jual"). xp = XP per panen (Bab 5.3).
-- byproduct = bonus per panen (Bab 5.3: Padi -> 2 Jerami).

export type Byproduct = {
	id: string, -- "jerami" | "daun_pisang" (Modules/Items, kind "bahan": tidak bisa dijual)
	count: number,
}

export type Crop = {
	id: string,
	unlockLevel: number,
	seedPrice: number, -- Koin, the price of one bibit at Pak Udin
	growSeconds: number,
	sellPrice: number,
	xp: number,
	yield: number,
	regrows: number,
	byproduct: Byproduct?,
	color: Color3,
	varian: boolean?, -- Bibit Varian Gerobak Kaget (Bab 13.1, P2-6): jual +50%, Kualitas tetap
}

local list: { Crop } = {
	{ id = "kangkung", unlockLevel = 1, seedPrice = 5, growSeconds = 180, sellPrice = 16, xp = 12, yield = 1, regrows = 0, color = Color3.fromRGB(118, 148, 86) },
	{ id = "bayam", unlockLevel = 1, seedPrice = 8, growSeconds = 300, sellPrice = 27, xp = 15, yield = 1, regrows = 0, color = Color3.fromRGB(86, 140, 84) },
	{ id = "tomat", unlockLevel = 2, seedPrice = 12, growSeconds = 360, sellPrice = 36, xp = 16, yield = 1, regrows = 0, color = Color3.fromRGB(190, 96, 72) },
	{ id = "sawi", unlockLevel = 2, seedPrice = 28, growSeconds = 1200, sellPrice = 95, xp = 35, yield = 1, regrows = 0, color = Color3.fromRGB(92, 152, 98) },
	{ id = "jagung", unlockLevel = 3, seedPrice = 39, growSeconds = 1800, sellPrice = 130, xp = 45, yield = 1, regrows = 0, color = Color3.fromRGB(214, 180, 92) },
	{ id = "ubi_jalar", unlockLevel = 3, seedPrice = 12, growSeconds = 420, sellPrice = 38, xp = 18, yield = 1, regrows = 0, color = Color3.fromRGB(184, 120, 92) },
	{ id = "singkong", unlockLevel = 6, seedPrice = 36, growSeconds = 1500, sellPrice = 119, xp = 40, yield = 1, regrows = 0, color = Color3.fromRGB(150, 110, 75) },
	{ id = "cabai", unlockLevel = 8, seedPrice = 43, growSeconds = 1800, sellPrice = 143, xp = 50, yield = 1, regrows = 0, color = Color3.fromRGB(200, 60, 50) },
	{ id = "padi", unlockLevel = 14, seedPrice = 56, growSeconds = 2700, sellPrice = 188, xp = 66, yield = 1, regrows = 0, byproduct = { id = "jerami", count = 2 }, color = Color3.fromRGB(220, 190, 110) },
	{ id = "labu_siam", unlockLevel = 23, seedPrice = 50, growSeconds = 2400, sellPrice = 167, xp = 58, yield = 1, regrows = 0, color = Color3.fromRGB(140, 180, 90) },
	{ id = "bawang_merah", unlockLevel = 30, seedPrice = 56, growSeconds = 2700, sellPrice = 187, xp = 65, yield = 1, regrows = 0, color = Color3.fromRGB(180, 80, 110) },
	{ id = "kopi", unlockLevel = 35, seedPrice = 75, growSeconds = 3600, sellPrice = 250, xp = 85, yield = 1, regrows = 0, color = Color3.fromRGB(150, 60, 60) },
	-- Bibit Varian Gerobak Kaget (Bab 13.1, P2-6): tumbuh seperti base, jual +50% (dibulatkan),
	-- Kualitas tetap Biasa/Bagus/Prima. Harga bibit Gerobak = 2x seedPrice (USULAN, v7.3 tak memberi harga).
	{ id = "jagung_ungu", unlockLevel = 3, seedPrice = 70, growSeconds = 1800, sellPrice = 165, xp = 45, yield = 1, regrows = 0, color = Color3.fromRGB(150, 80, 180), varian = true },
	{ id = "tomat_kuning", unlockLevel = 2, seedPrice = 24, growSeconds = 360, sellPrice = 54, xp = 16, yield = 1, regrows = 0, color = Color3.fromRGB(230, 200, 80), varian = true },
	{ id = "semangka_kotak", unlockLevel = 20, seedPrice = 200, growSeconds = 10800, sellPrice = 450, xp = 120, yield = 1, regrows = 0, color = Color3.fromRGB(80, 160, 90), varian = true },
	{ id = "cabai_pelangi", unlockLevel = 8, seedPrice = 80, growSeconds = 1800, sellPrice = 188, xp = 50, yield = 1, regrows = 0, color = Color3.fromRGB(200, 80, 200), varian = true },
}

local byId: { [string]: Crop } = {}
for _, crop in list do
	byId[crop.id] = crop
end

return {
	list = list,
	byId = byId,
}
