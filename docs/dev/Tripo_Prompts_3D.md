# Rencana model 3D lewat Tripo + prompt gambar Meta AI (revisi 2, 2026-11-30)

Alur: **owner generate gambar di Meta AI -> kirim ke Claude -> Claude kirim ke Tripo (image-to-model) -> remesh -> GLB -> pasang di Studio**.
Anggaran segitiga dan daftar aset: [[04_Asset_Bible]] Bab 2 dan 4.

## Yang berubah dari revisi 1

- Kata "Indonesian village 1990s" dibuang dari kalimat awal. Itu yang membuat Meta menambah motif batik oranye di semua benda.
- Warna ditentukan **per kategori** (tabel di bawah), supaya tidak semua terakota.
- **Gaya mengikuti map**: acuannya `docs/references/concept_ring_map_3q.jpg` (3D low-poly halus, hangat, jenuh, kayu coklat, atap jerami atau genteng, tajuk pohon bergumpal, palem). Revisi 2 sempat memakai kata "clay" dan hasilnya salah; sudah dibuang.
- Pohon dan batu **dibuat baru dan dipakai di seluruh map**. Pemain bisa menebang atau menambang di mana saja. Pohon dan batu paket Yasu diganti.
- **Pohon tidak punya tunggul.** Saat ditebang, pohon jatuh (animasi dari kode), lalu hilang.
- **Batu, tanah liat, bambu, pasir punya 4 keadaan**: 100%, 75%, 50%, 25%. Di 0% node hilang. Cocok dengan 4 pukulan per node. Tiap keadaan = prompt sendiri, dibuat **setelah** gambar dasar (100%) disetujui.

## Koreksi gaya (2026-11-30, dari owner setelah hasil Meta)

Hasil Meta (pohon mangga, tebing tanah) **bukan** gaya Kampoeng Tedoeh: terlalu mengkilap, bulat gemuk, tekstur 3D "clay/render". Gaya yang benar diambil dari map yang berjalan di Studio (screenshot di `docs/references/style-map/`):

- `pohon_map.jpg`: tajuk gumpalan daun datar (flat, lukis tangan), tiap pohon beda hijau (hijau segar, kuning-hijau, hijau toska), **batang ramping coklat gelap**, bayangan lembut. Bukan tajuk mengkilap.
- `batu_map.jpg`: batu **sederhana dan polos**, abu kebiruan, sedikit facet, tanpa kerikil tambahan, tanpa lumut berlebihan.
- `jembatan_map.jpg`: kayu coklat **matte** dengan tali dan tiang bambu, bentuk ringan dan lurus, bukan chunky.

Aturan baru: lampirkan 3 screenshot itu sebagai gambar gaya di Meta (bukan `concept_ring_map_3q.jpg` saja), dan ganti kalimat awal: buang "chunky proportions", "soft shading", "cozy mobile farming game"; pakai `matte hand-painted flat-shaded low-poly, simple faceted forms, no glossy highlights, no render look, like a Roblox-style stylized game asset`.

Pohon, batu, jembatan di map **sudah sesuai** gaya yang diinginkan. Keputusan "ganti pohon dan batu Yasu" (revisi 2) perlu ditinjau ulang oleh owner: model baru hanya perlu untuk yang belum ada di map (bambu, tanah liat, pasir, 4 keadaan node, ayam, bangunan).

## Aturan gambar

- **Satu objek per gambar**, utuh di dalam bingkai, ada ruang kosong di sekeliling.
- Sudut **3/4 dari depan, sedikit dari atas**. Untuk satu aset, semua keadaan memakai **sudut, jarak, dan pencahayaan yang sama**.
- Latar **putih polos**, tanpa bayangan jatuh, tanpa tanah atau rumput di bawah (kecuali itu bagian objek).
- **Tanpa motif hias**: tanpa batik, tanpa pola geometris, tanpa ukiran.
- Bagian kecil (daun, tali) jangan terlalu tipis.
- Beri nama file sesuai **Id** di tabel (misalnya `batu_kali_100.jpg`), jangan nama bawaan Meta.

Kalimat awal, tempel di depan **setiap** prompt dasar:

> Stylized low-poly 3D game asset in the style of a cozy 3D mobile farming game, clean hand-painted texture, smooth rounded edges, slightly chunky proportions, warm sunlit saturated colors, soft shading. No ornamental patterns, no batik, no carved decoration. One single object, three-quarter front view from slightly above, centered, full object visible, plain pure white background, no cast shadow.

**Lampirkan `docs/references/concept_ring_map_3q.jpg` ke Meta sebagai gambar gaya** di setiap prompt dasar, dan tambahkan: `Match the art style of the attached reference image.`

