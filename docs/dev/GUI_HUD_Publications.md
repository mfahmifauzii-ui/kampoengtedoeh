# Publikasi aset HUD v2 (2026-11-29)

Gambar dari owner (Meta AI), dibersihkan dan diukur oleh `tools/gui_v2_prepare.py`, sumber di `assets/gui/v2/raw/hud_*.png`, hasil di `assets/gui/v2/ready/` (`slices.json`). Dipublish lewat ForgeGUI `artifact_publish` (tipe Image) ke akun Roblox owner. Setelah status `published`, ambil `asset_id` lewat `publication_status` dan isi `UiAssets.V2`.

| Aset | publication_id | Slice (kiri, atas, kanan, bawah) |
|---|---|---|
| hud_player_card | 92490c71-d13d-4405-94db-165b52a73e5f | 107 × 4 |
| hud_chip (chip Koin/Bunga + toast) | 35d3c220-5922-415d-b2e8-b029d02de7af | 134 × 4 |
| hud_round (tombol bulat) | 6563401e-5dc0-43eb-94ae-f3310c511f3d | tanpa slice, Fit |
| hud_round_active | 7a3c2b87-9b7f-460e-bd4c-a5230c59276f | tanpa slice, Fit |
| hud_xp_track | 138384a0-6709-4283-8d01-376ee369669f | 60, 40, 60, 40 |
| hud_badge_dot | 476cecdd-a8fc-45b2-b65b-63ff7be46970 | tanpa slice, Fit |
| hud_quest_card (strip kiri) | 07485725-36dc-428d-948b-1dc7a56eaa60 | 125 × 4 |
| hud_quest_header (ujung kiri bambu) | b26b07c4-4788-4dd2-b49b-997b162ff0fa | 130, 55, 50, 55 |

Semua status `ready` dan disetujui (2026-11-29). Asset id: player_card 73128105392150 · chip 86700592619523 · round 137183168172957 · round_active 76588961510440 · xp_track 104135098568146 · badge_dot 80384564628406 · quest_card 77398404008113 · quest_header 112769115112418. Sudah di `UiAssets.V2` (HUD_*).

Belum dibuat: panel menu hamburger (nomor 5, owner lewati).

## Aset layout Meta AI putaran 1 (2026-11-29)

Sumber `assets/gui/v2/raw/layout_*.png` (latar magenta dihapus), diperkecil ke maks 1024 px di `ready/layout_*.png`, dipublish lewat ForgeGUI. Id ada di `UiAssets.V2` (FISH_METER, REEL_ICON, BITE_BUBBLE, PRODUCT_CARD, CART_PANEL, BASKET_ICON, STEPPER, CHOICE_PLANK, PANEL_RATTAN, PANEL_SCROLL). PANEL_WATER (publication 95bbde86-b7a9-4633-b719-6dadc9f01930) masih `publishing`: id dikosongkan di `UiAssets` sampai status `ready`.

Terpasang: REEL_ICON di tombol Tarik, BITE_BUBBLE saat ikan menggigit (belum dilihat saat gigitan sungguhan). Belum dipasang (sudah ada idnya): FISH_METER (meter pancing masih horizontal), PRODUCT_CARD, CART_PANEL, BASKET_ICON, STEPPER (perlu sistem keranjang Toko), CHOICE_PLANK, PANEL_RATTAN, PANEL_SCROLL. Slice 9-slice STEPPER, CHOICE_PLANK, PANEL_* adalah perkiraan, belum diuji.

### Putaran 2 (2026-11-29)

Id baru di `UiAssets.V2`: TAB_FOLDER 90630620655591 (tab tidak aktif, belum dipasang), PENNANT 112227496747214, DIALOG_BOX 103896472526907, NAME_PLATE 115847689816758, PANEL_FESTIVAL 133936629475652 (belum dipasang), PANEL_WATER 83685276364737 (belum dipasang). Terpasang: DIALOG_BOX + NAME_PLATE di `T1Dialog` (papan nama kayu terpisah, jarak ke teks 9 px), PENNANT di tab Acara (`UiKit.pennantTabs`). Dicek di Studio Play 844x390 lewat tes langsung (Show dan pennantTabs); panel Acara asli belum dibuka karena tombol hanya muncul saat event aktif.

### Bendera festival (2026-11-29, tertunda)

`ready/layout_bunting.png` (satu ulangan untaian, 618x154) dan `ready/layout_panel_festival2.png` (papan tanpa bendera) sudah diunggah, tapi publikasi Roblox masih `publishing` setelah >15 menit (publication a2dc1f75..., c11cdaf7..., ulang ea7f37c8..., 867435ce...). Kode `UiKit.board` sudah menyiapkan strip bendera ber-tile; `UiAssets.V2.BUNTING` kosong, dan `PANEL_FESTIVAL` masih id lama sampai kedua publikasi `ready`.

Selesai: PANEL_FESTIVAL 107457941130865, BUNTING 116678290985959 (ID dari owner, 2026-11-29); terpasang dan dicek di Studio.

## Ikon skill (2026-11-30)

16 gambar Meta AI (latar sudah transparan) dirapikan ke 512 px di `assets/gui/v2/icons/skill_<id>.png`, diunggah lewat ForgeGUI dan dipublish ke akun owner (connection 1df1b111...). Id Roblox masuk `UiAssets.ICONS[<id skill>]`.

| Skill | publication_id |
|---|---|
| bibit_hemat | 4696be42-7553-4b1c-b127-be4709f72d0a |
| firasat | 49fc8bf7-dafb-4432-8c2d-268e9d4ea5e9 |
| ikan_besar | 9b65a6cf-af56-4223-ba8f-fa4bdd5ff7db |
| joran_kuat | 19411ed6-5d40-41cc-87ec-8162b31c21a4 |
| kayu_kuat | fcc9a4dc-4112-4b60-b9c7-92035aad0af6 |
| koki_cepat | 1daba748-1d9a-48ad-9433-0bd24540b340 |
| mata_kualitas | bb6f2723-32d5-4352-a896-13e64f02ec2d |
| panen_raya | 8534deab-9802-4bbd-8734-49d58c93d1a4 |
| rasa_prima | 8c32f717-8105-4d71-b33a-57d734da4d87 |
| susu_melimpah | e4f2d0ac-4d13-4c21-969a-c1d0ef195253 |
| tangan_hijau | e10f8fac-adfe-4180-b5e6-31cd2483c771 |
| telur_cepat | 79274e32-3f61-4229-84a3-57650b394472 |
| tempat_pakan_besar | 844e3a67-55cd-40e0-8c63-091da19edc1c |
| tetangga_baik | c4339f1a-11bb-4c52-9cbf-a1411473d0ae |
| tukang_cepat | 4771f46c-0e9b-4c34-b5d8-0bceea90ea19 |
| umpan_hemat | 9bbf28b1-811d-4415-8da6-d8ed7bb8070e |

Semua `ready` dan `approved` (2026-11-30). Id sudah di `UiAssets.ICONS` (kunci = id skill).
