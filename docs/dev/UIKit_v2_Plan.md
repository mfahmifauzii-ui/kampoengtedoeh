# UIKit v2 — Plan

> Status: **disetujui owner 2026-11-29 (K-175)**. `05_GUI_Spec.md` (§2, §3, §5, §7) diperbarui di commit yang sama dengan kodenya.
> Referensi disimpan di `docs/references/gui_v2/`:
> - `cozy/` (5 gambar) = **gaya** (warna, material, bentuk).
> - `forge/` (17 gambar, game The Forge) = **layout** (struktur panel, navigasi, pola detail).

## 1. Ringkasnya

**Gaya cozy, kerangka The Forge.** Kulit bambu + krem + terakota + daun dari `cozy/`, dipasang di struktur panel The Forge: header lebar, tab berwarna, daftar kiri + detail kanan, dan nav bawah yang sama di semua menu.

| Dari `cozy/` (gaya) | Dari `forge/` (layout) |
|---|---|
| Bingkai bambu dengan simpul, isi kertas krem | Shell panel lebar ±92 % layar, header satu baris |
| Terakota = aksi utama dan tab aktif | Judul kiri, meta/progres di tengah-kanan, tombol X blok di kanan |
| Hijau daun = klaim / sukses, biru = ikan/air, ungu = langka | Daftar atau grid di kiri, **panel detail** di kanan (gambar besar, kotak statistik, deskripsi, satu CTA) |
| Ikon hand-painted, sudut bulat 16, bayangan lembut | Tab berwarna dengan garis bawah aktif |
| Daun dan bunga teratai kecil di sudut header | **Nav bawah** tetap di semua menu (pindah layar tanpa menutup) |
| Font bulat tebal (tetap FredokaOne, GUI §2) | Baris Pengaturan: ikon · judul · keterangan · kontrol (slider, OFF/ON, `< nilai >`) |

Yang **tidak** diambil dari The Forge: latar gelap, aksen logam, dan kepadatan teks. Panel tetap terang (krem di atas scrim gelap 50 %), sesuai GUI §1.5 "Cozy, bukan ramai".

## 2. Token baru (`UiKit`)

Token lama tetap ada sebagai alias sampai semua layar pindah.

| Token | Nilai usulan | Pakai |
|---|---|---|
| `PAPER` | 250, 240, 214 | Isi panel (= `BG` lama) |
| `PAPER_DEEP` | 240, 226, 190 | Panel detail, kotak statistik |
| `WOOD` / `WOOD_DARK` | 214, 164, 64 / 150, 104, 40 | Bingkai, garis pemisah |
| `TERRA` | 196, 100, 64 | CTA utama, tab aktif, tombol X |
| `LEAF` | 112, 160, 70 | Klaim, selesai, ON |
| `SKY` | 74, 140, 196 | Ikan, air, tab Side |
| `PLUM` | 140, 96, 180 | Langka, tab Harian |
| `SCRIM` | 30, 20, 10 @ 50 % | Di belakang shell |
| `RARITY` | Biasa krem · Tidak Biasa hijau · Langka biru · Epik ungu · Legenda emas | Bingkai sel item (pola rarity frame The Forge) |

Teks, jarak, radius, target sentuh, layer: **tidak berubah** (GUI §3.2–3.5).

## 3. Komponen baru

Semua komponen punya fallback flat bila gambar ForgeGUI gagal dimuat (pola `attachSkin` yang sudah ada).

| Komponen | Isi | Dari ref |
|---|---|---|
| `UiKit.shell(name, title, opts)` | Scrim, bingkai bambu, header, X, slot nav bawah. Menggantikan `panel`/`sheet` | forge semua menu |
| `headerMeta(shell, text, progress?)` | Teks + bar tipis di header (mis. `Tas 12/24`, `Album 145/371`) | forge stash, index, quests |
| `navBar(shell, items, active)` | 6 tombol bawah, warna kategori, badge angka | forge bottom bar |
| `tabRow(parent, defs)` | Tab berwarna, garis bawah saat aktif | forge quests, cozy quest log |
| `split(shell, leftShare)` | Kiri daftar/grid, kanan detail (±55/45) | forge quests, stash, index |
| `detailPane(parent, def)` | Gambar besar, nama, chip tipe, `statBox`×3, deskripsi, 1 CTA | forge stash/index/quest detail |
| `statBox(parent, label, value, color)` | Label kecil di atas, nilai tebal, garis warna di kiri | forge PROGRESS/FROM/TYPE |
| `itemCell(grid, def)` | Nama di atas, gambar, jumlah kanan bawah, bingkai rarity, bintang favorit | forge stash, cozy inventory |
| `listCard(list, def)` | Garis warna kiri, judul, sub, bar progres, tombol status kanan | forge quest list, cozy quest log |
| `progressBar(parent, value, color)` | Bar bulat dengan isi berwarna | semua |
| `slider` / `segmented` / `cycler` | Kontrol Pengaturan | forge settings |
| `settingRow(list, def)` | Ikon · judul · keterangan · kontrol | forge settings |
| `categoryCard(list, def)` | Kartu kategori kiri dengan gambar latar | forge settings kiri |
| `rewardDay(grid, def)` | Kartu hari: status Diambil / Hari ini / terkunci + timer | forge events daily |
| `cta(parent, text, kind)` | Tombol besar terakota / hijau / krem | cozy KONFIRMASI, KLAIM HADIAH |

