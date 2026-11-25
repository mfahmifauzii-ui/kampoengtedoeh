# KAMPOENG TEDOEH — Roadmap (sinkron GDD v8.4 + Audit K-01…K-83)

> Menggantikan `Roadmap.md`. Rencana kerja, **bukan** dokumen desain: angka ada di `01_GDD`, keputusan di `02_Audit_Perbaikan.md`.
> Ditulis untuk owner yang **tidak menulis kode**: semua pekerjaan dan semua keputusan dilakukan Claude / Claude Code. **Owner hanya playtest dan memberi masukan** (`09_Playtest_Checklist.md`). Tidak ada tugas yang menunggu persetujuan owner.
> ID tugas baru: `R<fase>.<nomor>` (unik, tidak dipakai ulang). ID lama (P2-x, Q-x, B-x, UI-Bx, F-x, ST-x, D-xx) hanya muncul di Bab 2 sebagai riwayat.

---

## Handoff (update setiap selesai tugas; sesi baru mulai dari sini)

- **Tombol tanpa outline hijau dan tanpa kedip (video owner 2026-11-25):** outline hijau = outline seleksi bawaan Roblox setelah tap; sekarang `Selectable = false` di semua GuiButton ScreenGui (UiKit.autoScale). Kedip = tab Log dibangun ulang setiap tap; sekarang bar tab dibangun sekali per panel dan tap hanya membangun ulang isi (QuestController.renderLog). Tab yang "ketinggalan" (teks ganda, bayangan lama di bawah caption) = teks asli tombol masih tampil di bawah overlay Caption; sekarang teks asli disembunyikan dan kecerahannya lewat atribut `WantTT` (UiKit.button). Terverifikasi di Studio Play: tab Harian terpilih bersih, tab lain redup terbaca. Ronde 2 (video 2026-11-25 15:15): outline hijau di tombol Cari/Lepas = flat fallback UiKit.button (garis tepi gelap saat skin belum dimuat), bukan seleksi Roblox; tunggu skin sekarang per frame, bukan 0,2 dtk. Bayangan di tab = garis teks gelap pada caption yang diredupkan; dimatikan. Terverifikasi di Studio: keadaan tab yang sudah tenang bersih. Belum: transisi tab per frame belum bisa diukur (screenshot per panggilan); cek di HP. Ronde 3 (screenshot owner 2026-11-25, dibaca piksel demi piksel): teks tab tidak terpilih dan Kirim nonaktif berwarna krem 55 % di atas plank pucat = hantu. Sekarang teks nonaktif coklat tua solid tanpa garis (UiKit.button, `WantTT` > 0). Teks aktif tetap krem berbingkai. Terverifikasi di Studio: tab Pesanan terpilih, tab lain terbaca jelas. Pita di bagian bawah daftar = baris yang terpotong oleh scroll (perilaku normal). Belum: tombol lain (Atur, Toko, Tas) belum dicek satu per satu.
- **Satu jalur tanah (K-139, DONE-CODE, Play NOT verified):** tutorial memakai `Workspace.QuestPath` lewat `QuestController.SetGuideTarget`; `GuideTrail` dan kodenya dihapus dari GuideController. Selene 75, rojo 0.
- **Tracker di kotak merah (K-140, DONE-CODE, Play dicek di Studio 2026-11-25):** tracker pojok kiri atas di 1,5% / 27% layar (bukan di atas kartu; `TRACKER_GAP` dan `TRACKER_TOP` dihapus). Terlihat di layar dengan quest yang dilacak. Belum: cek 844×390.
- **Posisi terkunci HP landscape (GUI 05 §0, DONE-CODE, Play NOT verified):** Aksi di pusat 0,80/0,67; dock 5 tombol (Garap, Hias, Kolam, Tas, Quest), Kolam pindah dari ≡ (≡ 8 ubin). Tombol "Track" jadi "Lacak". Perbaikan `fitTracker`: AbsolutePosition/Size dibagi KT_Scale sebelum dicampur dengan Position (sebelumnya campur satuan). Tracker tidak muncul: **penyebab ditemukan dan diperbaiki (Studio Play, 2026-11-25):** tap tiap baris ukurannya 1×1 dari induknya dan ikut `UIListLayout` dalam baris AutomaticSize, jadi baris membesar sampai ~183 px dan keluar dari area tracker. Sekarang baris diatur tanpa layout dan tap tinggi tetap (28). Selain itu, jarak tracker ke kartu diukur dari titik asal ScreenGui (probe `Origin`), karena selisih bilah atas. Gap terukur = 64 × KT_Scale (69 px pada skala 1,077, 48 px pada 0,75). Terverifikasi di Studio Play: tiga baris tampil di atas kartu. Belum: screenshot 844×390 (viewport Studio 1347×603). Selene 75, rojo 0.
- **Jalur tanah tracking (K-138, DONE-CODE, Play NOT verified):** panah tracking diganti chevron emas di tanah (`Workspace.QuestPath`), rute PathfindingService, kuning terang dengan kedip halus (fade coklat dihapus, owner 2026-11-24), tersembunyi dalam 9 stud dari target. Detail K-138 (02), GUI 05 6.8b, checklist 09 item 445. Selene 75 (baseline), rojo 0.
- **Hujan v2 (K-135, DONE-CODE; Studio BELUM terukur: kode belum tersinkron ke Studio, sudut dan percikan belum dilihat di gambar):** garis hujan `FacingCameraWorldUp` (sudut tetap tegak), percikan 25% dengan cincin riak dan semburan tetes, genangan pluggable (`ReplicatedStorage/Assets/Puddle`, placeholder bila kosong). Owner: B28 item 7–9.
- **Hujan tegak, percikan, genangan (K-132, K-133, K-134, DONE-CODE; Studio terukur sebagian):** garis tegak (orientasi `VelocityPerpendicular`, ukuran 0,5), percikan 12% dari laju hujan, 12 genangan 3 menit (hook: `weather:puddles`, `weather:puddles_clear`). Terukur: genangan muncul saat hujan berhenti (12), hilang di masa uji (12→0), tidak di air/jalan batu. Belum terukur: sudut garis di tengah layar, percikan dalam gambar. Owner: B28 item 7–9.
- **Garis hujan horizontal (K-131, DIBATALKAN oleh K-132):** tetes mengalir mendatar dari kiri layar. Bentuk di Studio masih tampak tegak; penyebab belum selesai (lihat K-131). Owner: B28 item 7.
- **Hujan terlihat (K-128, K-129, K-130, DONE-CODE; Studio terukur, owner belum cek):** penyebab: siklus Terik 8–15 menit, dan partikel 0,12 studs tidak terbaca. Kini Terik 3–5 menit, partikel 0,35 studs biru pucat, kotak 40 studs di atas kamera, laju 80/120/150, Kurangi gerak ×0,4. DEV: `!cuaca gerimis`, `!rain`, `!clear`. Uji Studio: `weather:rain` dan `weather:clear` (lihat hasil di laporan). Belum diuji: kepekatan lewat chat, transisi tengah, Kurangi gerak. Owner: B28.
- **Kait uji Studio (K-127, DONE-CODE, belum diuji di Play):** `TestHookService` (server) dan `TestHookController` (klien) hanya aktif di Studio. Permintaan lewat atribut `KTTestRequest`: `skipTutorial`, `grant`, `open:<layar>`. **Smoke test (2026-11-24, setelah Studio dibersihkan owner):** `skipTutorial` dan `grant` berfungsi di Play (perbaikan: klien mengirim nama aksi tanpa akhiran `#n`). `open:<layar>` hanya menyiapkan target: `GuiButton:Activate()` tidak ada di build ini dan tap nyata lewat `user_mouse_input` tidak sampai ke tombol GUI. Maka Hadiah, Tas, dan Atur belum bisa dibuka dari uji. Lihat K-127. Tugas B (lima butir) dan C (portrait K-125) BLOCKED sampai ada cara tap GUI yang bekerja.
- **Remap HUD (K-125, DONE-CODE; landscape dan tablet terukur di Studio, portrait BELUM):** sembilan ubin ≡ dalam kisi (5 x 2 landscape, 3 x 2 + gulir portrait). Bug ditemukan dan diperbaiki: AksiSlot tidak pernah jalan sejak K-104 (K-126). Keputusan chest: tetap 5 (owner, final).
- **UI putaran 7, butir 5 (K-124, dokumen saja; sekarang diterapkan oleh K-125):** GUI 05 4.0 berisi peta HUD target (dock 4, 1 Aksi, ≡ dengan 6 ubin, info pasif kiri), hitungan sebelum/sesudah (≡ 10 → 7), dan cek tumpang tindih terhitung untuk landscape 844×390 dan portrait 390×844. Remap belum dikerjakan. Ubin Warga, Buku, Kolam belum punya tempat: pertanyaan ke owner.
- **UI putaran 7, butir 4 (B27.9–12, K-123, DONE-CODE, Play NOT verified):** Hadiah dipecah: tab Login Harian (7 kartu + satu Klaim) dan Peti Main (garis waktu + satu Buka), Musim dan Koleksi tetap. Jumlah peti 5 (keputusan owner: tetap 5; catatan "4" sudah dicabut, K-123). Selene 76→75 setelah perbaikan, rojo 0.
- **UI putaran 7, butir 3 (B27.7–8, K-122, DONE-CODE, Play NOT verified):** Tas dan token terbang memakai gambar item lewat `UiKit.itemPicture` (THUMBS, ikon kategori, model, huruf terakhir). Item tanpa gambar sendiri ada di bagian "Needs asset" di bawah. Selene 75, rojo 0.
- **UI putaran 7, butir 2 (B27.4–6, K-121, DONE-CODE, Play NOT verified):** "+N XP" naik dari bar XP di kartu pemain, geser bar, kilat; pengaturan baru `reduceMotion` "Kurangi gerak" di Atur (default off) mematikan geser, naik, dan kilat. Selene 75, rojo 0.
- **UI putaran 7, butir 1 (B27.1–3, K-120, DONE-CODE, Play NOT verified):** kartu bibit 2 x 4 per halaman dengan chevron ‹ › (`UiKit.TOUCH`), bibit dimiliki dulu, x0 redup terakhir. Sisa butir UI (XP, ikon tas, Hadiah dipisah, dok 05 §4) belum. Selene 75, rojo 0.
- **Putaran 7 owner (B26, 2026-11-24, DONE-CODE, Play NOT verified; cek di 09 B26):** (1) Kerja Bakti K-117: sampah per pemain (16 tiap pemain, server memutuskan jumlah dan posisi lewat `KBPieces`), tersebar di piringan alun-alun (jarak min 7 studs, tidak di batang pohon), digambar klien (`KerjaBaktiController`, placeholder kotak), pungut lewat `KBPick` (server cek id, jarak 16 studs, sekali saja), animasi "plant" yang ada (`FarmFx.pickUp`). Hadiah tidak berubah. (2) Gerobak K-118: gerobak placeholder di alun-alun (`GerobakCart`), tombol Aksi "Lihat Gerobak" (prioritas 7, `UiKit.placeAksi`), M1 langkah 3 menunjuk gerobak dan selesai dari gerobak atau tab Acara. Art R4.10 menggantikan. (3) Peti Bunga tetap klaim di panel Hadiah; peti dunia + gali 20 dtk tidak dibangun (K-119, owner memilih opsi b; tinjau ulang setelah playtest end-to-end pertama). Selene 75 peringatan, rojo 0.
- **Putaran 6 owner (B25, 2026-11-24, DONE-CODE, Play NOT verified; cek di 09 B25 butir 1–9):** B25.1 Jual Pertama fade + shot dekat (K-105, 359c545). B25.2 NPC menoleh di server dan kembali, 0,35 dtk, direplikasi (K-106, 45a07cb). B25.3 kamera kembali dari karakter sekarang, tanpa snapshot (K-107, 32c45bf). B25.4 pelampung mendarat di air, dianimasikan tiap klien (K-108, b47b41d). B25.5 ikon gulungan untuk Quest (K-109, 0345a79). B25.6 panah lurus + "!" di NPC, Lepas membersihkan (K-110, 15497b2). B25.7 tracker: migrasi sekali + Main selalu tampil (K-111, ac8a175). B25.8 tombol Quest di kartu dihapus (K-112, c11775c). B25.9 Tunjukkan jadi Cari, satu ping (K-113, 568a181). Selene 0 error / 75 warning, rojo 0. Catatan: penempatan kartu pemain (kiri bawah di kode, kiri atas di GUI 05) belum diubah (K-111).
- **Satu pintu kolam dan satu slot Aksi (B25.11 K-115, B25.12 K-116):** ubin Kolam di ≡ dan tombol Aksi Kolam membuka panel Kolam yang sama; "Bangun Kolam" ada di atas panel. Semua tombol Aksi di satu tempat (84 px, kanan bawah, 200 px dari bawah). Cek tumpang tindih di GUI 05 4.9 (dihitung; kolom ≡ terbuka di landscape HP bisa menumpuk). DONE-CODE, Play NOT verified; owner cek di 09 B25 butir 12–14. Selene 0 error / 75 warning, rojo 0.
- **Koreksi kartu dan tracker (B25.10, K-114):** kartu pemain TETAP kiri bawah (layout owner; K-34 "kiri atas" digantikan). Tracker ditumpuk tepat di atas kartu, posisi dari `AbsolutePosition` kartu, maks 3 baris + "+N lagi", tap membuka Quest Log. Cek tumpang tindih dihitung di GUI 05 4.8 (belum diukur di perangkat). DONE-CODE, Play NOT verified; owner cek di 09 B25 butir 10–11. Selene 0 error / 75 warning, rojo 0.
- **Dock 4 + slot Aksi (R5.9, K-104):** dock hanya Garap, Hias, Tas, Quest. Kolam pindah ke ubin ≡ dan tombol Aksi "Kolam" dekat kolam. Satu slot Aksi lewat `src/client/AksiSlot.luau`: terdekat menang, jarak sama → objek quest yang dilacak, lalu prioritas (GUI 05 4.7). DONE-CODE, Play belum; owner cek di 09 B24 butir 16–18. Selene 0 error / 75 warning, rojo 0.
- **Tungku (R5.8a, K-101, cfee047), R5.8b (K-102, 95e3313), M6 pointer (K-103):** craft Tungku di Meja Crafting (resep `tungku`, 10 Kayu + 8 Batu + 5 Tanah Liat, Lv 6), `DapurBuild` memakai item tungku, bukan bahan. DONE-CODE, Play belum; owner cek di 09 B24 butir 11. Aksi (R5.8b) menyusul.
- **Quest butir 8 (Q5.8, K-95), walk selesai:** M6 s2/s3 pakai panah ke Tungku (Config), teks M6 s1 dibetulkan. Dua hal M6 belum ada di kode dan belum dibangun: craft Tungku di Meja Crafting (R5.8a) dan Aksi dapur dekat Tungku (R5.8b), menunggu keputusan owner. Gap pointer M1–M9 dan S1–S9 di `reports/Quest_Pointer_Walk_2026-11-24.md`, TODO R5.8c–e.
- **Quest butir 2, 3, 5, 6 (Q5.2, Q5.3, Q5.5, Q5.6, K-94, K-95, K-96), commit C3:** satu Quest Log dengan tab Main · Side · Harian · Pesanan (dock Quest, tombol Quest di kartu pemain); Track / Lepas (maks 3); tracker dengan baris siap diserahkan dan panah layar-tepi; Baca di baris Surat dan S2; baris Kerja Bakti kosong dihapus. DONE-CODE, Play belum; owner cek di 09 B24 butir 5–8. Selene 0 error, rojo 0.
- **Quest butir 4 dan 7 (Q5.4, Q5.7, K-93, K-94, K-97), commit C2:** server punya status siap diserahkan, daftar tracked (maks 3), dan remote QuestTurnIn/QuestTrack; "!" pemberi dan dialog penyerahan jalan; baris level-up Kanal Barat menyebut Kak Fajar. Panah dan UI Quest Log menyusul di C3 (Q5.2, Q5.3). DONE-CODE, Play belum; owner cek di 09 B24 butir 2–4.
- **Owner playtest 2026-11-24, quest butir 1 (Q5.1, K-92):** tracker tetap tampil saat bicara dengan NPC (`QuestUI` masuk `KEEP_VISIBLE`). DONE-CODE, Play belum; owner cek di 09 B24 butir 1. Butir quest 2–8 = Roadmap bab 24 (Q5.2–Q5.8), belum dikerjakan.
- **Owner playtest 2026-11-24, butir 6 (fix, K-89):** toast naik level dan toast "Terbuka" berurutan satu chip sekaligus (1,8–5 dtk sesuai panjang). DONE-CODE, Play belum; owner cek di 09 B23 butir 6.
- **Owner playtest 2026-11-24, butir 5 (fix, K-88):** tombol Ok toast "Bibit habis" = tombol UiKit standar, tinggi `TOUCH` 32 (GUI 4.2 44 px diganti). DONE-CODE, Play belum; owner cek di 09 B23 butir 5.
- **Follow-up owner (K-91, 2026-11-24):** potret Pak Kumis tetap kosong (tidak ada placeholder yang tepat); Roadmap R4.5 `needs asset: Pak Kumis portrait`. DONE-CODE (teks saja), Play NOT verified.
- **Follow-up owner (K-90, 2026-11-24):** hadiah tutorial langkah 11 kembali ke Cacing ×5 (sesuai K-21). DONE-CODE, Play NOT verified; owner cek di 09 B23 butir 2.
- **Owner playtest 2026-11-24, butir 4 (fix, K-87, sebagian):** teks sapaan Pak Kumis dan 5 pedagang Pasar Malam lain ditambah (kunci mentah hilang). Portret Pak Kumis BELUM: tidak ada gambar, butuh dari owner. DONE-CODE (teks), Play belum; owner cek di 09 B23 butir 4.
- **Owner playtest 2026-11-24, butir 3 (fix, K-86):** sungai dan empang wajib umpan (server tolak, tombol mati, chip "Umpan habis, beli di Kak Fajar"). Kolam tetap 6–12 dtk tanpa umpan. Hadiah tutorial = Cacing x5 (K-90, sesuai K-21). DONE-CODE, Play belum; owner cek di 09 B23 butir 3. Selene 0 error / 85 warning, rojo 0.
- **Owner playtest 2026-11-24, butir 2 (fix, K-85):** langkah "3 ikan" (mancing) pakai toast tersemat dengan hitungan n/3, hilang saat langkah selesai. DONE-CODE, Play belum; owner cek di 09 B23 butir 2. Selene 0 error / 85 warning, rojo 0.
- **Owner playtest 2026-11-24, butir 1 (fix, K-84):** Jual Pertama dibangun ulang: kamera lebar dekat pohon, pemain jalan masuk frame (MoveTo), Pak Udin menoleh, baru dialog. DONE-CODE, Play belum; owner cek di 09 B23 butir 1. Selene 0 error / 85 warning, rojo 0.
- **Terakhir selesai:** T0 (`03c643b` + fix `995d049`, DONE-CODE, Play belum). Lalu `06521d5` (CLAUDE.md + handoff), `6c5e593` (gitignore Obsidian), `1f562d0` (vault Obsidian).
- **MS-2 selesai (2026-11-24), verified by owner:** tutorial 15 langkah (GDD 16.2 + langkah 15 waktu) sudah dites owner di Play dan dicentang di checklist (`09_Playtest_Checklist.md` B16, artifact `A6NTqsiwqJZVHRYCZJFetx`). Waktu PLAY sampai Lv 2: 2 menit. Claude tidak menandai apa pun VERIFIED; centang itu dari owner.
- **Kode MS-2 hari ini:** `!masuk` / `DevService.Enter` (DEV, dikunci `IsAllowed`, `77c3e17`); K-71 tanam cepat ditahan sampai siram (`ddc0230`, `b78b635`, pill tanpa hitung mundur). Owner menyetujui K-71 dan K-70 ditutup. K-71 status DIPUTUSKAN (opsi a), baris dipindah setelah K-70 di `02_Audit_Perbaikan.md`.
- **Hasil tes Claude (remote path, not UI, sebelum owner mengambil alih):** `sapa`, `cangkul`, `tanam`, `siram`, `panen_1` lolos; `garap_5` macet di 4/5 petak baru (penyebab belum dibuktikan; owner lulus garap_5 di tangannya).
- **R2.3 (feat(R2.3), 2026-11-24):** Surat #1: tap baris Surat di tracker = baca (event `surat_read`, Quest S2; server menampilkan surat itu lagi). Gerobak: panel Acara dibuka dengan tab Gerobak = `gerobak_view` (M1 langkah 3; sebelumnya tidak ada pengirim, jadi M1 macet). Pesanan dibuka dengan fitur `agenda` (M1), klien dan server. Sisa starter chain tidak ada di `src/` (grep `starter`, `pagar`: 0). K-74. DONE-CODE, Play belum; owner cek di 09 B20. Selene 0 error / 85 warning, rojo 0.
- **SFX pertama (feat R7.x, 2026-11-24):** panen, siram, gigitan dipasang (DONE-CODE, Play belum; owner cek di 09 B17). Id panen dan gigitan sudah dipilih dari toolbox (`farm_harvest` = 126130663615387, `fish_bite` = 18145114696); `farm_harvest` punya fallback `plant_seed` yang hanya dipakai saat id kosong. Selene 85 peringatan, rojo 0. Baseline di CLAUDE.md sekarang 85.
- **Hujan visual (R6.5, feat(R6.x): rain vfx, 2026-11-24):** satu emitter yang sudah ada di `WorldController` sekarang naik-turun rate 3 dtk, dan Kualitas gambar Rendah mematikannya. DONE-CODE, Play belum; owner cek di 09 B18. Tanda hujan, kabut, kunang, kilat, genangan belum.
- **Seed-out (T3, feat(T3), 2026-11-24):** "Bibit habis" (`farm.no_seed`) sekarang toast Ok dismissible (`seed_out`), hilang saat Ok atau setelah beli bibit (K-72). DONE-CODE, Play belum; owner cek di 09 B19. Ok toast (09 B15 butir 5) ikut selesai lewat ini.
- **R2.5 (feat(R2.5), 2026-11-24):** Bantu Tetangga disembunyikan lewat `Config/Features.BANTU_ENABLED = false` (K-73). Tidak ada UI Bantu, server tolak `SocialBantu`, S6 dan side Bantu `blocked`, Agenda ganti slot Bantu dengan Tanam 5 (150 Koin, 25 XP), Surat yang minta Bantu dibayar langsung (6, 13, 20, 29). Kebun Warga dibatalkan. DONE-CODE, Play belum; owner cek di 09 B21. Selene 0 error / 85 warning, rojo 0.
- **Jalan gerbang Lv 0–10 (di atas kertas, 2026-11-24):** `docs/reports/Quest_Gate_Walk_2026-11-24.md`. Enam gap jadi baris R2.G1–R2.G6 (TODO, tidak diperbaiki di tugas ini). Gap terbesar: G1 (Warga tanpa pintu masuk solo).
- **R2.G1 (fix(R2.G1), 2026-11-24, K-75):** tombol Warga selama Bantu mati tampil hanya saat 2+ pemain di server (`FeatureClient.GateHud` menerima aturan opsional). DONE-CODE, Play belum; owner cek di 09 B22. Selene 85 peringatan, rojo 0.
- **R2.G2 (fix(R2.G2), 2026-11-24, K-76):** Tetangga Baik disembunyikan selama Bantu mati (tidak tampil, cabang Sosial tidak tampil, beli ditolak `locked`). GDD 4.5 mencatat 15 skill / 75 SP. DONE-CODE, Play belum; owner cek di 09 B22 butir 3.
- **R2.G3 (fix(R2.G3), 2026-11-24, K-77):** surat 6/13/20/29 punya teks alt tanpa Bantu selama flag mati, dipakai saat dibayar dan saat dibaca (`SuratService.TextKey`). DONE-CODE, Play belum; owner cek di 09 B22 butir 4.
- **R2.G4 (fix(R2.G4), 2026-11-24, K-78):** dokumen only. Season "Bantu 20 lahan" tidak dibangun; GDD 19 dan Quest 03 menandai syarat flag. DONE-DOC, tidak ada yang perlu dicek di HP.
- **R2.G5 (fix(R2.G5), 2026-11-24, K-79):** dokumen only. Kerja Bakti tetap dipicu hujan Deres/Petir (tidak diubah); GDD 13.4 dan Quest 03 menulis ketergantungan cuaca; 09 B22 butir 5 menegaskan tidak ada tes solo yang menunggunya. DONE-DOC.
- **R2.G6 (fix(R2.G6), 2026-11-24, K-80):** dokumen only. Agenda tetap dari pool dengan syarat (kode tidak diubah); GDD 14.5 dan checklist menulis 3–5 sesuai fitur. DONE-DOC.
- **Walk ulang Lv 0–10 (2026-11-24, setelah R2.G1–G6):** 3 gap baru, R2.G7 (Kerja Bakti Lv 1 tidak bisa maju), R2.G8 (solo tanpa konten sosial), R2.G9 (surat dibayar tanpa toast). Lihat `reports/Quest_Gate_Walk_2026-11-24.md` bagian 2b. Tidak diperbaiki.
- **R2.G7 (fix(R2.G7), 2026-11-24, K-81):** Pekerja Bakti (`side_kerjabakti`) mulai di Lv 2, sama dengan gerbang prompt pungut. DONE-CODE, Play belum; owner cek di 09 B22 butir 6.
- **R2.G8 (fix(R2.G8), 2026-11-24, K-82):** diterima, tanpa kode baru. Sosial solo (Warga) kembali bersama `BANTU_ENABLED`. DONE-DOC.
- **R2.G9 (fix(R2.G9), 2026-11-24, K-83):** toast hadiah surat 6/13/20/29 selalu tampil saat dibayar (teks alt + hadiah), lewat Notify/Toast yang sudah ada. DONE-CODE, Play belum; owner cek di 09 B22 butir 7 dan B21 butir 3.
- **Walk akhir Lv 0–10 (2026-11-24, setelah R2.G1–G9): no open gaps Lv 0–10.** Lingkup dan catatan di `reports/Quest_Gate_Walk_2026-11-24.md` bagian 2c. Kucing/Joran tetap ditunda (K-16).
- **Berikutnya:** owner menjalankan tes end-to-end lewat gerbang G1 di docs/09 (dan B20–B22 di HP). Tidak ada tugas kode yang menunggu. Keputusan terbuka: K-72 dan K-73…K-83 adalah default pilihan Claude (konservatif), belum ditinjau owner.
- **Branch:** `feat/v.7`. Semua sudah di-push sampai `9546190` (2026-11-24). Tidak ada commit yang belum di-push selain commit yang memuat baris ini.
- **Sinkron dokumen (docs(sync), 2026-11-24):** README dan Home ke K-01…K-83; laporan `Quest_Gate_Walk_2026-11-24` masuk Home; Audit Bab 3.6 K-70…K-83 berurutan (hanya urutan baris, teks tidak diubah).
- **Baseline (2026-11-24, setelah quest butir 1–8):** selene 0 error / **75 warning** (turun dari 85); rojo build exit 0. CLAUDE.md sudah 75. Angka 85 di baris sejarah di bawah tetap apa adanya.
- **Keputusan owner terbuka:** tidak ada yang menunggu. Gerbang rilis di bawah (Bab 23) belum dikerjakan.

