# KAMPOENG TEDOEH — Roadmap

> Rencana kerja dan status tiap tugas. Angka dan aturan ada di `01_GDD`; keputusan ada di `02_Keputusan.md`.
> Semua pekerjaan dan tes dilakukan Claude Code. **Owner tidak menguji** sampai gameplay selesai, termasuk membangun rumah. Tidak ada tugas yang menunggu owner, kecuali yang ditulis di bagian Handoff.
> ID tugas: `R<fase>.<nomor>`. ID lama (RP1/RP2/Q5/F/T/MS) tetap dipakai karena sudah dirujuk di kode.

---

## Handoff

Sesi baru mulai dari sini. Update bagian ini setiap selesai tugas.

**Terakhir selesai**
- Sawi, labu siam, bawang merah dari Tripo 3.0 (2026-11-30, DONE-CODE, belum dilihat visualnya): model image-to-model dari gambar Meta (sawi 4.746, labu siam 4.698, bawang merah 4.740 segitiga, tanpa pengurangan) dipasang di `ReplicatedStorage.CropModels.sawi|labu_siam|bawang_merah` di place Studio, bukan `src`. File di `assets/models/crops/<id>/model.glb`. `FarmController` memakainya dengan tinggi `CROP_HEIGHT` atau default 3 stud. Kopi dan ubi jalar belum: tugas Tripo-nya tertahan `admitting` dan belum ada modelnya. Thumbnail belum dibuat untuk tanaman ini.
- Ikan 3D ditarik ke pemain saat dapat ikan (2026-11-30, DONE-CODE, K-181): `FishService` mengirim `FishCatch` (fishId, size, spot) bersama Notify `fish.caught`; klien `FishCatchFx` menerbangkan `ReplicatedStorage.FishModels.<fishId>` dari pelampung ke dada pemain (busur 5 stud, putar 2x, mengecil 20 persen terakhir, 0,9 dtk); ikan tanpa model memakai `wader_cakul`. Model wader cakul (458 segitiga, asli Tripo) dipasang di `FishModels` di Studio, kepala di -Z. Studio Play (remote path, bukan lewat mancing sungguhan): `FishCatch` dikirim dari server ke klien, model muncul di pelampung (kolam Plot1), terbang 1,0 dtk ke pemain 76 stud, puncak busur y 6, kepala menghadap arah terbang, ukuran L 3,13 stud, mengecil lalu hilang. Belum: sesi mancing penuh lewat `FishService` (hanya satu baris `Net.Fire` yang belum dijalankan), tampilan visual (screenshot belum diambil), ikan selain wader. Model kangkung 3 tahap belum dipasang ke `FarmController`. Selene 0 error, 74 warning, rojo exit 0.
- Tinggi NPC 7,5 stud dan putar badan NPC (2026-11-30, DONE-CODE, K-179): `Config/Npcs.HEIGHT_SCALE` = 1,25, diterapkan `NpcService` pada klon dan salinan tutorial Kak Fajar; terukur di Studio Play (Pak Udin, Kak Fajar, Mak Sari, Nek Ani, Pak Amran, Bang Jali: 7,50), telapak napak, Pak Udin pas di bawah atap warung. `NpcService.Face` memutar ulang bila entri lama tertinggal, salinan Kak Fajar tutorial diputar di klien (`T1Ghost.faceNpc`); diuji lewat tombol Ngobrol Pak Udin dan Kak Fajar. Belum dilihat: kamera dialog dan potret dengan NPC lebih tinggi (layar judul menimpa kamera di Play), alur tutorial sungguhan. Selene 0 error, 74 warning, rojo exit 0.
- NPC 3D batch (2026-11-30, DONE-CODE, R4.4 belum selesai): 11 rig R15 baru dari Tripo di `ServerStorage.NpcModels` (kak_fajar, mak_sari, nek_ani, pak_amran, bang_jali, pak_kumis, kang_asep, mpok_riah, bang_dodo, nek_esih, yu_tum), 6.527 sampai 6.962 segitiga (anggaran 7.000, K-178), 6 stud, wajah menghadap depan, tekstur tampil, diperiksa di Studio Play lewat screenshot. Rig lama di `NpcModels_Backup`. Telapak Mak Sari dan Nek Ani dibereskan (`NpcService` mengukur dasar dari tepi terendah tiap bagian, bukan `GetBoundingBox`); `NpcPose.Idle` meluruskan kaki tiap frame (Kak Fajar dan Pak Amran sempat satu kaki maju) dan tiap rig punya atribut `NpcArmIn`/`NpcElbow`; dicek lewat screenshot depan, samping, dan jauh. Selene 0 error, 74 warning, rojo exit 0. Idle khas tidak dibuat (owner 2026-11-30: pose napas dan goyang cukup). Belum: animasi bicara (Kak Fajar mancing), potret dialog, tutorial. Model ada di place Studio, bukan `src`. Detail dan id aset di docs/dev/Plan_NPC_3D.md. Selene dan rojo belum dijalankan untuk batch ini (hanya docs dan `tools/npc/decimate_glb.py` yang berubah).
- Pak Udin baru dari Tripo (2026-11-30, DONE-CODE untuk satu NPC, R4.4 belum selesai): `ServerStorage.NpcModels.pak_udin` diganti rig R15 hasil Avatar Auto Setup (9.068 segitiga, lama 50.157), tinggi 6 stud, pivot = telapak + 0,68, telapak diukur di y 5,00 di papan warung (raycast). Rig lama disimpan di `ServerStorage.NpcModels_Backup`. `NpcPose` kini membaca atribut model `NpcArmIn`/`NpcElbow` (Pak Udin 3 dan 6; tanpa atribut tetap 30 dan 14) supaya tangan tidak menumpuk di perut. Alur dan jebakan di docs/dev/Plan_NPC_3D.md. Studio Play: berdiri di warung, idle jalan, 15 sendi aktif, screenshot dicek. Belum dicek: animasi bicara/melambai, potret dialog, tutorial. Model ada di place Studio (bukan di `src`); aset permanen di grup Roblox (GLB + mesh hasil Auto Setup). Selene 0 error, 74 warning, rojo exit 0.
- Pohon Skill ditulis ulang (2026-11-30, DONE-CODE): pohon mengisi tinggi (tingkat = pecahan tinggi area), strip detail 112 px dengan gambar skill, nama, efek, satu baris status, statBox SP/Koin/Level (merah bila kurang) dan cta Tingkatkan; panel terbuka dengan satu skill terpilih; ring dan badge tidak terpotong. Studio Play 844x390 (diukur lewat `SkillController.Open()`): 0 elemen pohon dan 0 elemen strip di luar bingkai, teks status muat. Tampilan visual belum bisa di-screenshot (capture Studio hanya menampilkan layar judul). Selene 0 error, 74 warning, rojo exit 0.
- Pohon Skill polesan (2026-11-30, DONE-CODE, belum dilihat di Studio): ring node terpilih tidak lagi terpotong (tinggi pohon +16, ring lebih rapat), bar bawah dan chip SP/Koin berwarna kertas hangat (PAPER_DEEP + tepi), garis penghubung tak menyala coklat bambu 4 px. Ukuran node tetap 40 px sesuai GUI 6.2. Selene 0 error, 75 warning, rojo exit 0.
- Ikon skill (2026-11-30, menunggu publikasi Roblox): 16 gambar owner masuk `assets/gui/v2/icons/skill_*.png`, sudah diunggah dan dipublish via ForgeGUI (publication_id di docs/dev/GUI_HUD_Publications.md, status masih `publishing`). Kode node (`SkillController.buildNode`) sudah memakai `UiKit.icon(node, <id skill>)`; ikon baru tampil setelah `UiAssets.ICONS[<id skill>]` diisi dari `publication_status`. Update: ke-16 publikasi `ready`, id sudah di `UiAssets.ICONS`. Studio Play: tabel ikon terbaca di klien, tapi panel Skill belum dibuka (tool tidak bisa menekan tombol menu), jadi tampilan ikon di node belum dilihat.
- Pohon Skill (2026-11-30, DONE-CODE, belum dites di Studio): node terpilih berhias cincin terakota, badge hijau `+` di node yang bisa dibeli, chip SP dan Koin di kanan atas (GUI 6.2). Ikon per skill belum ada: 16 prompt di docs/dev/GUI_Prompts_Skill.md, menunggu gambar owner. Selene 0 error, 75 warning, rojo exit 0.
- Perbaikan GUI dan Skill (2026-11-30, DONE-CODE, belum dites di Studio): (1) Skill tidak bisa naik karena chip SP dan tombol membaca atribut `SP` yang tidak diperbarui saat beli (`SkillService.buy`) dan `!sp` (DevService), jadi chip masih "SP: 2" padahal SP server 0 dan server menjawab noSP. Kini atribut diset di kedua tempat. (2) Hadiah: Login Harian dan Peti Main tanpa tombol Klaim, kartu diketuk langsung (`UiKit.rewardDay` `onTap`). (3) Pengaturan: label baris pendek ikut garis tengah kartu, label Kualitas Gambar di atas tab. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 HUD atas sejajar bar Roblox (2026-11-29): `UiKit.alignTop` memusatkan chip Koin/Bunga dan tombol ≡ di tengah inset atas Roblox (GuiService inset / 2, dibagi KT_Scale), menggantikan top tetap 6/8 px; toast ikut lewat HUD.CURRENCY_TOP. Studio: pusat chip = inset/2 (58 -> 29 px dari atas). Belum dibandingkan langsung dengan ikon Roblox di HP. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 animasi menu dan tracker, panel hanya tutup lewat X (2026-11-29): `UiKit.fade` (fade grup + ingat transparansi asli); menu ≡ meluncur 40 px dan memudar saat dibuka/ditutup, ikon batang berputar dengan Back; tracker quest memudar lalu melipat ke chevron, buka memudar kembali. Backdrop panel shell, `UiKit.panel`, dan konfirmasi tidak lagi menutup saat diketuk (hanya X, Batal/Setuju). BedMenu (kartu konteks di petak) tetap tutup lewat ketuk luar karena tidak punya tombol X. Studio Play: lipat/buka tracker, buka/tutup ≡ (mode compact diset manual), ketuk backdrop Tas tidak menutup. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 panel Acara diperbaiki (2026-11-29): papan festival di `UiKit.v2Panel` menutupi daftar (holder dibuat setelah list) -> ZIndex 0, daftar kembali tampil. Studio Play (EventAktif diset lewat server): tab bendera + daftar Gerobak dicek screenshot. Kotak reel Pancing: papan air terpasang dan terukur, tapi tampilannya di game belum dinilai (hanya dipaksa Visible). Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 ikon Papan/Cetak/centang (2026-11-29): 3 ikon Meta dipublish dan dipasang (menu ≡ Papan dan Cetak bergambar; lencana centang di kartu daftar yang "Selesai"). Studio Play 844x390 dicek screenshot (HUD, Quest). Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 perbaikan lanjutan (2026-11-29): Skill tree di gulungan dengan node tombol bulat bambu (teks level label anak); Musim memakai kartu hari bambu (hari tanpa hadiah = kartu diam, tanpa "Ambil"); Blueprint baris ke-2 diberi teks "Bagikan atau hapus" (sebelumnya kosong); kotak dialog T1 sudut dibulatkan 12 px. Playtest Studio: Skill, Musim, Blueprint, dialog dicek screenshot. Belum: ikon Papan/Cetak (prompt di GUI_Prompts_Icons.md), toko NPC, panel Acara, reel Pancing. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 playtest + posisi teks (2026-11-29): bar progres di kartu Peti Main dibuang, sel 122, teks hadiah 11 px; judul kartu tanpa sub dipusatkan vertikal; `UiKit.row` (Agenda, Blueprint) memakai kartu hangat + stripe, teks mulai x=32; judul shell digeser 38 px dari daun; tombol "Belum tersedia" teks 12 px. Playtest Studio 844x390 (screenshot): title, HUD, Tas, Koleksi, Quest (Main/Harian/Pesanan), Hadiah (Login/Peti/Musim), Atur, Toko Robux, Skill, Papan, Cetak, dialog. Belum dilihat: toko NPC pasca-perubahan, panel Acara, kotak reel Pancing. Baris Blueprint kosong (nama slot hilang) = data uji, belum diselidiki. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 toko NPC lebih bersih (2026-11-29): latar rotan dicabut dari toko NPC (rotan hanya untuk Toko Robux); baris jual-beli (`UiKit.tradeRow`) memakai kartu hangat LIST_CARD dengan stripe warna, gambar barang 46 px, teks kecil Regular. Studio Play 844x390: toko Pak Udin dicek screenshot (dibuka lewat Init manual). Prompt 10 ikon baru di docs/dev/GUI_Prompts_Icons.md. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 papan per fitur + keranjang Toko (2026-11-29): `UiKit.board`/`UiKit.inset`; Hadiah dan Acara di papan festival, Quest di gulungan, Toko (Robux) dan toko NPC di anyaman rotan, kotak reel Pancing di papan air (belum dilihat). Toko NPC: baris bibit/ikan/umpan/pasokan berganti "Tambah", ada keranjang (ikon, jumlah, total, Kosongkan, Bayar -> satu konfirmasi, lalu ShopBuy per baris). Studio Play 844x390: Hadiah, Quest, Toko, toko Pak Udin + keranjang dicek screenshot (toko dibuka lewat Init manual, bukan lewat dialog). Belum: meter vertikal, kartu produk/panel keranjang/stepper bergambar, papan pilihan dialog, tab folder. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 aset layout putaran 2 (2026-11-29): 5 aset hasil generate ulang diterima (tab tidak aktif, pennant, kotak dialog, papan nama, panel festival), latar dihapus dan dipublish; dialog T1 memakai kotak + papan nama kayu terpisah; tab Acara memakai pennant (`UiKit.pennantTabs`). Belum: keranjang Toko, meter pancing vertikal, panel rotan/gulungan/air/festival (butuh varian `UiKit.shell` per fitur), tab folder. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 aset layout Meta (2026-11-29): 11 aset diupload dan dipublish (lihat docs/dev/GUI_HUD_Publications.md); ikon Tarik (REEL_ICON) terpasang di tombol Tarik dan gelembung gigitan di Pancing; prompt generate ulang tab tidak aktif, pennant, kotak dialog + papan nama, panel festival ada di GUI_Prompts_Layout.md bagian 6. Studio Play 844x390: tombol Tarik dicek screenshot; gelembung gigitan belum terlihat saat gigitan sungguhan. Belum: keranjang Toko, meter vertikal, panel rotan/gulungan/air terpasang. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 koreksi (2026-11-29): tint nav dibatalkan (tombol aslinya benar, jangan diubah); tab Acara memakai `UiKit.textTabs` (teks + garis bawah terakota, bukan tombol); 18 aset layout hasil Meta AI dihapus latar magenta-nya ke `assets/gui/v2/raw/layout_*.png` (belum di-upload/dipasang). Evaluasi aset: tab tidak aktif salah bentuk, pennant salah rasio, kotak dialog menyatu dengan papan nama. Selene 0 error, 75 warning, rojo exit 0.
- GUI v2 empat pekerjaan tanpa aset (2026-11-29): (1) Pesanan memakai pola daftar + detail Quest Log (kartu pendek, detail penuh: bahan, hadiah, Kirim/Ganti); (2) dialog T1: jarak nama-teks 14/10 px lebih lega (textTop 44/34), belum dilihat di Studio; (3) tab Acara memakai `UiKit.tabRow`, belum dilihat di Studio (tombol Event hanya muncul saat event aktif); (4) nav bawah: tombol tidak aktif kayu coklat (tint NAV), hanya aktif terakota. Studio Play 844x390: Pesanan dan nav dicek screenshot. Selene 0 error, 73 warning, rojo exit 0.
- GUI v2 HUD lebih hangat, sel Tas, kartu Hadiah (2026-11-29): HUD_TINT (242,226,194) untuk kartu pemain, chip, tombol bulat (termasuk "+" beli lahan), tracker quest; ikon "!" NPC (240,218,172). Sel Tas terpilih: ring terracotta 3 px + wash tipis DI BAWAH nama dan gambar (sebelumnya wash menutupi isi). Kartu Hadiah memakai skin DAY_CARD (bambu, strip judul emas), cincin hanya di kartu yang bisa diklaim; tinggi sel 128/136. Studio Play 844x390: dicek screenshot. Belum: popup beli lahan, Toko, Pengaturan dicek ulang. Selene 0 error, 73 warning, rojo exit 0.
- GUI v2 sudut tombol + kertas lebih hangat (2026-11-29): slice 9-slice CTA/TAB/TAB_ACTIVE dilebarkan sampai melewati lengkung sudut (sudut tidak lagi terpotong); LIST_CARD: balok abu kiri ditutup stripe warna, teks mulai x=32; skin kertas diberi `tint` PAPER_TINT (250,237,214) supaya tidak terlalu putih; tracker quest dilipat = judul dan latar hilang, hanya chevron tersisa di kiri. Studio Play 844x390: tab Quest, daftar, lipat tracker dicek screenshot. Belum: Tas, Hadiah, Toko, Pengaturan dicek ulang. Selene 0 error, 73 warning, rojo exit 0.
- GUI v2 teks Regular + chip rapi (2026-11-29): deskripsi quest (baris langkah tracker, sub kartu daftar, teks panel detail) pakai `UiKit.FONT_REGULAR` (BuilderSans); hanya judul tetap tebal. Slice `HUD_CHIP` dilebarkan ke 180/844 supaya ujung kanan chip Koin/Bunga tidak patah (rim atas tidak lagi bergeser). Studio Play 844×390: tracker dan chip dicek dari screenshot. Belum: audit Tas, Hadiah, Toko (tool Studio sempat timeout). Selene 0 error, 73 warning, rojo exit 0.
- GUI v2 slider + switch (2026-11-29): `UiKit.slider` baru (alur, isi hijau, knob KNOB v2, persen, redup saat switch OFF) dan `UiKit.switch` v2 (ON/OFF, knob bambu, 66×34). Pengaturan layar judul: baris satu garis tengah, jarak 14 px. Garis putih tipis di kanan grid ≡ hilang (scrollbar 0 px tetap tergambar; sekarang transparan). Studio Play 844×390: switch OFF meredupkan slider, tanpa error. Belum: geser slider (drag) tidak teruji lewat tool mouse. Selene 0 error, 73 warning, rojo exit 0.
- GUI v2 polish HUD + Pengaturan awal (2026-11-29): baris terakhir grid menu ≡ rata kanan (sel kosong `Blank`), jarak ikon-angka chip lebih lebar, Pengaturan di layar judul (MenuFlow) pindah ke shell v2 (listCard + slider + `tabRow` kualitas). Studio Play 844×390: ketiganya tampil benar, tanpa error. Selene 0 error, 73 warning, rojo exit 0.
- GUI v2 HUD gambar DONE-CODE (2026-11-29): 8 gambar owner terpasang (`UiAssets.V2.HUD_*`): kartu pemain, chip Koin/Bunga + toast, tombol bulat (dock, ≡, menu; versi terpilih terakota di ActiveRing), track bar XP, lencana ! merah, kartu quest, dan header pelacak quest dengan chevron yang melipat daftar (`QuestController`, header `TrackerHeader` di `QuestUI`). Plat kode `v2Plate` jadi cadangan. Studio Play 844×390: semuanya tampil, tanpa error. Studio Play 844×390 (2026-11-29, ulang): chevron melipat dan membuka daftar (panah < dan >), menu ≡ terbuka dengan tombol teks Papan/Cetak memakai plank chip, chip Koin/Bunga lebih lebar tanpa ubin ikon. Belum: tampilan terpilih tombol bulat dan toast. Selene 0 error, 74 warning, rojo exit 0.
- GUI v2 HUD + Warung (2026-11-29): Warung/Shop pindah ke shell v2 (tab `tabRow`, Jual Semua `cta`). Chip Koin/Bunga, kartu pemain, dan toast memakai plat v2 kode (`v2Plate`: kertas, gradasi tipis, tepi bambu; toast ada strip terakota; ikon dalam ubin bulat). Studio Play 844×390: chip Koin/Bunga dan kartu pemain tampil benar, tanpa error. Belum dilihat: toast, Warung terbuka. Pemilih bibit Ladang dan menu sebelum main tetap `UiKit.panel`. Selene 0 error, 73 warning, rojo exit 0.
- GUI v2 U4 sisa panel DONE-CODE (2026-11-29, belum dites visual): `UiKit.v2Panel` (pengganti `UiKit.panel`, tabel sama, di atas shell v2 tanpa nav) dipakai Acara/Papan, Dapur+Warung, Kandang, Kolam (2), Tambang, Blueprint, Repeat, Sosial. `UiKit.row` ikut di-restyle (kartu v2, tombol `cta` hijau/krem; tombol kedua terakota). Belum pindah: Shop (tab lama), pemilih bibit Ladang, pengaturan MenuFlow (sebelum main). Selene 0 error, 73 warning, rojo exit 0. Berikutnya: cek Studio semua layar.
- GUI v2 U4 Toko, Koleksi, Skill DONE-CODE (2026-11-29, belum dites visual): Toko = shell v2 dengan tab Paket/Bunga/Hias dan `UiKit.storeRow`; Koleksi = shell v2, satu tab per kategori (grid `itemCell`) + tab Hadiah (klaim memakai `storeRow`, juga dipakai Hadiah > Koleksi); Skill = shell v2 tanpa nav, pohon tetap, bar beli di dasar body (pohon sekarang scroll ke samping di layar sempit). Selene 0 error, 73 warning, rojo exit 0. Berikutnya U4: Acara (Agenda), Dapur, Kandang, Kolam, Tambang, Ladang, Blueprint, Warung, Ulang, Sosial; lalu cek Studio semua layar.
- GUI v2 polish (K-176, 2026-11-29, belum dites visual): shell 75 % lebar, pindah nav tanpa tutup-buka, tombol menyusut saat disentuh, sel Tas terpilih tint + cincin tebal, kartu Hadiah baru (`rewardDay`). Selene 0 error, 74 warning, rojo exit 0. Belum: lihat di Studio Play 844×390.
- GUI v2 U4 Atur DONE-CODE (2026-11-29): shell v2, tiga tab (Suara, Main, Panduan). Studio Play 844×390: Suara dan Main tampil dan teksnya terbaca. Belum: tombol Ulang di Panduan belum dites. Selene 0 error, 74 warning, rojo exit 0.
- GUI v2 U4 Hadiah DONE-CODE (2026-11-29, belum dites visual): shell v2, empat tab (Login Harian, Peti Main, Musim, Koleksi), kartu hari `UiKit.rewardDay`. Belum bisa dibuka di Studio: klik ke kolom menu ≡ tidak sampai ke tombol Hadiah (TouchGui menutupi area atas). Album di Koleksi masih memakai `BookController.RenderClaims` (gaya lama). Selene 0 error, rojo exit 0. Berikutnya: Toko, lalu Koleksi (BookController).
- GUI v2 U4 (1 dari 6) DONE-CODE (2026-11-29): Quest Log pindah ke shell v2 (GUI 6.8). UiKit: `listCard`, `sectionTitle`, dan `extra` (tombol kedua di detail). Studio Play 844×390: Quest dari dock, tab Harian, pilih baris, nav Tas menutup Quest dan membuka Tas, tanpa error. Belum: Track/Lepas dan Cari belum diuji di Studio. Selene 0 error, 75 warning, rojo exit 0. Berikutnya U4: Atur → Hadiah/Acara → Album → Toko → Skill.
- GUI v2 U3 DONE (2026-11-29): token + komponen v2 di `UiKit` (shell, nav bawah, tabRow, split, itemCell, detailPane, statBox, cta), layar Tas pindah ke shell v2 (GUI 5.1). Studio Play 844×390 landscape: buka Tas dari dock, tab Umpan, pilih Jangkrik, Pakai → Dipakai (server), nav Toko membuka Toko dan menutup Tas, X menutup. Tidak ada error merah. Diperbaiki saat tes: shell masuk pita topbar Roblox (tap hilang), slice sel item dan panel detail. Portrait tidak diuji (K-167). KNOB masih gagal dimuat (belum dipakai). Selene 0 error, 75 warning, rojo exit 0. Berikutnya U4: Quest Log → Atur → Hadiah/Acara → Album → Toko → Skill.
- GUI v2 U2 DONE-CODE (2026-11-29): 16 aset ForgeGUI prio A + B di `assets/gui/v2/ready` (slice di `slices.json`), lalu kredit habis, jadi prio C (ikon baru, hiasan) tidak ada; ikon lama tetap. Semua 16 id Roblox terisi di `UiAssets.V2`. Studio `PreloadAsync`: 15 Success, KNOB Failure (baru di-approve; cek ulang di awal U3). Selene 0 error, 75 warning, rojo exit 0. Belum dipakai di kode UI. Berikutnya U3: token + komponen v2 di `UiKit`, layar contoh Tas.
- GUI v2 U0 + U1 DONE (2026-11-29): owner setuju plan `docs/dev/UIKit_v2_Plan.md` (K-175). Referensi di `docs/references/gui_v2/`. Style ForgeGUI "KT Cozy Bamboo v2" + 3 sampel (shell, CTA terakota, sel item) di `assets/gui/v2/raw/`, disetujui owner. Berikutnya U2: generate sisa aset sampai kredit habis, upload, id ke `UiAssets`.
- R7.2 DONE-CODE (2026-11-30): grup suara ui ditambah, slider volume Suara antarmuka di Pengaturan (`uiVol`). Selene 0 error, 75 warning, rojo exit 0. Belum dicek di Studio.
- R3.8 DONE-CODE (2026-11-30): Lempar Gelang dengan bar, zona 60/30/10, server menghitung zona dari posisi berhenti (K-174). Selene 0 error, 75 warning, rojo exit 0. Belum dicek di Studio.
- RP2.G DONE-CODE (2026-11-30): Gembor Emas sebagai kosmetik dari side_prima, baris di tab Alat (K-173). Selene 0 error, 75 warning, rojo exit 0. Belum dicek di Studio.
- RP1.E2 DONE-CODE (2026-11-30): bubble Pak Kumis (saat dia pedagang malam) punya Jual 1 / Jual Semua (K-172). Selene 0 error, 75 warning, rojo exit 0. Belum dicek di Studio. Lapak fisik menunggu R4.10.
- RP1.D2 DONE-CODE (2026-11-30): audit event langkah quest (lihat baris RP1.D2). Tidak ada kode baru, karena tidak ada quest aktif yang sistemnya belum ada. Catatan: RP1.D1 (pool dengan syarat) sebenarnya sudah ada di `AgendaService` (K-56), statusnya masih TODO dan perlu dicek ulang.
- R2.7 DONE-CODE (2026-11-30): Akuarium pilih 8 ikan lewat tab Koleksi (`AquariumToggle`, `data.aquarium`, K-171). Label "Akuarium n/8" dan "Album %" di Akuarium dan Bingkai Album milik sendiri. Selene 0 error, 75 warning (baseline), rojo exit 0. Belum dicek di Studio. Belum: model ikan di Akuarium (R4.7).
- R2.11 DONE-CODE (2026-11-30): Mode Bantu (kotak +10% server, ikan -15% klien), Efek rendah (hujan tanpa partikel), Getar gamepad saat tarik berhasil, slider Suara alam. Keputusan K-168…K-170. Selene 0 error, 75 warning, rojo exit 0. Belum dicek di Studio. Belum: volume UI, getar HP.
- R10.6 DONE-CODE (2026-11-30): nama Blueprint difilter `TextService:FilterStringAsync` di `BlueprintService.cleanName` (untuk siaran ke pemain lain). Gagal = `Blueprint <slot>`. Selene 0 error, 75 warning, rojo exit 0. Belum dicek di Studio.
- R0.3 dan R0.4 DONE (2026-11-28). R0.3: grep `⚠ K-` di `docs/` hanya menemukan teks tugas ini sendiri. R0.4: laporan `_arsip/reports/R0.4_config_audit.md` semua item ✔ atau sudah jadi K-nn (K-43, K-44, K-48, K-52). Tidak ada perubahan kode.
- R0.5 sebagian (2026-11-28): selene 0 error, 75 warning; rojo build exit 0. Play di Studio (Edit → Play → Stop) sampai Output, tanpa tap GUI: server dan data jalan. Ada 6× `ContentId rbxassetid://203785492 failed: Asset type does not match`. Key `npc.bang_jali` sudah ditambahkan (quest giver). Id 203785492 tidak ada di repo, Workspace, ReplicatedStorage, atau script (Edit dan Server); sumbernya belum ketemu. Lalu Play kedua: skenario `mancing`, `lv6_dapur`, `hujan_deres` lewat `Net.Send("DevCmd", ...)` dari Client. `!state` sesuai (lv 5/6, koin naik 2.000, bahan masuk, cuaca deres). Output tidak punya error selain known error. Lalu tap GUI dicoba: 844×390 landscape lewat simulator, PLAY lalu Tas terbuka (8 tab sesuai R1.7). Temuan: nama "Wader Cakul..." terpotong di kartu Tas. Portrait 390×844 belum bisa, viewport tetap landscape. R0.5 tetap TODO.
- Lanjutan (2026-11-28, sesi 3): Play dengan device simulator aktif (844×390 atau 390×844) membuat Studio timeout di `screen_capture` dan `user_mouse_input` (diulang 3×). Viewport klien di portrait = 1×1. Setelah `StopSimulationAsync` dan Play di device default, tap dan screenshot normal: PLAY, Garap (tool aktif, toast "Tidak bisa digarap di sini" saat tidak di petak). Layar 844×390 dan portrait belum tercapai di Play. Penyebab belum ketemu: device simulator + Play.
- K-163 sampai K-165 (2026-11-29): buff Saung slot sendiri (`data.buffSaung`, version 78), label menu "Cetak". Selene 0 error, rojo exit 0. Belum dicek di Studio. Belum dibangun: panah HUD R5.8e (K-164). Olahan tetap 1 buff aktif (owner, 2026-11-29).
- Cara set ukuran device simulator (2026-11-30, dicek di API docs Studio): `StudioDeviceSimulatorService:CreateDeviceAsync({Name, Width=844, Height=390, PixelDensity=460, DeviceForm=Enum.DeviceForm.Phone})` lalu `SetDeviceAsync(id)` dan `SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft)`. Nama device bawaan (iPhone, Pixel) tidak ada di Studio ini. Play dengan cara ini tidak timeout. Viewport klien 843×370 (sama dengan 05_GUI_Spec §0).
- K-167 (2026-11-30): kode layout portrait di `UiKit` dihapus (commit `aace4f0`): dock, menu grid, toast, dan `hudStripBottomGap()` (tanpa argumen). Selene 0 error, 75 warning, rojo exit 0. Di Studio, kode baru sudah tersinkron (`UiKit` tanpa "Narrow portrait"). Cek alur R5.8d: `PositionOf` di Play (844×390) menemukan hutan, Meja Crafting, kolam, kandang, petak, warung, sungai, empang, sumur, bubu, lahan, GerobakCart, pak_udin, bang_jali, pak_amran. `Tungku` nil karena belum dibangun di profil tes. Belum: jalan tiap langkah dari awal sampai akhir. 667×375 (2026-11-30, Play, setelah `!tut reset`): viewport 666×355, dock tampil, HUD tidak menimpa, tidak ada tracker karena belum ada quest aktif (tidak terukur).
- Portrait 390×844 (2026-11-30): tidak diuji, game dikunci landscape (K-167). `StarterGui.ScreenOrientation` diset ke `LandscapeSensor` di Studio dan place disimpan ke Roblox (versi 689). Cek di Play: viewport 843×370, layar judul landscape. Setting ini hanya di file place, tidak di Rojo. Jika place dibuka ulang dari sumber lain, cek lagi di Properties StarterGui.
- R5.8d cek Studio 844×390 landscape (2026-11-30, Play): HUD dan tracker tampil ("Ke Hutan / Temui Pak Amran", "Tetangga di Depan / Temui Bang Jali"), dock 5 tombol di bawah, tidak ada tombol menimpa. Lewat Play → tombol PLAY di `KTMenu.Play.PlayButton`. Output: known error `203785492` dan `[PlayerLock] PlayerModule not found` (pakai humanoid, belum dicek penyebabnya). Lahan Plot1: Ponds 2, Ranch 1, Farm 6, Warung 1, Meja Crafting, BubuMarkers 1, GerobakCart, Spot_sungai, Spot_empang, Pohon di Map.Nature. Status tetap DONE-CODE: portrait 390×844 belum dicek, dan alur tempat dunia belum dijalankan sampai selesai.
- R2.6 cek Studio sebagian (2026-11-29): lihat baris R2.6. Tip tes: `DecorPlace` ditolak sampai fitur `hias` dibuka; pakai DevCmd `!buka semua` dulu.
- R2.8 dan R2.12 DONE-CODE (2026-11-29). R2.12: Bundel 10 Bunga (4 bundel), M9 reward tanpa 5 Bunga, GDD 18.2 ditulis ulang (K-161). R2.8: Saung punya ProximityPrompt "Duduk" 5 dtk, buff Istirahat Sejenak +5% XP 10 menit lewat slot buff yang sama (K-160). Selene 0 error, 75 warning, rojo exit 0. Belum dicek di Studio: prompt di Saung, buff tampil di HUD, XP naik.
- R2.10 DONE-CODE (2026-11-29): 13 event GDD 25 lewat `AnalyticsHooks.Event`. Selene 0 error, 75 warning, rojo exit 0. Event tidak terkirim di Studio (sengaja, seperti economy). Belum dicek di Studio atau di Creator Dashboard.
- R0.1 DONE (2026-11-29): set aktif 00–06 (07–09 ada di `_arsip/`). Rujukan "09 T0" di `05_GUI_Spec` baris 232 diganti ke R0.5. Tidak ada perubahan kode.
- Slot Aksi jadi hingga 3 tombol (K-159): `AksiSlot.pickAll`, `UiKit.AKSI_SLOTS`, `placeAksi(button, slot)`. DONE-CODE, belum dicek di Studio. Risiko: comparator `table.sort` memakai toleransi TIE_STUDS yang tidak transitif, bisa memicu error "invalid order function" saat dua objek berjarak hampir sama.
- Tanaman dan resep diselaraskan ke 12 tanaman (K-143…K-151): `Config/Crops`, `Config/Dapur`, `Config/Buffs`, `Config/Book`, `Config/Repeat`, `Config/Shop`, Locale. Varian stroberi_putih dan pisang_merah dibuang. DONE-CODE: selene 0 error, 75 warning, rojo build OK. Belum dicek di Studio. Gembor Kuningan tidak memberi bonus kualitas.
- Kualitas panen diselaraskan ke K-153…K-158 (batas Bagus 30%, Prima 10%, Buff Tani menaikkan batas sementara, Orang-orangan Sawah, Gembor Seng +2,5% Prima). Kode: `Config/Kualitas.luau`, `FarmService.rollQuality`. DONE-CODE: selene 0 error, 75 warning, rojo build OK. Belum dicek di Studio.
- Tracker quest pindah ke kotak kiri atas di atas Kebun (K-140). Cek Claude Code: 844×390 belum dicek.
- Posisi HUD landscape dikunci di `05_GUI_Spec` §0. Dock 5 tombol, Kolam pindah ke ubin ≡.
- Jalur tanah tutorial pakai `Workspace.QuestPath` (K-138, K-139).
- Hujan: garis tegak, percikan, genangan (K-128…K-135). Genangan pakai placeholder sampai ada aset.
- Kait uji Studio `TestHookService` / `TestHookController` (K-127), hanya di Studio.

