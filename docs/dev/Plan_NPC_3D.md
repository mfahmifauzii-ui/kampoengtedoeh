# Rencana model NPC lewat Tripo, acuan rig R15 (2026-11-30)

NPC sekarang (`ServerStorage.NpcModels`) dinilai owner belum bagus. Model diganti bertahap. Daftar dan ciri siluet: [[04_Asset_Bible]] baris NPC. Peran: GDD 10.1. Gaya: lihat bagian "Gaya NPC" di bawah (bukan gaya benda di [[Tripo_Prompts_3D]]). NPC sekarang sudah R15 MeshPart + SurfaceAppearance, jadi jalur 1 (mesh terpisah) paling dekat.

## Alur

**Owner generate gambar (wajah + badan penuh) -> kirim ke Claude -> Tripo image-to-model -> remesh -> Blender: cocokkan ke `assets/rig/r15.blend` -> GLB/FBX di `assets/models/npc_<id>/` -> impor Studio -> uji.**

## Gaya NPC (revisi 2026-11-30, dari owner)

Gaya NPC **tidak** mengikuti gaya low-poly flat benda di `Tripo_Prompts_3D.md`. Percobaan pertama (kepala low-poly bersudut, kulit oranye) ditolak owner. Acuannya adalah **NPC sekarang** (Pak Udin di Studio): wajah lembut semi-realistis, ramah, sedikit tersenyum, peci hitam dengan sedikit kilau coklat, kemeja batik krem-coklat, kulit coklat hangat. Yang dipertahankan: bentuk, warna, kesan ramah, pakaian Indonesia.

Cacat NPC sekarang yang harus hilang:

- tekstur wajah buram dan berbercak, kulit tidak rata
- mata putih kebiruan, kosong, tidak ada pupil dan alis jelas
- mulut samar, hidung tidak terbaca
- batik buram seperti noda, bukan motif jelas
- tepi pakaian tidak tegas, kerah dan kancing hilang

Aturan prompt NPC: lukisan bersih dan tajam, wajah **bersih tanpa bercak**, mata berpupil coklat gelap dengan putih mata dan alis jelas, senyum tipis terbaca, motif batik **kecil, rapi, tegas** (hanya untuk baju yang memang batik). Bukan low-poly bersudut, bukan fotorealistis.

Catatan: aturan "tanpa batik" di Tripo_Prompts_3D berlaku untuk **benda**, bukan baju NPC.

## Acuan R15 untuk gambar

Tripo hanya melihat gambar, jadi proporsi R15 harus sudah ada di gambar:

- Pose **A-pose** (lengan turun 30° dari badan, jari terbuka sedikit; bukan T-pose kaku), kaki selebar bahu, tampak **depan lurus**, kepala menghadap depan.
- Proporsi R15: tinggi sekitar **4 sampai 4,5 kepala**; kepala besar membulat, badan atas persegi, lengan dan kaki lurus tanpa lekukan otot, tangan **mitten** (tanpa jari terpisah), kaki sederhana.
- Pakaian **menempel di badan** dan tidak menutup sendi: lengan baju berhenti sebelum siku atau pergelangan dengan tepi jelas; rok, sarung, kain panjang **jangan** menjuntai (bikin kaki tidak bisa digerakkan). Kain tersangkut jadi satu bagian dengan paha.
- Aksesori (peci, caping, kerudung, tongkat) **menyatu** dengan kepala atau tangan, tidak melayang. Properti besar (tongkat, sapu) **tidak** di gambar badan; dibuat terpisah dan dipasang ke tangan.
- Wajah dilukis rata di muka (mata, alis, hidung kecil, mulut tertutup, ekspresi netral ramah). Kumis atau jenggot dilukis rata.
- Latar putih polos, tanpa bayangan, satu karakter utuh, ruang kosong di sekeliling.

## Dua gambar per NPC

| Gambar | Isi | Dipakai untuk |
|---|---|---|
| `<id>_wajah` | Kepala dan bahu dari depan, close-up | Tekstur wajah, dan potret bubble dialog (2D) |
| `<id>_badan` | Badan penuh, A-pose, depan | Image-to-model Tripo |

Tambahan opsional (hemat kredit dulu): tampak belakang `<id>_belakang` bila hasil Tripo punya punggung salah.

## Yang harus dipecah untuk R15

Animasi Roblox bergerak lewat 15 bagian rig. Hasil Tripo adalah satu mesh. Dua jalur, **kalibrasi pada Pak Udin dulu**:

1. **Mesh terpisah (R15 klasik)**: di Blender, pecah mesh Tripo menurut tulang `r15.blend` jadi 15 bagian (Head, UpperTorso, LowerTorso, tiap UpperArm/LowerArm/Hand, UpperLeg/LowerLeg/Foot), pivot di sendi, pasang Motor6D lewat kode atau Studio. Animasi lama NPC tetap jalan.
2. **Mesh berkulit (skinned)**: satu mesh dengan bobot tulang dari `r15.blend`. Rapi, tapi belum dicek Studio mendukung untuk NPC di game ini.

Putusan jalur ada di tahap 0; tulis K-nn di `02_Keputusan.md` bila owner memilih.