## 1. Cara Kerja

### 1.1 Aturan (LOCKED)

1. **Satu tugas = satu commit**, pesan `<jenis>(R<id>): <ringkas>` (contoh `feat(R2.1): sistem Bubu`).
2. Tiap tugas punya tiga baris verifikasi:
   - **Cek AI** — dibuktikan dari kode: `selene src`, `rojo build`, grep, file:baris.
   - **Tes AI** — Claude Code menjalankan Play di Studio lewat MCP (kalau tool Studio tersedia di sesi itu). Kalau tidak tersedia, tulis "Tes AI: tidak tersedia".
   - **Playtest USER** — yang hanya bisa dirasakan owner (alur, tampilan, tempo, multiplayer). Tetap `[ ]` sampai owner konfirmasi.
3. **Jangan karang angka secara liar.** Angka tidak ada di GDD → pilih nilai paling konservatif, catat `K-nn` baru (`DIPUTUSKAN (otomatis)`) di Audit Bab 3.6, **lanjut bekerja**, dan laporkan di akhir tugas.
4. **Semua K-01…K-66 sudah `DIPUTUSKAN`** (Audit Bab 3.0 dan 3.0b). Kerjakan sesuai tabel itu; GDD v8.4 sudah memuat hasilnya.
5. **Layout map tidak diubah.** Menambah prop (meja, papan, node, dekor) boleh.
6. Error selene tidak boleh bertambah (target 0 setelah R1.9). `rojo build` harus exit 0.
7. Dokumen ikut kode: tugas yang mengubah perilaku juga memperbarui bab GDD / GUI / Quest terkait **dalam commit yang sama**.
8. Kerjakan berurutan dalam satu jalur (Bab 3). Jalur Aset boleh paralel karena tidak menyentuh logika.