Komponen lama yang tetap: `confirm`, `toastStack`/`toastChip` (satu sistem toast, LOCKED), `actionButton` (bulat, LOCKED), `tabs` (jadi alias `tabRow`), `closeBadge`, `notifyDot`.

## 4. Layar: dari The Forge ke Kampoeng Tedoeh

| Layar The Forge | Layar kita | Bentuk v2 |
|---|---|---|
| Personal Stash | **Tas** | Tab kategori ikon · grid `itemCell` kiri · `detailPane` kanan (Pakai / Jual / Makan). Drawer Detail tidak dipakai lagi |
| Quests | **Quest Log** | Tab Main · Side · Harian · Pesanan · kartu bab di atas · `listCard` kiri · detail kanan (tujuan, hadiah, Track/Lepas, Cari) |
| Index | **Album / Koleksi** | Tab jenis · grid · detail (sumber, lokasi, "Penemuan pertama") · `headerMeta` % |
| Settings | **Atur** | `categoryCard` kiri (Suara, Main, Grafik, Tampilan) · `settingRow` kanan |
| Events | **Hadiah + Acara** | Daftar acara kiri dengan timer · konten kanan (Login Harian 7 hari, hari 7 besar) |
| Shop | **Toko Robux** | Tab atas · kartu besar banner · paket bertahap |
| Achievements | **Prestasi** (baru, K-175) | Baris prestasi: tingkat bonus, bar progres, tombol Pakai · statistik pemain di kanan. Isi prestasi perlu dirancang (GDD) sebelum kode |
| Profile | **Profil** (baru, K-175) | Foto/avatar, Lv + bar XP, title · kiri: avatar 3D + alat terpasang · kanan: statistik. Dibuka dari kartu pemain |
| HUD Layout editor | **Atur › Tampilan › Tata HUD** (baru, K-175) | Pemain menggeser dan mengubah ukuran elemen HUD sendiri, disimpan di data pemain. Posisi bawaan tetap GUI §0; Reset Semua kembali ke §0. Thumbstick kiri bawah tetap kosong |

**Nav bawah (usulan):** Tas · Koleksi · Quest · Hadiah · Toko · Atur. Dock HUD (Garap · Hias · Kolam · Tas · Quest) tidak berubah.

## 5. HUD

Posisi di GUI §0 **LOCKED** dan tidak dipindah. Yang berubah hanya kulit:
- Tracker quest kiri pakai `listCard` versi kecil (garis warna kiri + bar progres), seperti tracker The Forge.
- Dock dan tombol HUD pakai bingkai slot baru.
- Koin/Bunga, kartu pemain, toast: warna token baru saja.

Kalau owner mau HUD ikut pindah ke susunan The Forge (hotbar, minimap, kompas), itu perubahan GUI §0 dan butuh K-nn terpisah.

## 6. Aset ForgeGUI

Owner minta generate sampai kredit habis. Urutan dibuat supaya yang paling penting jadi duluan; kalau kredit habis di tengah, sisanya tetap pakai fallback flat.

**Langkah 0 (gratis):** `style_create` "KT Cozy Bamboo v2" dari 4 gambar `cozy/` (perlu upload lewat `image_upload_authorize`).

| Prio | Aset | Tipe ForgeGUI | Catatan |
|---|---|---|---|
| A | Shell frame (bambu + krem, 9-slice) | `gui_panel` | Sampel 1, dicek owner |
| A | Header bar + tombol X blok terakota | `gui_frame`, `gui_button` | |
| A | Tombol CTA terakota, hijau, krem | `gui_button` | Satu gambar, diwarnai di kode bila bisa |
| A | Sel item + bingkai rarity | `gui_frame` | Satu bingkai netral, diwarnai |
| B | Tab (normal / aktif), nav bawah | `gui_button` | |
| B | `listCard`, `statBox`, panel detail | `gui_frame` | |
| B | Bar progres, slider track + knob, toggle | `gui_asset` | |
| B | Kartu hari Login Harian | `gui_frame` | |
| C | Ikon nav (6), ikon kategori Tas (8), ikon Pengaturan (4+12), ikon rarity | `gui_icon` | 256 px transparan |
| C | Hiasan sudut (daun, teratai, simpul bambu) | `gui_asset` | |
| C | Latar kartu kategori Pengaturan (4) | `gui_asset` | |

