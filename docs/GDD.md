# GAME DESIGN DOCUMENT (GDD)
# Patch & Ping: LAN Operations
> **Sub-Materi Kurikulum**: Media Transmisi Fisik dan Pengujian Konektivitas Jaringan Lokal (ICMP)  
> **Target Engine**: Godot Engine 4.x (Target Build Utama: Web HTML5 Export)  
> **Dokumen Rujukan**: Spesifikasi Proyek Akhir PPLG (10-Spesifikasi Proyek Akhir PPLG.pdf)  
> **Status**: Final Specification v1.0.0  

---

## 1. Executive Summary & Identitas Game

- **Judul Game**: *Patch & Ping: LAN Operations*
- **Sub-Judul**: *Simulator Pengkabelan Terstruktur TIA/EIA-568 & Diagnostik ICMP*
- **Genre**: *Technical Simulation / Puzzle RPG Mini-game* (Dilarang keras: Visual Novel & Endless Runner).
- **Target Platform**: Web Browser (HTML5 WebGL 2.0 via Godot 4 Web Export) & Standalone PC (Windows x64).
- **Resolusi Dasar**: 1280 × 720 (16:9 Aspect Ratio, Pixel-Snap 2D).
- **Tim Pengembang**:
  1. **Muhammad Rayhan Najib** (NIM: 240533600012) — *Lead Programmer & System Architect*
  2. **Luigy Liem** (NIM: 240533600468) — *Lead 2D Pixel Artist & UI/UX Designer*
  3. **M. Faizun Ni'am** (NIM: 240533600539) — *Audio Composer, Level Designer & QA Lead*
- **Dosen Pengampu & Pembina**: Dosen Pengampu Matakuliah PPLG & Asisten Praktikum Game Dev.

### Core Logline:
> *"Jadilah teknisi jaringan handal di ruang server! Kupas kabel UTP, tata 8 helai konduktor sesuai standar T568A/B, crimping konektor RJ-45 dengan presisi mekanis, alokasikan port patch panel rack server, dan buktikan konektivitas end-to-end melalui perintah ICMP Ping tanpa packet loss!"*

---

## 2. Gaya Visual & Dual-Perspective Camera System

Game mengusung pendekatan visual hibrida dua sudut pandang (*Dual-Perspective System*):

```
+--------------------------------------------------------------------------+
| 1. PERSPEKTIF MAKRO: OVERWORLD TOP-DOWN 2D (RPG MAKER VIBE)              |
| - Karakter teknisi bergerak (WASD / Panah) di lab komputer, kantor, rack |
| - Interaksi meja kerja, rak server, papan pengumuman tiket               |
| - Resolusi grid: 16x16 atau 32x32 pixel art                              |
+--------------------------------------------------------------------------+
                                     │ (Tekan tombol INTERACT / Spacebar)
                                     ▼
+--------------------------------------------------------------------------+
| 2. PERSPEKTIF MIKRO: WORKBENCH & RACK CLOSE-UP (HIGH-DETAIL PIXEL ART)   |
| - Tampilan close-up resolusi tinggi dengan tekstur visual nyata:         |
|   a) Meja Crimping: Serat tembaga 8 warna, jaket PVC, pin emas RJ-45     |
|   b) Cable Tester: 8 deret lampu LED hijau/merah menyala berurutan       |
|   c) Server Rack: Port RJ-45 switch 24-port dengan lampu link/activity   |
|   d) Laptop Teknisi: Virtual Terminal CLI monospaced untuk perintah ping |
+--------------------------------------------------------------------------+
```

---

## 3. Core Gameplay Loop (Siklus Bermain)

Setiap sesi shift kerja teknisi berjalan melalui 5 fase terintegrasi:

```
[1. Ambil Tiket Gangguan]
        │ Membaca keluhan user (misal: "PC-04 Ruang CBT mati koneksi").
        ▼
[2. Eksplorasi Ruangan]
        │ Berjalan ke meja kerja client atau rack server di overworld.
        ▼
[3. Meja Kerja / Workbench Mini-Game]
        │ a. Kupas jaket pelindung kabel UTP Cat5e/Cat6.
        │ b. Urutkan 8 helai warna tembaga (T568A atau T568B).
        │ c. Potong rata kabel dengan tang potong.
        │ d. Dorong masuk ke konektor RJ-45 & crimp dengan tang crimping.
        │ e. Nyalakan Cable Tester untuk verifikasi kontinuitas 8 pin.
        ▼
[4. Rack Server & Port Patching]
        │ Pasang patch cord dari patch panel ke port switch yang sesuai.
        │ Hindari port mati / loop fisik (*broadcast storm*).
        ▼
[5. Diagnostik ICMP Ping di Laptop]
        │ Jalankan perintah `ping 192.168.1.1 -c 4`.
        │ Jika "Reply from ... bytes=32 time=1ms TTL=64" -> Tiket SUKSES!
        │ Jika "Request timed out" -> Cek ulang kabel / pin / port switch.
```