### 1.2 Template Prompt untuk Claude Code (English)

```
Task R<id> — <title>
Read first: docs/06_Roadmap.md (R<id>), docs/01_GDD_Kampoeng_Tedoeh_v8.4.md (Bab ...),
docs/02_Audit_Perbaikan.md (K-.. must be DIPUTUSKAN), docs/05_GUI_Spec.md / 04_Asset_Bible.md if relevant.
Goal: <one sentence>.
Done when: <copy "Selesai kalau" from the roadmap row>.
Rules: one commit "<type>(R<id>): ..."; no invented numbers (missing → add new K-xx to Audit Bab 3 and stop);
do not change map layout; selene error count must not increase; rojo build must pass;
update the related doc section in the same commit.
Report back: commit hash, Cek AI evidence (file:line / grep / command output), Tes AI result if Studio is available,
the exact Playtest USER checklist for me, and any new K-xx.
```

### 1.3 Peran Owner

| Kapan | Owner melakukan |
|-------|-----------------|
| — | Tidak ada keputusan yang dibutuhkan dari owner. |
| Akhir tiap fase | Jalankan bagian terkait di `09_Playtest_Checklist.md`, tulis hasil singkat (format di bab 0 checklist) |
| R4.1, R7.1 | Lihat contoh aset (checklist 09 bagian C) dan beri masukan. Produksi **tidak menunggu**; masukan masuk sebagai revisi batch berikutnya. |
| R8.1, R8.2 | Baca cerita yang terpasang di game saat playtest; masukan jadi revisi naskah. |
| Gate G1–G4 | Isi checklist gate di 09. Gate lulus bila **tidak ada temuan Blocker**; owner tidak perlu "tanda tangan". |

---

### 1.4 Status (kolom Status di setiap tabel)

| Status | Arti |
|--------|------|
| DONE-CODE | Ada commit (kolom Commit) atau ada di kode. Belum dijalankan di Play dengan cara yang tercatat. |
| VERIFIED | Dijalankan di Play atau di HP owner, dan caranya tertulis di body commit atau laporan. **Belum ada tugas yang berstatus ini.** |
| CEK | Mungkin sudah ada di kode, tetapi belum ada bukti commit. Perlu cek kode atau Play. |
| TODO | Belum dikerjakan (tidak ada bukti commit atau kode). |
| BLOCKED | Menunggu sesuatu di luar repo (mis. owner, aset, Studio). |

Sumber status: `git log` di `feat/v.7` (subject commit memuat ID) dan pemeriksaan kode. Tugas tanpa bukti = TODO atau CEK, tidak DONE.

---

## 2. Yang Sudah Selesai (riwayat, ringkas)

