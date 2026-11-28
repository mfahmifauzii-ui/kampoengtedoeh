--!strict
-- Kualitas Panen (docs/01_GDD_Kampoeng_Tedoeh_v8.4.md Bab 5.4, K-153…K-157). Kualitas ditentukan saat panen, dari timing + siram.
-- Nil (Biasa) = panen biasa, tidak ada prefix di id item. Bagus / Prima jadi prefix: "bagus_<crop>" / "prima_<crop>".
-- Super DIHAPUS (Update owner 2026-11-22). Harga = sellPrice x mult (Bab 17.7).
--
-- timely: panen <=5 menit setelah matang (TIMELY_WINDOW_SECONDS). Siram wajib (K-142), jadi semua panen Basah (K-154).
--   timely : Biasa 77% / Bagus 18% / Prima 5%
--   telat  : Biasa 87% / Bagus 10% / Prima 3%

export type Quality = {
	id: string,
	mult: number,
	nameKey: string, -- Locale key of the quality name
	announce: boolean, -- server banner to every player in the server when it is harvested
}

local list: { Quality } = {
	{ id = "bagus", mult = 1.1, nameKey = "kualitas.bagus", announce = false },
	{ id = "prima", mult = 1.25, nameKey = "kualitas.prima", announce = true },
}

-- Batas akhir peluang, dihitung SETELAH semua bonus (K-153, K-155). Biasa = sisanya.
-- Buff Tani aktif menaikkan batas sementara.
local CAP_BAGUS = 0.30
local CAP_PRIMA = 0.10
local CAP_BAGUS_BUFF = 0.40
local CAP_PRIMA_BUFF = 0.15

-- Bonus tambahan (K-156, K-157). Mata Kualitas dan Buff Tani ada di FarmService.
local SCARECROW_BAGUS = 0.03 -- Orang-orangan Sawah, dalam radius SCARECROW_RADIUS_TILES petak
local SCARECROW_RADIUS_TILES = 5
local GEMBOR_PRIMA = 0.025 -- Gembor Seng (alat siram) memberi Prima +2,5%

-- Panen tepat waktu: <=5 menit setelah matang.
local TIMELY_WINDOW_SECONDS = 300

-- Banner Prima hanya untuk tanaman Late (2 jam+). Bab 5.4: "Panen Prima pada tanaman Late".
local ANNOUNCE_MIN_GROW_SECONDS = 7200

local DISTRIBUTION = {
	timely = { bagus = 0.18, prima = 0.05 }, -- sisanya Biasa (77%)
	late = { bagus = 0.10, prima = 0.03 }, -- sisanya Biasa (87%)
}

local byId: { [string]: Quality } = {}
for _, quality in list do
	byId[quality.id] = quality
end

-- roll: hasil random:NextNumber() dari pemanggil (FarmService). Returns quality id atau nil (Biasa).
-- bonusBagus/bonusPrima: jumlah semua bonus (Mata Kualitas, Buff Tani, Orang-orangan, Gembor), additive di atas tabel.
-- buffTani: true saat Buff Tani aktif, batas naik sementara (K-155).
local function pick(timely: boolean, wet: boolean, roll: number, bonusBagus: number, bonusPrima: number, buffTani: boolean): string?
	local dist = if timely and wet then DISTRIBUTION.timely else DISTRIBUTION.late
	local capBagus = if buffTani then CAP_BAGUS_BUFF else CAP_BAGUS
	local capPrima = if buffTani then CAP_PRIMA_BUFF else CAP_PRIMA
	local bagus = math.min(dist.bagus + bonusBagus, capBagus)
	local prima = math.min(dist.prima + bonusPrima, capPrima)
	if roll < bagus then
		return "bagus"
	elseif roll < bagus + prima then
		return "prima"
	end
	return nil -- Biasa
end

return {
	list = list,
	byId = byId,
	TIMELY_WINDOW_SECONDS = TIMELY_WINDOW_SECONDS,
	CAP_BAGUS = CAP_BAGUS,
	CAP_PRIMA = CAP_PRIMA,
	SCARECROW_BAGUS = SCARECROW_BAGUS,
	SCARECROW_RADIUS_TILES = SCARECROW_RADIUS_TILES,
	GEMBOR_PRIMA = GEMBOR_PRIMA,
	ANNOUNCE_MIN_GROW_SECONDS = ANNOUNCE_MIN_GROW_SECONDS,
	pick = pick,
}
