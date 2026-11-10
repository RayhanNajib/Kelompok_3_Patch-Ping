# BACA AUDIT - Layout Workbench v2 (rombak total, tanpa panel kanan & tanpa bar info bawah)

Sumber: `docs/stage1_concepts/workbench_layout_v2.html` -> `renders/wb_v2_full.png` (1440x4860, 6 bagian) + 6 tile.
Render ulang: `python docs/stage1_concepts/gen_wb_layout_v2.py`

## Masalah layout lama yang dibuang

| # | Cacat | Akibat |
|---|-------|--------|
| 1 | Panel kanan 340 px berisi SOP 4 baris + telemetri 7 baris | dinding teks, mata lelah, informasi tak terbaca sekilas |
| 2 | Bar rail alat + info di bawah (158 px) | mencuri tinggi kanvas -> arena zoom hanya 428 px |
| 3 | Label baked bahasa Inggris di tekstur mat (PARTS TRAY, REFERENCE, OFF-CUTS) | terlihat seperti placeholder, tumpang tindih objek |
| 4 | Label status tahap 5 terukur meluber (container tersembunyi belum ter-layout) | teks terpotong saat tahap dibuka |
| 5 | Cache `.godot/imported` tak diperbarui | sprite baru tidak tampil walau berkas sudah diganti |

## Bandingkan 4 konsep

| Konsep | Info status | Rak alat | Dinding teks | Risiko |
|--------|-------------|----------|--------------|--------|
| 1 Kanvas penuh + chip | chip 1 baris di strip atas (3-4 chip) | mengambang kiri-bawah di dalam kanvas | 0 | status angka mudah terlewat kalau pemain tak lihat atas |
| 2 Roda radial | 4 chip di strip atas | roda alat di kursor | 0 | pemain harus hafal posisi alat; butuh opsi "paku rak" |
| 3 Laci tarik | 2 chip + SOP lewat tombol `?` | laci tersembunyi di tepi bawah | 0 | alat kurang terlihat di awal, perlu affordance tarik |
| 4 Rail kiri | chip kecil di dalam rail | rail vertikal 96 px kiri | 0 | kanvas bergeser 96 px; kolom kiri bisa terasa sempit |

Semua konsep: **tidak ada panel kanan**, **tidak ada bar informasi bawah**, tanpa emoji, interaksi tetap simulasi tangan.

## Aturan zona (berlaku keempat konsep)

- `0-54 px` strip atas: judul tahap + label `TAHAP` + 5 tab navigasi + chip status 1 baris.
- `54-810 px` arena kerja: mat ESD full-bleed.
- Teks hanya 2 jenis: chip status (angka) dan chip kontekstual (perintah 1 baris, menempel objek).
- Kerangka sama untuk 5 tahap; hanya isi arena yang berganti.

## Rekomendasi

**Konsep 1** dipilih dulu sebagai basis (paling dekat dengan kebutuhan pembelajaran: alat tetap terlihat, status tetap terbaca, kanvas dapat +1060 px). Konsep 4 jadi varian opsional bila ingin kolom angka di kiri.

## Pertanyaan untuk Anda

1. Pilih konsep mana sebagai basis implementasi: 1 (kanvas penuh + chip), 2 (roda radial), 3 (laci tarik), atau 4 (rail kiri)?
2. Rak alat: tetap terlihat permanen (konsep 1/4) atau hanya muncul saat dipanggil (konsep 2/3)?
3. Chip status di strip atas: cukup 3 angka (`Kupas`, `Pisau`, `Urai`) atau perlu tambahan (`Lurus`, `Skor`)?