| Kelompok | Isi | Status |
|----------|-----|--------|
| P0, P1 | Larangan Bab 29 dibersihkan; 18 tanaman, 20 ikan, joran/umpan/alat, Album 214, playtime, cap hias 800, Agenda, XP ikan | Selesai |
| P2-1 … P2-7 | Nambang + craft, Ternak + Kolam + breeding, Dapur 24 resep + Warung + buff + Order, Skill + pity, Sosial, Gerobak / Pasar Malam / Kerja Bakti / event, Quest Harian/Mingguan + Surat + Bundel | Selesai (kode) |
| P2-8 | FTUE: no-skip, blok NPC, cutscene jual, kolam keluar dari tutorial | Selesai, diterima owner |
| P2-9 | Login Mingguan, Peti Bunga, Title, Season F2P | Selesai (belum playtest) |
| Task 1–7 | Sungai Lahan 32 spot, Super dihapus, mini-game, tracker, peti/title/season, Kak Fajar klien | Selesai |
| Q-1 … Q-5 | Data quest v0.3, feature gate, alur tawar-terima, tracker + Quest Log, layer | Selesai (belum playtest) |
| UI-1, UI-3 | Token UiKit, bubble 2 varian, Hadiah 3 tab | Selesai (belum playtest) |
| ST-1 … ST-3, D-38, D-39 | Skill Tree dokumen + kode + panel; Joran Kuat di server; gerbang Skill Lv 2 | Selesai (belum playtest) |
| F-1 … F-3, UI-B1 … UI-B15 | Tab Umpan, toast tunggal, chip umpan, HUD map, 15 bug UI | Selesai (belum playtest) |
| B-1 … B-5 | Timing cutscene, tombol ♥, kolam stok, kunci gerak saat mancing, mancing direplikasi + 6 animasi | Selesai (belum diuji Studio) |

| R1.1 … R1.11 | Angka & aturan GDD (Pakan Jagung, unlock bahan, hujan dan mancing, kualitas olahan, XP Nambang, kurva skill, Tas 8 tab, label lokasi, selene 0 error, Season) | DONE-CODE (commit per ID di Status tabel Fase 1) |
| R0.1, R0.4 | Install doc set (v8.1, sekarang v8.4); audit config vs GDD (`docs/reports/R0.4_config_audit.md`) | DONE-CODE |
| A1 … A7, B1, B2, C1, C2, E1 | Bug grup A (Garap, toast, "!", Joran, Bang Jali), tutorial (panen, mancing), Pakai di Tas, Tarik, tombol Event | DONE-CODE (commit di Bab 19) |
| R2.1, R2.1b, R2.2 | Bubu di sungai + dijual di Pak Udin; Papan Hari Ini (Agenda) | DONE-CODE (commit di Fase 2) |
| Tutorial fix 2026-11-23 | Tanpa gelap (F1), Pak Udin Jual/Beli (F7), tracker guard (F4 sebagian) | DONE-CODE (Bab 18) |

Semua "belum playtest" dikumpulkan di `07_QA_Test_Plan.md` Bab D.1 dan diuji di **R0.5**.

---

## 3. Peta Milestone & Jalur

```
G0 Dokumen rapi ──► G1 Vertical Slice (Lv 1–10 lengkap + art + audio) ──► G2 Konten lengkap Lv 1–60
                                                                         ──► G3 Release Candidate ──► G4 Rilis ──► G5 Update 1

Jalur Kode   : Fase 0 → 1 → 2 → 3 ─────────────► 9 → 10 → 11
Jalur Aset   :          4 (mulai setelah contoh R4.1 lolos pemeriksaan Claude Code) → 5 → 6 → 7   (paralel, tidak menyentuh logika)
Jalur Tulisan:          8 (mulai setelah R0.3)                          (paralel)
```

| Gate | Syarat lulus |
|------|--------------|
| **G0** | Dokumen baru terpasang, semua keputusan K sudah DIPUTUSKAN dan masuk dokumen (GDD v8.1), playtest backlog (09 bagian A) dicek. |
| **G1 Vertical Slice** | Pemain baru bisa main **2 jam pertama (Lv 1–10)** tanpa buntu, semua tugas ★ di Fase 1–7 selesai, FPS ≥ 30 di HP 4GB dengan 2 pemain. Checklist 09 bagian G1 tanpa temuan Blocker, dan 2 jam pertama tidak ada titik "terus ngapain?". |
| **G2 Konten lengkap** | Semua sistem GDD ada, Quest Lv 10–60 + Surat 30 tertulis dan terpasang, semua aset non-★ selesai. |
| **G3 Release Candidate** | Simulasi & playtest ekonomi lulus Bab 17.8, audit keamanan & data lulus, performa 8 pemain lulus, DEV ONLY dikunci. |
| **G4 Rilis** | Closed test selesai, halaman game siap, Season 1 mulai di hari rilis. |

Ukuran tugas: **S** ≤ 1 sesi Claude Code · **M** 2–3 sesi · **L** > 3 sesi (pecah jadi sub-commit).

---

## 4. Fase 0 — Dokumen & Keputusan (G0)

| ID | Tugas | Selesai kalau | Uk | Status | Commit |
|----|-------|---------------|----|---|---|
| R0.1 | Ganti 10 dokumen lama dengan set baru (`00_README` … `09_Playtest_Checklist`). Hapus file lama dari `docs/` (git menyimpan riwayat). | `docs/` hanya berisi 10 file baru (00–09); commit `docs(R0.1): v8.1 doc set`. | S | DONE-CODE | 1755c34 |
| R0.2 | ✔ SELESAI — Claude memutuskan K-01 … K-42 (Audit Bab 3.0). K-16 = ditunda ke Update 1. | Semua K berstatus DIPUTUSKAN. | — | CEK | — |
| R0.3 | ✔ SELESAI di set dokumen ini — keputusan sudah tertulis di GDD v8.1, Quest, GUI. Claude Code cukup memeriksa bahwa tidak ada `⚠ K-` tersisa (`grep`). | `grep "⚠ K-" docs/` kosong. | S | CEK | — |
| R0.4 | **Audit angka kode ↔ GDD** (QA Bab B-DOC): bandingkan setiap angka di `Config/*` dengan GDD, termasuk yang ditandai "dari kode" / "cek" (biteMult, biaya Warung, umpan hadiah, bibit gratis, sisa starter chain, id Warung Laris, lokasi lapak Kak Fajar, Joran Kuat poin/relatif). | Laporan tabel cocok/tidak cocok; yang tidak cocok jadi tugas R1.x baru atau K baru. Tidak ada perubahan kode. | M | DONE-CODE | 30eaa83 |
| R0.5 | Playtest backlog: owner menjalankan `09_Playtest_Checklist.md` bagian A (semua "belum playtest" dari riwayat). | Hasil tercatat; bug → R1.x. | M (owner) | TODO (Play) | — |

---

## 5. Fase 1 — Perbaikan Konsistensi Kode (★ semua)

Butuh: R0.3 selesai.

| ID | Tugas | Dasar | Selesai kalau | Uk | Status | Commit |
|----|-------|-------|---------------|----|---|---|
| R1.1 | Unlock bahan resep + harga resep + Pakan Jagung | K-02, K-03, K-04 | `Config/Crops` & `Config/Dapur` sama dengan GDD v8.1; kartu resep menampilkan bahan terkunci | S | DONE-CODE | a32917d, 8c172c7, 999dd55 |
| R1.2 | Hujan & mancing: efek hujan, kondisi Belut Emas, watchdog, biteMult | K-01, K-07, K-25, K-26 | `biteDelayFor` / jendela gigitan sesuai GDD; uji 1000 sampel (QA C-6) | S | DONE-CODE | 6f322d7 |
| R1.3 | Kualitas olahan dari ikan/telur/susu + Rasa Prima naik 1 tingkat | K-05 | Ikan Early Goreng Prima bisa dibuat dari ikan Jumbo; Album Dapur 72 bisa lengkap | M | DONE-CODE | 651ab8c, 0ed5c44 |
| R1.4 | Album Legenda (ukuran berikutnya yang belum dimiliki) | K-06 | 4 tangkapan Legenda = 4 ukuran | S | DONE-CODE | ca50a18 |
| R1.5 | Quest & hadiah: MQ11 ATAU, Warga Teladan dihapus, hadiah side (K-15), Kebun Favorit tanpa peti, naskah side baru ke Locale (K-14), 3 baris naskah usulan (M3, S4, S9) | K-13, K-14, K-15, K-18, K-28 | Locale berisi semua kunci `03_Quest_Naskah` Bab 6; side tanpa naskah = 0 | M | DONE-CODE | b9b8219, 01b520d |
| R1.6 | XP Nambang, aturan refund, hapus timer kolam | K-08, K-09, K-10 | XP per bahan tercatat; Kolam refund 100%; `collectPond` timer dihapus | S | DONE-CODE | c4d5ff0 |
| R1.7 | Tab Tas 8 tab, teks gerbang level & Kerja Bakti, Diskon Warga di Kak Fajar, bahan tak bisa dijual | K-33, K-37, K-41, K-42 | QA B-UI-6 lulus | S | DONE-CODE | 9153fbc |
| R1.8 | Kurva biaya skill 1.000 … 5.000 | K-12 | QA C-2 lulus (total 15.000 / 240.000) | S | DONE-CODE | 989e6b8, a7e2acb |
| R1.9 | Bersihkan error selene lama (FarmFloat ×2, SettingsService, MapService, FishSpotFx bila ada) | Audit A-11 | `selene src` = 0 error | S | DONE-CODE | 0953721 |
| R1.10 | Label pemain: "Kanal Barat / Kanal Timur / Sungai Lahan", hapus "Pro/Basic Mancing" & "Spot 4" dari Locale; Lv 18 jadi "Kanal Timur malam" | K-22, K-23 | grep Locale "Pro Mancing\|Spot 4\|Empang" hanya untuk Bundel | S | DONE-CODE | ad0050e |
| R1.11 | Season mulai di hari rilis (konstanta di Config, diisi di R11.3) | K-29 | `Rewards.SEASON.START` bisa diubah tanpa kode lain | S | DONE-CODE | 5386e5b |

---

## 6. Fase 2 — Sistem yang Belum Ada

