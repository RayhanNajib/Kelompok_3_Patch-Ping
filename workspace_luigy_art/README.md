# WORKSPACE ART & UI (LUIGY LIEM)
# Patch & Ping: LAN Operations
> **Penanggung Jawab**: Luigy Liem (NIM: 240533600468) — Lead 2D Pixel Artist & UI/UX Designer  

Selamat datang di ruang kerja Art & UI! Folder ini adalah tempat khusus Luigy menyiapkan, mendesain, dan mereview aset grafis sebelum diintegrasikan Rayhan ke dalam engine Godot 4.

---

## 1. Daftar Tanggung Jawab Utama Luigy

1. **Perspektif Makro (Overworld Lab & Server Room)**:
   - Tileset lantai lab, meja komputer CBT, kursi putar teknisi, dan rak server (Server Rack 42U).
   - Sprite karakter teknisi (Walk animation 4 arah: Idle, Walk Up, Down, Left, Right).
2. **Perspektif Mikro (Close-Up Meja Kerja & Rack)**:
   - Tekstur kabel UTP Cat5e/Cat6: Jaket pelindung abu-abu/biru yang terkelupas, memperlihatkan 8 helai kawat tembaga berwarna cerah.
   - Konektor RJ-45 transparan bertekstur klip plastik elastis dan 8 pin tembaga emas.
   - Tang Crimping presisi dengan tuas logam dan pegangan karet.
   - Cable Tester kotak dengan 8 titik lampu LED hijau dan merah.
   - Close-up Patch Panel 24-port dan Switch managed dengan slot RJ-45 berpenomoran (1-24).
3. **Antarmuka Pengguna (UI & HUD)**:
   - Panel tiket gangguan (*Trouble Ticket Paper UI*) dengan font ketik mesin.
   - Status bar atribut: *Signal Integrity (%)*, *Latency (ms)*, dan *Reputasi (3 Bintang)*.
   - Tampilan dialog box retro pixel art.
4. **Desain Poster Resmi A4 Steam-Style**:
   - Menyusun poster promosi tugas akhir berformat A4 sesuai panduan `docs/POSTER_SPEC_A4.md`.

---

## 2. Alur Kerja Penyerahan Aset (Submission Workflow)

1. Kerjakan aset di software pilihan Luigy (Aseprite, Photoshop, atau Pixelorama).
2. Simpan file mentah proyek (`.aseprite`, `.psd`) ke dalam folder `workspace_luigy_art/submissions/raw/`.
3. Ekspor file siap pakai dalam format `.png` dengan background transparan ke `workspace_luigy_art/submissions/png/`.
4. Beri nama file secara deskriptif (contoh: `spr_cable_cat6_stripped.png`, `ui_ticket_card.png`).
5. Rayhan akan mereview dan memindahkan aset yang sudah lolos kurasi ke direktori resmi engine `assets/sprites/`.
