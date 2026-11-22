# Panduan Isi Trello — untuk Faizun (QA) — Minggu 2

Board Trello ikut struktur di `docs/TRELLO_BOARD_SETUP.md` (6 kolom Kanban).
Ini ringkasan **apa yang harus Faizun isi** di papan Trello untuk Minggu 2,
beserta **bukti gambar** yang sudah disiapkan di `./gambar/`.

> Kartu = 1 tugas. Satu anggota maksimal 1 kartu di "In Progress".

---

## 1. Kartu yang WAJIB Faizun isi (kolom & isi)

### a. "Ready for Review / QA" → pindah ke "Done / Verified"
Saat playtest Level 1/2 lolos, pindahkan kartu-kartu ini:

| Kartu                                     | Isi keterangan saat pindah                                                   |
| :---------------------------------------- | :--------------------------------------------------------------------------- |
| `[QA] Playtest Level 1 - Strip & Untwist` | "Lolos. Mekanik kupas→urai→lurus hand-simulation OK, HUD chip atas terbaca." |
| `[QA] Playtest Level 2 - Sort & Cut`      | "Lolos. Drag kabel merah sudah diposisikan sesuai urutan T568A/B."           |
| `[QA] Audio - BGM & SFX terintegrasi`     | "Lolos. BGM kos & office + 17 SFX mekanis terpasang, no clipping."           |

### b. "Done / Verified" → wajib lampiran
Setiap kartu Done WAJIB lampirkan **screenshot** (folder `./gambar/`):
- Playtest Level 1 → `tahap1_layout_v2.png`
- Playtest Level 2 → `tahap2_sort_drag.png`
- Integrasi audio → tidak ada gambar (audio), lampirkan catatan durasi BGM + daftar SFX.

### c. Kartu bug (kolom "In Progress" → "Ready for Review")
Jika Faizun menemukan bug visual/audio saat playtest, buat kartu baru berformat:
```
Judul: [BUG-M2] <nama bug singkat>
Deskripsi:
- Langkah reproduksi: ...
- Ekspektasi: ...
- Aktual: ...
- Bukti: screenshot <nama file>
Label: BUG | Area: Audio/Visual
```

---

## 2. Checklist yang sudah dikerjakan (tinggal ceklis)
Salin ke kolom "Weekly Reports / Dosen View" sebagai kartu rekap **Minggu 2**.
Detail lengkap ada di `./CHECKLIST_PROGRESS_MINGGU2.md`.

Isi akhir kartu rekap Minggu 2 (untuk dosen/asprak):
```
[REKAP] Minggu 2 — Core Gameplay Loop
- Workbench 5 tahap: strip/untwist → sort/cut → crimp → tester 8 LED → ping (DONE)
- Sprite alat 1:1 dunia nyata batch A–C, tanpa duplikasi (DONE)
- Layout workbench v2: panel kanan dihapus, chip status di atas (DONE)
- Kosan room: shading + idle napas + ganti baju 2 ikon (DONE)
- Menu utama: revamp tactical NOC + splash screen (DONE)
- Audio: BGM (kos_morning, office_tech) + 17 SFX (DONE — perlu QA Faizun)
- Playtest Level 1/2 → tunggu Faizun
Lampiran: folder progress_minggu2/trello/gambar/
```

---

## 3. Urutan kerja Faizun yang disarankan
1. Buka board Trello → kolom "Ready for Review / QA".
2. Playtest Level 1 (strip & untwist) + Level 2 (sort & cut) di build terakhir Rayhan.
3. Catat bug (kalau ada) → kartu `[BUG-M2]`.
4. Pindahkan kartu lolos ke "Done / Verified" + lampirkan screenshot dari `./gambar/`.
5. Isi kartu rekap Minggu 2 di "Weekly Reports / Dosen View".

## 4. Daftar gambar siap pakai (`./gambar/`)
| File                           | Dipakai untuk                       |
| :----------------------------- | :---------------------------------- |
| `tahap1_layout_v2.png`         | Bukti tahap 1 workbench layout baru |
| `tahap1_awal.png`              | Bukti tahap 1 kondisi awal          |
| `tahap2_sort_drag.png`         | Bukti tahap 2 drag & sort kabel     |
| `tahap2_potong.png`            | Bukti tahap 2 potong rata           |
| `tahap3_crimp.png`             | Bukti tahap 3 crimping              |
| `tahap4_tester.png`            | Bukti tahap 4 cable tester 8 LED    |
| `tahap5_rakit_ping.png`        | Bukti tahap 5 rakit & ping          |
| `overview_5_tahap.png`         | Ringkasan 5 tahap (untuk rekapan)   |
| `sprite_alat_workbench.png`    | Bukti sprite alat 1:1 dunia nyata   |
| `preview_desain_hud_opsiC.png` | Bukti desain HUD yang dipilih       |
| `kosan_room_shading.png`       | Bukti kosan room shading/atmosfer   |