| ID | Tugas | Dasar | Selesai kalau | ★ | Uk | Status | Commit |
|----|-------|-------|---------------|---|----|---|---|
| R2.1 | **Sistem Bubu** (pasang di air, 6 jam, isi per tipe, maks 3, tanpa instant) + buka M8 | GDD 6.6 | M8 tidak lagi `blocked`; panen bubu offline jalan | ★ | M | DONE-CODE | f877f4d |
| R2.1b | Bubu bisa dibeli di Pak Udin (Koin), dipasang dan diambil dari layar (GDD 6.6, K-66) | K-66 | Tombol Pasang / Ambil di slot Aksi; tiang di sungai; alur 6 jam | | M | DONE-CODE | fad0c1b |
| R2.2 | **Agenda UI** di Papan Hari Ini + langkah M1 "Buka Agenda" | GDD 14.5, GUI 6.9 | Agenda terlihat, tugas sesuai fitur (3–5, K-80), hadiah otomatis tercatat | ★ | M | DONE-CODE | be81d41 |
| R2.3 | Sisa tutorial/quest: event Surat #1 dibaca, Gerobak terbuka di M1 (bukan `starter_pagar`), hapus sisa starter chain | Audit A-28, K-74 | Feature gate Agenda/Gerobak/Order hanya dari M1 | ★ | S | DONE-CODE | feat(R2.3) |
| R2.4 | Kucing Alun-alun + Joran Hilang: **belum di kode** (tidak ada di `Config/Quests`, tidak ada flag `released`). Ditunda ke R12.4 (K-16 b). Quest Log tidak menampilkannya karena tidak ada di data. | K-16 (b) | Tidak ada error; tidak tampil di Quest Log rilis; dibangun di R12.4 | | S | DITUNDA (R12.4) | — |
| R2.5 | Sembunyikan Bantu Tetangga lewat `Config/Features.BANTU_ENABLED = false`. **Kebun Warga CANCELLED** (K-73, ganti K-17). | K-73 (ganti K-17) | Flag false: tidak ada UI/remote/quest Bantu; Agenda 5 tugas tanpa Bantu; S6 dan side Bantu `blocked` | ★ | S | DONE-CODE | feat(R2.5) |
| R2.6 | Blueprint simpan (3 slot) + kirim ke pemain + kode di panel | GDD 8.7, K-39 | Simpan → pasang ulang di lahan sendiri pakai bahan sendiri | | L | TODO | — |
| R2.7 | Akuarium (8 ikan, Legenda/Jumbo) + Bingkai Album (%) | GDD 8.6 | Keduanya bisa dipasang dan berfungsi | | M | TODO | — |
| R2.8 | Buff Saung (duduk 5 dtk → +5% XP 10 menit) + cek 5 Bundel jalan semua | GDD 14.6 | Semua Bundel bisa dipulihkan | | S | TODO | — |
| R2.9 | Event selesai → Peti; Pesanan Tamu per event | K-19 | 1 event uji bisa selesai | | S | TODO | — |
| R2.10 | Analytics (GDD 25.2 + TutorialStep + FeatureOpen) lewat `AnalyticsService` | GDD 25 | Event muncul di dashboard Creator Hub saat playtest | ★ | M | TODO | — |
| R2.11 | Cek & lengkapi: toast sehat 120 menit, Settings (Mode Bantu, Efek rendah, Kurangi gerak, volume 4 grup, Haptic, Notif Gerobak) | GDD 2.3, GUI 6.10 | Semua setting tersimpan & berpengaruh | ★ | S | TODO | — |
| R2.12 | Tabel Bunga & sumber Peti sesuai K-31 (Bundel 10 Bunga, tanpa dobel) | K-31 | Angka di Config = GDD 18.2 baru | | S | TODO | — |
| R2.G1 | **Warga panel tanpa pintu masuk solo** (tombol memakai gerbang `bantu`, S6 diblokir K-73): tombol tampil saat ada 2 pemain di server selama Bantu mati | `reports/Quest_Gate_Walk_2026-11-24.md` G1, K-75 | Solo tidak melihat tombol Warga kosong; 2 pemain melihatnya | ★ | S | DONE-CODE | fix(R2.G1) |
| R2.G2 | Skill Tetangga Baik tanpa efek saat Bantu mati: disembunyikan (cabang Sosial juga) dan tidak bisa dibeli | walk G2, K-76 | Pohon Skill tanpa Tetangga Baik; beli ditolak | | S | DONE-CODE | fix(R2.G2) |
| R2.G3 | Teks surat 6, 13, 20, 29 yang menyebut Bantu: teks alt tanpa Bantu selama flag mati (asli dipakai saat flag hidup) | walk G3, K-77 | Toast surat memakai teks alt; tidak ada kata Bantu | | S | DONE-CODE | fix(R2.G3) |
| R2.G4 | Season "Bantu 20 lahan" (K-58) belum ada di kode: dokumen diberi tanda "aktif saat BANTU_ENABLED" (K-78); kartu tidak dibangun | K-58, K-78, walk G4 | GDD 19, Quest 03, RP2.S menyebut syarat flag; tidak ada yang menjanjikan kartu tanpa flag | | M | DONE-DOC | fix(R2.G4) |
| R2.G5 | side_kerjabakti (Lv 1) hanya mulai saat hujan Deres/Petir berakhir. Pemicu tidak diubah (K-79); dokumen menulis ketergantungan cuaca dan checklist tidak menunggunya | walk G5, K-79 | GDD 13.4 dan Quest 03 menyebut cuaca; B22 butir 5 | ★ | S | DONE-DOC | fix(R2.G5) |
| R2.G6 | Agenda hanya 3–4 tugas sebelum Lv 6 (GDD 14.5 minta 5): GDD 14.5 dan docs ditulis 3–5 sesuai fitur (K-80); kode tidak diubah | walk G6, K-80 | GDD 14.5 dan checklist tidak mengharapkan 5 sebelum Lv 6 | | S | DONE-DOC | fix(R2.G6) |
| R2.G7 | side_kerjabakti tidak bisa maju di Lv 1: `unlockLevel` dinaikkan ke 2 agar sama dengan gerbang prompt Gerobak (K-81). Gerbang Gerobak tidak diubah | walk 2b N1, K-81 | Quest muncul di Lv 2, bukan Lv 1 | | S | DONE-CODE | fix(R2.G7) |
| R2.G8 | Solo tidak punya konten sosial (Warga butuh 2 pemain, K-75). **Diterima (K-82):** tidak ada konten pengganti; sosial kembali bersama `Config/Features.BANTU_ENABLED` | walk 2b N2, K-82 | Keputusan tertulis di K-82; tidak ada quest yang macet | | M | DONE-DOC | fix(R2.G8) |
| R2.G9 | Surat 6/13/20/29 dibayar tanpa toast saat fitur Surat belum terbuka. Sekarang toast hadiah selalu tampil lewat sistem toast (K-83); pembayaran tidak ditunda | walk 2b N3, K-83 | Pemain tahu surat yang dibayar dan hadiahnya | | S | DONE-CODE | fix(R2.G9) |

---

## 7. Fase 3 — GUI

| ID | Tugas | Dasar | ★ | Uk | Status | Commit |
|----|-------|-------|---|----|---|---|
| R3.1 | UI-2 HUD: kartu pemain kiri atas + chip buff, slot Tombol Aksi tunggal (`UiKit.actionButton`, termasuk Craft & Dapur), label tombol baru 4 dtk, `attachTip` (tekan lama / hover), hapus tombol HUD Dapur | GUI 4, K-34 | ★ | M | TODO | — |
| R3.2 | UI-5 Stasiun: Dapur + Warung, Meja Crafting, Kandang, Kolam (komponen `slotCard`, `timerRing`, `recipeCard`, `filterChips`) | GUI 6.3–6.5 | ★ | L | TODO | — |
| R3.3 | UI-6: Acara (Hari Ini / Kalender), Pesanan, Quest Log penuh, Papan Hari Ini | GUI 6.6–6.9 | ★ | L | TODO | — |
| R3.4 | Sisa Hadiah: kartu Login, bar Peti Main, kartu Peti Bunga, Klaim Semua (remote batch), Milestone Album hanya di Koleksi | K-36 | ★ | M | TODO | — |
| R3.5 | Pohon Skill: ikon per skill di node | K-35 | ★ | S | TODO | — |
| R3.6 | Tas (8 tab + Drawer + Makan), Album rapi, Atur lengkap, Menu awal & loading | GUI 6.10 | ★ | M | TODO | — |
| R3.7 | Pass layar & aksesibilitas: 4 resolusi, toast vs bubble (K-40), layer coachmark vs toast (A-72: tertutup 2026-11-23, overlay coachmark dihapus), kualitas pakai bentuk + warna, teks ≥ 12 | GUI 3, 4 | ★ | M | TODO | — |
| R3.8 | **Lempar Gelang minigame:** bar bergerak, tap berhenti; zona 60/30/10% (kecil/sedang/besar); 3 lemparan per malam; Pasar Malam jadi tempat di dunia (K-57) | K-57 | Hadiah sesuai zona; 3 lemparan per malam; tidak ada menu jual | | S | TODO | — |
| R3.9 | Hias GUI "Warna Dinding": 12 warna muted (Asset Bible Bab 1) + "Dinding Spesial" (K-61) | K-61 | Warna terpasang di dinding dekor dan tersimpan | | S | TODO | — |
| R3.10 | Pasang semua ikon dari R4.2 ke `Config/UiAssets`, hapus fallback pil teks | Asset Bible 10 | ★ | S | TODO | — |
| R3.11 | `UiKit.sheet` kind list/grid/wide menggantikan `panel` di semua controller; hapus `Instance.new` manual yang punya komponen | GUI 5, 7 | | M | TODO | — |

---

## 8. Fase 4 — Aset 2D & 3D (jalur paralel, `04_Asset_Bible.md`)

| ID | Tugas | ★ | Uk | Status | Commit |
|----|-------|---|----|---|---|
| R4.1 | **Contoh gaya**: 1 tanaman (4 tahap), 1 bangunan (Kandang Ayam), 1 piece hias, 3 ikon item, 1 NPC — screenshot disimpan di laporan; Claude Code memeriksanya terhadap Asset Bible Bab 1 (palet, outline, proporsi) lalu produksi massal lanjut. Owner memberi masukan lewat 09 bagian C. | ★ | M | TODO | — |
| R4.2 | Ikon: HUD (Acara, Skill, dll.), Tombol Aksi, item Lv 1–10, umpan ×4, skill ×16, kualitas, skin bambu tipis bubble | ★ | L | TODO | — |
| R4.3 | Objek fungsi wajib: **Meja Crafting**, 6 node Hutan (penuh + habis, part `Mining` + `NodeId`), Tungku T1, Warung, Kandang Ayam Lv1, Kolam Tanah, Bubu Bambu, Kebun Warga | ★ | L | TODO | — |
| R4.4 | NPC: cek 6 utama + Bang Jali (siluet, potret); buat 6 Pedagang Tamu, Tamu Event, 3 pengunjung Warung, kucing | ★ (utama) | L | TODO | — |
| R4.5 | needs asset: Pak Kumis portrait. Potret kosong sampai gambar ada; lalu tambah `UiAssets.PORTRAIT_IMAGES.pak_kumis` (K-87, K-91) | ★ | S | TODO | — |
| R4.5 | Tanaman 18 × 3 tahap + 6 varian | ★ (9 pertama) | L | TODO | — |
| R4.6 | Hewan 3 + 2 varian, produk, ikan 20 | ★ (Ayam, ikan Early) | L | TODO | — |
| R4.7 | Bundel 5 (rusak + pulih), Akuarium, Bingkai, Tungku T2/T3, Kandang lain, Kolam Semen/Keramik, Bubu Kayu/Besi | ★ (Kolam & Sumur) | L | TODO | — |
| R4.8 | Katalog Hias 80 (nama di Asset Bible 4.8 dianggap final; key boleh disesuaikan dengan Config) + tandai 30 Dekor Berkah | ★ (Pagar Bambu + 10 piece dasar) | L | TODO | — |
| R4.9 | Alat dipegang (cangkul, gembor ×5, sabit ×3, kapak ×4, joran ×6) | ★ (versi gratis) | M | TODO | — |
| R4.10 | Props alun-alun & event (Gerobak, Pasar Malam, Lempar Gelang, sampah, Galeri, 5 set event) | ★ (Gerobak, sampah) | L | TODO | — |
| R4.11 | Hapus fallback node DEV (268,268) setelah node asli ada | ★ | S | TODO | — |