## Jalur yang terbukti (Pak Udin, 2026-11-30): Avatar Auto Setup

Jalur 1 dan 2 di atas **tidak dipakai**. Jalur 1 (potong mesh) menghasilkan sobekan baju, jalur bangun-dari-nol di Blender hasilnya kotak dan kalah bagus. Yang berhasil:

1. Gambar badan (Meta) -> Tripo `image_to_model` (hd v3.1, tekstur standar).
2. Blender: **satukan titik dulu** (remove doubles), lalu Decimate ke **7.900 segitiga** dengan `delimit UV`. Auto Setup menambah 15 sampai 20% segitiga, jadi target input = batas akhir / 1,2.
3. Ekspor GLB **tanpa kompresi**. GLB Tripo memakai `EXT_meshopt_compression` yang tidak terbaca Roblox (mesh masuk berukuran 0,001). Lewati Blender atau pakai `export_draco_mesh_compression_enable=False`.
4. Unggah lewat Open Cloud (`assetType: Model`, grup pemilik game), sisipkan ke Workspace, `ScaleTo(5)`, anchor semua bagian.
5. `auto_setup_avatar` tipe **Development** (butuh model statis tanpa rig). Hasil: R15 15 bagian, sendi `AnimationConstraint` bernama standar (Neck, Waist, LeftShoulder, ...), tekstur satu atlas 1024.
6. Tekstur awalnya abu-abu: **assign ulang `SurfaceAppearance.ColorMap`** (kosongkan lalu isi lagi) di Edit, lalu muncul.
7. Skala: semua NPC 6 stud. Hasil Auto Setup 5 stud, jadi `ScaleTo(1.2)` (skala model sudah 1 sesudah rig dibuat).
8. Ganti di `ServerStorage.NpcModels.<id>`; model lama disimpan di `ServerStorage.NpcModels_Backup`.

Hasil Pak Udin: 9.068 segitiga (lama 50.157). Tiap unggahan membuat aset permanen di grup (GLB + sekitar 16 mesh dan gambar hasil Auto Setup); hanya Creator Dashboard yang bisa menghapus. Hemat percobaan: hitung target segitiga dulu.

9. Titik pivot: pakai `HumanoidRootPart.PivotOffset` supaya pivot = telapak kaki + 0,68 (sama dengan rig lama), karena `Config/Npcs` Pak Udin memakai `y` eksplisit. Cek telapak dengan raycast ke lantai (papan warung tidak rata).
10. Pose idle (`NpcPose`) memutar bahu 30° ke dalam: di badan gemuk tangan menumpuk di perut. Atur per rig lewat atribut model `NpcArmIn` dan `NpcElbow` (Pak Udin: 3 dan 6; tanpa atribut = 30 dan 14 seperti semula).

Yang belum dicek: animasi bicara dan melambai, dan potret dialog dengan rig baru.

### Batch 2026-11-30: 11 NPC (K-178)

Terpasang di `ServerStorage.NpcModels`, semuanya 15 bagian R15, 6 stud, pivot = telapak + 0,68, wajah menghadap depan, tekstur tampil (Studio Play, screenshot): `kak_fajar` 6.617, `mak_sari` 6.732, `nek_ani` 6.653, `pak_amran` 6.834, `bang_jali` 6.962, `pak_kumis` 6.704, `kang_asep` 6.728, `mpok_riah` 6.664, `bang_dodo` 6.634, `nek_esih` 6.527, `yu_tum` 6.779 segitiga. Rig lama (kak_fajar, mak_sari, nek_ani, pak_amran, bang_jali) ada di `NpcModels_Backup`. Pedagang malam baru tidak punya rig lama. Semua 11 NPC selesai. Pengunjung Warung acak dari rig yang ada (K-178).

