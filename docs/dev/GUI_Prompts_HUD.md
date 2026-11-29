# Prompt ForgeGUI: shell HUD (gaya sama dengan shell v2)

Style: **KT Cozy Bamboo v2** (style yang sama dengan shell, CTA, tab). Semua gambar: tanpa teks, tanpa ikon di tengah (ikon dan angka digambar di kode), bagian tengah polos supaya bisa ditarik (9-slice). Palet: krem `#FAF0D6`, kertas dalam `#F0E2BE`, bambu emas `#D6A440`, bambu tua `#966828`, terakota `#C46440`, hijau daun `#70A046`, garis coklat tua `#4A3020`.

Pakai kalimat awal yang sama di semua prompt supaya serasi dengan shell:

> Cozy farming game UI, hand-painted, warm cream paper surface with a thick golden bamboo frame, small bamboo knots at the corners, soft top-to-bottom shading, thin dark-brown outline, soft drop shadow. Same style as the existing "KT Cozy Bamboo v2" shell panel.

## 1. Kartu pemain (gui_frame, ±750×280, landscape)

```
Cozy farming game UI, hand-painted, warm cream paper surface with a thick golden bamboo frame, small bamboo knots at the corners, soft top-to-bottom shading, thin dark-brown outline, soft drop shadow. Same style as the existing "KT Cozy Bamboo v2" shell panel. A wide rounded plank card, about 2.7:1 landscape, for a player status card. The center is a plain flat cream paper area with no icons, no text, no portrait, no bar, so it can be stretched (9-slice). Bamboo frame about 8% of the height, tiny leaf sprig on the bottom-left corner only. Transparent PNG background, front view, nothing outside the frame.
```

## 2. Chip Koin / Bunga dan toast (gui_frame, ±640×160, pil)

```
Cozy farming game UI, hand-painted, warm cream paper surface with a thick golden bamboo frame, small bamboo knots at the corners, soft top-to-bottom shading, thin dark-brown outline, soft drop shadow. Same style as the existing "KT Cozy Bamboo v2" shell panel. A wide pill-shaped plank (fully rounded ends, about 4:1) for a currency counter. Plain flat cream paper center with no icon, no coin, no number, no text, so it can be stretched (9-slice). Slim bamboo rim, one small bamboo knot at each end. Transparent PNG background, front view.
```

## 3. Tombol bulat (gui_button, 512×512)

Dipakai: dock bawah (Garap, Hias, Kolam, Tas, Quest), tombol ≡ dan semua tombol di menu hamburger, serta slot Aksi. Ikon digambar di kode.

```
Cozy farming game UI, hand-painted, warm cream paper surface with a thick golden bamboo frame, small bamboo knots at the corners, soft top-to-bottom shading, thin dark-brown outline, soft drop shadow. Same style as the existing "KT Cozy Bamboo v2" shell panel. A round button plate: a perfect circle with a golden bamboo ring (four tiny knots at north, south, east, west) around a smooth warm cream paper disc with a faint inner shadow. The disc is completely empty: no icon, no text, no symbol. Square 512x512, circle fills 92% of the canvas, transparent PNG background, front view.
```

## 4. Tombol bulat aktif / ditekan (gui_button, 512×512)

Bentuk dan ukuran persis sama dengan nomor 3, supaya bisa ditukar tanpa bergeser.

```
Cozy farming game UI, hand-painted, thick golden bamboo frame, soft shading, thin dark-brown outline. Exactly the same round button plate as the empty cream one (same circle, same bamboo ring with four knots, same size and position), but the inner disc is terracotta #C46440 with a lighter top highlight and a slightly darker bottom edge, looking pressed in a little, with a smaller soft shadow. The disc is completely empty: no icon, no text. Square 512x512, circle fills 92% of the canvas, transparent PNG background, front view.
```

## 5. Panel menu hamburger (gui_panel, ±300×900, kolom tegak)

```
Cozy farming game UI, hand-painted, warm cream paper surface with a thick golden bamboo frame, small bamboo knots at the corners, soft top-to-bottom shading, thin dark-brown outline, soft drop shadow. Same style as the existing "KT Cozy Bamboo v2" shell panel. A tall narrow rounded plank panel (about 1:3 portrait) for a dropdown menu column. Plain flat cream paper center with no icons, no buttons, no text, so it can be stretched (9-slice). A small bamboo notch at the top-right corner where it hangs from a button. Transparent PNG background, front view.
```

## 6. Track bar XP (gui_asset, ±600×80)

Isi hijau digambar di kode.

```
Cozy farming game UI, hand-painted, thin golden bamboo rim, soft shading, thin dark-brown outline. A long, slim, fully rounded progress bar track (about 7.5:1), empty inside: a recessed dark cream-brown groove with a soft inner shadow, no fill, no text, no marks. Same style as the existing "KT Cozy Bamboo v2" progress track. Transparent PNG background, front view.
```

## 7. Lencana notifikasi (gui_icon, 256×256)

```
Cozy farming game UI, hand-painted. A small round notification dot: glossy terracotta-red #D0442C disc with a thin cream rim and a tiny highlight at the top-left, thin dark-brown outline, soft drop shadow. No text, no symbol. Square 256x256, centered, transparent PNG background.
```

## Setelah generate

- Kirim PNG aslinya. Saya trim, ukur 9-slice, upload ke Roblox, isi id di `UiAssets.V2`, lalu ganti plat kode (`v2Plate`, tombol dock, menu ≡) dengan gambar. Plat kode tetap jadi cadangan selama gambar belum dimuat.
- Nomor 3 dan 4 harus **sama persis** bentuk dan posisinya; kalau berbeda, minta ulang nomor 4 dengan nomor 3 sebagai referensi.
- Nomor 2 dipakai ganda (chip Koin/Bunga dan toast), jadi jangan beri ikon di dalamnya.