Prompt keadaan (75/50/25) memakai kalimat ini, **dengan gambar dasar dilampirkan**:

> Use the attached image as the exact reference: same object, same camera angle, same distance, same art style, same colors, same white background. Only change what is described next.

## Palet per kategori

| Kategori | Warna utama | Hindari |
|---|---|---|
| Pohon, tanaman | hijau segar, hijau kekuningan di pucuk, batang abu-coklat hangat | batang oranye |
| Batu | abu dingin kebiruan, sedikit lumut hijau | tan atau oranye |
| Tanah liat | terakota berlapis, krem, oker (hanya di sini terakota dominan) | motif |
| Pasir | krem keemasan pucat | oranye |
| Bambu | hijau segar, cincin ruas kuning | coklat tua |
| Alat | baja abu kebiruan, gagang kayu pucat, satu aksen warna (teal, merah, atau kuning) | gagang oranye bermotif |
| Bangunan | kayu coklat hangat, atap jerami coklat keemasan atau genteng merah bata, pagar bambu, sedikit aksen teal | motif, semua oranye |
| Air | biru kehijauan | |

## Urutan kerja

| Tahap | Isi | Prompt |
|---|---|---|
| **0 Kalibrasi** | Ayam, Kandang Ayam Lv 1 | #1, #2 |
| **1a Dasar node** | 4 pohon + dasar batu, bambu, tanah liat, pasir | #3 sampai #10 |
| **1b Keadaan node** | 75/50/25 untuk batu, bambu, tanah liat, pasir (12 gambar). Menunggu 1a disetujui. | #11 sampai #22 |
| **2 Alat dan bangunan** | Meja Crafting, alat, dapur, kolam, lapak, gerobak | sudah ada gambar kandidat, lihat bagian bawah |
| **3 Tanaman dan ikan** | 13 tanaman (matang, tumbuh, bibit) + 20 ikan | #23 sampai #55, bagian Tahap 3 |

Per aset di sisi Claude: image-to-model -> cek -> `smart_low_poly` atau remesh ke batas segitiga -> tekstur bila perlu -> GLB di `assets/models/` -> impor ke Studio -> uji. Kredit Tripo dihemat: satu percobaan per gambar.

## Prompt

### Tahap 0 — Kalibrasi

| # | Id | Tri | Prompt (setelah kalimat awal) |
|---|---|---|---|
| 1 | `ayam` | 800 | `A cute plump hen standing, white and light-brown feathers, small red comb, yellow beak and legs, round chunky body, plain feathers without any pattern.` |
| 2 | `kandang_ayam_1` | 3000 | `A small chicken coop on four short bamboo legs, woven bamboo walls, a small arched door with a wooden ramp, a gabled roof of brown-gold thatch, a small nesting box on one side with a teal-painted door.` |

### Tahap 1a — Gambar dasar node (100%)

Pohon: **hanya satu keadaan**, empat jenis supaya hutan tidak seragam. Tri 800 tiap pohon.

| # | Id | Prompt (setelah kalimat awal) |
|---|---|---|
| 3 | `pohon_bulat` | `A broadleaf shade tree with a tall straight sturdy grey-brown trunk making up about 40 percent of the height, a wide round canopy made of four or five big soft leaf clumps in fresh green with lighter yellow-green on top, two small roots at the base.` |
| 4 | `pohon_jati` | `A tall teak tree with a straight light grey-brown trunk and a narrow oval canopy of large broad olive-green and yellow-green leaves.` |
| 5 | `pohon_mangga` | `A mango tree with a short thick forked trunk and a dense dome canopy of glossy deep-green leaves, a few small yellow-green mangoes hanging.` |
| 6 | `pohon_kelapa` | `A coconut palm with a slim slightly curved grey-brown trunk with faint ring marks, a crown of eight long green fronds, three green coconuts under the crown.` |

Dasar batu, bambu, tanah liat, pasir. Tri 500 untuk keadaan 100%, turun tiap keadaan.

| # | Id | Prompt (setelah kalimat awal) |
|---|---|---|
| 7 | `batu_kali_100` | `A cluster of three smooth river boulders, one large and two medium, cool blue-grey colour, soft rounded shapes, a little green moss on top of the large one, a few pale mineral flecks.` |
| 8 | `rumpun_bambu_100` | `A clump of seven tall fresh-green bamboo stalks with yellow joint rings, thin pointed leaves at the top, a little green grass at the base, stalks growing close together.` |
| 9 | `tebing_tanah_100` | `A mound of clay earth with horizontal layered strata in terracotta, ochre and pale cream, a few embedded grey pebbles, a little green grass on top, rounded edges, flat bottom.` |
| 10 | `pinggir_kali_100` | `A smooth sand bank heap in pale cream-gold, softly rounded, with a few seashells and flat pebbles on it and one small green plant at the side.` |