Setelah generate: trim → potong 9-slice → upload ke Roblox → id ke `Config/UiAssets.luau` (blok `V2`). File sumber di `assets/gui/v2/`.

**Hasil U2 (2026-11-29):** prio A dan B lengkap, 16 gambar: shell, detail, CTA terakota/hijau/krem, tab, tab aktif, nav, sel item, list card, stat box, kartu hari, kartu kategori, track progres, X, knob. Kredit habis sebelum prio C, jadi **belum ada ikon baru dan hiasan sudut**; ikon lama di `UiAssets.ICONS` tetap dipakai.
- Alur: `tools/forgegui_fetch.py` (unduh hasil), `tools/gui_v2_prepare.py` (trim ke maks 1024, ukur inset 9-slice, assert inti ≥ 2 px, tulis `ready/slices.json`).
- Semua 16 id terisi di `UiAssets.V2` (publish butuh ±15 menit). Dicek di Studio dengan `ContentProvider:PreloadAsync`: 15 Success. **KNOB masih Failure** tepat setelah approve; cek ulang di awal U3, dan kalau tetap gagal, publish ulang `ready/slider_knob.png`. Id publikasi untuk referensi:
  shell_panel `1bdff9ea-f472-4949-aabd-498720f015b9` · detail_pane `7ae90e32-e1ae-4621-9bf4-702a70d6bc9a` · cta_terra `b0b99af3-3df0-468a-aa69-b125e9b0c436` · cta_green `8cabab20-fc69-4a6b-9821-3b6402c11451` · cta_cream `658a1502-df0b-419a-9dfc-951e5373cbee` · tab `fff46e30-6d3f-422c-b193-a78b86b0e519` · tab_active `59680da6-ede2-4ad0-9877-c5aadf0af529` · nav_button `44d3797b-a432-4dfb-b3d5-d1193a290798` · item_cell `fccc4d29-fdea-4010-bb7b-da116ee91f76` · list_card `d76cb290-ef33-4953-88ec-73dc4d9399ee` · stat_box `0b10de35-075b-4b6a-a43c-358fee195ac8` · category_card `178a0512-3bb8-4024-9e5f-d4b3e70c0c03` · progress_track `447c7d29-b0cc-495f-b4f3-e84ae893ec08` · slider_knob `94540dca-0b5b-4b9e-b08b-1f9082613d6f`
- Upload: ForgeGUI `artifact_publish` tipe Image ke akun Roblox owner. Id yang keluar adalah Image id, bisa langsung dipakai (bukan Decal; dicek `PreloadAsync` = Success di Studio).

## 7. Urutan kerja (satu langkah, lalu tunggu "lanjut")

| Langkah | Isi | Selesai bila |
|---|---|---|
| U0 | Owner setuju plan ini. Catat K-nn | K-nn tertulis |
| U1 | Style ForgeGUI + 3 sampel (shell, CTA, sel item) | Owner setuju tampilannya |
| U2 | Generate sisa aset A → B → C sampai kredit habis; upload; id ke `UiAssets` | Semua id terisi atau kredit habis (dilaporkan) |
| U3 ✔ | Token + komponen §3 di `UiKit`, dengan fallback flat. Satu layar contoh (Tas). Komponen yang belum dipakai layar mana pun (`listCard`, `progressBar`, `slider`, `segmented`, `cycler`, `settingRow`, `categoryCard`, `rewardDay`) dibuat bersama layarnya di U4 | Selene 0 error, baseline 75, rojo exit 0, cek Studio 844×390 |
| U4 | Pindah layar satu per satu: Quest Log ✔ → Atur ✔ → Hadiah ✔ → Album ✔ → Toko ✔ → Skill ✔ (semua DONE-CODE, belum dites Studio) → sisanya (Acara, Dapur, Kandang, Kolam, Tambang, Ladang, Blueprint, Warung, Ulang, Sosial) | Tiap layar dicek Studio, screenshot |
| U5 | Kulit HUD (posisi tetap) | Cek Studio, tutorial sorot masih benar |
| U6 | GUI Spec §2/§3/§5/§7 dan Roadmap diperbarui | Dokumen cocok dengan kode |
| U7 | Layar baru: Profil, Prestasi (setelah isinya dirancang di GDD), editor Tata HUD | Tiap layar dicek Studio |

## 8. Jawaban owner (2026-11-29, K-175)

1. Nav bawah Tas · Koleksi · Quest · Hadiah · Toko · Atur: setuju.
2. HUD: posisi tetap, hanya ganti kulit.
3. Panel terang krem: setuju.
4. Profil, Prestasi, editor HUD Layout: ikut dibuat (U7).
