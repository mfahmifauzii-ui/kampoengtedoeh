# KAMPOENG TEDOEH — Peta Dokumen

> Baca `Home.md` dulu. Vault Obsidian: buka folder `docs/`.
> Game ini dibuat 100% oleh Claude Code. Owner tidak menguji sampai gameplay selesai, termasuk membangun rumah.

## 1. Peta

| File | Isi | Siapa |
|------|-----|-------|
| `00_README_Docs.md` | Peta dokumen dan aturan (file ini) | Semua |
| `01_GDD_Kampoeng_Tedoeh_v8.4.md` | Sumber kebenaran gameplay: aturan dan semua angka | Claude Code |
| `02_Keputusan.md` | Keputusan desain K-nn dan usulan penyempurnaan P-nn, satu baris per keputusan | Claude Code |
| `03_Quest_Naskah.md` | Feature gate, rantai Main dan Side quest, semua teks dialog | Claude Code |
| `04_Asset_Bible.md` | Arah gaya, anggaran performa, daftar aset 3D, animasi, VFX, SFX, musik, ikon | Claude Code |
| `05_GUI_Spec.md` | Aturan dan layout GUI mobile-first. Bagian 0 = posisi terkunci owner | Claude Code |
| `06_Roadmap.md` | Urutan kerja dan status tiap tugas. Mulai dari Handoff | Claude Code |
| `dev/QA_Claude_Code.md` | Cek yang dijalankan Claude Code sebelum tugas DONE | Claude Code |
| `references/` | Gambar konsep dan referensi posisi HUD | Semua |
| `_arsip/` | Dokumen lama dan laporan tes. Tidak dipakai untuk kerja | Tidak ada |

## 2. Urutan kebenaran (kalau dua dokumen beda)

1. Instruksi owner terbaru.
2. `05_GUI_Spec` bagian 0 (posisi terkunci owner).
3. `01_GDD`: angka dan aturan.
4. `02_Keputusan`: keputusan K-nn. Kalau beda dengan GDD atau bagian 0, GDD atau bagian 0 menang, lalu perbaiki baris yang basi.
5. `03_Quest_Naskah`: urutan quest dan teks.
6. `05_GUI_Spec`: tampilan. `04_Asset_Bible`: aset.
7. `06_Roadmap`: urutan kerja dan status. Tidak pernah sumber angka.

Beda antara dokumen dan kode yang belum tercatat: Claude Code memutuskan sendiri dengan nilai paling konservatif, lalu menulis K-nn baru di `02_Keputusan` dan lanjut kerja.

## 3. Hak Claude Code mengubah dokumen

**a) Boleh tanpa izin owner:**
- Status di `06_Roadmap` (Handoff dan tabel tugas).
- `dev/QA_Claude_Code.md`.
- Catatan kerja sendiri, dan K-nn baru untuk angka yang tidak ada di GDD (dicatat sebagai keputusan otomatis).

**b) Hanya kalau owner minta eksplisit:**
- Angka, aturan, atau baris di `01_GDD`, `03_Quest_Naskah`, `05_GUI_Spec` (termasuk bagian 0), dan aturan atau posisi di `02_Keputusan`.
- Claude Code tidak boleh memutuskan perubahan GUI sendiri, dan tidak boleh memindah atau menghapus elemen GUI yang sudah ada.
- Kalau kode dan dokumen beda dan jawabannya tidak jelas, tanyakan ke owner di laporan. Jangan memutuskan diam-diam.

**c) Owner tidak menguji.** Jangan minta owner playtest dan jangan menulis checklist untuk owner. Semua tes dilakukan Claude Code di Studio (lihat `dev/QA_Claude_Code.md`).

## 4. Aturan tetap (ringkas)

- **Sorot tutorial:** dua gaya, hanya untuk pertama kali. Tombol HUD tetap = satu lubang gelap (bukan menutup joystick). Objek atau GUI mengambang = outline saja. Pengulangan = toast saja. Detail: `01_GDD` bab 16.6, `05_GUI_Spec` 4.6.
- **Satu permukaan instruksi per langkah.** Langkah pertama = bubble. Pengulangan = toast. Detail: `05_GUI_Spec` 4.6.
- **Tombol Aksi bulat dan satu komponen** (Pancing, Tarik, Pasang, Ambil, Panen Semua): `05_GUI_Spec` 6.12.
- **Tanda "!" di atas pemberi quest** yang punya quest Tersedia atau siap diserahkan: `05_GUI_Spec` 4.5, 6.8.
- **Pak Udin dan pemberi shop setelah tutorial:** Jual / Beli + Sampai jumpa. "Jual semua panen" hanya untuk langkah jual tutorial: `05_GUI_Spec` 4.5, 6.8.

## 5. Tanda di dokumen

| Tanda | Arti |
|-------|------|
| LOCKED | Final. Ubah hanya kalau owner minta |
| USULAN | Sudah di kode, angka belum dikunci. Boleh disetel saat balancing |
| K-nn | Keputusan di `02_Keputusan`. Teks di baris itu = aturan final |
| (cek) | Belum pasti. Perlu dicek ulang |
| ★ | Dibutuhkan untuk Vertical Slice Lv 1–10 |

## 6. ID (tidak pernah dipakai ulang)

| Awalan | Arti | Tempat |
|--------|------|--------|
| `K-nn` | Keputusan desain. K-98 dan K-99 tidak dipakai | `02_Keputusan` bagian 1 |
| `P-nn` | Usulan penyempurnaan | `02_Keputusan` bagian 3 |
| `R<fase>.<n>` | Tugas kerja | `06_Roadmap` |
| `RP1.*`, `RP2.*`, `Q5.*`, `F*`, `T*`, `MS*`, `TB` | Tugas batch owner, sudah dirujuk di kode | `06_Roadmap` |
| `M<n>`, `S<n>`, `MQ11`, `MQ12`, `side_*` | Quest | `03_Quest_Naskah` |

## 7. Cara revisi dan kerja

- Angka berubah → versi GDD naik (v8.5, …). Tambah satu baris di "Riwayat revisi" GDD dan satu baris di `02_Keputusan` bagian 1.
- Satu topik = satu file. Jangan buat file `v7.8`, `v0.4`, dll. di samping. Riwayat ada di git.
- Tiap commit kode yang mengubah perilaku juga memperbarui dokumen terkait di commit yang sama.
- Cara kerja: buka `06_Roadmap` → Handoff → tugas pertama yang belum DONE dan tidak BLOCKED. Jalankan `dev/QA_Claude_Code.md` sebelum menandai DONE.

Status tugas: lihat `06_Roadmap`.