## 9. Fase 5 — Animasi

| ID | Tugas | ★ | Uk | Status | Commit |
|----|-------|---|----|---|---|
| R5.1 | Uji 6 animasi yang ada (FarmPlant, FarmWater, Fishing ×4) termasuk dilihat pemain kedua | ★ | S | TODO | — |
| R5.2 | Animasi aksi pemain: cangkul, panen, tebang, pukul, aduk, makan, pakan/ambil, pasang hias, serah barang | ★ | L | TODO | — |
| R5.3 | Gestur 4 (termasuk Jempol), sorak, pungut sampah, lempar gelang | | M | TODO | — |
| R5.4 | NPC: bicara loop, melambai, idle khas 6 NPC, pengunjung warung | ★ (bicara) | M | TODO | — |
| R5.5 | Hewan (ayam, bebek, sapi) + kucing; ikan berenang prosedural | ★ (ayam, ikan) | M | TODO | — |
| R5.6 | Token motion UI (`MOTION.*`) + setting Kurangi gerak | ★ | S | TODO | — |

## 10. Fase 6 — VFX

| ID | Tugas | ★ | Uk | Status | Commit |
|----|-------|---|----|---|---|
| R6.1 | `FxService` (pool, id efek, setting Efek rendah, batas partikel) | ★ | M | TODO | — |
| R6.2 | Kebun: till, plant, water, harvest ×3, ready, market | ★ | M | TODO | — |
| R6.3 | Mancing: cast, bite, catch, escape, firasat, legend | ★ (kecuali legend) | M | TODO | — |
| R6.4 | Hutan & craft & dapur: hit per bahan, crit, node gone/back, craft, cook, cook_done, buff | ★ | M | TODO | — |
| R6.5 | Cuaca & waktu: hujan ×3, tanda hujan, kabut, kunang | ★ (hujan) | S | DONE-CODE (hujan: fade 3 dtk, Rendah = tanpa hujan; tanda hujan, kabut, kunang belum; Play belum diverifikasi, owner cek di 09 B18) | feat(R6.x): rain vfx |
| R6.6 | Progres: fly Koin/Bunga/XP, levelup, album, banner, restore, set_done | ★ | M | TODO | — |
| R6.7 | Sosial & event: like, cart, trash, night market, firework | | S | TODO | — |

## 11. Fase 7 — Audio & Haptic

| ID | Tugas | ★ | Uk | Status | Commit |
|----|-------|---|----|---|---|
| R7.1 | Contoh suara: 5 SFX UI + 1 musik menu → diperiksa terhadap Asset Bible Bab 7–8 (tanpa menunggu owner) | ★ | S | TODO | — |
| R7.2 | `SoundService` 4 grup + volume Settings + `Config/Audio` | ★ | S | TODO | — |
| R7.3 | SFX UI & aksi (Asset Bible 7), ganti placeholder Critical. **Sfx pertama (2026-11-24):** panen, siram, gigitan lewat `Shared/Sfx` + `Config/SoundBank` (satu tempat untuk id), satu suara per aksi, jitter pitch kecil, throttle 0.08 s, grup `KT_sfx` (Atur > Efek suara). **Id dipilih (2026-11-24, edit mode, toolbox):** `farm_harvest` = "cartoon pluck" 126130663615387 (0.267 s, fallback `plant_seed` tidak dipakai lagi); `fish_bite` = "cartoon plop sound" 18145114696 (0.540 s). Kepemilikan akun owner belum dicek di luar IsLoaded. Placeholder Critical dan SFX lain belum | ★ | L | DONE-CODE (panen, siram, gigitan; Play belum diverifikasi, owner cek dengan telinga) | feat(R7.x): sfx harvest, water, fish bite |
| R7.4 | Ambience 4 fase + sungai + hutan; suara cuaca | ★ | M | TODO | — |
| R7.5 | Musik: menu + 1 lagu fase (★), lalu 3 lagu fase, hujan, pasar malam | ★ (2 lagu) | M | TODO | — |
| R7.6 | Haptic (cek dukungan perangkat) | | S | TODO | — |

## 12. Fase 8 — Konten & Tulisan (jalur paralel)

| ID | Tugas | Uk | Status | Commit |
|----|-------|----|---|---|
| R8.1 | Rancang **Babak 2** (Lv 10–30) dari `08_Penyempurnaan.md` P-03 → P-03 dianggap diterima → data quest + naskah + feature gate | L | TODO | — |
| R8.2 | Rancang **Babak 3** (Lv 30–60) + finale "Surat Terakhir Kakek" → P-03 dianggap diterima → pasang | L | TODO | — |
| R8.3 | Teks **Surat Kakek #2–#30** (tugas kecil + hadiah dari tabel yang sudah ada di Config) | M | TODO | — |
| R8.4 | Side quest lanjutan Lv 10+ (Quest doc Bab 7) | M | TODO | — |
| R8.5 | Pool teks Order Villager per NPC, sapaan harian NPC (3 variasi per NPC), baris Pedagang Tamu | M | TODO | — |
| R8.6 | 5 event musiman: Pesanan Tamu, hadiah, dekor, teks | L | TODO | — |

## 13. Fase 9 — Balancing

| ID | Tugas | Selesai kalau | Uk | Status | Commit |
|----|-------|---------------|----|---|---|
| R9.1 | **Simulasi pace & ekonomi** (skrip di luar game yang membaca angka Config): XP/jam per fase, jam ke Lv 10/20/60, faucet/sink, porsi per sistem, setelah Super dihapus & K-03/K-12 | Laporan dengan angka; target Bab 17.8 dicek; usulan setelan ditulis sebagai K baru | M | TODO | — |
| R9.2 | Protokol playtest 30 / 60 / 120 menit (akun baru) + catatan Koin, XP, level per 10 menit | Data 3 sesi | M (owner) | TODO | — |
| R9.3 | Setel angka (XP aksi dulu, harga skill kedua) sesuai hasil R9.1–R9.2 | Bab 17.8 lulus | S | TODO | — |

## 14. Fase 10 — Teknis Sebelum Rilis

| ID | Tugas | Selesai kalau | Uk | Status | Commit |
|----|-------|---------------|----|---|---|
| R10.1 | Audit keamanan remote (QA B-SRV): semua handler cek pemain, tipe, rentang, kepemilikan, jarak, cooldown | 0 handler yang percaya nilai klien | M | TODO | — |
| R10.2 | Data: session lock, `BindToClose`, retry, reconcile default, **migrasi versi** (wajib setelah rilis) | Rejoin/kill server tidak kehilangan data | M | TODO | — |
| R10.3 | Performa HP 4GB: 8 pemain, hujan + Kerja Bakti, 2 lahan penuh 800 piece; streaming, LOD, anggaran Asset Bible 2 | FPS ≥ 30, memori stabil 30 menit | L | TODO | — |
| R10.4 | Developer Product Pack Bunga (harga Robux sesuai K-32: 75 / 150 / 300 / 600 R$, disetel di Config), `ProcessReceipt` idempoten | Beli → Bunga masuk sekali, aman saat server mati | S | TODO | — |
| R10.5 | Kunci DEV ONLY: `!kakek`, `!sp`, `!cuaca`, `DevService`, fallback node → hanya di Studio | Tidak bisa dipanggil di server live | S | TODO | — |
| R10.6 | Teks user-generated (nama Blueprint, dsb.) lewat `TextService:FilterStringAsync` | Semua teks dari pemain difilter | S | TODO | — |

## 15. Fase 11 — Rilis

| ID | Tugas | Uk | Status | Commit |
|----|-------|----|---|---|
| R11.1 | Closed test 10–20 orang (teman/komunitas), 1 minggu; baca analytics funnel tutorial & D1 | M | TODO | — |
| R11.2 | Halaman game: ikon, 5 thumbnail, deskripsi (ID + EN), kuesioner maturity / compliance di Creator Hub (cek ulang klaim 16+, Audit A-80), genre & tag | S | TODO | — |
| R11.3 | Rilis publik; isi `Rewards.SEASON.START` = hari rilis 05:00 WIB | S | TODO | — |
| R11.4 | Pantau D1 / D7 / sesi / konversi 2 minggu; perbaikan cepat | M | TODO | — |

## 16. Fase 12 — Pasca Rilis (Update 1, ±2 bulan setelah rilis)

| ID | Isi | Status | Commit |
|----|-----|---|---|
| R12.1 | Level Cap 80, +20 piece hias, +3 resep, +2 ikan, +1 tanaman, +1 hewan penghasil wol (Domba) | TODO | — |
| R12.2 | Season Premium dibuka (daftar kosmetik P-14 diterima, K-30) | TODO | — |
| R12.3 | Bahasa Inggris (Penyempurnaan P-12) | TODO | — |
| R12.4 | Spot 4 sebagai prop baru (K-22 b) **dan** Kucing Alun-alun + Joran Hilang dibangun penuh (K-16 b) | TODO | — |
| R12.5 | Lomba Hias Bulanan pertama | TODO | — |

---

## 17. Utang & DEV ONLY (dipantau sampai sebelum rilis)

| Item | Ditutup oleh |
|------|--------------|
| Fallback node Nambang (268,268) | R4.11 |
| `!kakek`, `!sp`, `!cuaca`, `DevService` | R10.5 |
| Prompt NPC masih terlihat saat tutorial (yang diblok interaksinya) | R3.7 (opsional sembunyikan per pemain) |
| Placeholder suara Critical (`place_item` pitch-up) | R7.3 |
| Dekor event sementara (Part) | R4.10 |
| `ftue_super` di save (sengaja dipertahankan) | Hapus saat migrasi pertama R10.2 |
| Stylua belum dikonfigurasi di repo (`aftman.toml` tidak mendaftar stylua); format tidak diperiksa otomatis. Diterima owner 2026-11-23. | Tidak ditutup; tinjau saat R10.x |

**DEV ONLY (dari bab lama 21, digabung):**

| Item | Ditutup oleh |
|------|--------------|
| `DevService` perintah `!` (`!state`, `!give`, `!skenario`, ...) dan panel DEV | R10.5 (+ `Config/DevAccess.LIVE_ENABLED = false`, K-64) |
| `Config/DevAccess.UserIds` (akun owner) | R10.5 (hapus sebelum rilis atau pindahkan ke Config rilis) |
| Jalur masuk gameplay tanpa PLAY: chat `!masuk`, `DevService.Enter` (server) dan atribut `KTDevEnter` yang dibaca `MenuFlow` (memanggil `leaveMenu()` yang sama). Dikunci `IsAllowed` | R10.5 (+ GR-1) |
| `DataService` mode studioMock (profil di memori di Studio, K-65) | R10.5 (tetap aman: hanya di Studio) |
| Atribut Workspace `DevSaveSuffix` (kunci simpan Studio) | R10.5 |
| Gerbang G3 "perintah DEV dimatikan" | G3 (AUTO check) |


