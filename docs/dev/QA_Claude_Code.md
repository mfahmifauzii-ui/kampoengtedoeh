# QA — cek yang dijalankan Claude Code sendiri

> Hanya untuk Claude Code. Owner **tidak** diminta menguji atau mengisi checklist. Arsip lama ada di `docs/_arsip/`.

Sebuah tugas `R…` boleh diberi status **DONE** hanya kalau semua cek di bawah lulus. Tulis hasilnya di catatan tugas (commit message atau Roadmap), termasuk cara tes.

## 1. Cek statis (wajib tiap commit)

- `selene src`: 0 error. Jumlah warning tidak boleh naik dari baseline (75).
- `rojo build default.project.json -o "$TEMP/kt_check.rbxl"`: exit 0.
- Tidak ada angka `DisplayOrder`/`ZIndex` mentah di luar `UiKit.LAYER`; tidak ada `Color3.fromRGB` atau `TextSize` angka di controller (kecuali `Config/UiAssets`).
- Remote baru: server memvalidasi pemain, tipe, rentang, kepemilikan, jarak, cooldown. Klien tidak pernah memberi Koin, Bunga, XP, atau item.

## 2. Playtest di Studio (Claude Code, via Studio MCP)

Jalankan Play, lalu:

- Ukur di dua ukuran layar: **844×390** (landscape) dan **390×844** (portrait).
- Fitur tugas itu bekerja dari awal sampai akhir (langkah yang dipakai pemain).
- Output (Output window) tidak ada error merah selama sesi tes.
- Tampilan: teks tidak terpotong, tombol minimal 32 px, tidak ada tombol yang menimpa tombol lain.
- Jika tugas mengubah data: keluar-masuk sekali, cek data tetap.

Yang tidak bisa dilakukan lewat UI (misalnya perintah remote saja) ditulis sebagai **"remote path, not UI"** dan statusnya tetap belum DONE.

## 3. Status yang dipakai

| Status | Arti |
|--------|------|
| TODO | Belum dikerjakan |
| IN PROGRESS | Sedang dikerjakan |
| DONE-CODE | Kode selesai, cek 1 dan 2 belum lengkap |
| DONE | Cek 1 dan 2 lulus, dicatat Claude Code |

## 4. Laporan singkat per tugas

- Hash commit.
- Cek mana yang dijalankan, dan hasilnya.
- Langkah Studio yang dicoba (layar, akun, fitur).
- Apa yang tidak bisa dicek, dan kenapa.
