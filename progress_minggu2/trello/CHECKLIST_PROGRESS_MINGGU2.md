# Checklist Progress Minggu 2 — Patch & Ping

Status aktual dari sesi kerja 8–10 November 2026. Dipakai Faizun untuk mengisi
kartu Trello "Done / Verified" dan rekap mingguan.

Legenda: `[x]` selesai · `[ ]` belum / menunggu pihak lain.

---

## A. Core Gameplay — Workbench (Rayhan, Lead Dev)

- [x] **Tahap 1 — Strip & Untwist**: simulasi tangan kupas jaket → urai 4 pasang → luruskan.
- [x] **Tahap 2 — Sort & Cut**: drag & drop kabel, posisi merah/biru diurutkan (T568A/B), potong rata 12 mm.
- [x] **Tahap 3 — Sisip & Crimp RJ-45 (Revamp Simulasi Praktikum TKJ Realistis)**:
  - [x] Sub-langkah 1: Pengukuran & pemotongan kawat terbuka 12-14 mm dengan penggaris milimeter visual.
  - [x] Sub-langkah 2: Verifikasi urutan pinout 8 kawat (T568A/T568B) dengan 8 bar warna & tombol rapikan.
  - [x] Sub-langkah 3: Penyisipan 100% kawat mentok tembaga ke pin emas RJ-45 transparan & strain relief klem jaket.
  - [x] Sub-langkah 4: Penekanan tuas tang crimper dengan sistem ratchet lock (<85% tuas membal, 85-100% lock sukses, >105% klip retak).
  - [x] Consequence model: Objek telemetry crimp_results per ujung (A & B) kausal ke kontinuitas Tahap 4 LAN Tester.
  - [x] Resolusi bug layout: Perbaikan overflow tombol bawah (CTA) & penghapusan floating wire sprite.
- [x] **Tahap 4 — Cable Tester**: 8 LED menyala berurutan verifikasi urutan pin.
- [x] **Tahap 5 — Rakit & Ping**: kabel dicolok ke switch, terminal ping `ip`.
- [x] **Layout workbench v2**: panel kanan dihapus (mengganggu), status jadi chip strip di atas, arena lebar.
- [x] **Sprite alat 1:1 dunia nyata** batch A→C (tester, tang, kabel, switch), tanpa duplikasi, ada animasi kerja per alat.

## B. UI / Scene

- [x] Menu utama revamp → tema *tactical NOC workstation*.
- [x] Splash screen baru.
- [x] HUD tahap 1 dirombak (3 opsi desain → opsi C dipakai).

## C. Kosan Room (scene kehidupan)

- [x] Shading lantai & dinding (vignette + beam jendela + gradien lantai).
- [x] Animasi idle player (napas) + contact shadow.
- [x] Ganti baju disederhanakan → 2 ikon (Seragam / Piyama), bukan drag&drop besar.
- [x] Tombol dirombak → warm amber rounded (bukan template olive).

## D. Audio (Faizun — perlu QA)

- [x] BGM: `bgm_kos_morning.wav`, `bgm_office_tech.wav`.
- [x] SFX mekanis: stripper_spin, wire_untwist, snip, gauge_tick, zoom, hover, stage_advance, alarm, cloth, coin, door, quest_accept/complete, shower, quick_untwist (+ total ±17 file).
- [ ] **QA audio oleh Faizun**: cek clipping, volume seimbang, loop mulus, sinkron dengan aksi.

## E. Testing / QA

- [x] 5 suite Godot headless (workbench step1 + mouse + full pipeline + evidence + wiring logic) hijau.
- [x] Build dicek `--check-only` tanpa parse error.
- [ ] Playtest Level 1 & 2 oleh Faizun + laporan bug.

## F. Kolaborasi

- [x] 8 commit di GitHub (branch `main`, remote `origin/main`).
- [ ] 433 perubahan belum di-commit → lihat `../github/PANDUAN_COMMIT_LUIGY.md`.
- [ ] Video gameplay 1 menit (luaran Minggu 2) — **menunggu** perekaman.
- [ ] Kartu Trello Minggu 2 diisi Faizun (lihat `PANDUAN_ISI_TRELLO_FAIZUN.md`).

---

## Ringkasan untuk rekap dosen
Workbench 5 tahap + kosan room + menu sudah jalan (dev selesai). Tinggal:
QA audio/playtest (Faizun), commit & video (Luigy + Rayhan), isi Trello (Faizun).