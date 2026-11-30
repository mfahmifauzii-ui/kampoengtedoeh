# Prompt ikon skill untuk Meta AI (GUI 6.2, K-35)

16 ikon, satu per skill. Dipakai di dalam node bulat bambu pohon Skill (menggantikan tulisan "0/5" di tengah; level tetap tampil kecil di bawah ikon). Ikon harus terbaca di ukuran 24 px, jadi **satu bentuk besar, sederhana, tanpa detail kecil**.

Tempel kalimat ini di depan **setiap** prompt:

> Cozy farming game UI icon, hand-painted, warm saturated colors, thin dark-brown outline, soft shading, same bamboo style as the existing kit. One single bold object centered, square 512x512, no text, no letters, flat solid magenta (#FF00FF) background.

Warna per dahan, supaya dahan terbaca sekilas: Bertani hijau, Mancing biru, Ternak kuning, Tukang coklat, Masak merah, Sosial merah muda.

| # | Id | Dahan | Prompt (setelah kalimat awal) |
|---|---|---|---|
| 1 | `tangan_hijau` | Bertani | `A green open hand with a small sprout growing from the palm, two fresh leaves.` |
| 2 | `bibit_hemat` | Bertani | `A small cloth seed pouch tied with string, a few seeds spilling out, a small green coin-saving sparkle.` |
| 3 | `mata_kualitas` | Bertani | `A round magnifying glass over a golden-edged leaf, a small gold star in the glass.` |
| 4 | `panen_raya` | Bertani | `A woven basket overflowing with harvested vegetables: tomato, corn, and leafy greens.` |
| 5 | `joran_kuat` | Mancing | `A strong bamboo fishing rod bending in an arc with a taut line and a small blue hook.` |
| 6 | `umpan_hemat` | Mancing | `A small bait tin with a pink worm, with a small blue coin beside it.` |
| 7 | `firasat` | Mancing | `A blue fish silhouette with a small glowing eye above it and three tiny sparkles.` |
| 8 | `ikan_besar` | Mancing | `One big chunky blue fish with a gold crown-shaped fin, mouth slightly open.` |
| 9 | `tempat_pakan_besar` | Ternak | `A wide wooden feeding trough full of golden grain with a few seeds on top.` |
| 10 | `telur_cepat` | Ternak | `A cream egg with a small yellow lightning bolt across it.` |
| 11 | `susu_melimpah` | Ternak | `A tall milk can overflowing with white milk, drops running down the side.` |
| 12 | `kayu_kuat` | Tukang | `A thick brown log with a small axe stuck in it, golden wood rings on the cut end.` |
| 13 | `tukang_cepat` | Tukang | `A hammer with a small yellow lightning bolt, wooden handle and grey head.` |
| 14 | `koki_cepat` | Masak | `A clay cooking pot with a lid, steam rising, a small yellow lightning bolt beside it.` |
| 15 | `rasa_prima` | Masak | `A steaming bowl of food with a gold star floating above it.` |
| 16 | `tetangga_baik` | Sosial | `Two small round friendly faces side by side with a pink heart above them.` |

## Setelah generate

- Kirim file aslinya, sebutkan nomor (#). Boleh dikirim per dahan.
- Saya hapus latar magenta, kecilkan ke 512, upload, isi `UiAssets.ICONS` (id sama dengan kolom Id), lalu pasang di node. Selama ikon belum ada, node tetap memakai tulisan `x/5` seperti sekarang.
