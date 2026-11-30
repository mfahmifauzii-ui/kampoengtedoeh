# KAMPOENG TEDOEH — Keputusan (K-nn) dan Penyempurnaan (P-nn)

> Satu baris per keputusan: `K-nn | aturan final | berlaku di`. Teks di baris itu = aturan final.
> Kalau dua baris bertentangan: keputusan owner terbaru menang. Lalu `05_GUI_Spec` §0 (posisi terkunci owner), lalu `01_GDD`. Bagian "Kontradiksi yang sudah diselesaikan" mencatat hasilnya.
> Keputusan baru = K-nn berikutnya (tidak dipakai ulang). Owner mengubah aturan hanya lewat permintaan eksplisit; lihat `00_README_Docs.md`.
> Temuan audit lama (A-nn) dan teks lengkap versi lama ada di `_arsip/02_Audit_Perbaikan.md` dan `_arsip/08_Penyempurnaan.md`. K-98 dan K-99 tidak pernah dipakai.
> Tanda `(cek)` = belum pasti, perlu dicek ulang.

---

## 1. Keputusan desain (K)

### 1.1 Angka dan gameplay

| K | Aturan final | Berlaku di |
|---|--------------|------------|
| K-01 | Hujan: jendela gigitan 2x (1,5 → 3 dtk). Waktu tunggu tidak digandakan (lihat K-49) | GDD 6.1–6.3, `Config/Fishing` |
| K-02 | Bahan resep terbuka: Jahe Lv 6, Tebu Lv 8, Melati Lv 15. Durian tetap Lv 45. Kartu resep terkunci: "Butuh Durian (Lv 45)" | GDD 4.4, 9.2, `Config/Crops` |
| K-03 | Harga jual resep baru (×1,6 bahan): Tumis Kangkung 220, Sambal Tomat 630, Selai Stroberi 3.200, Kopi Tubruk 4.400, Teh Melati 4.500, Es Krim Durian 5.200. Turunan: Nasi Goreng Spesial 2.600, Nasi Padang Mini 2.900, Kopi Susu Gula Aren 5.200 | GDD 9.2, `Config/Dapur` |
| K-04 | Pakan Jagung: 1 Jagung → 6 jatah | GDD 7.1, 9.2 |
| K-05 | Kualitas olahan: ikan dari ukuran (Kecil/Sedang Biasa, Besar Bagus, Jumbo Prima). Telur & susu Bagus bila diambil saat Mood Hujan, selain itu Biasa. Garam & Daun Pisang netral. Rasa Prima: naik 1 tingkat, +1%/lv | GDD 9.1, 11 |
| K-06 | Album Legenda: tangkapan Legenda berikutnya selalu ukuran yang belum dimiliki. Total album 214 | GDD 11 |
| K-07 | Belut Emas: kondisi Hujan Deres atau Petir (±5,6 menit/jam) | GDD 6.4–6.5 |
| K-08 | Nambang: 2 XP per bahan (USULAN, disetel di R9.1) | GDD 4.2 |
| K-09 | Refund: bangunan dan dekor 100% (termasuk Kolam, Kandang, Dapur, Warung). Petak 50% | GDD Prinsip 1, 5.2; `REFUND_RATE` |
| K-10 | Kolam: timer dihapus. Ikan dari setoran pemain dan breeding (dari stok). Mancing di kolam mengambil dari stok | GDD 7.2, `Config/Ranch` |
| K-11 | Target 55–70 jam ke Lv 60 (GDD 17.8) tetap acuan. Angka 1.500 XP/jam hanya untuk Lv 1–10 | GDD 17.2 |
| K-12 | Biaya skill per level 1.000 / 2.000 / 3.000 / 4.000 / 5.000 Koin. Total per skill 15.000, total semua 240.000 | GDD 4.5 |
| K-13 | MQ11: syarat ATAU (Legenda atau Prima Late). Title Penakluk Legenda syarat sama | Quest 03 M/MQ11 |
| K-14 | Side quest tanpa dialog: pakai naskah usulan (dialog dulu, baru mulai) | Quest 03 bab 5.3 |
| K-15 | Hadiah side: Rumah Rapi = Title Dinding Spesial + 1 warna dinding. Tetangga Baik (Ringan Tangan) = 300 Koin. Resep Mak = 200 Koin. Panen Prima = skin Gembor Emas (visual saja) | Quest 03 bab 5.3 |
| K-16 | FINAL (b): Kucing Alun-alun dan Joran Hilang ditunda ke Update 1 (R12.4). Quest disembunyikan, data `released=false` | Quest 03 bab 5.3 |
| K-17 | Diganti K-73 (Kebun Warga dibatalkan) | — |
| K-18 | Title Warga Teladan dihapus | GDD 8 |
| K-19 | Event musiman selesai = semua Pesanan Tamu event itu disetor → 1 Peti Bunga, sekali per event per tahun | GDD 19, 25 |
| K-20 | NPC dikenal lewat tutorial. Baris perkenalan m1/s3/s4 tanpa perkenalan. Pemberi quest yang belum pernah bicara dapat sapaan pertama saat dialog Mulai | Quest 03 |
| K-21 | Umpan hadiah Kak Fajar tutorial = Cacing (lihat K-90, jumlah 5) | GDD 16.2 |
| K-22 | Danau dan Spot 4 dihapus dari desain. Lv 18 = "Kanal Timur malam" (Tapah, Sidat, Belida, Ikan Dewa). Prop Spot 4 boleh di Update 1 (R12.4) | GDD 3.1, 4.4 |
| K-23 | Nama pemain: Kanal Barat (id `sungai`), Kanal Timur (`empang`), Sungai Lahan (`sungai_lahan`). "Empang" hanya untuk Bundel Empang & Dermaga Kakek. S9 = "Kanal Timur". Id kode tidak diganti | GDD 3.1 (tabel alias) |
| K-24 | Ikan Late hanya di Kanal Timur | GDD 6.4 |
| K-25 | Pemain dikunci saat memancing. Watchdog server 24 stud. Kalimat "8 stud" dihapus | GDD 6.1 |
| K-26 | `biteMult` per joran disalin dari kode ke tabel Joran GDD 6.3. Kolam tanpa umpan: 6–12 dtk | GDD 6.3 |
| K-27 | Jarak jual ke Kak Fajar saat tutorial: 25 stud | GDD 16.4 |
| K-28 | Title Kebun Favorit (like 200): tanpa Peti Bunga. Title yang syaratnya bergantung pemain lain tidak memberi Bunga | GDD 15.4 |
| K-29 | Season 1 mulai hari rilis, reset 05:00 WIB. Daftar hadiah F2P tiap 5 hari | GDD 19, R11.3 |
| K-30 | Season Premium: "Segera hadir" saat rilis. Dibuka setelah owner setuju daftar kosmetik (P-14, R12.2) | GDD 19 |
| K-31 | Tabel Bunga dua bagian: Rutin per bulan (Login, Season F2P, peti hari 30, Event) dan Sekali jalan (Title, milestone Album, Pencapaian, Bundel, quest). Bundel 10 Bunga per bangunan pulih, menggantikan "5 Bunga" M9 | GDD 18.2 |
| K-32 | Pack Bunga Robux: 50 Bunga = 75 R$, 120 = 150 R$, 300 = 300 R$, 700 = 600 R$. Angka ada di Config, bisa disetel di R10.4 | GDD 18.4 |
| K-33 | Tab Tas: Semua · Bibit · Panen · Ikan · Olahan · Bahan · Umpan · Alat (baris bisa digeser). Panen memuat tanaman, telur, susu | GUI 6.3 |
| K-34 | HUD: tombol HUD Dapur dihapus (Dapur lewat tombol Aksi dekat Tungku). Craft ikut slot Aksi. Album dan Surat masuk Papan Hari Ini (P-04). Posisi kartu pemain: lihat K-114 | GUI 4, 6 |
| K-35 | Node skill: ikon unik per skill (16) dan pil level `x/5`. Nama di drawer | GUI 6.2 |
| K-36 | Hadiah: node milestone 80 px. Klaim Semua lewat remote batch. Milestone Album hanya di Koleksi. Login 7 kartu. Peti Main bar 0–60 menit. Peti Bunga kartu besar | GUI 6.1 |
| K-37 | Teks: gerbang level "Terbuka di Level {n}". Gerbang quest "Belum terbuka. Ikuti quest dulu." Kerja Bakti: "Setelah hujan deres atau petir: pungut sampah di alun-alun. +15 Koin +3 XP per poin." | Locale, GUI |
| K-38 | Deviasi kecil yang sudah di kode diterima: panel Toko standar + gulir; label Quest "Tersedia" / "Berikutnya"; toast fade 0,25 dtk; reward popup dan banner bukan toast; Gembor 32 px; pil HUD 50 px; bubble: nama di atas teks, nama 14 px, inset 34 px | GUI 4.2, 6 |
| K-39 | Blueprint: kode hanya diketik di panel Blueprint. Tombol "Kirim ke pemain" untuk pemain di server yang sama. Chat tetap melarang kode | GDD 8.7 |
| K-40 | Bubble Instruksi tetap atas-tengah. Toast stack turun tepat di bawah bubble | GUI 4.2 |
| K-41 | Diskon Warga: berlaku di Pak Udin (bibit, pakan) dan Kak Fajar (umpan) | GDD 13.4 |
| K-42 | Bahan tidak punya harga jual. Bang Jali membeli barang yang punya harga jual | GDD 10.1 |
| K-43 | Kolam Tanah dibuka Lv 4 (`Config/Ranch`) | GDD 7.2 |
| K-44 | Pack Bunga 700 = `bunga_xl`, id 0 (belum bisa dibeli sampai R10.4) | GDD 18.4 |
| K-45 | Mujair dan Nila juga bisa di kolam | GDD 6.4 |
| K-46 | Basis ukuran ikan: 40 / 40 / 15 / 5 (S / M / L / Jumbo). Modifier Ikan Besar tetap di atasnya | GDD 6.4 |
| K-47 | Legenda: bobot L = 0,5. Peluang 0,5% per lemparan | GDD 6.5 |
| K-48 | Koin awal 100, Bunga awal 10. Hadiah Album ladang dan sungai 300 Koin | GDD 4.1 |
| K-49 | Hujan tidak menggandakan waktu tunggu (`BITE_RAIN_MULT` dihapus). Tidak ada batas waktu gigitan | GDD 6 |
| K-50 | Dinding Spesial = warna ke-13 (dibuka Title) | GDD 8 |
| K-51 | Dialog side quest memakai id penuh `side_*` (bug, bukan desain) | Quest 03 bab 6.3 |
| K-52 | Diganti K-59 | — |
| K-53 | Garap: sorot dan tanam di sel yang sama. Ketuk 1 = sorot, ketuk 2 = tanam. Keluar mode menghapus outline. Toast di bawah HUD Koin/Bunga (padding 12 px) dan di bawah bubble. Kartu pemain: pill "Lv n", slot buff kosong disembunyikan. "!" di semua pemberi. Bang Jali: sebelum S3 "Terbuka di Level {n}", sesudah "Jual / Beli". Joran di tab Alat | GUI 4, 6; Quest 03 |
| K-54 | Tutorial: setelah panen pertama, 5 Garap lagi, tanam ulang 6 bibit Kangkung gratis, tunggu semua panen, lalu Pak Udin. Mancing: tangkapan 1–2 hanya bubble "Coba lagi"; ke-3 cutscene "Kamu jago juga mancingnya, sini ikannya aku beli.", lalu jual. Umpan hadiah cukup 3 lemparan. XP tutorial diatur agar akhir tepat Lv 2 | GDD 16.2 |
| K-55 | Pancing dan umpan: tombol "Pakai" di Tas, badge "Dipakai", chip HUD. Umpan habis → pindah otomatis + toast. `equippedRod` dan `equippedBait` di PlayerData. Tarik memakai slot Aksi yang sama dengan Pancing. Mengganti "tanpa pilih umpan" (D#42, D#49) | GDD 6.3, GUI 6.11–6.12 |
| K-56 | Pool Harian/Mingguan: tiap templat punya syarat fitur dan level. Templat tidak eligible tidak dipilih. Di bawah 3 eligible → tampil kurang. "Bantu lahan" keluar dari pool → Season 500 Koin. Quest yang sistemnya belum ada diblok. Tiap langkah punya baris pemain. Pohon Skill: tombol Beli selalu terlihat. Quest Log tab Main · Side · Harian · Pesanan, tracker maks 3 | GDD 14.1, GUI 6.8 |
| K-57 | Tombol Event hanya saat event aktif. Pasar Malam tempat di dunia. Pak Kumis NPC, jual lewat bubble. Lempar Gelang: bar bergerak, zona 60/30/10%, 3 lemparan per malam (R3.8) | GDD 13.2, 13.4 |
| K-58 | Season "Bantu 20 lahan": 500 Koin, tanpa Bunga, hanya saat Bantu terbuka. Belum dibangun (K-78) | GDD 19 |
| K-59 | Album dekor hanya menghitung entri yang sudah dibangun, jadi 100% bisa tercapai. Isi 80 piece = R4.8. Mengganti K-52 | GDD 11 |
| K-60 | Order mingguan: 4 jenis (`Orders.WEEKLY_TYPES`), jumlah ×3, hadiah ×3, XP ×0,5 | GDD 14.7 |
| K-61 | Pemilih warna dinding: R3.9 (12 warna muted + Dinding Spesial) | GDD 8.3 |
| K-62 | Gembor Emas: kosmetik di tab Alat (tint emas), statistik sama. Quest side_prima memberi item ini | GDD 5.5, Asset Bible 12 |
| K-63 | "Jual Semua" yang terpotong hilang bersama E2. Jual pindah ke bubble lapak Pak Kumis | GDD 10.2 |
| K-64 | Akses DEV: `DevService.IsAllowed` = Studio ATAU UserId ada di `Config/DevAccess.UserIds`. `LIVE_ENABLED = true` sekarang. Harus `false` sebelum rilis (R10.5, G3) (cek) | GDD 29 |
| K-65 | Studio: profil gagal dimuat dibuat di memori dengan `studioMock = true`, tidak pernah disimpan. Di server live tetap kick | GDD 29 |
| K-66 | Bubu dijual di Pak Udin, harga Koin saja: Bambu 400, Kayu 1.500, Besi 4.000. Bahan ditunda. Pasang memakai bubu pertama yang dimiliki | GDD 6.6, R2.1b |
| K-67 | Bubu Besi: panen mengambil ikan merata dari semua ikan U dan R. Aturan "5% 1 Late" dihapus | GDD 6.6 |
| K-68 | Bahan Bubu ditunda (K-66). Harga Bubu hanya Koin | GDD 6.6 |
| K-69 | Toast quest mulai: `Quest baru: <judul>`, menggantikan "Misi baru". Teks di Locale belum diganti (cek) | Locale `quest.new`, Quest 03 bab 9 |
| K-70 | DITUTUP. Penyebab miss klik di Studio tidak terbukti. Jalur DEV `!masuk` dibuat sebagai gantinya (R10.5) | — |
| K-71 | Tanam cepat (6 tanam pertama save baru, 20 dtk): ditahan sampai siram pertama. Siram memulai timer 20 dtk dikurangi 15%. Pill "Siram" tanpa hitung mundur saat ditahan | GDD 16.2 |
| K-72 | Seed-out: toast Ok dismissible "Bibit habis". Hilang saat Ok atau setelah beli bibit. Tanpa tombol beli. Default Claude, belum ditinjau owner (cek) | GUI 4.2 |
| K-73 | Bantu Tetangga disembunyikan: `Config/Features.BANTU_ENABLED = false`. Tanpa tombol Warga atau Bantu. Server tolak `SocialBantu`. S6 dan side_tetangga `blocked`. Slot Bantu di Agenda → Tanam 5 (150 Koin, 25 XP). Surat 6/13/20/29 dibayar langsung. Kebun Warga DIBATALKAN. Menggantikan K-17 | GDD 12.2, 14.5, Prinsip 16 |
| K-74 | Surat #1 dibaca = tap baris Surat di tracker (event `surat_read`). "Lihat Gerobak Kaget" = panel Acara tab Gerobak. Pesanan dibuka fitur `agenda`. Starter chain tidak ada di `src/` | GDD 14.7, Quest 03 bab 5 |
| K-75 | Tombol Warga selama Bantu mati: tampil hanya saat 2 pemain atau lebih di server | GUI 6 |
| K-76 | Tetangga Baik tidak tampil dan tidak bisa dibeli selama Bantu mati. 15 skill yang bisa dibeli = 75 SP + 225.000 Koin | GDD 4.5 |
| K-77 | Surat 6/13/20/29 selama Bantu mati: teks alt `surat.<n>.alt` (tanpa kata Bantu). Flag hidup: teks asli | Quest 03 bab 8 |
| K-78 | Season "Bantu 20 lahan" belum dibangun. Aktif hanya saat `BANTU_ENABLED = true` dan kartu dibuat (RP2.S) | GDD 19 |
| K-79 | Kerja Bakti dipicu hujan Deres/Petir yang berakhir. Prompt pungut mengikuti gerbang Gerobak (lihat K-81 untuk level) | GDD 13.4 |
| K-80 | Agenda: 3 tugas di Lv 1–3, 4 di Lv 4–5, 5 di Lv 6+. Bantu menambah satu saat flag hidup | GDD 14.5, GUI 6.9 |
| K-81 | side_kerjabakti `unlockLevel` 2 (sama dengan gerbang Gerobak). Mengganti "Lv 1" di K-79 | GDD 13.4, Quest 03 |
| K-82 | Solo tanpa konten sosial: diterima. Sosial kembali bersama `BANTU_ENABLED` | — |
| K-83 | Toast hadiah surat 6/13/20/29 selalu tampil (teks alt + hadiah). Pembayaran tidak ditunda. Mengganti "tanpa toast" di K-73 | HudController Notify |

### 1.2 Quest, FTUE, Mancing, Kolam, Gerobak

| K | Aturan final | Berlaku di |
|---|--------------|------------|
| K-84 | Digantikan K-105 | — |
| K-85 | Langkah "3 ikan": toast tersemat `n/3`. Hilang saat langkah selesai atau tutorial berakhir. Toast "Coba lagi" dihapus | GDD 16, Quest 03 |
| K-86 | Sungai dan empang wajib umpan: server tolak lemparan tanpa umpan. Tombol mati, chip "Umpan habis, beli di Kak Fajar". Kolam tetap 6–12 dtk tanpa umpan. Hadiah tutorial Cacing ×5 (K-90) | GDD 6.1, 16 |
| K-87 | Pak Kumis: teks sapaan dan jual 1 / Jual Semua di bubble. Pedagang rotasi lain (nek_esih, bang_dodo, mpok_riah, kang_asep, yu_tum) memakai teks sama. Portret Pak Kumis belum ada (K-91) | GDD 13.2 |
| K-88 | Tombol Ok toast = `UiKit.button`, tinggi `TOUCH` 32 px (menggantikan 44 px di GUI 4.2) | GUI 3.4, 4.2 |
| K-89 | Naik level: toast "Naik ke Level n!", lalu "Terbuka: {nama}" satu per buka kunci. Satu chip sekaligus. Durasi 1,8–5 dtk sesuai panjang. Toast biasa tetap 1,8 dtk | GUI 4.2 |
| K-90 | Hadiah tutorial langkah 11 = Cacing ×5 (sesuai K-21). Pelet bukan umpan tutorial | GDD 16.2, `TutorialService.FAJAR_BAIT` |
| K-91 | Potret Pak Kumis tetap kosong sampai owner memberi gambar. Tidak dipakai potret NPC lain (R4.5) | Asset Bible 04 |
| K-92 | Tracker tetap tampil saat bicara dengan NPC (`QuestUI` di `KEEP_VISIBLE`) | GUI 4.5, Quest 03 bab 9 |
| K-93 | Turn-in: Main dan Side dengan pemberi NPC masuk status "Siap diserahkan" saat semua langkah selesai. Hadiah dibayar saat bicara (`dlg.<prefix>.done`). Quest auto (MQ12) dan tanpa pemberi (Surat) selesai langsung | Quest 03 bab 9, GDD 14.1 |
| K-94 | Track maks 3 (`QuestService.TRACK_MAX`). Main selalu masuk tracker dan menggeser Side. Side, Harian, Mingguan lewat tombol Track, kecuali yang baru ditawarkan atau diambil bila ada slot. Lepas di baris mana pun | GUI 6.8 |
| K-95 | S2 Surat: tombol Baca di baris Surat tracker dan di baris S2 (bukan panah dunia). M6 s1: "Pasang Tungku di lahanmu lewat panel Dapur" | Quest 03 bab 5 |
| K-96 | Baris "Tidak ada Kerja Bakti sekarang" dihapus. Bagian Kerja Bakti di Acara hanya tampil saat aktif | GUI 6.4 |
| K-97 | Lv 5 Kanal Barat: baris level-up menyebut Kak Fajar. S5 ditawarkan Kak Fajar dan masuk tracker dengan panah | Quest 03 bab 9 |
| K-100 | `QuestTurnIn` ditolak bila quest belum siap diserahkan, atau pemain lebih dari 16 stud dari pemberi (`Npcs.TALK_DISTANCE`). Toast "Dekati <pemberi> dulu" | GDD 14.1 |
| K-101 | Tungku (Inti Dapur Tier 1) dicraft di Meja Crafting: 10 Kayu + 8 Batu + 5 Tanah Liat, Lv 6, sekali per craft. Tier 1 dipasang dari tas. Tier 2 dan 3 tetap pakai bahan | GDD 9, `Config/Mining` |
| K-102 | Dapur dibuka dari tombol Aksi, bukan dock. Masak dalam 12 stud dari Tungku sendiri. Pasang Tungku saat Tier 1 belum berdiri dan Tungku ada di tas. Warung dan upgrade di panel Dapur | GDD 9, GUI 4.7 |
| K-103 | M6 empat langkah dengan panah: craft_tungku (ke Meja Crafting), dapur_built (ke `lahan` sendiri), cook (ke Tungku), eat (ke Tungku). Target `lahan` dibaca dari atribut `PlotName` | Quest 03 M6 |
| K-104 | Dock dan Kolam: DICABUT sebagian oleh GUI §0 (dock 5 tombol, Kolam ada di dock). Satu slot Aksi: terdekat menang. Jarak sama (≤ 1,5 stud): objek quest yang dilacak menang. Prioritas: 1 Pancing, 2 Pukul, 3 Bubu, 4 Kelola, 5 Kolam, 6 Masak / Pasang Tungku, 7 Lihat Gerobak | GUI 4.7, 4.9 |
| K-105 | Jual Pertama: layar hitam, pemain dipindah 4,5 stud di depan Pak Udin, fade masuk di shot bicara dekat (`NpcCamera.Shot` BACK 2,4, SIDE 2,4, RISE 1,7, FOV 34). Tanpa jalan masuk frame. Menggantikan K-84 | GDD 16.4 |
| K-106 | NPC menghadap pemain saat bicara selama 0,35 dtk, lalu kembali. Server memutar rotasi saja, jadi semua pemain melihat. Respawn atau keluar pemain mengembalikan seketika | GUI 4.3 |
| K-107 | Kamera kembali ke karakter yang sekarang (`NpcCamera.ReturnToPlayer()`, Custom, FOV 70). Tanpa snapshot | GDD 16.4 |
| K-108 | Pelampung mendarat di permukaan air: sinar dari 30 stud di atas spot. Bila tak ada air, atribut `WaterY`. Server membuat model, klien menganimasikan | GDD 6.2 |
| K-109 | Tombol Quest di dock memakai ikon gulungan. Bintang tetap untuk Hadiah di kolom kanan | GUI 6.8 |
| K-110 | Melacak = panah arah saja, tanpa label. NPC target diberi "!" emas (`TrackBang`). Lepas menghapus semuanya. Jalur tanah: lihat K-138 | GUI 6.8 |
| K-111 | Tracker: server sekali per save (`quests.trackInit`) melacak quest Main dan Side yang sedang jalan. Klien selalu menampilkan quest Main aktif | GUI 6.8 |
| K-112 | Tombol Quest di kartu pemain dihapus. Pintu Quest Log: tombol dock Quest dan tap tracker | GUI 4.5 |
| K-113 | "Tunjukkan" diganti "Cari": tutup log, munculkan "!" emas di atas target (naik-turun 3 kali, pudar 0,5 dtk). Tracker tidak berubah | GUI 6.8 |
| K-118 | Gerobak Kaget: gerobak placeholder di plaza (`GerobakCart`). Aksi "Lihat Gerobak" dalam 10 stud, prioritas 7. M1 langkah 3 selesai dari gerobak atau tab Acara. Art R4.10 menggantikan | GDD 13.1, Quest M1 |
| K-119 | Peti Bunga tetap klaim di panel Hadiah. Peti dunia + gali 20 dtk tidak dibangun. Tinjau ulang setelah tes end-to-end pertama (cek) | GDD 15.3 |

### 1.3 Kerja Bakti, GUI, Kolam, Hadiah UI

| K | Aturan final | Berlaku di |
|---|--------------|------------|
| K-114 | Kartu pemain tetap kiri bawah (menggantikan "kiri atas" di K-34 dan K-111). Tracker di atas kartu, lebar 200 px, maks 3 baris + "+N lagi". Posisi tracker sekarang: K-140 | GUI 4.8 |
| K-115 | Pintu kolam: tombol Kolam di dock (GUI §0). Tombol Aksi Kolam dekat kolam sendiri tetap. Panel Kolam berisi "Bangun Kolam" di baris atas. Ubin Kolam di ≡ dicabut (lihat Kontradiksi) | GUI 4.9, §0 |
| K-116 | Satu tempat tombol Aksi: `UiKit.placeAksi`, 84×84 px, posisi di GUI §0 (pusat 0,80 / 0,67). Berlaku untuk Pancing, Tarik, Bubu, Pukul, Kelola, Kolam, Masak / Pasang Tungku. Kolom ≡ terbuka bisa menumpuk di landscape (cek) | GUI 4.9 |
| K-117 | Kerja Bakti: 16 sampah per pemain (`Repeat.KERJA.PIECES_EACH`). Digambar klien (`KerjaBaktiController`, folder `KBLitter`). Sebaran r 44 dari pusat toko, jarak min 7 stud antar sampah, 6 stud dari batang pohon. Pungut lewat `KBPick` (server cek). Hadiah per poin, maks 20 poin, maks 4 event per hari, dan bonus 100% tidak berubah | GDD 13.4 |
| K-120 | Kartu bibit (di atas petak): 8 per halaman (2×4), chevron ‹ ›. Bibit dimiliki dulu, x0 redup dan terakhir | GUI 4.10 |
| K-121 | "+N XP" dari bar XP kartu pemain, geser 0,35 dtk, kilat 0,5 dtk. Pengaturan `settings.reduceMotion` "Kurangi gerak" (default off) mematikan geser, naik, dan kilat | GUI 4.11 |
| K-122 | Gambar item: `UiKit.itemPicture` memakai THUMBS, lalu ikon kategori, model 3D, huruf pertama. Token panen dan koin pakai ikon. Item tanpa gambar: lihat `04_Asset_Bible` | GUI 4.12 |
| K-123 | Hadiah dibagi 4 tab: Login Harian (7 kartu, satu Klaim), Peti Main (hitung mundur, satu Buka), Musim, Koleksi. Jumlah peti = 5 (catatan "4" dicabut) | GUI 6.1, GDD 15.2 |
| K-124 | Peta target HUD (GUI 4.0): dock, 1 slot Aksi, ≡ dengan ubin, info pasif di kiri. Angka dan peta terbaru: GUI §0 | GUI 4.0 |
| K-125 | ≡ terbuka jadi kisi (`UiKit.menuItem` → Items, `UIGridLayout`). Landscape 5 kolom, portrait 3 kolom + gulir. Ubin 50 px. Jumlah ubin: lihat GUI §0 (8 ubin, bukan 9) | GUI 4.0, §0 |
| K-126 | Bug: `AksiSlot` dipanggil dengan `WaitForChild` dari parent salah, jadi tidak pernah jalan. Diperbaiki (`script:WaitForChild`) | kode |
| K-127 | Kait uji Studio (`TestHookService`, `TestHookController`), hanya di Studio: `skipTutorial`, `grant`, `open:<layar>`. `open` belum bisa tap tombol GUI (BLOCKED, lihat Roadmap) | dev |
| K-128 | Siklus cuaca: Terik 3–5 menit (sebelumnya 8–15). Hujan 3 menit. Peluang Gerimis 55% / Deres 30% / Petir 15% | `Config/Weather` |
| K-129 | Hujan terlihat: partikel 0,35 stud biru pucat. Kotak 40 stud di 18 stud di atas kamera. Laju 80 / 120 / 150. Kurangi gerak: laju × 0,4 | `Config/Weather` |
| K-130 | Kait cuaca: `weather:rain`, `weather:clear` (Studio). DEV chat `!rain` dan `!clear` | dev |
| K-131 | DIBATALKAN oleh K-132 | — |
| K-132 | Tetes jatuh ke bawah (garis tegak): `VelocityPerpendicular`, ukuran 0,5, transparansi 0,05 | `WorldController` |
| K-133 | Percikan: cakram datar 30×30 studs di tanah di bawah kamera. Laju 12% (K-135: 25%) | `WorldController` |
| K-134 | Genangan (`PuddleService`): muncul saat hujan berhenti, maks 12, radius 150 stud dari pusat kota. Hanya rumput, tanah, mud, datar. Umur 3 menit (fade 3 dtk). Hujan baru menghapus semua | server |
| K-135 | Garis hujan `FacingCameraWorldUp` (tegak dari semua sudut). Percikan 25% dengan cincin riak. Genangan pakai `ReplicatedStorage/Assets/Puddle` bila ada, placeholder bila tidak | `WorldController` |
| K-136 | DITOLAK: asset Rain System Creator Store tidak dipakai | — |
| K-137 | Hujan tidak tembus atap: di bawah atap, hujan dan percikan pudar ke 0 (raycast ke atas 80 stud). Pohon dan batu di `Map.Nature` dikurangi ±27% (permanen, owner setuju) | `Map.Nature` |
| K-138 | Tracking = jalur tanah: chevron emas di `Workspace.QuestPath`, rute PathfindingService, tersembunyi dalam 9 stud dari target. Panah layar dan panah tepi dihapus | GUI 6.8 |
| K-139 | Satu jalur tanah untuk tutorial dan quest: `QuestController.SetGuideTarget`. `GuideTrail` dihapus | — |
| K-140 | Tracker quest di pojok kiri atas, kotak merah di atas kartu Kebun: x 1,5% lebar layar, y 27% tinggi layar. Tidak mengikuti kartu. Tinggi min(200 px, 25% layar). Menggantikan posisi di K-114 untuk tracker | GUI 05 §0 |
| K-141 | Hujan jarang: siklus terik 20–25 mnt (acak), hujan 3 mnt, sekitar 12% waktu main (sebelumnya sekitar 40%). Tidak pernah hujan 2x berturut. Angka pasti di R9.1. Menggantikan K-128 untuk siklus | GDD 3.3 |
| K-142 | Siram wajib, tanpa mati: tanaman yang belum disiram berhenti tumbuh sampai disiram. Tidak pernah layu atau mati. Menggantikan prinsip "siram itu bonus" (GDD 1 no. 3) | GDD 1, 3.3, 5.1 |
| K-143 | Tanaman dipangkas ke 12: Early Kangkung, Bayam, Tomat, Ubi Jalar. Mid Sawi, Jagung, Singkong, Cabai. Late Padi (Lv 14), Labu Siam (Lv 23), Bawang Merah (Lv 30), Kopi (Lv 35). Semua waktu tumbuh maks 1 jam, harga jual ikut menyesuaikan. Dibuang: Tebu, Jahe, Melati, Teh, Mangga, Durian, Stroberi, Pisang. Resep yang memakai bahan dibuang ditunda (K-02 belum diubah) | GDD 5.3, 9.2 |
| K-144 | Peluang Kualitas: Bagus maks 20%. Bonus Mata Kualitas, Buff Tani, Orang-orangan Sawah tetap, dalam batas itu. (Batas Prima 7% di versi ini diganti K-153) | GDD 5.4 |
| K-145 | Pepes dihapus dari resep (Daun Pisang tidak ada lagi). Resep lain yang memakai bahan yang dibuang ditunda | GDD 9.2 |
| K-146 | Sumber Koin tetap: jual hasil tani dan ternak saja. Tidak ada sumber Koin baru (warung, quest, event) | GDD 17 |
| K-147 | Resep dihapus (bahan utama pohon atau buah yang dibuang): Jus Jagung, Es Tebu, Selai Stroberi, Kue Pisang, Es Krim Durian, Durian Goreng, Teh Melati, Salad Buah. Pepes (K-145) juga dihapus. Sisa 15 resep | GDD 9.2 |
| K-148 | Bahan dibuang tanpa pengganti: Jahe di Sup Ubi, Tebu di Kopi Tubruk dan Kopi Susu Gula Aren. Jahe di Gulai Telur dan Ikan Late Bakar diganti Bawang Merah. Ikan Late Bakar tetap tier 3. Syarat unlock bahan Jahe, Tebu, Melati, Durian, dibuang bersama tanamannya (menggantikan K-02 untuk bahan itu) | GDD 4.4, 9.2 |
| K-149 | Gulai Telur pindah dari tier 2 (Lv 15) ke tier 3 (Lv 35), karena bahan barunya Bawang Merah baru terbuka Lv 30. Resep tidak terbuka sebelum bahannya | GDD 9.2 |
| K-150 | Harga dan bibit 12 tanaman dihitung dari rate per jam, (jual − bibit) ÷ waktu tumbuh. Target: Early 200–250, Mid 180–220, Late 160–190. Tanaman cepat sedikit lebih untung per jam, selisihnya kecil. Bibit = 30% jual. Angka: Kangkung 16/5, Bayam 27/8, Tomat 36/12, Ubi Jalar 38/12, Sawi 95/28, Jagung 130/39, Singkong 119/36, Cabai 143/43, Padi 188/56 (45 mnt), Labu Siam 167/50 (40 mnt), Bawang Merah 187/56 (45 mnt) | GDD 5.3 |
| K-151 | Kopi: 1 jam, jual 250, bibit 75 (rate 175). Tanaman Late paling mahal, tetap Lv 35 | GDD 5.3 |
| K-152 | XP tanaman Late mengikuti rasio harga lama (sekitar 0,34–0,35 dari jual): Padi 66, Labu Siam 58, Bawang Merah 65, Kopi 85 | GDD 5.3 |
| K-153 | Kualitas: peluang dasar Tepat waktu + Basah 77/18/5, Telat + Basah 87/10/3 (Biasa/Bagus/Prima). Batas akhir Bagus 30%, Prima 10%. Prima naik dari 5% ke 10% hanya lewat skill tree atau alat siram. Menggantikan K-144 (batas Bagus 20%, Prima 7%) | GDD 5.4 |
| K-154 | Siram wajib (K-142) berarti semua panen Basah. Baris "tidak Basah" dihapus dari tabel Kualitas. Baris Telat memakai angka 87/10/3 | GDD 5.4 |
| K-155 | Buff Tani menaikkan batas sementara selama buff aktif: Bagus maks 40%, Prima maks 15%. Di luar buff batas Bagus 30%, Prima 10% | GDD 5.4, 9.4 |
| K-156 | Alat Siram = Gembor Seng (2.000 + 10 Kayu, siram 2 petak, lini Gembor di 17.5). 1 tingkat, memberi Prima +2,5%. Dengan Mata Kualitas Lv 5 dan dasar 5%, Prima mencapai 10%. Alat ini satu-satunya sumber Prima di atas 7,5% selain Buff Tani | GDD 5.4, 17.5 |
| K-158 | Skill tree dicek ulang: 15 skill, 5 cabang, harga 1.000–5.000 per level tetap (K-12). Tidak ada skill yang diubah atau ditambah. Mata Kualitas dan Rasa Prima tetap. Tangan Hijau dan Bibit Hemat tetap meski tanaman maks 1 jam. Tetangga Baik tetap disembunyikan (K-76) | GDD 4.5 |
| K-159 | Slot Aksi hingga 3 tombol (owner 2026-11-28, gaya ML): slot 1 = objek terdekat atau quest yang dilacak (84 px, posisi lama), slot 2 dan 3 = 64 px, melengkung ke kanan atas dan kiri bawah. Menggantikan "satu slot" di K-104 dan K-116 | GUI 0, 4.7, 4.9 |
| K-157 | Orang-orangan Sawah tetap: Bagus +3% dalam radius 5 petak. Kode belum punya bonus ini, menunggu izin edit kode | GDD 5.4, 8.4 |
| K-160 | Saung Kakek: duduk = ProximityPrompt "Duduk" dengan tahan 5 dtk, di saung yang dipasang pemiliknya. Buff Istirahat Sejenak (+5% XP, 10 menit) hanya untuk pemilik. Pengunjung boleh duduk tanpa buff. Buff memakai slot buff yang sama (1 aktif, ganti yang lama). Default Claude, belum ditinjau owner | GDD 14.6, 9.4 |
| K-163 | Buff Istirahat Sejenak (Saung) punya slot sendiri (`data.buffSaung`), tidak lagi berbagi slot dengan buff Olahan. Ikon HUD sendiri (`Buff_istirahat_*`), kosong disembunyikan. Aturan umum: buff dengan efek sama saling mengganti, efek berbeda boleh aktif bersama. Keputusan owner 2026-11-29. Mengganti bagian "slot yang sama" di K-160. Buff Olahan tetap 1 aktif (GDD 9.4), tidak ikut aturan bertumpuk; hanya Istirahat yang punya slot sendiri. Dijawab owner 2026-11-29 | GDD 9.4, 14.6, K-160 |
| K-164 | Panah HUD untuk quest (R5.8e): sorot kuning, sekali per langkah pertama, sesuai aturan tutorial. Keputusan owner 2026-11-29. Belum dibangun | GUI 4.6, CLAUDE.md |
| K-175 | GUI v2 (owner 2026-11-29): gaya cozy bambu (`docs/references/gui_v2/cozy/`) dipasang di kerangka layout The Forge (`gui_v2/forge/`). Panel terang krem di atas scrim gelap, header satu baris + X blok, tab berwarna, daftar kiri + detail kanan, nav bawah di semua menu: Tas · Koleksi · Quest · Hadiah · Toko · Atur. HUD: posisi GUI §0 tetap, hanya ganti kulit. Layar baru ikut dibuat: Profil, Prestasi, editor HUD Layout. Aset digenerate dengan ForgeGUI sampai kredit habis; sisanya fallback flat. Plan: `docs/dev/UIKit_v2_Plan.md` | GUI 0, 2, 3, 5, 7 |
| K-174 | Lempar Gelang (R3.8, keputusan owner lewat grilling 2026-11-30): bar di panel Acara tab Pasar Malam, bolak-balik, siklus 0,8 dtk (USULAN). Zona kiri ke kanan Koin 0–0,6 | Bahan 0,6–0,9 | Bunga 0,9–1, tanpa meleset. Tap atau Spasi berhenti, tanpa batas waktu, bar reset setelah 0,5 dtk. Server menghitung zona dari posisi berhenti, dan nilai hadiah tetap. Lingkaran placeholder 0,5 dtk. Model dan animasi menunggu aset | GDD 13.2, GUI 9.6, K-57 |
| K-173 | Gembor Emas (RP2.G, K-62): kosmetik, tanpa stat. Didapat dari side_prima lewat `reward.skin` dan tampil sebagai baris di tab Alat. Pemain yang sudah lulus side_prima sebelum perubahan ini tidak dapat otomatis. Tint emas pada alat dipegang menunggu R4.9 | K-15, K-62 |
| K-181 | Ikan tangkapan tampil 3D (owner 2026-11-30): saat dapat ikan, model ikan melompat dari pelampung ke pemain lalu mengecil dan hilang, ukuran ikut S/M/L/Jumbo. Model di `ReplicatedStorage.FishModels.<fishId>`; ikan tanpa model sementara memakai `wader_cakul`; tanpa folder itu efek tidak jalan. Server mengirim event `FishCatch` (fishId, sizeId, spot). Ikon terbang ke tas tetap | Asset Bible 4.4, 5.3 |
| K-180 | Model tanaman dan ikan 3D (owner 2026-11-30): gaya sama dengan NPC (Pixar halus, tanpa gambar acuan). Tripo tidak bisa di bawah 500 segitiga, jadi anggaran tanaman = maks 500 per tahap (mengganti 300 dan 800 di Asset Bible 2) dan ikan = maks 500 (mengganti 400). Dicoba dulu; dinaikkan bila hasil kasar | Asset Bible 2, 4.2, 4.4 |
| K-179 | Tinggi NPC dinaikkan 25 persen (owner 2026-11-30): rig tersimpan 6 stud, `NpcService` menskalakan tiap klon dengan `Config/Npcs.HEIGHT_SCALE` = 1,25, jadi 7,5 stud. Satu konstanta; `y` eksplisit Pak Udin dikoreksi otomatis supaya telapak tetap di papan; salinan Kak Fajar tutorial ikut diskalakan. Putar badan NPC ke pemain (K-106) diperbaiki bersamaan: perintah ulang dari pemain yang sama kini memutar lagi, salinan tutorial diputar di klien | Asset Bible 2, Plan_NPC_3D, K-106 |
| K-178 | NPC 3D (owner 2026-11-30): anggaran segitiga NPC = maks 7.000 setelah Auto Setup (mengganti 4.000 di Asset Bible dan 10.000 di catatan Pak Udin). Tripo dipakai tiga tugas paralel. Pengunjung Warung tidak dibuat sendiri: dipilih acak dari rig NPC yang ada. Gambar NPC dibuat owner di Meta AI | Asset Bible 2, Plan_NPC_3D |
| K-177 | GUI v2 lanjutan (owner 2026-11-29): hanya tombol X menutup panel (ketuk area gelap tidak); aksen terakota 10 % saja (60/30/10), kertas HUD lebih hangat; papan per fitur (rotan, gulungan, festival, air), tab bendera untuk Acara, tab teks, keranjang di toko NPC, animasi menu ≡ dan tracker quest, HUD atas sejajar bar Roblox, deskripsi Regular dan hanya judul tebal. Pilihan Claude: ketuk luar BedMenu tetap menutup karena tanpa X | GUI 5.2, K-175, K-176 |
| K-176 | Shell v2 dipersempit ke 75 % lebar (maks 800). Pindah layar lewat nav tidak lagi tutup lalu slide ulang: panel baru langsung di tempat dengan pop kecil. Umpan sentuh (menyusut) di semua tombol v2, sel terpilih lebih jelas, kartu Hadiah digambar kode. Dari feedback owner pada U4 Hadiah/Tas | GUI 5, K-175 |
| K-172 | Pasar Malam (RP1.E2): pedagang malam tampil di slot toko 6 (kosong di ring). Pemain bicara dengannya, bubble menawarkan Jual 1 / Jual Semua (server tetap cek batas 10 per malam). Lapak fisik menunggu aset (R4.10) | GDD 13.2, K-57, K-87 |
| K-171 | Akuarium (R2.7): pilih sampai 8 ikan yang sudah tercatat di Album Sungai, lewat ketuk ikan di tab Koleksi (ketuk lagi = lepas). Data `data.aquarium`. Label "Akuarium n/8" dan "Album %" tampil di dekor milik sendiri (hanya pemilik). Pilihan Claude: tanpa panel baru dan tanpa model ikan (menunggu R4.7). Tombol baru di menu butuh persetujuan owner | GDD 8.6, GUI 4.x |
| K-168 | Mode Bantu (R2.11, `settings.assist`, default mati): kotak tarik +10% (server, FishService) dan ikan 15% lebih lambat (klien, FishingController). Hadiah sama. Angka dari GDD 6.2, tidak ditinjau owner | GDD 6.2, P-11 |
| K-169 | Efek rendah (R2.11, `settings.lowFx`, default mati): hujan tanpa partikel, sama seperti kualitas Rendah. Pilihan Claude: hanya hujan, bukan lampu atau bayangan (sudah diatur Kualitas Gambar) | P-11 |
| K-170 | Getar (R2.11, `settings.haptic`, default nyala): Roblox tidak punya getar untuk layar sentuh, jadi hanya getar gamepad saat tarik berhasil. Getar HP menunggu API Roblox | P-10, P-11 |
| K-167 | Game hanya landscape. `StarterGui.ScreenOrientation` = `LandscapeSensor` (sebelumnya `Sensor`). Layar uji: 844×390 dan 667×375 dan 1920×1080. Portrait tidak diuji dan tidak didukung; kode portrait di `UiKit` dibiarkan dulu, belum dihapus. Keputusan owner 2026-11-30. Setting ini ada di file place Studio, bukan di Rojo | GUI 0, GUI 05 §0, R5.8d |
| K-166 | Meja Crafting: satu meja per pemain, dibuat otomatis di lahan pemain sendiri (bukan satu meja bersama di kampung). Tombol Craft dan panah quest mencari meja di lahan sendiri. Keputusan owner 2026-11-29. Mengubah GDD 8.2 | GDD 8.2, R4.3, R5.8c |
| K-165 | Tombol menu Blueprint diberi label "Cetak" (label "Blueprint" terpotong). Ghost Blueprint: ketuk hanya di satu bagian dekor, cukup untuk sekarang. Keputusan owner 2026-11-29 | GUI, R2.6 |
| K-162 | Blueprint (R2.6): 3 slot gratis, slot tambahan 30 Bunga per slot, maks 3 tambahan (USULAN harga). Kode 6 karakter disimpan di memori server, kedaluwarsa 24 jam, hilang saat server mati. Kirim langsung hanya ke pemain di server yang sama. Nama dari pemain difilter TextService (R10.6) | GDD 8.7, K-39 |
| K-161 | Tabel Bunga ditulis ulang jadi Rutin dan Sekali jalan, sesuai angka di kode (R2.12). Bundel: 10 Bunga per bangunan pulih (Sumur Tua, Saung, Lumbung, Empang). Quest M9 kehilangan 5 Bunga (tidak dobel). Event dan Pencapaian belum ada di kode | GDD 18.2, K-31 |

---

## 2. Keputusan lama yang final

| Asal | Keputusan final |
|------|-----------------|
| D#1, D#24 | 32 spot Sungai Lahan (Early, Lv 1). Kanal Barat Lv 5 (Mid + Belut Emas). Kanal Timur Lv 10 (Late + Legenda) |
| D#2, D#3 | Mini-game tarik: `FILL_GAIN 0.28`, `FILL_DRAIN 0.06`, `ZONE_SPEED 0.9`, `ZONE_SPEED_LEFT 0.55`. Coachmark tarik tidak dipakai |
| D#8, D#49 | Tracker: tinggi maks min(200 px, 25% layar), maks 3 baris + "+N lainnya" |
| D#11 | XP top-up 115 di langkah `jual_ikan`. (Tutorial akhir sekarang Lv 2, lihat K-54) |
| D#12 | Semua quest menunggu tutorial jual ikan (`t1b_kolam`) selesai |
| D#13, D#30 | Kolam Tanah Lv 4 lewat Kolam Kakek (M3). `Fishing.POND.UNLOCK_LEVEL = 4` |
| D#14 | Hapus petak berbayar: refund 50% (lihat K-09) |
| D#15 | Login Mingguan berulang tiap minggu (Senin 05:00 WIB), 10 Bunga per minggu |
| D#16, D#17 | Peti Bunga = 25 Bunga. Sumber peti: tiap Title, tiap milestone Album, Season F2P hari 30 |
| D#19 | Galeri: pemilik offline = lahan kosong. Tanpa toast, tanpa rumah snapshot |
| D#29 | Semua `DisplayOrder` memakai `UiKit.LAYER` |
| D#31 | Bang Jali tidak digerbang (S3 mulai dari sana). Jual digerbang server. KBPungut digerbang Gerobak |
| D#38 | Lebar kotak tarik dihitung server (`FishService.zoneWidthFor`) |
| D#39 | Skill dibuka di Player Lv 2 (`FeatureGate.LEVEL_GATES`) |
| D#42, D#49 | Tidak ada pilih umpan. Umpan pertama menurut urutan `Fishing.BAITS` (diganti K-55) |
| Roadmap §5 #1 | FTUE berakhir di jual ikan ke Kak Fajar |
| Roadmap §5 #2 | Super dihapus. Kualitas cap Bagus 50%, Prima 20%. Buff Tani +10% absolut ke Bagus |
| Roadmap §10 | Rantai quest v0.3 disetujui (Warung Lv 7, Bubu Lv 8, Hias Lv 5, Bang Jali Lv 3, Kolam Lv 4 lewat Kolam Kakek) |
| Skill Tree Bab 6 | Kapak + Tukang Cepat menumpuk, maks +4 bahan per node (dasar 4 → 8). Kapak Bunga = alternatif Kapak Besi (+1). Buff Tukang / Tebang hanya +1 saat Critical |
| Roadmap playtest 2 | Jual pertama ke Pak Udin lewat bubble "Jual semua" (tanpa GUI Jual). Siram wajib di tutorial |
| Usulan interim | Milestone Album 25 / 50 / 75 / 100%. Split hadiah Agenda (Panen 200 / Pancing 250 / Masak 300 / Bantu 150 / Nambang 400). Feeder per ekor. Warung 1 slot = 1 jenis + tumpukan. Dapur / Warung auto-place 2×2. Firasat bubble ≤ 25 stud. Chat `/e` diblok. Angka P2-6 dan P2-7 tetap berlaku di kode (cek) |

---

## 3. Penyempurnaan (P)

Semua P berprioritas Wajib dan Disarankan dianggap diterima. Prioritas: **Wajib** = sebelum rilis · **Disarankan** = sebelum rilis bila waktu cukup · **Nanti** = Update 1+. Angka gameplay sah hanya bila ada di GDD.

| P | Usulan | Prioritas | Terkait |
|---|--------|-----------|---------|
| P-01 | Hujan = momen bagus: waktu tunggu normal, jendela gigitan 2x (K-01). Badge 🌧 untuk ikan hujan (Gabus, Sidat, Belut Emas) di kartu dan Album. Toast 1× di hujan pertama. Ikon cuaca berdenyut 3 dtk | Wajib | K-01, R1.2 |
| P-02 | Kurva biaya skill naik (= K-12). SP pertama di Lv 2 terpakai | Wajib | K-12, R1.8 |
| P-03 | Babak 2 & 3 (Lv 10–60), lihat bagian 3.1 di bawah | Wajib | R8.1, R8.2 |
| P-04 | Papan Hari Ini: satu panel (tombol HUD tunggal) berisi 5 tugas Agenda, Surat hari ini, 3+1 Order, hari Login, % Album | Wajib | K-34, R2.2, R3.3 |
| P-05 | Kualitas olahan masuk akal (= K-05). Telur dan susu Bagus saat Mood Hujan | Wajib | K-05, R1.3 |
| P-06 | Album 100% bisa dicapai (= K-06, K-07) | Wajib | K-06, K-07, R1.4 |
| P-07 | Main sendiri tetap lengkap: Kebun Warga, dibatalkan (K-73). Title berbasis like tetap, tanpa Bunga (K-28) | Wajib | K-17, K-73, R2.5 |
| P-08 | Ekonomi resep sehat (= K-02, K-03, K-04) | Wajib | K-02, K-03, K-04, R1.1 |
| P-09 | Momen pertama dirayakan (sekali, lalu diam): panen Prima pertama (partikel emas + toast), ikan Jumbo pertama (bingkai emas), Lv 5 / 10 / 20 (banner panjang), bundel pertama pulih (kamera 2 dtk), Legenda pertama (banner + fanfare), Album 25 / 50 / 75 / 100% (tawarkan Bagikan) | Disarankan | R6.6 |
| P-10 | Standar juice: tiap aksi punya animasi + VFX + SFX + umpan balik UI (+ haptic momen besar). Tabel di `04_Asset_Bible` bab 11. Tanpa paket ini aksi dianggap belum selesai di G1 | Wajib | Asset Bible 11, Fase 5–7 |
| P-11 | Aksesibilitas: kualitas dengan bentuk + warna (titik / daun / bintang). Teks ≥ 12 px, kontras ≥ 4,5:1. Setting Efek rendah, Kurangi gerak, volume per grup, Haptic. Semua aksi bisa satu jari | Wajib | R3.7, R2.11 |
| P-12 | Bahasa Inggris: `en.luau` di Update 1. Nama tempat tetap Indonesia | Nanti | R12.3 |
| P-13 | Performa terukur: anggaran aset dari R4.1, uji FPS di HP 4 GB tiap gate. Lahan pemain lain di-stream. "Efek rendah" otomatis bila FPS < 25 selama 10 dtk (toast 1×) | Wajib | R10.3 |
| P-14 | Monetisasi kosmetik: isi Season Premium (topi caping musim, skin joran ukir, skin gembor musim, Perahu Mini lampion, warna dinding musim, bingkai Album musim, jejak kaki daun). Pack Bunga = K-32. Tidak ada penawaran yang muncul sendiri | Disarankan | K-30, K-32 |
| P-15 | Surat Kakek: 30 surat = 30 hari pertama. Tiap surat 2–3 kalimat + 1 tugas kecil. Surat #30 finale ke M21. Notifikasi opt-in opsional | Disarankan | R8.3 |
| P-16 | Sosial ringan: gelembung kosmetik saat memancing dekat, kunjungi lahan teman dari daftar teman, Lambai kontekstual | Nanti | — |
| P-17 | Rumah 2 Lantai: tangga, lantai atas, snap vertikal, kamera dalam ruangan | Nanti | — |
| P-18 | Anti-bingung: tiap langkah quest punya target panah. Baris petunjuk untuk langkah bergantung kondisi. Tanpa quest aktif dan tanpa "!", Papan menyorot 1 tugas Agenda | Wajib | R3.3 |
| P-19 | Analytics funnel: log `TutorialStep` dan `QuestStep` Lv 1–10 | Wajib | R2.10, R11.1 |
| P-20 | Simulasi pace sebelum Babak 2–3 (XP dan Koin per jam per fase) | Wajib | R9.1 |
| P-21 | Endgame Lv 50–60: Set Joglo, Album 100%, 3 Legenda × 4 ukuran, Lomba Hias, Galeri, Season. Papan Kebanggaan pribadi (dekor tanpa stat) | Disarankan | R8.2 |
| P-22 | Aturan dokumen: satu topik satu file. Keputusan hanya di `02_Keputusan`. Riwayat di git. Tiap kode mengubah dokumen terkait di commit yang sama. ID tidak dipakai ulang | Wajib | README |

### 3.1 P-03 Babak 2 & 3: rancangan (diterima)

Babak 1 "Pulang" (Lv 1–10) sudah ada (M1–M9). Babak berikutnya memakai fitur yang sudah ada di GDD. Benang merah: Bundel Kakek dan Surat Kakek. Hadiah ditentukan di R8.1 (XP quest ≤ 25% per rentang level).

**Babak 2 — "Menghidupkan Lahan Kakek" (Lv 10–30)**

| # | Lv | Judul · Pemberi | Isi |
|---|----|-----------------|-----|
| M10 | 12 | Rancangan Kakek · Pak Amran | Blueprint pertama. Pak Amran menemukan sketsa rumah Kakek |
| M11 | 15 | Lumbung Kakek · Nek Ani | Bundel Lumbung. Cerita panen raya kampung zaman dulu |
| MQ11 | 15 | Legenda Pertama · Kak Fajar | Sudah ada |
| M12 | 18 | Malam di Kanal · Kak Fajar | Kanal Timur malam. Firasat dijelaskan lewat dialog |
| M13 | 20 | Saung Kakek · Mak Sari | Bundel Saung + buff Istirahat Sejenak. Surat tentang tempat istirahat Kakek |
| M14 | 20 | Titip Salam · Nek Ani | Kirim Hadiah ke NPC sekali. Bisa solo |
| M15 | 25 | Akuarium · Kak Fajar | Pajang 1 ikan |
| MQ12 | – | Warga Kampoeng Tedoeh · Mak Sari | Sudah ada (Album 50%) |

**Babak 3 — "Warisan" (Lv 30–60)**

| # | Lv | Judul · Pemberi | Isi |
|---|----|-----------------|-----|
| M16 | 30 | Empang & Dermaga Kakek · Kak Fajar | Bundel Empang (spot pribadi) |
| M17 | 35 | Dapur Lengkap · Mak Sari | Dapur Tier 3. Resep pesta Kakek |
| M18 | 40 | Pesta Panen · Nek Ani | Setor olahan untuk pesta pribadi. Dekor pesta sebagai hadiah |
| M19 | 45 | Durian Kakek · Pak Udin | Tanam dan panen Durian (Late 8 jam). Tidak menahan Main lain |
| M20 | 50 | Rumah Joglo · Pak Amran | Set Joglo lengkap |
| M21 | 60 | Surat Terakhir · Mak Sari | Surat #30, cutscene lahan dari atas, Title. Penutup cerita rilis |

Di Quest Log, Main berikutnya tampil `???` sampai levelnya tercapai.

---

## 4. Kontradiksi yang sudah diselesaikan

Setiap baris: yang kalah → yang menang. Baris lama di dokumen lain sudah diperbaiki.

1. K-17 (Kebun Warga) → K-73 menang. Kebun Warga dibatalkan.
2. K-34 dan K-111 (kartu pemain kiri atas) → K-114 menang: kartu tetap kiri bawah.
3. K-52 (album 33 entri) → K-59 menang: entri yang sudah dibangun.
4. K-84 (kamera lebar Jual Pertama) → K-105 menang.
5. K-104 dan K-115 (dock 4 tombol, ubin Kolam di ≡) → GUI §0 menang: dock 5 tombol, Kolam di dock, ≡ 8 ubin.
6. K-125 (sembilan ubin ≡) → GUI §0 menang: 8 ubin.
7. K-131 (garis horizontal) → K-132 menang. K-131 dibatalkan.
8. K-79 ("Lv 1") → K-81 menang: Lv 2.
9. K-73 (surat tanpa toast) → K-83 menang: toast selalu tampil.
10. K-16 default (a) → final (b).
11. K-22 default (a) dan (b) → final (a) untuk rilis. Prop Spot 4 di Update 1.
12. K-110 (jalur tanah "nanti") → K-138 menang: jalur tanah sudah dibangun.
13. K-114 (tracker di atas kartu) → K-140 menang untuk posisi tracker. Kartu tetap kiri bawah (K-114).
14. K-125 (≡ terbuka menumpuk) dan K-116 → GUI §0 menentukan posisi. Cek tumpang tindih tetap di GUI 4.9.
15. Roadmap R3.1 "kartu pemain kiri atas" → diperbaiki: kartu kiri bawah (K-114).
16. README "K-01…K-83" → diperbaiki: ada sampai K-140.
17. Quest 03 K-11 "digeser −6 menit" dan "tutorial ±4 menit" → versi lama dihapus. Angka pace ada di K-11.
18. GDD 16.2 "158 XP" → K-54: akhir tutorial tepat Lv 2 (230 XP).

## 5. Perlu dicek ulang (cek)

- K-64: `LIVE_ENABLED = true` sekarang, harus `false` sebelum rilis.
- K-69: teks toast `Quest baru` belum di Locale.
- K-72, K-82: keputusan default Claude, belum ditinjau owner.
- K-116: kolom ≡ terbuka bisa menumpuk di landscape.
- K-119: peti dunia dan gali 20 dtk.
