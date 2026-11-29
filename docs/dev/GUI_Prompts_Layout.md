# Prompt layout GUI per fitur (Meta AI) — v2.1 "kurang monoton"

Konsep tetap **bambu cozy** (K-175). Yang diubah: pembagian warna 60/30/10, bentuk kerangka per fitur, dan komponen yang belum ada (keranjang, ikon tarik, tab bukan tombol, dll). Tulis hasilnya ke `assets/gui/v2/raw/` lalu kirim; saya yang trim, ukur 9-slice, upload, dan pasang.

## 1. Diagnosis (dari screenshot HP)

| Masalah | Penyebab | Perbaikan |
|---|---|---|
| Terlalu monoton | Semua layar: satu panel krem + satu strip judul + daftar kartu krem. Tidak ada zona. | Tiap fitur punya "kulit" panel sendiri (bahan beda, bingkai sama) + tata letak sendiri (bagian 3) |
| 60/30/10 tidak terasa | Oranye/terakota dipakai untuk **nav bawah (6 tombol), tab, CTA, dan Beli** sekaligus, jadi aksen ±25 %, bukan 10 %. Krem ±65 %, bambu emas ±10 %. | Alokasi di bagian 2 |
| Bubble dialog menempel judul | Nama NPC dan teks di satu strip, tanpa jarak. | Papan nama terpisah (prompt D1) |
| Tab Event masih tombol | Memakai tombol kayu gelap biasa. | Tab bergaya bendera/folder (prompt B) |
| Pesanan: teks terpotong, tidak bisa dibuka | Baris dipaksa satu baris + "..." dan tidak ada panel detail yang terisi. | Ketuk baris = detail terbuka (kode, bagian 4) |
| Beli tanpa keranjang | Tiap baris langsung "Beli". | Keranjang + total + satu tombol Bayar (prompt C) |
| Pancing: tidak ada ikon Tarik | Tombol bulat polos bertulisan "Tarik". | Ikon gulungan joran (prompt E2) |

## 2. Aturan warna 60 / 30 / 10 (berlaku di semua layar)

- **60 % netral hangat**: kertas krem atau (untuk Toko) anyaman rotan. Hanya latar.
- **30 % sekunder**: bambu emas (bingkai, strip, kartu, tab tidak aktif) dan kayu coklat tua untuk bagian yang perlu "berat" (nav, dok).
- **10 % aksen**: terakota **hanya** untuk satu hal per layar: tab/ikon yang aktif **atau** satu tombol aksi utama. Hijau daun hanya untuk "klaim / selesai / uang masuk".
- Nav bawah: tombol kayu bambu (30 %), hanya yang aktif terakota. Sekarang semuanya oranye.
- Tiap fitur boleh punya satu warna latar sendiri **di dalam** 60 % (tabel bagian 3) tetapi aksennya tetap terakota.

Palet tambahan (selain krem `#FAF0D6`, emas `#D6A440`, terakota `#C46440`, hijau `#70A046`, coklat `#4A3020`): rotan `#C9A468`, kayu jati `#6B4226`, teal air `#3E8FA3`, merah bendera `#C8472D`.