---

## 4. Tiga (3) Atribut Game Utama (Wajib Spesifikasi)

1. **Signal Integrity / Link Quality (%)**:
   - Menunjukkan keakuratan fisik kabel tembaga dan pin RJ-45.
   - Nilai 100% jika urutan warna T568 tepat, kupasan rapi, dan crimp sempurna (Link Gigabit 1000 Mbps).
   - Nilai drop jika kabel tertekuk, ada pin tembaga tidak menyentuh konduktor, atau kupasan terlalu panjang sehingga timbul *crosstalk*.
2. **Network Latency / RTT (Round Trip Time dalam milidetik - ms)**:
   - Merefleksikan responsivitas koneksi jaringan saat dilakukan pengujian ICMP ping.
   - Skenario normal LAN: Latency stabil 1 ms – 3 ms.
   - Skenario gangguan: Latency melonjak > 100 ms (kabel cacat/noise tinggi) atau tak terhingga (Request Timed Out).
3. **SLA Uptime / Reputasi Teknisi (Bintang / Lives)**:
   - Indikator performa kerja teknisi (skala 1-3 bintang, 3 poin toleransi kesalahan per shift).
   - Berkurang jika salah memasang standar urutan pin, salah colok port VLAN, atau waktu shift habis sebelum tiket selesai.

---

## 5. Tiga (3) Collectible Items & In-Game Economy (Wajib Spesifikasi)

Setiap tiket yang terselesaikan memberikan upah koin Rupiah (`Rp`) yang dapat dibelanjakan di **IT Supply Store**:

1. **Gold-Plated RJ-45 Modular Connectors (Item Fisik)**:
   - Pin konektor berbahan tembaga lapis emas 50-micron.
   - *Fungsi Gameplay*: Memberikan pasif booster +15% toleransi kesalahan crimping dan mengunci *Signal Integrity* minimal 95%.
   - *Harga Beli*: Rp 50.000 (dapat dijual kembali seharga Rp 25.000).
2. **Digital Fluke Cable Continuity Tester (Item Alat)**:
   - Alat uji kabel digital multifungsi dengan layar LCD.
   - *Fungsi Gameplay*: Membaca kelemahan urutan pin secara otomatis dalam 0.5 detik tanpa pemain harus menunggu animasi LED 1-8 berjalan manual.
   - *Harga Beli*: Rp 250.000.
3. **Heavy-Duty Ratchet Crimping Tool (Item Alat)**:
   - Tang crimping profesional dengan mekanisme *ratchet release*.
   - *Fungsi Gameplay*: Mempercepat durasi proses penekanan pin konektor hingga 50% dan meniadakan resiko pin bengkok saat ditekan.
   - *Harga Beli*: Rp 150.000.

---

## 6. Progresi Tiga (3) Level Berbasis Materi Kurikulum

### Level 1: Lab Komputer Sekolah SMK/Kampus
- **Fokus Materi**: Dasar Media Transmisi UTP & Standar Pengkabelan *Straight-Through* (TIA/EIA-568B).
- **Studi Kasus**: Sebanyak 3 unit PC di laboratorium komputer tidak bisa terhubung ke server ujian lokal karena kabel patch cord lama putus terinjak kursi dan pengunci konektor RJ-45 patah.
- **Tugas Pemain**:
  1. Mengambil spool kabel UTP Cat5e baru dari rak inventory.
  2. Melakukan kupas, urutkan 8 warna standar T568B (*Putih-Oranye, Oranye, Putih-Hijau, Biru, Putih-Biru, Hijau, Putih-Cokelat, Cokelat*).
  3. Crimp kedua sisi ujung dengan standar yang sama (Straight-Through).
  4. Uji kabel dengan Cable Tester (LED 1-8 menyala hijau sekuensial).
  5. Colok ke PC dan port wall-plate.
  6. Buka laptop teknisi, eksekusi `ping 192.168.1.1` -> Sukses Reply 1ms!

### Level 2: Gedung Kantor Startup 2 Lantai
- **Fokus Materi**: Pengkabelan *Crossover* (T568A ke T568B) & Manajemen Port Patch Panel.
- **Studi Kasus**: Switch distribusi lantai 1 kehilangan link ke switch lantai 2 karena port uplink model lama belum mendukung auto-MDIX (memerlukan kabel Crossover). Selain itu kabel di patch panel berantakan sehingga teknisi harus menelusuri nomor port yang benar.
- **Tugas Pemain**:
  1. Membuat kabel Crossover: Ujung A menggunakan standar T568A (*Putih-Hijau, Hijau, Putih-Oranye, Biru, Putih-Biru, Oranye, Putih-Cokelat, Cokelat*), Ujung B menggunakan T568B.
  2. Menguji kabel: Cable Tester menunjukkan pin 1 bersilang ke 3, pin 2 ke 6.
  3. Menancapkan kabel patch cord dari Patch Panel port #12 ke Switch port Gigabit Uplink.
  4. Menjalankan diagnostik ICMP `ping 10.10.2.1` -> Sukses Reply 2ms.