### Tahap 1b — Keadaan 75%, 50%, 25%

Tempel kalimat "Use the attached image..." di depan, lampirkan gambar dasar. Satu gambar per prompt.

| # | Id | Prompt (setelah kalimat keadaan) |
|---|---|---|
| 11 | `batu_kali_75` | `The same boulder cluster after being mined a little: the large boulder has a cracked chipped top and a small broken chunk lying beside it, the two medium boulders are intact.` |
| 12 | `batu_kali_50` | `The same boulder cluster half mined: the large boulder is broken down to about half its height with a rough flat top, one medium boulder is gone, a few chunks lie around.` |
| 13 | `batu_kali_25` | `The same boulder cluster mostly mined: only one small medium boulder remains, with a few small rubble pieces around it.` |
| 14 | `rumpun_bambu_75` | `The same bamboo clump after harvesting a little: two of the seven stalks are cut to short stumps with diagonal cuts, the other five are still tall.` |
| 15 | `rumpun_bambu_50` | `The same bamboo clump half harvested: three stalks are still tall, the other four are cut to short stumps.` |
| 16 | `rumpun_bambu_25` | `The same bamboo clump mostly harvested: one stalk is still tall, the other six are cut to short stumps with diagonal cuts.` |
| 17 | `tebing_tanah_75` | `The same clay mound after digging a little: a scooped notch on the front, a few loose clay lumps at its base, the rest is intact.` |
| 18 | `tebing_tanah_50` | `The same clay mound half dug away: its height is about half, one side is cut open showing the layers, loose clay lumps around.` |
| 19 | `tebing_tanah_25` | `The same clay mound mostly dug away: only a low flat hump remains with a shallow pit beside it, a few small clay lumps.` |
| 20 | `pinggir_kali_75` | `The same sand bank after scooping a little: a small scooped dip on the front, slightly lower, shells still on the top.` |
| 21 | `pinggir_kali_50` | `The same sand bank half scooped: about half the height, flattened on one side, only two shells remain.` |
| 22 | `pinggir_kali_25` | `The same sand bank mostly scooped: a low flat patch of sand with a few pebbles and one shell.` |

## Tahap 2 — alat dan bangunan (gambar kandidat sudah ada)

Meja Crafting, kolam tanah, lapak Kak Fajar, gerobak, dapur, joran, gembor, sabit, kapak: gambar dari revisi 1 masih dinilai. Kalau ada yang diulang, pakai kalimat awal baru dan palet di atas (gagang dan atap jangan oranye bermotif).

## Tahap 3 — tanaman dan ikan

Daftar mengikuti `Config/Crops` (K-143, 12 tanaman) dan `Config/Fish` (20 ikan). Bibit Varian = recolor dari model dasar, tidak perlu gambar; hanya Semangka Kotak yang baru. Anggaran (K-180): Tripo tidak bisa di bawah 500 segitiga, jadi tanaman dan ikan maks **500** ([[04_Asset_Bible]] Bab 2).

Aturan tambahan untuk tahap ini:
- **Gaya = gaya NPC** (owner, 2026-11-30: tanaman dan ikan harus konsisten dengan NPC), bukan low-poly flat di atas. Kalimat awal diambil dari skill `roblox-npcKT`, **tanpa gambar acuan**:
  `Stylized 3D animated-film <objek>, Pixar-like smooth clay-sculpted look with soft realistic shading, rounded organic forms, subtle surface texture, clean sharp texture, not low-poly, not blocky, not boxy, no noise or smudges.` lalu prompt objek, lalu penutup `One single <objek>, full object visible, plain pure white background, no cast shadow.`
- Jangan tulis "Roblox-style", "blocky", "square" (Meta lalu membuat kotak). Kata "matte", "glossy-free", "flat-shaded" tidak dipakai.
- Catatan anggaran: 500 segitiga masih ketat untuk gaya halus ini. Coba dulu; naikkan lewat K-nn bila hasil terlihat kasar.
- **Tanaman**: gambar **matang dulu** (dasar). Tumbuh dan bibit memakai kalimat "Use the attached image..." dengan gambar matang dilampirkan. Tiap tanaman tumbuh **satu rumpun kecil di petak tanah** (boleh ada gundukan tanah di bawah, tanpa rumput liar). Tahap 4 (telat) = model matang diperbesar 1,1x di kode, tanpa gambar.
- **Ikan**: **tampak samping, sedikit dari atas**, kepala menghadap kiri, sirip terbuka, mulut tertutup, tanpa air dan tanpa pancing. Satu ikan per gambar, panjang badan mengisi sekitar 70 persen bingkai.
- Nama file = Id di tabel (`kangkung_matang.jpg`, `kangkung_tumbuh.jpg`, `wader_cakul.jpg`).