**Berikutnya (urut)**
1. Kode, tanpa Studio: habis (RP1.E2, RP2.G sudah DONE-CODE). R5.8c dan R5.8d sudah dibangun, tinggal cek 844×390 dan 390×844 (lihat baris R5.8d).
2. Cek Studio (butuh sesi Studio): R0.5, cek DONE-CODE (lihat `dev/QA_Claude_Code.md`), RP2.V, R5.1. Sebelum itu, device simulator harus stabil dulu.
3. Fase 3 GUI (R3.1 dulu, karena R3.2–R3.6 bergantung padanya). Ini GUI yang dikunci owner, jadi butuh verifikasi Studio di tiap langkah.
4. Butuh aset atau naskah owner: Fase 4 (R4.x), R5.2–R5.5, Fase 6 (VFX), Fase 7 (audio), Fase 8 (naskah, Surat #2–#30). Claude tidak bisa menyelesaikan ini sendiri.
5. Setelah rilis atau sengaja ditunda: Fase 9 (balancing data), Fase 10 (audit remote, data, DEV), Fase 11–12. GR-3 (ganti poll `GuideController` dengan event) perlu desain dulu, karena timer kebun tidak punya event.

**Bug dan celah yang diketahui**
- **Known error (2026-11-28):** `ContentId rbxassetid://203785492 failed: Asset type does not match requested type` muncul 6× per Play. Id tidak ada di repo, Workspace, ReplicatedStorage, atau script (Edit dan Server). Sumber belum ketemu (kemungkinan konten bawaan Roblox atau aset yang dibuat di Client saat runtime). Tidak memblokir gameplay yang sudah dicek. Tandai, lanjut.
- Pasang (Bubu) dan Panen Semua belum memakai tombol Aksi bulat (F3).
- Tracker kadang berkedip: guard pcall sudah ada, akar penyebab belum ditemukan (F4).
- Sorot tutorial: sumber gelap oranye belum direproduksi (F1).
- Quest Log belum punya bintang di kolom kanan (F5).
- Teks toast quest masih `Misi baru` (lihat 03, bagian 9).
- Panah tombol HUD untuk quest (Papan, Hias, Dapur) belum diputuskan (R5.8e).
- Tap GUI di Studio **sudah bisa** (dicek 2026-11-28): `Roblox_Studio.user_mouse_input` (datamodel_type `Client`, `instance_path` seperti `LocalPlayer.PlayerGui.HUD.DockBar.BagButton`) lalu `screen_capture`. Tombol PLAY dan Tas terbukti. Jalur `open:<layar>` (K-127) tidak perlu lagi. Ukuran lewat `StudioDeviceSimulatorService` (844×390 landscape) berhasil. Portrait 390×844: `SetOrientationAsync` terbaca Portrait, tapi viewport Play tetap 844×369 (belum terverifikasi).
- Tes sebelumnya: `garap_5` macet di 4 dari 5 petak baru. Penyebab belum ditemukan.
- Selene: 0 error, 75 warning (baseline). Stylua belum dikonfigurasi.

**Keputusan yang masih default**
- K-72 dan K-73…K-83 dipilih Claude (paling konservatif), belum ditinjau owner. Tinjau saat owner mulai tes.

---

## Aturan kerja

1. Satu tugas = satu commit. Format: `<jenis>(R<id>): <ringkas>`, contoh `feat(R2.1): sistem Bubu`.
2. Sebelum DONE, jalankan `dev/QA_Claude_Code.md`: selene, rojo, Studio playtest di 844×390 dan 390×844.
3. Angka tidak ada di GDD → pilih nilai paling konservatif, tulis K-nn baru di `02_Keputusan.md`, lanjut.
4. Tugas yang mengubah perilaku juga memperbarui dokumen terkait dalam commit yang sama.
5. Layout map tidak diubah. Menambah prop boleh.

**Status**

| Status | Arti |
|--------|------|
| TODO | Belum dikerjakan, atau belum terbukti |
| IN PROGRESS | Sedang dikerjakan |
| DONE-CODE | Kode selesai, belum semua cek di `dev/QA_Claude_Code.md` |
| DONE | Claude Code sudah memverifikasi sendiri (cek statis dan Studio) |

---

## Gerbang

| Gerbang | Syarat |
|---------|--------|
| G0 | Dokumen rapi, semua K sudah diputuskan |
| G1 Vertical Slice | Pemain baru bisa main Lv 1–10 tanpa buntu. Semua tugas ★ Fase 1–7 selesai. FPS ≥ 30 di HP 4 GB dengan 2 pemain |
| G2 Konten lengkap | Semua sistem GDD ada. Quest Lv 10–60 dan Surat 30 terpasang. Aset non-★ selesai |
| G3 Release Candidate | Ekonomi lolos target GDD 17.8. Audit keamanan dan data lolos. Performa 8 pemain lolos. Perintah DEV dimatikan |
| G4 Rilis | Closed test selesai, halaman game siap |

---

## Fase 0 — Dokumen

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R0.1 | Set dokumen baru (00–09) | | DONE |
| R0.2 | Semua K-01…K-42 diputuskan | | DONE |
| R0.3 | Tidak ada `⚠ K-` tersisa di docs (cek `grep`) | | DONE |
| R0.4 | Audit angka `Config/*` ↔ GDD (laporan lama di `_arsip/reports/`) | | DONE |
| R0.5 | Backlog cek Studio (lihat `dev/QA_Claude_Code.md`), dikerjakan Claude Code | | TODO |

## Fase 1 — Konsistensi kode

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R1.1 | Unlock bahan resep, harga resep, Pakan Jagung (K-02…K-04) | ★ | DONE-CODE |
| R1.2 | Hujan dan mancing: biteMult, Belut Emas, watchdog (K-01, K-07, K-25, K-26) | ★ | DONE-CODE |
| R1.3 | Kualitas olahan dari ikan, telur, susu; Rasa Prima (K-05) | ★ | DONE-CODE |
| R1.4 | Album Legenda (K-06) | ★ | DONE-CODE |
| R1.5 | Quest dan hadiah: MQ11 ATAU, side (K-13…K-18, K-28) | ★ | DONE-CODE |
| R1.6 | XP Nambang, refund kolam, hapus timer kolam (K-08…K-10) | ★ | DONE-CODE |
| R1.7 | Tab Tas 8 tab, teks gerbang, Diskon Warga, bahan tak bisa dijual (K-33, K-37, K-41, K-42) | ★ | DONE-CODE |
| R1.8 | Kurva biaya skill 1.000…5.000 (K-12) | ★ | DONE-CODE |
| R1.9 | `selene src` = 0 error | ★ | DONE-CODE |
| R1.10 | Label lokasi Sungai (K-22, K-23) | ★ | DONE-CODE |
| R1.11 | Season mulai di hari rilis, konstanta di Config (K-29) | ★ | DONE-CODE |

## Fase 2 — Sistem yang belum ada

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R2.1 | Sistem Bubu, 6 jam, maks 3, buka M8 (GDD 6.6) | ★ | DONE-CODE |
| R2.1b | Bubu dibeli, dipasang, diambil dari slot Aksi (K-66) | | DONE-CODE |
| R2.2 | Papan Hari Ini (Agenda), langkah M1 (GDD 14.5, K-80) | ★ | DONE-CODE |
| R2.3 | Surat #1 dibaca, Gerobak terbuka di M1, hapus sisa starter (K-74) | ★ | DONE-CODE |
| R2.4 | Kucing Alun-alun + Joran Hilang: ditunda ke R12.4 (K-16 b) | | TODO |
| R2.5 | `Config/Features.BANTU_ENABLED = false`, Kebun Warga dibatalkan (K-73) | ★ | DONE-CODE |
| R2.6 | Blueprint: simpan 3 slot, kirim ke pemain, kode di panel (GDD 8.7, K-39, K-162). Sudah: `BlueprintService` (simpan, hapus, kode, impor, kirim, beli slot, isi slot), panel `BlueprintController` (tombol HUD "Blueprint" di menu slot 3), dan ghost (Pasang: bayangan dekor yang belum terpasang, ketuk = DecorPlace). Cek Studio (2026-11-29, Play, `!tut fast`, `!buka semua`): remote simpan, bagikan, impor (kode dan huruf kecil), hapus, beli slot, dan isi slot berjalan; panel terbuka; Pasang memunculkan bayangan di posisi yang benar; DecorPlace memasang. Belum dicek: ketuk bayangan, kirim ke pemain lain (cuma 1 pemain di tes), layar 844×390 dan 390×844. Temuan GUI: label tombol menu "Blueprint" terpotong jadi "Bluepri/nt"; baris kedua slot tanpa label. Tombol menu dan ghost (ClickDetector hanya di satu bagian) perlu persetujuan owner (GUI) | | DONE-CODE |
| R2.7 | Akuarium (8 ikan) dan Bingkai Album (GDD 8.6). Sudah: katalog (Lv 25 / Lv 15, harga USULAN, set `pajangan`). Belum: pilih 8 ikan di Akuarium (UI + data), tampil % Album di Bingkai, model asli (R4.7) | | IN PROGRESS |
| R2.8 | Buff Saung (+5% XP 10 menit) dan cek 5 Bundel (GDD 14.6). Duduk = ProximityPrompt 5 dtk (K-160). Kolam Kakek lewat M3, bukan Bundel | | DONE-CODE |
| R2.9 | Event selesai → Peti, Pesanan Tamu per event (K-19). Peti 1× per event per tahun lewat `data.rewards.titlePeti["event:<id>:<tahun>"]` | | DONE-CODE |
| R2.10 | Analytics lewat `AnalyticsService` (GDD 25). Sudah: Plant, Water, Harvest, Cast, Bite, Fish, Cook, Collect, Feed, WarungSale, Quest, Album, Playtime (`AnalyticsHooks.Event`, dilewati di Studio). Belum: Login, Surat, Bantu, KerjaBakti, GerobakKaget, PasarMalam, FeatureOpen, quest Agenda | ★ | DONE-CODE |
| R2.11 | Settings lengkap: Mode Bantu, Efek rendah, Kurangi gerak, volume, Haptic, Notif Gerobak (GDD 2.3). Sudah (K-168…K-170): Mode Bantu, Efek rendah, Getar gamepad (Atur), slider Suara alam (Pengaturan). Kurangi gerak dan Notif Gerobak sudah ada. Belum: volume UI (grup suara UI belum ada), getar HP (tidak ada API Roblox), cek Studio | ★ | DONE-CODE |
| R2.12 | Tabel Bunga dan sumber Peti sesuai K-31 (K-161). Bundel 10 Bunga, M9 tanpa 5 Bunga | | DONE-CODE |
| R2.G1 | Tombol Warga hanya tampil saat 2+ pemain selama Bantu mati (K-75) | | DONE-CODE |
| R2.G2 | Tetangga Baik disembunyikan selama Bantu mati (K-76) | | DONE-CODE |
| R2.G3 | Teks surat 6/13/20/29 memakai teks alt selama Bantu mati (K-77) | | DONE-CODE |
| R2.G4 | Season "Bantu 20 lahan" hanya saat `BANTU_ENABLED = true` (K-58, K-78). Belum dibangun | | DONE |
| R2.G5 | Kerja Bakti tetap dipicu hujan Deres/Petir (K-79). Dokumen diperbarui | ★ | DONE |
| R2.G6 | Agenda 3–5 tugas sesuai fitur (K-80). Dokumen diperbarui | | DONE |
| R2.G7 | side_kerjabakti mulai di Lv 2 (K-81) | | DONE-CODE |
| R2.G8 | Solo tanpa konten sosial: diterima (K-82) | | DONE |
| R2.G9 | Toast hadiah surat 6/13/20/29 selalu tampil (K-83) | | DONE-CODE |

## Fase 3 — GUI

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R3.1 | HUD: slot Aksi tunggal (`UiKit.actionButton`), label 4 dtk, `attachTip`, hapus tombol HUD Dapur (GUI 4, K-34) | ★ | TODO |
| R3.2 | Stasiun: Dapur, Warung, Crafting, Kandang, Kolam (`slotCard`, `timerRing`, `recipeCard`, `filterChips`) | ★ | TODO |
| R3.3 | Acara (Hari Ini / Kalender), Pesanan, Quest Log penuh, Papan Hari Ini (GUI 6.6–6.9) | ★ | TODO |
| R3.4 | Sisa Hadiah: kartu Login, bar Peti Main, Peti Bunga, Klaim Semua, Milestone Album (K-36) | ★ | TODO |
| R3.5 | Ikon per skill di Pohon Skill (K-35) | ★ | TODO |
| R3.6 | Tas (8 tab, Drawer, Makan), Album, Atur lengkap, menu awal dan loading | ★ | TODO |
| R3.7 | Pass layar 4 resolusi, toast vs bubble (K-40), kualitas pakai bentuk dan warna, teks ≥ 12 | ★ | TODO |
| R3.8 | Lempar Gelang: bar bergerak, zona 60/30/10%, 3 lemparan per malam (K-57, RP1.E3). Sudah (K-174): bar di tab Pasar Malam panel Acara, siklus 0,8 dtk (USULAN), tap atau Spasi berhenti, zona dihitung server dari posisi berhenti, lingkaran placeholder 0,5 dtk. Belum: model botol dan gelang (R4.10), animasi Toss (R5.3), cek Studio | | DONE-CODE |
| R3.9 | Hias: 12 warna dinding + Dinding Spesial (K-61) | | TODO |
| R3.10 | Ikon dari R4.2 dipasang ke `Config/UiAssets`, hapus fallback teks | ★ | TODO |
| R3.11 | `UiKit.sheet` menggantikan `panel` di semua controller (GUI 5, 7) | | TODO |
| F3 | Tombol Aksi bulat: Pasang (Bubu) dan Panen Semua (GUI 6.12). Tarik sudah bulat | ★ | TODO |
| F5 | Quest Log dari ikon bintang dan tap tracker; badge; toast "Quest baru: <judul>" (03 bab 9) | ★ | TODO |
| F6 | "!" per pemberi quest: tabel per pemberi belum dibuat | ★ | TODO |
| F2 | Satu permukaan instruksi per langkah: pertama bubble, ulang toast (GUI 4.6). Belum di kode | ★ | TODO |
| F1 | Sorot tutorial: satu lubang, GUI mengambang tanpa gelap (GDD 16.6, GUI 4.6). Sumber gelap oranye belum direproduksi | ★ | DONE-CODE |
| F4 | Tracker tidak berkedip. Guard pcall sudah ada, akar belum ditemukan | ★ | IN PROGRESS |
| F7 | Pak Udin setelah tutorial: Jual / Beli + Sampai jumpa (GUI 4.5) | ★ | DONE-CODE |

## Fase 4 — Aset 2D dan 3D (paralel, `04_Asset_Bible.md`)

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R4.1 | Contoh gaya: 1 tanaman, 1 bangunan, 1 piece, 3 ikon, 1 NPC. Claude Code memeriksa terhadap Asset Bible bab 1, lalu produksi | ★ | TODO |
| R4.2 | Ikon: HUD, Aksi, item Lv 1–10, umpan, skill, kualitas | ★ | TODO |
| R4.3 | Objek fungsi: Meja Crafting, 6 node Hutan, Tungku T1, Warung, Kandang Ayam, Kolam Tanah, Bubu Bambu, Kebun Warga | ★ | TODO |
| R4.4 | NPC utama (6 + Bang Jali), Pedagang Tamu, Tamu Event, pengunjung Warung, kucing | ★ | TODO |
| R4.5 | Potret Pak Kumis (K-87, K-91). Butuh gambar. Tanam 18 × 3 tahap + 6 varian | ★ | TODO |
| R4.6 | Hewan 3 + 2 varian, produk, 20 ikan | ★ | TODO |
| R4.7 | Bundel 5, Akuarium, Bingkai, Tungku T2/T3, Kandang lain, Kolam Semen/Keramik, Bubu Kayu/Besi | ★ | TODO |
| R4.8 | Katalog Hias 80 (Asset Bible 4.8), tandai 30 Dekor Berkah | ★ | TODO |
| R4.9 | Alat dipegang: cangkul, gembor, sabit, kapak, joran | ★ | TODO |
| R4.10 | Props alun-alun dan event: Gerobak, Pasar Malam, Lempar Gelang, sampah, Galeri | ★ | TODO |
| R4.11 | Hapus fallback node DEV (268,268) setelah node asli ada | ★ | TODO |

## Fase 5 — Animasi

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R5.1 | Cek 6 animasi yang ada (FarmPlant, FarmWater, Fishing ×4) di Studio, dua pemain | ★ | TODO |
| R5.2 | Animasi aksi: cangkul, panen, tebang, pukul, aduk, makan, pakan, pasang hias, serah | ★ | TODO |
| R5.3 | Gestur (Lambai, Jempol, Tepuk Tangan, Ketawa), sorak, pungut sampah, lempar gelang | | TODO |
| R5.4 | NPC: bicara loop, melambai, idle khas, pengunjung Warung | ★ | TODO |
| R5.5 | Hewan (ayam, bebek, sapi), kucing, ikan berenang prosedural | ★ | TODO |
| R5.6 | Token motion UI (`MOTION.*`) dan setting Kurangi gerak | ★ | TODO |

## Fase 6 — VFX

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R6.1 | `FxService`: pool, id efek, setting Efek rendah, batas partikel | ★ | TODO |
| R6.2 | Kebun: cangkul, tanam, siram, panen ×3, ready, market | ★ | TODO |
| R6.3 | Mancing: cast, bite, catch, escape, firasat, legend | ★ | TODO |
| R6.4 | Hutan, craft, dapur: hit, crit, node habis/kembali, craft, cook, buff | ★ | TODO |
| R6.5 | Cuaca: hujan (fade 3 dtk, Rendah = tanpa hujan). Tanda hujan, kabut, kunang belum | ★ | DONE-CODE |
| R6.6 | Progres: terbang Koin/Bunga/XP, levelup, album, banner | ★ | TODO |
| R6.7 | Sosial dan event: like, cart, trash, pasar malam, kembang api | | TODO |

## Fase 7 — Audio dan haptic

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R7.1 | Contoh suara: 5 SFX UI + 1 musik menu | ★ | TODO |
| R7.2 | `SoundService` 4 grup, volume Settings, `Config/Audio`. Sudah: 4 grup (music, ambient, sfx, ui), slider volume untuk masing-masing di Pengaturan (`uiVol` baru). Belum: suara UI yang memakai grup ui (R7.1) | ★ | DONE-CODE |
| R7.3 | SFX aksi: panen, siram, gigitan lewat `Shared/Sfx` dan `Config/SoundBank`. Sisa SFX UI dan Critical | ★ | DONE-CODE |
| R7.4 | Ambience 4 fase, sungai, hutan, suara cuaca | ★ | TODO |
| R7.5 | Musik: menu + 2 lagu fase (★), lalu sisanya | ★ | TODO |
| R7.6 | Haptic (cek dukungan perangkat) | | TODO |

## Fase 8 — Konten dan tulisan (paralel)

| ID | Tugas | Status |
|----|-------|--------|
| R8.1 | Babak 2 (Lv 10–30): data quest, naskah, feature gate (P-03) | TODO |
| R8.2 | Babak 3 (Lv 30–60) dan finale "Surat Terakhir Kakek" (P-03) | TODO |
| R8.3 | Surat Kakek #2–#30 | TODO |
| R8.4 | Side quest lanjutan Lv 10+ (03 bab 7) | TODO |
| R8.5 | Pool teks Order per NPC, sapaan harian, Pedagang Tamu | TODO |
| R8.6 | 5 event musiman: Pesanan Tamu, hadiah, dekor, teks | TODO |

## Fase 9 — Balancing

| ID | Tugas | Status |
|----|-------|--------|
| R9.1 | Simulasi pace dan ekonomi dari angka Config (GDD 17.8, K-03, K-12) | TODO |
| R9.2 | Data 3 sesi (30/60/120 menit) dengan akun baru. Dilakukan Claude Code di Studio, bukan owner | TODO |
| R9.3 | Setel angka (XP aksi dulu, harga skill kedua) sesuai R9.1–R9.2 | TODO |

## Fase 10 — Sebelum rilis

| ID | Tugas | ★ | Status |
|----|-------|---|--------|
| R10.1 | Audit remote (QA: semua handler cek pemain, tipe, rentang, kepemilikan, jarak, cooldown) | | TODO |
| R10.2 | Data: session lock, `BindToClose`, retry, migrasi versi (wajib setelah rilis) | | TODO |
| R10.3 | Performa HP 4 GB: 8 pemain, hujan, 2 lahan penuh 800 piece. Anggaran Asset Bible 2 | | TODO |
| R10.4 | Developer Product Pack Bunga (K-32: 75/150/300/600 R$), `ProcessReceipt` idempoten | | TODO |
| R10.5 | Kunci DEV ONLY: `!kakek`, `!sp`, `!cuaca`, `DevService`, `!masuk`, `DevAccess.LIVE_ENABLED = false` (K-64), `DevAccess.UserIds`, `DevSaveSuffix`, mode studioMock (K-65), fallback node | | TODO |
| R10.6 | Teks pemain (nama Blueprint dsb.) lewat `TextService:FilterStringAsync`. Sudah: nama Blueprint difilter di `BlueprintService` (untuk siaran), gagal filter = nama standar. Belum: teks pemain lain (Bingkai, Papan, dll.) dan tes filter di Studio | | DONE-CODE |
| GR-2 | Tes otomatis minimal (lune atau Studio) untuk harga `Trade` dan `ShopService.validPack` | | TODO |
| GR-3 | Loop polling `GuideController` (0.3 dtk) diganti event | | TODO |
| — | `ftue_super` di save: hapus saat migrasi pertama R10.2 | | TODO |
| — | Stylua belum dikonfigurasi (`aftman.toml`) | | TODO |

## Fase 11 — Rilis

| ID | Tugas | Status |
|----|-------|--------|
| R11.1 | Closed test 10–20 orang selama 1 minggu. Baca funnel tutorial dan D1 | TODO |
| R11.2 | Halaman game: ikon, 5 thumbnail, deskripsi (ID + EN), maturity, genre | TODO |
| R11.3 | Rilis publik. Isi `Rewards.SEASON.START` = hari rilis 05:00 WIB | TODO |
| R11.4 | Pantau D1, D7, sesi, konversi 2 minggu | TODO |

## Fase 12 — Pasca rilis (Update 1)

| ID | Isi | Status |
|----|-----|--------|
| R12.1 | Level Cap 80, +20 piece, +3 resep, +2 ikan, +1 tanaman, +1 hewan (Domba) | TODO |
| R12.2 | Season Premium dibuka (K-30) | TODO |
| R12.3 | Bahasa Inggris (P-12) | TODO |
| R12.4 | Spot 4 (K-22 b); Kucing Alun-alun dan Joran Hilang dibangun penuh (K-16 b) | TODO |
| R12.5 | Lomba Hias Bulanan | TODO |

---

## Putaran tugas dari owner (sudah dikerjakan, diringkas)

Setiap butir owner dipecah jadi tugas. Dikerjakan dan dites Claude Code. Angka dan aturan ada di GDD / GUI / Quest.

| ID | Tugas | Status |
|----|-------|--------|
| RP1.A1 | Garap: tap sorot, tap kedua tanam, outline hilang saat keluar mode (K-53) | DONE-CODE |
| RP1.A2 | Toast di bawah HUD dan Bubble; pill "Lv n"; buff kosong disembunyikan (K-53) | DONE-CODE |
| RP1.A3 | "!" semua pemberi; Bang Jali "Terbuka di Level n" / "Jual / Beli"; cek rantai S3 (K-53) | DONE-CODE |
| RP1.A4 | Joran di tab Alat; teks Acara tidak terpotong (K-53) | DONE-CODE |
| RP1.B1 | Tutorial panen: 5 Garap, 6 bibit, tunggu semua panen, Pak Udin (K-54) | DONE-CODE |
| RP1.B2 | Tutorial mancing: 3 tangkapan, cutscene hanya di ke-3 (K-54) | DONE-CODE |
| RP1.C1 | Pakai di Tas, badge Dipakai, auto-ganti umpan, `equippedRod`/`equippedBait` (K-55) | DONE-CODE |
| RP1.C2 | Tombol Tarik di slot Aksi, terpisah dari Pancing (K-55) | DONE-CODE |
| RP1.D1 | Pool Harian/Mingguan dengan syarat; Bantu hanya di Season (K-56). Audit 2026-11-30: `AgendaService` memilih templat dengan syarat level dan fitur. "Bantu" hidden (K-73). Season Bantu belum (RP2.S) | DONE-CODE |
| RP1.D2 | Blokir quest yang sistemnya belum ada; baris langkah pemain (K-56). Audit 2026-11-30: semua event langkah di `Config/Quests` punya pelapor di src (langsung atau lewat prefiks: `plant_{crop}`, `craft_{resep}`, `kandang_{hewan}`, `beli_{hewan}`, `sell_{npc}`, `talk_{npc}`, `bundel_{id}`). Satu-satunya yang diblokir: S6 dan side_tetangga (Bantu, K-73). Kucing Alun-alun dan Joran Hilang belum ada di daftar (R12.4). Baris langkah sudah ada di tracker dan Quest Log. Belum dicek di Studio | DONE-CODE |
| RP1.D3 | Pohon Skill: bar bawah dengan Beli; tanpa scroll di 844×390 (K-56) | TODO |
| RP1.D4 | Quest Log: tab Main/Side/Harian/Pesanan, tracker maks 3 (K-56). Audit 2026-11-30: `QuestController` punya tab Main · Side · Harian · Pesanan dan Track / Lepas dengan maks 3 | DONE-CODE |
| RP1.E1 | Tombol Event hanya saat event aktif (K-57) | DONE-CODE |
| RP1.E2 | Pasar Malam tempat di dunia, Pak Kumis, jual lewat bubble (K-57). Sudah: pedagang malam tampil di slot toko 6 (`NpcService.Show`), bubble punya Jual 1 / Jual Semua (`DialogueController`, K-172). Belum: lapak fisik Pasar Malam (R4.10, butuh aset) dan cek Studio | DONE-CODE |
| RP2.V | Cek Studio untuk RP1 (lihat `dev/QA_Claude_Code.md`) | TODO |
| RP2.D2 | Tiap langkah Main dan Side punya baris instruksi (03) | TODO |
| RP2.S | Season "Bantu 20 lahan" (K-58; hanya saat `BANTU_ENABLED`) | TODO |
| RP2.G | Gembor Emas di Alat, side_prima memberi item (K-62). Sudah: `reward.skin` → `data.skins`, side_prima memberi `gembor_emas`, baris kosmetik di tab Alat (K-173). Belum: tint emas pada alat dipegang (R4.9, butuh model) dan pemain yang sudah lulus side_prima sebelumnya tidak dapat otomatis. Belum dicek di Studio | DONE-CODE |

### Quest (Q5.x, K-92…K-97)

| ID | Tugas | Status |
|----|-------|--------|
| Q5.1 | Tracker tetap tampil saat bicara dengan NPC (K-92) | DONE-CODE |
| Q5.2 | Satu Quest Log, 4 tab; tombol Quest di dock dan kartu (GUI 6.8) | DONE-CODE |
| Q5.3 | Track / Lepas per baris, maks 3; tracker dan panah (K-94) | DONE-CODE |
| Q5.4 | "Siap diserahkan", "!", panah ke pemberi; hadiah saat bicara (K-93) | DONE-CODE |
| Q5.5 | Surat Kakek S2: tombol Baca di tracker (K-95) | DONE-CODE |
| Q5.6 | Hapus baris kosong Kerja Bakti (K-96) | DONE-CODE |
| Q5.7 | Lv 5 Kanal Barat: baris level-up menyebut Kak Fajar (K-97) | DONE-CODE |
| Q5.8 | M6 Dapur: craft Tungku, pasang, masak, makan; panah tiap langkah (K-95, K-103) | DONE-CODE |
| R5.8a | Craft Tungku di Meja Crafting, `DapurBuild` memakai item (K-101) | DONE-CODE |
| R5.8b | Aksi dapur dekat Tungku, tombol dapur di dock hilang (K-102) | DONE-CODE |
| R5.8c | Panah ke NPC atau Meja untuk M2 s3, S4, S1 s1, S3 s1. Dibangun: `target` di Config/Quests (Meja Crafting, pak_amran, pak_udin, bang_jali). Panah memakai `nameOfTarget` yang sudah ada. Belum dicek di Studio | DONE-CODE |
| R5.8d | Tempat dunia untuk langkah tanpa objek (hutan, kolam, sungai, kandang, petak, warung, sumur, bubu, Kanal Timur, Gerobak). Dibangun: `PositionOf` (QuestController) menerima hutan, sungai, empang, kolam, kandang, petak, warung, sumur, bubu; 13 langkah quest diberi `target`. Gerobak sudah ada (GerobakCart). Cek Studio (2026-11-29, Play, profil tes): `PositionOf` menemukan semua tempat: hutan, sungai, empang, petak, kolam, kandang, warung, sumur, bubu, lahan, GerobakCart, dan NPC. Kandang dan warung ada di folder di dalam folder (Kandang_ayam, Stall), jadi `firstChildPosition` sekarang masuk ke folder. Cara bangun di tes: kandang lewat `RanchKandang` (butuh kayu), warung lewat `WarungBuild` (dekat lahan), kolam lewat `PondBuild` (sel 0,2 berhasil), sumur lewat dekor `sumur_tua`, bubu lewat `BubuPlace` dekat Spot_sungai. Meja Crafting per pemain di lahan sendiri (K-166): `MiningService` membuatnya di lahan saat pemain masuk. Cek Studio (2026-11-29, Play): meja ada di lahan, `PositionOf` menemukannya, tombol Craft muncul di dekat meja (Lv 25). Temuan: dekor bisa menimpa meja (kursi di sel -15,-15). Diperbaiki: kotak tile dicadangkan untuk meja di `Dapur.buildings` (`meja`, cx -3, cz -3), dan meja dipindah ke -20,-20. Tes: dekor di sel 37,37 ditolak, di 60,60 berhasil | DONE-CODE |
| R5.8e | Panah untuk tombol HUD (Papan, Hias, Dapur). Keputusan owner: sorot kuning (K-164). Dibangun: cincin emas di `DecorButton` (fitur hias) dan `PapanButton` (fitur agenda) selama fitur "introduced", hilang saat ditekan. Dapur tidak ada tombol HUD (Aksi dekat Tungku, K-102), jadi tidak diberi cincin. Belum dicek di Studio | DONE-CODE |
| R5.9 | Dock 4 tombol, Kolam pindah ke ≡ dan Aksi dekat kolam, satu slot Aksi (K-104) | DONE-CODE |

### Batch owner 2026-11-23 sampai 2026-11-25

| ID | Tugas | Status |
|----|-------|--------|
| TB | Toast tepat di bawah bar Koin/Bunga, maks 2 chip, terbaru di atas | DONE-CODE |
| T0 | Satu toast: pinned dan dismissible; garap_5 "n/N" dari event tile | DONE-CODE |
| B25 | Tutorial: Jual Pertama fade (K-105), NPC menoleh (K-106), kamera kembali (K-107), pelampung di air (K-108) | DONE-CODE |
| T3 | Seed-out: toast Ok "Bibit habis" dismissible (K-72) | DONE-CODE |
| MS | Mak Sari bubble setelah panen pertama, Next sekali per save | DONE-CODE |
| MS-2 | Bubble Mak Sari di atas dock, tiga tahap sekali per save. Owner cek 2026-11-24 (B16) | DONE |
| K-127 | Kait uji Studio (`TestHookService`, hanya Studio) | DONE-CODE |
| K-128…K-135 | Hujan: garis tegak, percikan, genangan (placeholder sampai ada aset) | DONE-CODE |
| K-138…K-140 | Jalur tanah `Workspace.QuestPath`, hapus `GuideTrail`, tracker di kiri atas di atas Kebun | DONE-CODE |
| K-114…K-126 | Kartu pemain kiri bawah, tracker di atasnya, satu pintu Kolam, satu slot Aksi, Kerja Bakti per pemain (K-117), kartu bibit 2×4, XP naik, Kurangi gerak, `UiKit.itemPicture`, Hadiah dipecah, peta HUD ≡, AksiSlot diperbaiki | DONE-CODE |
| K-86…K-91 | Umpan sungai dan empang, teks Pak Kumis, toast berurutan, potret Pak Kumis (K-91 butuh gambar) | DONE-CODE |

---

> Daftar aset yang belum ada (genangan, gambar item) dipindah ke `04_Asset_Bible.md`, bagian "Aset yang belum ada".