---

## 18. Batch perbaikan owner 2026-11-23 (F1–F8)

Sumber: video dan HP owner (playthrough 8:21 di PC + screenshot). Setiap F = satu atau lebih commit, dengan syarat yang sama dengan Bab 19. Status Play: lihat kolom Status; belum ada yang VERIFIED.

| ID | Perbaikan | Status | Commit | Catatan |
|----|-----------|--------|--------|---------|
| F1 | Sorot tutorial: satu lubang hanya tombol HUD tetap pertama kali; GUI mengambang tanpa gelap (GDD 16.6, GUI 4.6, 9.7) · F1c: Garap tutup = reset semua seleksi | F1a+F1b+F1c DONE-CODE (Play belum: input Studio timeout; sumber oranye belum direproduksi) | 00e8cdf, lalu commit feat(F1a) | Play belum diverifikasi: input Studio timeout di sesi ini. Cek HP: joystick dan HUD bisa dipakai (docs/09) |
| F2 | Satu permukaan instruksi per langkah: pertama = bubble, pengulangan = toast; toast hilang saat langkah berganti | TODO | — | Tabel per langkah ada di GUI 4.6 dan GDD 16.2; belum diterapkan di kode |
| F3 | Tombol Aksi bulat satu komponen: Tarik (done), Pasang, Ambil, Panen Semua (GUI 6.12) | DONE-CODE (Tarik) · TODO (Pasang, Panen Semua) | 0fb8032 | Pasang: `BubuController` ~106; Panen Semua: `FarmController` ~1165 |
| F4 | Tracker tidak berkedip; hilang hanya bila tidak ada quest dilacak | DONE-CODE (sebagian) | 425d393 | Guard pcall saja. Akar penyebab belum direproduksi di Play |
| F5 | Quest Log terbuka dari ikon bintang dan tap tracker di semua keadaan; badge; toast "Quest baru: <judul>" untuk quest pembelian (03 Bab 9) | TODO | — | Bintang belum ada di kolom kanan (`HudController`). Teks toast sekarang "Misi baru" |
| F6 | "!" di atas setiap pemberi quest (Tersedia atau siap), termasuk setelah quest pembelian dan rejoin | DONE-CODE (jarak) · CEK (per pemberi) | 43b4719 | Tabel per pemberi belum dibuat (Bab 21) |
| F7 | Pak Udin setelah tutorial: Jual / Beli + Sampai jumpa | DONE-CODE | 5641d7a | Cek HP pending |
| F8 | docs/09: cek HP per perbaikan F1–F7 | TODO | — | Dikerjakan di tugas D8 (lihat 09 bagian baru) |
| TB | Toast tepat di bawah bar Koin/Bunga, tidak ikut bubble coachmark atau dock; maks 2 chip, terbaru di atas; langkah pengulangan = toast saja (tanpa bubble, tanpa ring) | DONE-CODE (TB; kode dicek terhadap keempat poin owner) | d4c3e55 | Akar: `UiKit.TOAST_AVOID` mendorong stack ke bawah bubble coachmark (CoachTop) sampai menutupi dock. Dihapus. Garap_5 dan tanam_5 sekarang toast. Visual Play sebagian: posisi stack y=60 (UI tree), gambar belum |
| T0 | Satu toast (GUI 4.2): pinned (`SetPinned`/`UpdatePinned`/`ClearPinned`) dan dismissible (`ToastDismissible`, tombol Ok 44 px); garap_5 "n/N" dihitung dari event tile (`GetInstanceAddedSignal`), bukan poll | DONE-CODE: API, garap_5, reroute GuideUI Hint, pil coachmark, Garap/Decor line, tip kartu bibit (FarmController). Status Memancing = slot tetap cream (GUI 4.2 tabel). Audit: GUI 4.2 tabel "Peta permukaan teks". Grep bukti: lihat laporan. Play belum | fix(T0) commit ini | Cek AI: selene 0 error / 86 warning (baseline), rojo build exit 0. Tes AI: belum (Play belum dijalankan untuk T0). Bug 4/5 belum direproduksi di Play |
| MS | Setelah panen pertama (panen_1 selesai), Mak Sari meminta {n}=5 petak lagi lewat bubble dialog (bukan toast). Next sekali per save (`guide.mkSariHarvestSeen`); pengingat sesudahnya toast; tidak ada gelap, pemain tetap bisa jalan | DONE-CODE (MS) | (lihat git log: feat(MS)) | Play sebagian: bubble tampil dengan dua baris benar ("5 petak"), Next dua kali, flag tersimpan di server (ms_seen). Toast pengingat setelah dismiss belum dilihat; uji ulang di save baru | 
| MS-2 | Bubble Mak Sari di atas dock (`T1Dialog.DOCK_CLEAR` 92 px); tiga tahap sekali per save (panen pertama, bibit ulang, panen semua); ring Garap kuning di garap_5; toast tersemat sampai N petak | VERIFIED by owner (2026-11-24, 09 B16) | feat(MS-2) `77c3e17`, `ddc0230`, `b78b635`, `ede540c` | Owner tes 15 langkah tutorial di Play, 2 menit ke Lv 2. Config bibit = 6 (owner menulis 5), dicatat di 03 4.2c |
| T3 | Seed-out: tanam tanpa bibit memunculkan satu toast Ok "Bibit {crop} habis. Beli di Pak Udin" (dismissible, key `seed_out`), hilang saat Ok atau saat beli bibit (K-72). Baris ini dibuat dari sebutan "Task 3 (seed-out)" di Handoff; tidak ada baris Roadmap sebelumnya | DONE-CODE (Play belum; owner cek di 09 B19) | feat(T3) | Ok toast (09 B15 butir 5) ikut selesai lewat sini. Tidak ada gelap dan tidak memblokir joystick |

## 19. Putaran Playtest 1 (K-53…K-57): dikerjakan sebelum Fase 2

Urutan: A bug → B tutorial → C mancing UI → D quest → E event/pasar. Satu tugas = satu commit. Setiap tugas: Play test Studio dan "Tes AI:" di body commit. selene 0 error dan rojo build exit 0.