### 3a — Tanaman (matang, lalu tumbuh dan bibit)

| # | Id | Matang (prompt dasar) | Tumbuh (delta) | Bibit (delta) |
|---|---|---|---|---|
| 23 | `kangkung` | `A small patch of water spinach (kangkung) with a bunch of hollow light-green stems and arrow-shaped fresh green leaves, on a small mound of dark soil.` | `Same plant half grown: shorter stems, fewer and smaller leaves.` | `Same plant as a tiny sprout: two small leaves on one thin stem.` |
| 24 | `bayam` | `A bunch of green spinach (bayam) with a rosette of broad soft leaves, reddish-pink at the stem base, on a small mound of dark soil.` | `Same plant half grown: a low rosette of about five smaller leaves.` | `Same plant as a tiny sprout: two round small leaves.` |
| 25 | `tomat` | `A tomato plant on a short bamboo stake, green leafy stems with five ripe red round tomatoes, on a small mound of dark soil.` | `Same plant half grown: taller stem on the stake, green unripe tomatoes, no red ones.` | `Same plant as a young seedling: a short stem with four small leaves tied to a tiny stake.` |
| 26 | `ubi_jalar` | `A sweet potato plant with heart-shaped green leaves on trailing vines, two purple-brown tubers showing out of the soil, small mound of dark soil.` | `Same plant half grown: short vines with a few heart-shaped leaves, no tubers visible.` | `Same plant as a cutting: one short vine tip with two small leaves stuck in the soil.` |
| 27 | `sawi` | `A mustard green (sawi) with a tall upright rosette of broad ruffled yellow-green leaves with pale ribs, on a small mound of dark soil.` | `Same plant half grown: a smaller upright rosette of about six leaves.` | `Same plant as a tiny sprout: three small round leaves.` |
| 28 | `jagung` | `A corn plant with a straight green stalk, long arching leaves and two ripe cobs wrapped in green husks with yellow silk tassels at the tip, on a small mound of dark soil.` | `Same plant half grown: half the height, long leaves, no cobs, a small green tassel at the top.` | `Same plant as a seedling: a very short stalk with three narrow leaves.` |
| 29 | `singkong` | `A cassava plant with a woody grey-brown stalk, hand-shaped green leaves with five narrow lobes, two brown tubers showing out of the soil, on a small mound of dark soil.` | `Same plant half grown: a short stalk with leaves, no tubers visible.` | `Same plant as a cutting: a short brown stick with two small leaves.` |
| 30 | `cabai` | `A chili pepper plant, a compact bush of green leaves with six ripe matte red chilies hanging, on a small mound of dark soil.` | `Same plant half grown: a small bush with green unripe chilies and a few tiny white flowers.` | `Same plant as a seedling: a short stem with four small leaves.` |
| 31 | `padi` | `A small clump of rice plants (padi) with slender golden-yellow stalks bending under heavy full grain heads, a few green leaves at the base, on a shallow mound of wet dark soil.` | `Same plant half grown: green upright blades with green grain heads, no gold.` | `Same plant as young shoots: five thin green blades.` |
| 32 | `labu_siam` | `A chayote (labu siam) vine climbing a short bamboo trellis, heart-shaped green leaves, two pale-green pear-shaped fruits hanging.` | `Same plant half grown: a shorter vine on the trellis, a few leaves, no fruit.` | `Same plant as a seedling: a short vine with two leaves next to the trellis post.` |
| 33 | `bawang_merah` | `A group of shallot (bawang merah) plants with green hollow tubular leaves and four purple-red bulbs sitting half out of the soil, on a small mound of dark soil.` | `Same plant half grown: green tubular leaves, bulbs still hidden in the soil.` | `Same plant as tiny sprouts: three thin short green blades.` |
| 34 | `kopi` | `A small coffee shrub with matte dark green oval leaves and clusters of red coffee cherries along the branches, short brown trunk, on a small mound of dark soil.` | `Same plant half grown: a smaller shrub with green leaves and green unripe berries.` | `Same plant as a seedling: a thin stem with two pairs of leaves.` |
| 35 | `semangka_kotak` | `A cube-shaped watermelon (square, sharp-edged cube with soft rounded corners) with dark and light green stripes, lying on a small mound of dark soil with a short curly vine and two leaves.` | `Same plant half grown: a small green cube-shaped fruit on a vine with leaves.` | `Same plant as a seedling: a short vine with two leaves.` |