Rujukan aturan 60-30-10: [UX Planet](https://uxplanet.org/the-60-30-10-rule-a-simple-way-to-creating-catchy-user-interfaces-e9e2cf957213), [itch.io: palet dan 60-30-10 untuk game](https://itch.io/blog/478705/a-short-recommendation-color-palettes-and-the-60-30-10-rule). Pencarian web hanya menemukan teori warna, bukan analisis menu toko game lain; tata letak di bawah adalah rancangan saya dari pola umum game bertani cozy (toko = kartu + keranjang, pancing = meter vertikal kecil + satu tombol, dialog = papan nama terpisah).

## 3. Tata letak per fitur (layar 844×390, landscape)

| Fitur | Tata letak | Kulit panel | Yang berbeda dari sekarang |
|---|---|---|---|
| **Tas / Koleksi** | Grid kiri, detail kanan (tetap) | Krem polos (tenang) | Sel terpilih sudah dirapikan; tab jadi tab folder |
| **Toko (Pak Udin)** | Kiri: grid kartu produk 3 kolom. Kanan: **keranjang** (daftar, total, tombol Bayar). Tab Beli/Jual di atas sebagai tab folder. | Rotan anyaman + papan harga kayu | Tidak ada tombol Beli per baris: ketuk kartu = masuk keranjang, stepper −/+ di keranjang |
| **Quest** | Kiri daftar, kanan detail **gulungan**. Pesanan: ketuk baris = detail penuh (bahan, hadiah, tombol Kirim/Ganti di detail). | Kertas gulungan tua + pita judul | Baris daftar hanya judul + progres; teks panjang pindah ke detail |
| **Hadiah** | 7 kartu hari satu baris miring ke papan "kalender" + tombol klaim besar | Oranye hangat + bendera kecil | Dipecah: strip 7 hari kecil + satu kartu besar hari ini |
| **Event** | Tab bendera (Gerobak/Pasar/Tamu/Acara), isi kartu lebar bergantian kiri/kanan ikon | Krem + bendera merah | Tab bukan tombol |
| **Dialog NPC** | Papan nama menonjol di kiri atas kotak (terpisah), potret bulat besar di kiri, teks lebih lega, pilihan jawaban berupa papan kayu bertanda panah | Krem, papan nama coklat | Jarak ≥ 12 px antara nama dan teks |
| **Pancing** | Meter vertikal ramping di kanan layar (bukan kotak lebar di tengah), tombol **Tarik** dengan ikon gulungan joran di bawahnya | Kayu teal air | Meter tidak menutup karakter |
| **Pengaturan** | Dua kolom (Suara / Grafik) dalam satu layar | Krem | — |

## 4. Pekerjaan kode saya (tidak perlu aset, saya kerjakan begitu kamu bilang)

1. Pesanan Pak Amran: ketuk baris membuka detail; teks tidak dipotong.
2. Dialog: jarak nama–teks, tanpa mengubah gambar.
3. Tab Event memakai `UiKit.tabRow` (sementara, sebelum tab bendera ada).
4. Nav bawah: warna aksen hanya di tombol aktif.
5. Keranjang Toko (sistem: item + jumlah + total + Bayar) dan ikon Tarik di Pancing bergantung pada aset di bawah.

## 5. Prompt

**Kalimat awal untuk SEMUA prompt** (tempel di depan):

> Cozy farming game UI asset, hand-painted, warm and saturated, thin dark-brown outline, soft top-to-bottom shading, soft drop shadow, same bamboo style as the existing "KT Cozy Bamboo v2" kit. Transparent PNG background, front view, no text, no letters, no numbers.

### A. Kulit panel (9-slice, tengah polos dan bisa ditarik)

**A1. Toko, rotan**
```
[kalimat awal] A wide rounded panel, about 16:9. Golden bamboo frame with small knots at the corners. The inside is a woven rattan wall pattern in warm tan (#C9A468) with subtle weave lines, very low contrast so text on top stays readable. A narrow darker wooden shelf strip runs along the bottom inside edge. Plain center, no objects.
```
**A2. Quest, gulungan**
```
[kalimat awal] A wide panel shaped like an unrolled parchment scroll, about 16:9. Aged cream-yellow paper (#F0E2BE) with softly curled rolled ends on the left and right, thin bamboo rods on the top and bottom edges. Plain center with a faint paper texture, no ornaments, no text, so it can be stretched (9-slice).
```
**A3. Event / Hadiah, festival**
```
[kalimat awal] A wide panel, about 16:9. Golden bamboo frame, warm peach-cream inside (#F6D9A8), a string of small red (#C8472D) and cream triangular bunting flags hanging along the top edge outside the frame. Plain center, no objects, so it can be stretched (9-slice).
```
**A4. Pancing, air**
```
[kalimat awal] A panel, about 4:3. Dark teak wood frame (#6B4226) with a thin gold bamboo inner rim, inside a calm teal water-colored surface (#3E8FA3) with faint ripple lines, low contrast. Plain center, no fish, no objects, so it can be stretched (9-slice).
```

### B. Tab (bukan tombol)

**B1. Tab folder tidak aktif**
```
[kalimat awal] A single bamboo index tab like a folder tab: a rounded-top trapezoid plank, about 3:1, tan bamboo (#D6A440 darkened) with a flat bottom edge that merges into a panel. Plain, empty, slightly lower and darker than the active tab. Plain center for 9-slice.
```
**B2. Tab folder aktif**
```
[kalimat awal] Same shape and size as the inactive bamboo folder tab, but raised a little, cream paper top (#FAF0D6) with a terracotta (#C46440) ribbon band across the top edge. Flat bottom edge, plain empty center for 9-slice.
```
**B3. Tab bendera (Event)**
```
[kalimat awal] A small hanging pennant tab: a rectangle plank, about 2.5:1, with a swallowtail (V-cut) bottom edge, red (#C8472D) cloth with a thin gold stitched border, hanging from a short bamboo rod at the top. Plain empty center for 9-slice.
```

### C. Toko dan keranjang

**C1. Kartu produk**
```
[kalimat awal] A portrait product card, about 3:4. Cream paper (#FAF0D6) inside a slim golden bamboo frame, a plain square area for an item picture in the upper two thirds, and a small hanging wooden price tag (empty, rope loop on top) overlapping the bottom edge. No picture, no text.
```
**C2. Panel keranjang**
```
[kalimat awal] A tall narrow panel, about 2:5, shaped like a hanging woven basket sign: golden bamboo frame, light rattan inside, a small basket rim at the top, a plain empty list area in the middle and a darker wooden strip at the bottom for a total. No text, no items.
```
**C3. Ikon keranjang**
```
[kalimat awal] A square 512x512 icon of a small woven rattan shopping basket with two handles and a few colorful vegetables peeking out, bold readable silhouette.
```
**C4. Stepper (− angka +)**
```
[kalimat awal] A wide pill, about 4:1, bamboo rim, cream inside with a plain empty center, and a small round wooden button on each end (left and right) with nothing drawn on them.
```

### D. Dialog

**D1. Kotak dialog + papan nama**
```
[kalimat awal] A wide dialog box, about 5:1, cream paper with a golden bamboo frame, and a separate small brown wooden name plate (#6B4226 with cream edge, about 3:1) overlapping the top-left corner so it sticks out above the box with a clear gap of paper under it. Plain empty center and plain empty name plate. Supply two pieces on one transparent canvas: the box and the name plate.
```
**D2. Pilihan jawaban**
```
[kalimat awal] A wide plank button, about 6:1, tan bamboo with a small leaf-green arrow marker on its left end. Plain empty center for 9-slice.
```

### E. Pancing

**E1. Meter vertikal**
```
[kalimat awal] A tall slim vertical meter frame, about 1:5, bamboo rod rails left and right, empty teal water inside with faint ripples, small notches along one side. No fish, no marker, no fill. Plain center for 9-slice.
```
**E2. Ikon Tarik (reeling)**
```
[kalimat awal] A square 512x512 icon of a fishing reel with a crank handle and a curved line of fishing line coming off it, simple bold shapes, bamboo gold and cream with a small terracotta handle.
```
**E3. Gelembung gigitan**
```
[kalimat awal] A square 512x512 round speech bubble pointing down, cream with a golden rim, a bold terracotta exclamation mark inside, and tiny water splash droplets around the bottom.
```

### F. Quest

**F1. Pita judul**
```
[kalimat awal] A wide ribbon banner, about 8:1, terracotta cloth with swallowtail ends and a thin gold stitched border, plain empty center for 9-slice.
```
**F2. Cap status**
```
[kalimat awal] A round rubber-stamp style badge, square 512x512, a green leaf-colored ring with a bold check mark in the middle, slightly rotated, worn ink texture.
```

## Setelah generate

- Cek: PNG alpha (bukan latar putih), tengah polos, tidak ada teks.
- Kalau Meta memberi latar, minta ulang dengan "transparent PNG background".
- Urutan yang saya sarankan dibuat dulu: **D1, C1–C3, E1–E3, B1–B2** (memperbaiki keluhanmu langsung), lalu A1–A4, F, B3.

## 6. Generate ulang (hasil Meta putaran 1: yang salah)

Latar magenta `#FF00FF` dari Meta tidak masalah, saya hapus sendiri. Pakai kalimat awal bagian 5.

**B1 (ulang). Tab tidak aktif** — hasil lama berbentuk sandaran kursi.
```
[kalimat awal] One single flat index tab for a UI tab bar: a plain rounded-rectangle bamboo plank, wide, about 3:1, with only the TOP two corners rounded and the BOTTOM edge perfectly straight and flat. Slim golden bamboo rim all around, warm tan paper inside, slightly darker than a normal panel so it looks "behind". The shape is a simple rectangle: no shoulders, no bumps, no extra parts, no notch, no handle. Plain empty center so it can be stretched (9-slice). Flat front view, centered, on a flat solid magenta (#FF00FF) background.
```

**B3 (ulang). Tab bendera** — hasil lama terlalu besar dan potret.
```
[kalimat awal] One small horizontal pennant tab for a UI tab bar, WIDE and LOW, about 3:1 landscape (not portrait). A short red (#C8472D) cloth rectangle with a swallowtail V-cut on the right end only, a thin gold stitched border, hanging from a thin bamboo rod along the whole top edge with two tiny rope loops. Plain empty center so it can be stretched (9-slice). Flat front view, centered, on a flat solid magenta (#FF00FF) background.
```

**D1a (ulang). Kotak dialog, polos** — papan nama dipisah.
```
[kalimat awal] A wide empty dialog box, about 5:1 landscape. Cream paper (#FAF0D6) inside a slim golden bamboo frame with small knots at the four corners. Completely plain inside: no name plate, no portrait, no objects, no text. All four corners must be clean and visible. Flat straight front view, not tilted, centered, on a flat solid magenta (#FF00FF) background.
```

**D1b (baru). Papan nama dialog, terpisah**
```
[kalimat awal] One small wooden name plate for a dialog box: a horizontal brown wood plank (#6B4226) with a thin cream edge and slightly rounded corners, about 3.5:1 landscape, plain empty surface with faint wood grain, no text, no rope, no nails. Flat straight front view, NOT tilted, centered, on a flat solid magenta (#FF00FF) background.
```

**A3 (ulang, opsional). Panel festival** — hasil lama terlalu pink.
```
[kalimat awal] Same as before, but the inside paper is a warm cream-yellow (#F3DFA8), NOT pink, and the small bunting flags hang OUTSIDE ABOVE the top bamboo rail instead of inside the paper area, so the whole inside stays plain. Wide panel about 16:9, golden bamboo frame, flat solid magenta (#FF00FF) background.
```
