# GAMBARAN UMUM DAN STRUKTUR PROYEK GAME
# Proyek: Patch & Ping: LAN Operations
# Engine: Godot Engine 4.3 / 4.7 (GL Compatibility)
# Repositori Resmi: RayhanNajib/Kelompok_3_Patch-Ping

---

## 1. Gambaran Kasar Game (High-Level Overview)

Patch & Ping: LAN Operations adalah game 2D Pixel Art simulasi dan puzzle teknis yang mengangkat topik kurikulum SMK PPLG / TKJ: Media Transmisi Fisik dan Pengujian Konektivitas Jaringan Lokal.

### Konsep Inti
Pemain bertindak sebagai teknisi jaringan (Network Administrator) di lingkungan laboratorium komputer sekolah. Tugas utama pemain mencakup:
1. Menerima tiket perbaikan jaringan (work order).
2. Memeriksa perangkat workstation dan switch rack pada lingkungan overworld 2D top-down.
3. Melakukan perakitan kabel UTP pada meja kerja (Workbench):
   - Mengupas jaket pelindung kabel.
   - Mengurutkan 8 pin kawat tembaga sesuai standar EIA/TIA-568A atau EIA/TIA-568B.
   - Melakukan crimping konektor RJ-45.
   - Menguji kabel menggunakan cable tester (deteksi kawat putus, silang, atau terbalik).
4. Menghubungkan kabel hasil rakitan ke port switch rack 24-port atau PC target (kabel Straight-Through vs Crossover).
5. Menguji konektivitas menggunakan utilitas terminal ICMP Ping (evaluasi respon TTL, delay latency, dan packet loss).

---

## 2. Struktur Arsitektur Direktori Game

```
Patch_And_Ping_Game/
├── project.godot                     # Konfigurasi engine Godot (Resolusi 1280x720, GL Compatibility)
├── .gitignore                        # Konfigurasi pengabaian file internal, binary, dan build
├── README.md                         # Ringkasan identitas proyek dan panduan kompilasi
├── scenes/                           # Scene visual tingkat tinggi
│   └── WiringWorkbench.tscn          # Meja kerja perakitan kabel UTP dan konektor RJ-45
├── scripts/                          # Skrip pengontrol dan logika game
│   ├── WiringWorkbench.gd            # Logika validasi standar T568A/B, crosstalk NEXT/FEXT, dan tipe kabel
│   └── screenshot_taker.gd           # Skrip otomatisasi penangkap layar headless engine
├── src/                              # Arsitektur kode sumber modular
│   ├── autoload/                     # Global singleton manager (GameManager, AudioManager)
│   ├── scenes/
│   │   ├── main_menu/                # Scene dan skrip antarmuka Menu Utama & Splash Screen
│   │   └── gameplay/                 # Modul gameplay (workbench_crimp, rack, overworld)
│   └── ui/                           # Komponen antarmuka pengguna modular
├── assets/                           # Aset resmi produksi yang siap dipakai engine
│   ├── audio/                        # Sound effects (WAV) dan musik latar (OGG)
│   ├── sprites/                      # Sprite terkurasi (workbench, overworld tileset, UI)
│   └── fonts/                        # Font piksel dan monospaced
├── assets_raw_ai/                    # Zona isolasi aset generator AI dan skrip otomasi pembuatan aset
│   ├── scripts/                      # Skrip Python pembuat palet kawat, tileset, dan sintesis audio
│   ├── palette/                      # Swatch warna acuan standar kawat T568A dan T568B
│   ├── sprites_raw/                  # Aset visual mentah sebelum kurasi
│   └── audio_raw/                    # Audio mentah sebelum dimasukkan ke engine
├── tests/                            # Pengujian mandiri berbasis skrip
│   └── test_wiring_logic.gd          # Unit test 6 kasus uji logika kabel RJ-45 (100% PASS)
├── workspace_luigy_art/              # Workspace pembagian tugas divisi grafis & lingkungan
├── workspace_faizun_audio_qa/        # Workspace pembagian tugas divisi audio, UI & QA
└── docs/                             # Dokumentasi arsitektur dan panduan desain
    ├── GAMBARAN_DAN_STRUKTUR_GAME.md # Gambaran kasar dan peta hierarki game (file ini)
    └── PANDUAN_DESAIN_UI_FAIZUN.md   # Spesifikasi visual, palet warna, dan prompt aset untuk desainer
```

---

## 3. Spesifikasi Teknis Engine

- Target Engine: Godot Engine v4.x (Kompatibel dengan 4.3 dan 4.7.2).
- Renderer: GL Compatibility (Dukungan penuh untuk ekspor Web HTML5 dan desktop ringan).
- Resolusi Layar: 1280 x 720 piksel (Rasio 16:9).
- Skalasi Jendela: Mode `canvas_items`, Aspect `keep`.
- Mode Tekstur: Filter Nearest (Pixel-Art Crisp, bebas blur).
- Standar Pinout:
  - T568A: Putih-Hijau, Hijau, Putih-Oranye, Biru, Putih-Biru, Oranye, Putih-Cokelat, Cokelat.
  - T568B: Putih-Oranye, Oranye, Putih-Hijau, Biru, Putih-Biru, Hijau, Putih-Cokelat, Cokelat.

---

## 4. Cara Menjalankan Game & Unit Test

### Menjalankan Game di Godot Editor
1. Buka Godot Engine.
2. Pilih Import, lalu arahkan ke file `project.godot`.
3. Buka scene `scenes/WiringWorkbench.tscn`.
4. Tekan tombol F6 untuk menjalankan scene.

### Menjalankan Unit Test Headless
Jalankan perintah berikut di terminal:
```bash
godot --headless --path . -s res://tests/test_wiring_logic.gd
```
Keluaran yang diharapkan:
```text
[UNIT TEST] MEMULAI PENGUJIAN LOGIKA WIRING RJ-45
HASIL PENGUJIAN: 6/6 TEST BERHASIL LULUS
UNIT_TEST_RESULT: SUCCESS
```