| ID | Tugas | Dasar | Selesai kalau | Uk | Status | Commit |
|----|-------|-------|---------------|----|---|---|
| RP1.A1 | Garap: tap = sorot, tap kedua = tanam, titik sama dengan ghost; outline hilang saat keluar mode (#15, #16) | K-53 | Sel tersorot = sel tertanam di 844×390, 667×375, 390×844 | S | DONE-CODE | 24387c5 |
| RP1.A2 | Toast di bawah HUD (12 px) dan di bawah Bubble; pill "Lv n"; buff kosong disembunyikan (#17, #18) | K-53 | Toast tidak menutupi HUD di 3 resolusi | S | DONE-CODE | e0da363, eb39486 |
| RP1.A3 | Marker "!" untuk semua pemberi quest; Bang Jali "Terbuka di Level n" / "Jual / Beli" (ganti 2026-11-23); cek rantai S3 (#6, #14) | K-53 | "!" tampil untuk Nek Ani; S3 bisa dimulai di level yang ditulis | S | DONE-CODE | 3efc8ff, fad8d0f |
| RP1.A4 | Joran di tab Alat; teks Acara tidak terpotong; glyph "A·" diganti (#7) | K-53 | Layout Acara bersih di 390×844 | S | DONE-CODE | 7fa99e3 |
| RP1.B1 | Tutorial panen: 5 Garap, 6 bibit Kangkung ulang, tunggu semua panen, lalu Pak Udin; XP tetap Lv 2 (#1) | K-54 | Alur 4 langkah berurutan, Locale lengkap | M | DONE-CODE | 5645398 |
| RP1.B2 | Tutorial mancing: 3 tangkapan, cutscene hanya di ke-3; umpan cukup 3 lemparan (#2) | K-54 | Tangkapan 1–2 tanpa cutscene | S | DONE-CODE | ece3ceb |
| RP1.C1 | Pakai di Tas, badge Dipakai, chip HUD, auto-ganti umpan + toast, `equippedRod`/`equippedBait` di save (#3) | K-55 | Server validasi; save lama terisi default | M | DONE-CODE | d22ba32 |
| RP1.C2 | Tombol Tarik di slot Tombol Aksi, terpisah dari Pancing (#4) | K-55 | Tarik bisa ditekan; Pancing tidak tertimpa | S | DONE-CODE | 9b998cb |
| RP1.D1 | Pool Harian/Mingguan dengan syarat; "Bantu lahan" pindah ke Season 500 Koin (#5) | K-56 | Tidak ada templat tak eligible; Bantu hanya di Season | M | CEK | — |
| RP1.D2 | Blokir quest yang sistemnya belum ada (M1 sampai R2.2); baris langkah pemain (#10) | K-56 | M1 tersembunyi; tiap langkah punya baris | M | CEK | — |
| RP1.D3 | Pohon Skill: bar bawah dengan Beli; tanpa scroll di 844×390 (#7) | K-56 | Tombol Beli selalu terlihat | S | CEK | — |
| RP1.D4 | Quest Log: tab Main/Side/Harian/Pesanan, dua panel, Tandai, tracker maks 3 (#8, #9, #11) | K-56 | Sesuai 05 Bab 6.8 | L | CEK · F5 | — |
| RP1.E1 | Tombol Event hanya saat event aktif (#12) | K-57 | Tidak tampil saat tidak ada event | S | DONE-CODE | 0368b15 |
| RP1.E2 | Pasar Malam tempat di dunia, Pak Kumis NPC, jual lewat bubble (#13) | K-57 | Tidak ada jual dari menu | M | CEK | — |
| RP1.E3 | Lempar Gelang minigame (= R3.8) | K-57 | Zona 60/30/10; 3 lemparan | M | → R3.8 | — |

---

---

## 20. Putaran Playtest 2 (K-58…K-63 + backlog Fase 2)

Urutan (satu tugas = satu commit, selene 0 error, rojo exit 0):

| ID | Tugas | Dasar | Selesai kalau | Status | Commit |
|----|-------|-------|---------------|---|---|
| RP2.V | Verifikasi putaran 1: Play D1/D2, warning selene, cek server | Hutang | Hasil Play dicatat per item | TODO | — |
| RP2.D2 | Jalan-jalan quest Main + Side, tiap langkah ada baris instruksi | 03 Langkah | Tabel per langkah di laporan | TODO | — |
| RP2.S | Season "Bantu 20 lahan" | K-58 | Progres tersimpan, hadiah 500 Koin | TODO (K-78: hanya saat BANTU_ENABLED = true) | — |
| RP2.G | Gembor Emas (K-62) | K-62 | Pakai di Alat, side_prima memberi item | TODO | — |
| RP2.6–9, 12 | R2.6 Blueprint, R2.7 Akuarium, R2.8 Saung, R2.9 event, R2.12 Tabel Bunga | K-31 | Sesuai GDD, placeholder di Asset Bible 12 | TODO | — |

Tugas yang sama dengan Fase 2 dan 3 tidak dicatat dua kali (dihapus dari tabel ini): RP2.1 = R2.1; RP2.2 = R2.2; RP2.5 = R2.5; RP2.10 = R2.10; RP2.11 = R2.11; RP2.D4 = RP1.D4; RP2.E2 = RP1.E2; RP2.E3 = R3.8. Status ada di Fase 2/3 atau Bab 19.

ID bentrok di Fase 3 sudah diperbaiki: ikon UiAssets = R3.10, UiKit.sheet = R3.11 (2026-11-23).

---

---

## 21. Utang verifikasi (belum dijalankan)

Semua baris di sini berstatus TODO kecuali disebut lain. Tidak ada yang VERIFIED.

| Item | Cara cek | Status | Ditutup oleh |
|------|----------|--------|--------------|
| Tes gerbang hujan 1000 sampel (K-01, K-49) | Simulasi di Studio atau Lune | TODO | R10.3 |
| Siklus ukuran Legenda (K-06, K-47) | 100k sampel Studio | TODO | QA C-6 |
| Telur Mood Hujan (K-05 a, R1.3) | Play: hujan, telur Bagus | TODO | Play |
| Refund kolam 100% (K-09, R1.6) | Play: bongkar kolam, cek koin | TODO | Play |
| Reset Agenda 05:00 WIB (Bab 14.5) | Ubah jam server di Studio | TODO | Play |
| Pill tap pada layar sentuh (F-pill, c5ae313, f70a660) | HP owner atau emulator sentuh | TODO | docs/09 F-section |
| Tabel marker "!" per pemberi (F6) | Play: tiap pemberi, catat jumlah marker | TODO | Bab 21 baris ini |
| Tutorial penuh dari profil baru | Play: akun baru, 13 langkah GDD 16.2 | TODO | Play + HP |
| Jalan quest side (docs/03) | Play: tiap side, catat langkah | TODO | Play |

## 22. Risiko Utama

| Risiko | Penanganan |
|--------|------------|
| Pace terlalu cepat/lambat (A-19) | R9.1 sebelum konten Babak 2–3 dikunci |
| HP 4GB tidak kuat dengan 8 lahan penuh | Anggaran aset sejak R4.1, uji R10.3 lebih awal (setelah G1) |
| Aset AI tidak seragam gayanya | Gerbang R4.1 + satu atlas per kategori |
| Animasi/audio tidak bisa diputar karena kepemilikan | Publish atas nama pemilik game yang sama (Asset Bible 3) |
| Dokumen kembali berantakan | Aturan 1.1 #7 + README: satu file per topik, keputusan hanya di Audit Bab 3 |

---

---

## 23. Gerbang rilis (dicatat, belum dikerjakan)

| ID | Gerbang | Status | Ditutup oleh |
|----|---------|--------|--------------|
| GR-1 | Perintah DEV dimatikan untuk akun owner di server live (`Config/DevAccess.LIVE_ENABLED = false`). Audit 2026-11-24: sekarang `true`. Termasuk jalur `!masuk` (masuk gameplay tanpa PLAY, feat MS-2, Bab 17). | TODO | R10.5 |
| GR-2 | Tes otomatis minimal: skrip assert (lune atau Studio) untuk harga `Trade` dan `ShopService.validPack`. Belum ada file tes di repo. | TODO | R10.x (sebelum perubahan ekonomi berikutnya) |
| GR-3 | Loop polling di `GuideController` (0.3 s) diganti event. Dijadwalkan setelah F8. | TODO | setelah F8 |

## 24. Putaran 5: quest (owner playtest 2026-11-24, K-92…)

Satu butir = satu commit. Selene 0 error / 85 warning, rojo exit 0 di tiap commit. Tidak ada Play run; semua DONE-CODE sampai owner cek di 09 B24.

| ID | Tugas | Dasar | Selesai kalau | Status | Commit |
|----|-------|-------|---------------|---|---|
| Q5.1 | Tracker tidak hilang saat quest diambil dari NPC | Butir 1, K-92 | Tracker tetap tampil selama bicara | DONE-CODE | 6e48981 |
| Q5.2 | Satu Quest Log, 4 tab (Main, Side, Harian, Pesanan); tombol dock Pesanan jadi Quest; tombol Quest di kartu pemain | Butir 2, GUI 6.8 | Satu panel, tanpa sheet Pesanan terpisah | DONE-CODE | C3 |
| Q5.3 | Track / Lepas per baris (maks 3); tracker dan panah arah | Butir 3, GUI 6.8, K-94 | Quest bertanda tampil di tracker dengan panah | DONE-CODE | C3 |
| Q5.4 | Turn-in Main dan Side: "siap diserahkan", "!" dan panah ke pemberi, hadiah saat bicara | Butir 4, K-93 | Hadiah hanya dibayar saat bicara | DONE-CODE | f775f63, C3 |
| Q5.5 | Surat Kakek (S2): tombol Baca di tracker, lalu penyerahan | Butir 5, K-95 | S2 selesai dari awal sampai akhir | DONE-CODE (tanpa panah dunia, K-95) | C3 |
| Q5.6 | Hapus baris kosong "Tidak ada Kerja Bakti sekarang" | Butir 6, K-96 | Kerja Bakti hanya muncul saat aktif | DONE-CODE | C3 |
| Q5.7 | Lv 5 Kanal Barat: baris level-up menyebut Kak Fajar; Kak Fajar "!"; quest masuk tracker | Butir 7, K-97, K-94 | Pemain tahu harus menemui Kak Fajar | DONE-CODE | f775f63, C3 |
| Q5.8 | M6 Dapur: craft Tungku di Meja Crafting → pasang di lahan → masak di Tungku (Aksi) → makan. Walk M1–M9 dan S1–S9 di atas kertas | Butir 8, K-95, K-103 | M6 punya panah tiap langkah; celah lain di `docs/reports/Quest_Pointer_Walk` jadi TODO | DONE-CODE untuk M6; celah lain = R5.8c–e | 820abd7 |
| R5.8a | Craft Tungku di Meja Crafting (resep baru, Tier 1 tidak lagi dibangun langsung dari bahan) | Butir 8, K-95 | Resep tungku ada di Mining, `DapurBuild` memakai item tungku | DONE-CODE, Play belum (K-101) | R5.8a |
| R5.8b | Aksi dapur dekat Tungku (tombol Aksi membuka dapur, bukan dock) | Butir 8, K-95, K-102 | Tombol Aksi muncul dekat Tungku dan membuka panel Dapur; tombol Dapur di dock hilang | DONE-CODE, Play belum | 95e3313 |
| R5.8c | Isi `target` langkah yang sudah punya tempat: M2 s3 (Meja Crafting), S4 (pak_amran), S1 s1 (pak_udin), S3 s1 (bang_jali) | Walk butir 8, GAP-C dan GAP-E | Panah ke NPC atau Meja pada langkah itu | TODO | — |
| R5.8d | Tempat dunia untuk langkah tanpa objek (hutan, kolam, sungai, kandang, petak, warung, sumur, bubu, Kanal Timur, Gerobak) | Walk butir 8, GAP-B | Nama objek di Workspace untuk tiap tempat | TODO (perlu nama dari Studio/owner) | — |
| R5.9 | Dock 4 tombol (Garap, Hias, Tas, Quest); Kolam pindah ke ubin ≡ dan tombol Aksi dekat kolam; satu slot Aksi dengan prioritas (GUI 05 4.7) | Owner 2026-11-24, K-104 | Dock hanya 4; Aksi tampil satu per waktu; urutan prioritas sesuai 4.7 | DONE-CODE, Play belum | — |
| R5.8e | Panah untuk tombol HUD (Papan, Hias, Dapur) | Walk butir 8, GAP-A | Keputusan: sorot tombol atau cukup teks | TODO (keputusan owner) | — |

## Needs asset: genangan (K-135)

- **Puddle model/texture (real, replaces placeholder):** dipasang sebagai `ReplicatedStorage/Assets/Puddle` (Part atau Model). Dibutuhkan: ukuran sekitar 5–8 studs diameter (sesuai placeholder), rata (tinggi ≤ 0,15 studs), reflektif (tampak air), tepi transparan (lembut, tidak keras). Tanpa template, placeholder dipakai. Tidak perlu ubah kode saat diganti. Status: PENDING (belum dibuat).

## Needs asset: gambar item (UI-4, K-122, owner 2026-11-24)

Belum ada `UiAssets.THUMBS` untuk item mana pun (tabel kosong). Sampai gambar diunggah, Tas dan token terbang memakai ikon kategori (GUI 05 4.12). Tidak ada id aset yang dibuat. Isi `UiAssets.THUMBS[id] = "rbxassetid://…"` untuk tiap id di bawah; satu isian mengganti semua varian (kualitas, ukuran) dari id itu.

| Kategori | Id yang perlu gambar (dari Config) |
|----------|-----------------------------------|
| Crop, hasil panen | kangkung, bayam, tomat, sawi, jagung, ubi_jalar, singkong, cabai, padi, jerami, stroberi, pisang, daun_pisang, tebu, jahe, kopi, teh, melati, mangga, durian, jagung_ungu, tomat_kuning, semangka_kotak, cabai_pelangi, stroberi_putih, pisang_merah |
| Bibit (`seed_<crop>`) | seed_ untuk tiap crop di atas |
| Ikan | wader_cakul, betok, sepat, lele, mujair, nila, tawes, gurame, patin, gabus, baung, jelawat, toman, tapah, sidat, semah, belida, gurame_raja, belut_emas, ikan_dewa |
| Olahan (Dapur) | papan, bata, semen, pakan_jagung, tumis_kangkung, tumis_bayam, sambal_tomat, sup_ubi, jus_jagung, keripik_singkong, ikan_early_goreng, telur_asin, selai_stroberi, pepes_ikan_mid, nasi_goreng_spesial, es_tebu, gulai_telur, salad_sawi, kue_pisang, kopi_tubruk, teh_melati, es_krim_durian, durian_goreng, kopi_susu_gula_aren, nasi_padang_mini, ikan_late_bakar, salad_buah |
| Ternak | ayam, bebek, sapi |
| Bahan | kayu, bambu, batu, tanah_liat, pasir, besi, semen, papan, bata, keramik, tanah, atap_ijuk, ijuk, genteng, kaca, anyaman_bambu, bambu_wulung, kayu_jati, batu_kali, tebing_tanah, pinggir_kali, pohon_aren, pohon, rumpun_bambu, cacing (umpan), jangkrik (umpan), pelet (umpan), udang_kecil (umpan) |
| Alat | bubu_bambu, bubu_kayu, bubu_besi; joran dan alat dari Config/Fishing dan Mining (periksa daftar lengkapnya sebelum mengunggah) |

Daftar ini dibaca dari grep Config, bukan dari daftar lengkap Items; periksa sebelum unggah. Varian kualitas dan ukuran (Biasa/Bagus/Prima, S/M/L) tidak perlu gambar sendiri.