### Level 3: Data Center & Network Operation Center (NOC)
- **Fokus Materi**: Penanganan Kabel Berperisai (STP Cat6 Shielded), Loop Switching (Broadcast Storm), dan Isolasi Port.
- **Studi Kasus**: Server transaksi keuangan mengalami *intermittent loss* karena interferensi elektromagnetik dari trafo listrik. Terjadi pula insiden jaringan lambat parah akibat kabel loop antar-port switch oleh teknisi magang.
- **Tugas Pemain**:
  1. Memilih kabel berpelindung STP Cat6 Shielded dan mengisolasi ground kabel.
  2. Menyelidiki rack server: Menemukan indikator LED berkedip histeris pada Port 7 dan 8 (terjadi switching loop). Pemain mencabut kabel pemicu loop.
  3. Mengalokasikan port server database ke Port 24 (VLAN Keuangan).
  4. Menjalankan pengujian mendalam terminal:
     - `ping 172.16.0.1 -c 10`
     - Evaluasi hasil: 0% packet loss, min/avg/max = 0.8/1.1/1.4 ms.
  5. Shift selesai dengan rating bintang 3!

---

## 7. Desain Audio & Soundscape (Tugas M. Faizun Ni'am)

- **BGM (Music)**:
  - *Main Menu*: Musik lo-fi synthwave santai bernuansa teknologi retro.
  - *Overworld Lab/Server Room*: Musik ambient dengan perpaduan suara desing kipas pendingin server (*server fan hum*) dan dengung trafo berfrekuensi rendah.
  - *Workbench Mini-Game*: Musik bertempo fokus (konsentrasi tinggi, minim melodi vokal).
- **SFX (Sound Effects)**:
  - `sfx_wire_cut.wav`: Bunyi gunting memotong jaket PVC kabel.
  - `sfx_wire_sort.wav`: Bunyi gesekan halus kawat tembaga saat diluruskan.
  - `sfx_crimp_snap.wav`: Bunyi *klek-klek-snap* mekanis dari tuas tang crimping.
  - `sfx_tester_beep.wav`: Bunyi bip ritmis indikator LED tester kabel (1 sampai 8).
  - `sfx_rj45_click.wav`: Bunyi *klik* pegas plastik konektor saat mengunci di port switch.
  - `sfx_ping_reply.wav`: Notifikasi chime sukses ICMP ping.
  - `sfx_ping_error.wav`: Buzzer peringatan saat *Request timed out* atau *Destination unreachable*.

---

## 8. Struktur Scene & Arsitektur Menu Godot 4

1. **SplashScreen (`src/scenes/main_menu/splash_screen.tscn`)**:
   - Animasi logo tim pengembang & identitas Jurusan Teknik Elektro & Informatika FT UM.
2. **MainMenu (`src/scenes/main_menu/main_menu.tscn`)**:
   - Menu: *Mulai Shift*, *Pilih Level*, *Toko Alat (Shop)*, *Tentang Pengembang (About)*, *Pengaturan Audio*, *Keluar*.
3. **LevelSelect (`src/scenes/level_select/level_select.tscn`)**:
   - Peta visual: Level 1 (Lab Sekolah), Level 2 (Kantor Startup), Level 3 (NOC Data Center).
4. **GameplaySession (`src/scenes/gameplay/`)**:
   - Mengatur state transisi antara `overworld_room` -> `workbench_crimp` -> `rack_patching` -> `terminal_icmp`.
5. **ScoreResultScreen (`src/scenes/result_screen/result_screen.tscn`)**:
   - Rekap nilai bintang 1-3, akurasi sinyal, latency rata-rata, reward uang, dan ulasan materi akademis.
6. **AboutCredits (`src/scenes/about_credits/about_credits.tscn`)**:
   - Menampilkan Foto, Nama, dan NIM pengembang (Rayhan, Luigy, Faizun).
   - Menampilkan Nama Dosen Pengampu PPLG dan Asisten Praktikum Game Development.

---

## 9. Kebijakan Manajemen Aset & Kode (Anti-Asal-asalan)

- **Folder `assets_raw_ai/`**: Seluruh skrip Python generator prompt, output gambar mentah dari Midjourney/DALL-E/StableDiffusion, dan file audio mentah DILARANG dimasukkan langsung ke game. Semuanya disimpan di sini.
- **Folder `assets/`**: Hanya berisi aset yang telah dikurasi, di-crop, dioptimasi resolusinya, dan diintegrasikan oleh Luigy (Art) dan Faizun (Audio).
- **Standar Kode GDScript**:
  - Menggunakan static typing penuh (`var speed: float = 200.0`).
  - Tidak ada kode spaghetti dalam satu file raksasa; dipisah menjadi controller, state machine, dan data resource.