### 3b — Ikan (satu prompt per ikan)

Warna dan bentuk dipisah per rarity supaya kartu tangkapan mudah dibedakan: C kecil dan polos, U sedang dengan satu ciri, R besar dengan ciri jelas, L berkilau lembut (tanpa glow, tanpa emas penuh). Tanpa motif hias.

| # | Id | Rarity | Prompt (setelah kalimat awal dan aturan ikan di atas) |
|---|---|---|---|
| 36 | `wader_cakul` | C | `A tiny slim silver minnow, pale silver body with a faint grey back, small forked tail.` |
| 37 | `betok` | C | `A small round-bodied climbing perch, olive-brown body, a dark spot near the tail, spiny-looking fins.` |
| 38 | `sepat` | C | `A small flat oval snakeskin gourami, golden-olive body with thin darker stripes, long thread-like pelvic fins.` |
| 39 | `lele` | C | `A slim catfish with a flat broad head, four pairs of whisker barbels, dark grey-olive smooth body, no scales.` |
| 40 | `mujair` | U | `A medium oval tilapia, olive-grey body with a faint blue sheen, a spiny dorsal fin running along the back.` |
| 41 | `nila` | U | `A medium Nile tilapia, silver-grey body with faint vertical dark bars, a pinkish tail with thin dark stripes.` |
| 42 | `tawes` | U | `A medium silver barb with a deep round body, bright silver scales, orange-tinted fins.` |
| 43 | `gurame` | U | `A medium oval gourami, tall flat body in warm brown-grey, a small bulging forehead, long thread-like pelvic fins.` |
| 44 | `patin` | U | `A medium striped catfish, a long smooth silver-grey body, a white belly, a small head with two short whiskers.` |
| 45 | `gabus` | U | `A medium snakehead, a long cylindrical dark olive-brown body with a paler belly, a flat snake-like head, a long dorsal fin.` |
| 46 | `baung` | U | `A medium naked catfish, a slim brownish-grey body with a pale belly, long whiskers, a sharp spine on the dorsal fin.` |
| 47 | `jelawat` | R | `A large silver barb with a deep body, bright silver scales, a red-orange tail and fins, a slightly upturned mouth.` |
| 48 | `toman` | R | `A large giant snakehead, a long heavy dark green-black body with irregular lighter patches on the flanks, a big toothy head.` |
| 49 | `tapah` | R | `A large wallago catfish, a long flat body in grey-brown, a wide flat head and wide mouth, two long whiskers.` |
| 50 | `sidat` | R | `A long freshwater eel, a smooth snake-like dark olive back, a pale yellow belly, a small pointed head, a continuous fin along the body.` |
| 51 | `semah` | R | `A large mahseer with a long muscular body, big rounded gold-silver scales, a red-orange tail and fins.` |
| 52 | `belida` | R | `A large knifefish, a flat blade-shaped silver body with a long fin along the belly, a small head with big eyes.` |
| 53 | `gurame_raja` | L | `A very large royal gourami, a broad oval body in deep warm orange-brown with a soft pearly sheen on the scales, long flowing thread fins, a gentle bulging forehead.` |
| 54 | `belut_emas` | L | `A long golden eel, a smooth snake-like body in soft golden-yellow with a pale cream belly, a slim elegant shape in a gentle S curve.` |
| 55 | `ikan_dewa` | L | `A very large legendary fish, a long elegant body in deep teal with soft silver scales, wide flowing translucent fins like a veil, a small crown-like ridge on the head. No glow, no sparkles.` |

Alur per ikan di sisi Claude: image-to-model -> remesh 500 segitiga -> tekstur -> GLB di `assets/models/fish/`. Animasi berenang dibuat prosedural di klien (Asset Bible 5.3), model tanpa rig.

## Dampak ke kode (belum dikerjakan, perlu K-nn dari owner)

- GDD 8.1 menetapkan 6 node per pemain, instanced, hanya di Hutan Lv 4. Menebang dan menambang di mana saja mengubah aturan itu. Perlu K-nn baru sebelum kode berubah.
- Keadaan 100/75/50/25 pas dengan `HITS_PER_NODE = 4`. Tebang pohon: animasi jatuh dari kode, tanpa model sisa.
- Pohon dan batu paket Yasu di `MapService` diganti model baru ini setelah semuanya lolos.