Perubahan dari jalur Pak Udin:
- Anggaran akhir 7.000. Decimate ke **5.700** (hasil akhir 6.617 sampai 6.962, +16 sampai +22%). Skrip: `tools/npc/decimate_glb.py`.
- **Arah wajah**: tanpa perlakuan, Auto Setup memberi rig menghadap belakang. Putar model statis **90° relatif pivotnya** (`PivotTo(GetPivot() * CFrame.Angles(0, pi/2, 0))`, bukan rotasi absolut) dan pakai `align_front_angle = true`. Berlaku untuk semua 9 model. Rotasi absolut menghasilkan rig terbalik.
- `ScaleTo(1.2)` tidak cukup (caping/peci menambah tinggi): ukur tinggi mesh dari semua MeshPart lalu skala ke 6,0.
- Telapak: Mak Sari dan Nek Ani sempat masuk lantai 0,09 sampai 0,16 karena `NpcService` memakai `GetBoundingBox()`, yang terbaca di atas sol sebenarnya. Kini dasar dihitung dari tepi terendah tiap BasePart; dicek lewat screenshot dari jauh. `PivotOffset` tidak mengubah posisi akhir.
- Telapak sejajar: mesh Tripo Mpok Riah punya telapak kiri 0,12 stud lebih tinggi (terlihat kaki kiri mundur); Nek Ani, Pak Kumis, Yu Tum 0,02 sampai 0,035. Kaki yang tinggi diturunkan di template lewat bagian kaki, `HipRigAttachment` dan `OriginalPosition` (tanpa yang terakhir Humanoid mengembalikannya). Selisih sol kini 0,000 sampai 0,003 pada klon di workspace.
- Rok Mpok Riah robek (celah diagonal di hem): bukan dari mesh Tripo (0 tepi terbuka di semua 11 GLB) tetapi dari Auto Setup yang memecah rok per kaki, dan diperparah bila satu kaki digeser penuh 0,12 stud. Perbaikan: Auto Setup ulang pada aset statis yang sama (tanpa unggah) dengan `reduce_triangles=true` (6.062 segitiga, takik hem kecil), lalu kaki kiri hanya diturunkan 0,06 (selisih telapak tersisa 0,046). Aturan: koreksi kaki maksimal setengah selisih bila ada rok/kain panjang; cek hem dari dekat.
- Server tidak lagi memutar animasi idle bawaan R15 untuk rig desain (`NpcService`): itu penyebab lutut menekuk dan satu kaki maju pada rig di luar jangkauan `NpcPose` (Kak Fajar, Pak Amran, Bang Jali 6 dan 7).
- **Pak Kumis abu-abu, sudah beres (2026-11-30)**: atlas hasil Auto Setup (image 113230678729452) berstatus Approved dan terbaca sebagai data, tetapi `SurfaceAppearance` merendernya abu-abu di mesh mana pun. Auto Setup memakai ulang atlas yang sama untuk tekstur yang sama: unggahan ulang GLB 5.600 segitiga (`npc_pak_kumis_static_v2` 93090576318476) menghasilkan id yang sama, jadi decimate lain tidak membantu. Yang berhasil: tekstur GLB dibuat 1,2 persen lebih terang lewat Blender (skrip sementara), diunggah sebagai `npc_pak_kumis_static_v3` 136903997601840, atlas baru 107011303792502 tampil benar (kemeja merah, peci, mustache; depan dan samping, selisih telapak 0,003, 6.817 segitiga). Aset v1 dan v2 tersisa sia-sia di grup. Pak Kumis tampil di Pasar Malam lewat `NpcService.Show` saat fase malam; belum dilihat di event sungguhan.
- Idle: `NpcPose.Idle` kini meluruskan kaki tiap frame (Kak Fajar dan Pak Amran berdiri dengan satu kaki maju, terlihat dari samping: pinggul 24 sampai 35 derajat, lutut -40). Atribut `NpcArmIn`/`NpcElbow` diisi di semua 11 rig (kak_fajar 16/10, mak_sari 20/12, nek_ani 22/12, pak_amran 8/8, bang_jali 18/12; pedagang malam tebakan: pak_kumis 5/6, kang_asep 18/12, mpok_riah 20/12, bang_dodo 16/10, nek_esih 22/12, yu_tum 20/12). Idle khas (mancing, masak, duduk, serut) tidak dibuat: owner memutuskan pose napas dan goyang sudah cukup (2026-11-30).
- Aset Roblox permanen (grup 596525857, `npc_<id>_static`): kak_fajar 76835052637926, mak_sari 87450626567667, nek_ani 137439353896840, pak_amran 88767599964500, bang_jali 133022140831145, pak_kumis 90300336552839, kang_asep 87989978527049, mpok_riah 103164565932621, bang_dodo 109788109802576, nek_esih 115694903858351, yu_tum 91512621440178.
- Satu rig Bang Jali dipakai 8 lahan; warna baju varian belum dibuat.

## Daftar dan urutan

| Tahap | NPC | Ciri siluet (dari Asset Bible) |
|---|---|---|
| **0 Kalibrasi** | `pak_udin` | peci, celemek warung, sapu (properti terpisah) |
| **1** | `kak_fajar` | topi caping kecil, rompi |
| | `mak_sari` | kerudung, selendang |
| | `nek_ani` | kebaya, tongkat (terpisah) |
| | `pak_amran` | kaus, sarung tangan, pensil di telinga |
| | `bang_jali` | satu rig dipakai 8x; warna baju varian per lahan |
| **2** | 6 Pedagang Tamu, 3 Pengunjung Warung, Tamu Event | setelah tahap 1 lolos |

Anggaran segitiga NPC: 4.000 per rig, satu atlas 512 untuk badan dan baju (Asset Bible bab 2).

## Sisi Claude per NPC

image-to-model (`<id>_badan`) -> cek -> remesh ke 4.000 segitiga -> Blender: pecah/kulit ke R15 -> uji gerak dengan animasi Idle dan Bicara yang ada -> GLB di `assets/models/npc_<id>/` -> impor Studio -> ganti model lama di `NpcModels` -> screenshot Studio. Satu percobaan Tripo per gambar.

## Belum diputuskan

- Jalur 1 atau 2 di atas (putus di kalibrasi).
- Wajah: tekstur lukis di mesh (default rencana ini) atau decal wajah Roblox.
- Model lama dibuang atau disimpan sampai semua NPC selesai.
