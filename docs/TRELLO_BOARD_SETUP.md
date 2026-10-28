# STRUKTUR PAPAN TRELLO & DETAIL KARTU SPRINT MINGGU 1 - 4
# [PROYEK AKHIR WORKSHOP PPLG - GAMEPROG]
# Game: Patch & Ping (Patch & Ping: LAN Operations)

> **Catatan Penting**: Seluruh checklist tugas di bawah ini berstatus **BELUM DICENTANG (`[ ]`)** sesuai instruksi. Silakan salin deskripsi dan kartu-kartu berikut langsung ke Board Trello tim.

---

## 1. Deskripsi Papan Trello (About This Board / Description)

```markdown
[PROYEK AKHIR WORKSHOP PPLG - GAMEPROG]
Game: Patch & Ping (Patch & Ping: LAN Operations)
Sub-Materi Resmi Kurikulum: Media Transmisi Fisik dan Pengujian Konektivitas Jaringan Lokal (ICMP)
Target Platform: Web Browser (HTML5 WebGL 2.0 via Godot Engine 4.x) & Windows x64

Board Trello ini berfungsi sebagai pusat manajemen sprint mingguan, pelaporan progres berkala, dan dokumentasi integrasi proyek akhir bagi tim pengembang, Dosen Pengampu, dan Asisten Praktikum.

---

TIM PENGEMBANG & DISTRIBUSI PERAN
1. Muhammad Rayhan Najib (NIM: 240533600012) - Lead Programmer & System Architect
2. Luigy Liem (NIM: 240533600468) - Lead 2D Pixel Artist & UI/UX Designer
3. M. Faizun Ni'am (NIM: 240533600539) - Audio Composer, Level Designer & QA Lead

Dosen Pengampu: [Nama Dosen Pengampu PPLG]
Asisten Praktikum: [Nama Asisten Praktikum Game Development]

---

RUANG LINGKUP MATERI & MEKANIK UTAMA
- Fokus Silabus: Standar pengkabelan terstruktur (Structured Cabling T568A/B pada kabel UTP Cat5e/Cat6), alokasi port patch panel rack server, dan verifikasi integritas data end-to-end via utilitas ICMP (ping).
- Genre: Technical Simulation / Puzzle RPG Mini-game (2D Dual-Perspective: Overworld Top-Down + Workbench Close-Up).
- Core Loop: Ambil Tiket Gangguan -> Eksplorasi Ruang Server -> Mini-game Crimping & Continuity Tester 8-LED -> Patching Port Switch 24-Port -> Verifikasi ICMP Ping CLI.

---

LUARAN WAJIB PROYEK (TARGET DELIVERABLES)
1. Web Build Game (Export Godot 4 GL Compatibility untuk deploy webhost lab).
2. Repositori Source Code & Aset Final.
3. Game Design Document (GDD) v1.0.0 Final.
4. Poster Promosi Digital format A4 (Steam Store Aesthetic).
5. Video Trailer Gameplay durasi ~5 menit.
6. Pendaftaran Hak Cipta (HKI) Game terbit sebelum Minggu ke-16.
7. Instrumen & Laporan Pengujian: Functional Test (Internal) & Alpha Test (Lintas Kelompok).
```

---

## 2. Struktur Kolom (Lists) Papan Trello

1. `📌 INFO & DOKUMEN PROYEK`
2. `📋 BACKLOG FITUR & ASET`
3. `🚀 SPRINT 1 (MINGGU 1): Pondasi Engine & Asset Setup`
4. `⚙️ SPRINT 2 (MINGGU 2): Core Mechanics & Workbench`
5. `🔍 SPRINT 3 (MINGGU 3): ICMP Terminal, Audio & 3 Level`
6. `🏁 SPRINT 4 (MINGGU 4): Polish, Web Build, Trailer, Testing & HKI`
7. `🔄 IN PROGRESS`
8. `🧪 REVIEW & QA`
9. `✅ DONE / VERIFIED`
10. `📊 LAPORAN DOSEN (WEEKLY LOGBOOK)`

---

## 3. Rincian Kartu Per Kolom (Card by Card)

### DAFTAR 1: 📌 INFO & DOKUMEN PROYEK

#### Kartu 1.1: [DOC] Berkas Spesifikasi, Pedoman & SOP Repositori
- **Members**: Rayhan, Luigy, Faizun, Dosen, Asprak
- **Labels**: `Documentation`, `High Priority`
- **Description**:
  Pusat tautan dan acuan berkas formal proyek akhir.
  - Link Dokumen GDD v1.0.0: `docs/GDD.md`
  - Link Spesifikasi Poster A4: `docs/POSTER_SPEC_A4.md`
  - SOP Kolaborasi Trello & GitHub: `docs/TRELLO_GITHUB_WORKFLOW.md`
- **Checklist Tugas**:
  - [ ] Membagikan link Trello board ini kepada Dosen Pengampu & Asisten Praktikum
  - [ ] Memastikan repositori GitHub berstatus PRIVATE (hanya diakses tim pengembang)
  - [ ] Mengunggah berkas PDF GDD v1.0.0 ke attachment kartu ini
  - [ ] Mengonfirmasi seluruh anggota memahami larangan Visual Novel & Endless Runner

---

### DAFTAR 3: 🚀 SPRINT 1 (MINGGU 1): Pondasi Engine & Asset Setup

#### Kartu 1.A: [DEV] Inisialisasi Proyek Godot 4 & Target Export WebGL 2.0
- **Member**: Muhammad Rayhan Najib
- **Labels**: `Code`, `Sprint 1`
- **Description**:
  Setup konfigurasi dasar engine Godot 4 dengan renderer GL Compatibility agar siap diekspor ke HTML5 Web.
- **Checklist Tugas**:
  - [ ] Membuat file `project.godot` dengan resolusi viewport 1280x720 (16:9, stretch canvas_items)
  - [ ] Mengatur default texture filter ke Nearest (0) untuk grafis pixel art tajam
  - [ ] Mengonfigurasi rendering method ke `gl_compatibility` (Web export requirement)
  - [ ] Menyiapkan struktur folder `src/autoload/`, `src/scenes/`, `assets/`, dan `assets_raw_ai/`
  - [ ] Menguji initial run Godot 4 tanpa error atau warning pada terminal debug

#### Kartu 1.B: [ART] Moodboard, Palet Warna & Tileset Dasar Overworld
- **Member**: Luigy Liem
- **Labels**: `Art/UI`, `Sprint 1`
- **Description**:
  Penyusunan palet warna retro cyber-industrial dan tileset overworld ruang lab komputer serta server room.
- **Checklist Tugas**:
  - [ ] Mengunci palet 8 warna standar TIA/EIA-568A dan T568B sesuai panduan `workspace_luigy_art/palette_and_specs.md`
  - [ ] Merancang tileset 16x16 atau 32x32: lantai lab linoleum, dinding bertekstur bata/panel, meja CBT, kursi teknisi
  - [ ] Membuat sprite Server Rack 42U (tampak depan berpintu kaca gelap)
  - [ ] Mengekspor aset hasil kurasi ke `assets/sprites/overworld/` dalam format PNG transparan

#### Kartu 1.C: [AUDIO] Soundscape Research & SFX Taktil Meja Kerja
- **Member**: M. Faizun Ni'am
- **Labels**: `Audio`, `Sprint 1`
- **Description**:
  Riset dan penyiapan sampel audio berkarakteristik mekanis untuk mini-game meja kerja teknisi.
- **Checklist Tugas**:
  - [ ] Menyiapkan sampel bunyi pisau cutter mengupas jaket PVC (`sfx_wire_strip.wav`)
  - [ ] Menyiapkan sampel gesekan kawat tembaga lentur (`sfx_wire_straighten.wav`)
  - [ ] Menyiapkan sampel potongan kawat rata (`sfx_wire_cut_flush.wav`)
  - [ ] Menyiapkan sampel bunyi tuas tang crimper ditekan (`sfx_crimp_action.wav`)
  - [ ] Menstandarisasi format seluruh sampel ke WAV 16-bit 44.1kHz

---

### DAFTAR 4: ⚙️ SPRINT 2 (MINGGU 2): Core Mechanics & Workbench

#### Kartu 2.A: [DEV] Mini-Game Meja Kerja (Kupas, Urut Pin T568, Crimp & Tester)
- **Member**: Muhammad Rayhan Najib
- **Labels**: `Code`, `Sprint 2`, `Core Mechanic`
- **Description**:
  Pengembangan sistem drag-and-drop 8 helai kawat tembaga, deteksi urutan standar T568A vs T568B, animasi crimping, dan simulasi 8-LED cable tester.
- **Checklist Tugas**:
  - [ ] Membuat logika interaksi pengupasan jaket kabel UTP
  - [ ] Mengimplementasikan slot susunan 8 pin tembaga dengan deteksi urutan warna akurat
  - [ ] Mengimplementasikan logika pemotongan rata dan insersi ke konektor RJ-45
  - [ ] Membangun mekanisme aksi tang crimper dengan feedback animasi penekanan pin
  - [ ] Membangun logika pengujian Cable Tester: 8 LED menyala berurutan (Pin 1 s.d. 8)
  - [ ] Mengintegrasikan kalkulasi atribut Signal Integrity (%) berdasarkan akurasi urutan pin

#### Kartu 2.B: [ART] Macro Close-Up Asset Pack (Meja Kerja & Konektor RJ-45)
- **Member**: Luigy Liem
- **Labels**: `Art/UI`, `Sprint 2`
- **Description**:
  Produksi aset visual high-detail pixel art untuk perspektif mikro meja kerja.
- **Checklist Tugas**:
  - [ ] Menggambar close-up kabel UTP Cat5e/Cat6 dengan 8 kawat terpisah
  - [ ] Menggambar bodi konektor RJ-45 transparan dengan rongga 8 pin tembaga
  - [ ] Menggambar tang crimping presisi (posisi terbuka dan posisi menekan)
  - [ ] Menggambar unit Cable Continuity Tester kotak dengan 8 LED indikator hijau/merah
  - [ ] Menggambar faceplate switch rack 24-port dengan slot RJ-45 berpenomoran jelas

#### Kartu 2.C: [DEV/DESIGN] Sistem Ekonomi In-Game & Collectible Items
- **Member**: Muhammad Rayhan Najib & M. Faizun Ni'am
- **Labels**: `Design`, `Code`, `Sprint 2`
- **Description**:
  Penerapan sistem komisi uang (`Rp`) dari penyelesaian tiket dan toko hardware (*IT Supply Store*).
- **Checklist Tugas**:
  - [ ] Membuat script `EconomyManager.gd` (saldo kas, riwayat upah tiket)
  - [ ] Menerapkan Item 1: *Gold-Plated RJ-45 Connectors* (+15% toleransi Signal Integrity)
  - [ ] Menerapkan Item 2: *Digital Fluke Cable Tester* (deteksi instan pin cacat)
  - [ ] Menerapkan Item 3: *Heavy-Duty Ratchet Crimping Tool* (kecepatan crimp 2x lipat)
  - [ ] Membuat antarmuka UI Toko Alat IT sederhana untuk transaksi beli/jual item

---

### DAFTAR 5: 🔍 SPRINT 3 (MINGGU 3): ICMP Terminal, Audio & 3 Level

#### Kartu 3.A: [DEV] Virtual Terminal ICMP Ping & Simulasi Latensi RTT
- **Member**: Muhammad Rayhan Najib
- **Labels**: `Code`, `Sprint 3`, `Core Mechanic`
- **Description**:
  Pengembangan terminal laptop teknisi untuk eksekusi perintah ICMP `ping` dengan feedback status jaringan nyata.
- **Checklist Tugas**:
  - [ ] Membangun UI jendela terminal CLI dengan font monospaced retro
  - [ ] Menerapkan parser perintah CLI: `ping <IP_Address> [-c count]`
  - [ ] Mensimulasikan output: `Reply from <IP>: bytes=32 time=<N>ms TTL=64`
  - [ ] Menangani kondisi galat: `Request timed out` (kabel putus/salah urutan pin)
  - [ ] Menangani kondisi galat: `Destination host unreachable` (salah colok port switch/VLAN)
  - [ ] Mengkalkulasi atribut Network Latency (RTT ms) berdasarkan kondisi fisik kabel

#### Kartu 3.B: [QA/DESIGN] Skenario 3 Level Cerita & Trouble Tickets
- **Member**: M. Faizun Ni'am
- **Labels**: `Design`, `QA`, `Sprint 3`
- **Description**:
  Perancangan alur cerita dan tiket kasus bertingkat untuk Level 1, Level 2, dan Level 3.
- **Checklist Tugas**:
  - [ ] Level 1 (Lab CBT): Kasus 3 PC klien putus koneksi, solusi Straight-Through (T568B), ping `192.168.1.1`
  - [ ] Level 2 (Kantor 2 Lantai): Uplink antar-switch tanpa MDIX (kabel Crossover T568A ke B), patch panel #12, ping `10.10.2.1`
  - [ ] Level 3 (NOC Server): Mengatasi kabel loop broadcast storm pada port 7-8 switch, isolasi server via kabel STP, ping `172.16.0.1`
  - [ ] Menyusun data resource tiket: deskripsi komplain, batas waktu shift, target IP, toleransi SLA

#### Kartu 3.C: [AUDIO] Komposisi BGM Lo-Fi & SFX Jaringan Selesai
- **Member**: M. Faizun Ni'am
- **Labels**: `Audio`, `Sprint 3`
- **Description**:
  Penyelesaian seluruh komposisi musik dan sound effect feedback jaringan.
- **Checklist Tugas**:
  - [ ] Menyelesaikan `bgm_main_menu.ogg` (lo-fi retro synthwave)
  - [ ] Menyelesaikan `bgm_server_room.ogg` (ambient kipas server + bass drone)
  - [ ] Mengintegrasikan `sfx_rj45_plug_click.wav` (bunyi klik mengunci di port switch)
  - [ ] Mengintegrasikan `sfx_ping_echo_reply.wav` (chime sukses ping) dan `sfx_ping_timeout.wav` (nada timeout)
  - [ ] Menguji seamless loop pada audio bus Master, Music, dan SFX

---

### DAFTAR 6: 🏁 SPRINT 4 (MINGGU 4): Polish, Web Build, Trailer, Testing & HKI

#### Kartu 4.A: [DEV] Halaman About/Credits & Build Web HTML5 (GL Compatibility)
- **Member**: Muhammad Rayhan Najib
- **Labels**: `Code`, `Release`, `Sprint 4`
- **Description**:
  Implementasi scene kredit lengkap dan ekspor final game ke format WebGL 2.0 siap hosting.
- **Checklist Tugas**:
  - [ ] Membuat scene `about_credits.tscn`: Foto, Nama, NIM (Rayhan, Luigy, Faizun)
  - [ ] Menambahkan identitas Dosen Pengampu & Asisten Praktikum di scene Credits
  - [ ] Memasang preset export HTML5 Web pada Godot 4
  - [ ] Menghasilkan output build di folder `build/web/` (`index.html`, `.wasm`, `.pck`, `.js`)
  - [ ] Menguji gameplay di browser Chrome/Edge tanpa kendala WebGL crash

#### Kartu 4.B: [ART] Finalisasi Poster Promosi Digital A4 (Steam Store Page Style)
- **Member**: Luigy Liem
- **Labels**: `Art/UI`, `Deliverable`, `Sprint 4`
- **Description**:
  Penyusunan poster promosi format A4 resolusi tinggi (300 DPI) mengadopsi estetika Steam Store.
- **Checklist Tugas**:
  - [ ] Menata tata letak poster sesuai spesifikasi `docs/POSTER_SPEC_A4.md`
  - [ ] Memasang 4 screenshot utama: Workbench Close-Up, Overworld Lab, Rack Switch, Terminal Ping
  - [ ] Memasang Steam Metadata Box: Review Score, Developer, Tags, System Requirements
  - [ ] Memasang foto, nama, dan NIM tim serta nama Dosen & Asprak
  - [ ] Mengekspor berkas poster akhir dalam format PDF Print & PNG High-Res

#### Kartu 4.C: [QA] Pelaksanaan Uji Coba Alpha (Lintas Kelompok) & Form Evaluasi
- **Member**: M. Faizun Ni'am
- **Labels**: `QA`, `Testing`, `Sprint 4`
- **Description**:
  Pelaksanaan pengujian fungsionalitas dan user experience ke kelompok mahasiswa lain.
- **Checklist Tugas**:
  - [ ] Menyiapkan form kuesioner berdasarkan `docs/ALPHA_TEST_FORM.md`
  - [ ] Mendistribusikan Web Build game kepada minimal 2 kelompok mahasiswa lain
  - [ ] Mengumpulkan data evaluasi pemahaman materi T568A/B dan ICMP ping
  - [ ] Mengisi lembar penilaian rekan sejawat internal tim (`docs/PEER_REVIEW_FORM.md`)
  - [ ] Merekap hasil umpan balik dan rekomendasi perbaikan

#### Kartu 4.D: [TIM] Perekaman Video Trailer Gameplay 5 Menit & Berkas HKI
- **Member**: Rayhan, Luigy, Faizun
- **Labels**: `Deliverable`, `Sprint 4`
- **Description**:
  Produksi video trailer gameplay durasi ~5 menit dan penyiapan kelengkapan pendaftaran Hak Cipta (HKI).
- **Checklist Tugas**:
  - [ ] Merekam footage gameplay: Alur tiket -> Kupas kawat -> Crimp -> Patch Rack -> ICMP Ping
  - [ ] Menambahkan voiceover/narasi teks penjelasan konsep kurikulum transmisi fisik & ICMP
  - [ ] Melakukan editing video trailer dengan durasi pas ~5 menit (resolusi 1080p)
  - [ ] Menyiapkan buku manual/deskripsi ciptaan untuk pendaftaran HKI sebelum Minggu ke-16
  - [ ] Menyimpan draf pendaftaran HKI dan surat pernyataan karya orisinal tim

---

### DAFTAR 10: 📊 LAPORAN DOSEN (WEEKLY LOGBOOK)

#### Kartu L1: 📑 Logbook Minggu 1: Arsitektur Engine & Setup Ruang Kerja
- **Checklist Evaluasi Dosen/Asprak**:
  - [ ] Struktur folder Godot 4 bersih dan isolasi folder `assets_raw_ai/` terpenuhi
  - [ ] Dokumen GDD v1.0.0 selesai memuat 3 atribut, 3 collectible item, dan 3 level
  - [ ] Repositori GitHub terkonfigurasi PRIVATE tanpa invite dosen/asprak
  - [ ] Seluruh kartu Trello Minggu 1 memiliki penanggung jawab jelas

#### Kartu L2: 📑 Logbook Minggu 2: Prototipe Meja Kerja Crimping & Toko Alat
- **Checklist Evaluasi Dosen/Asprak**:
  - [ ] Mini-game perakitan kabel T568A dan T568B dapat dimainkan
  - [ ] Cable continuity tester 8-LED berfungsi sekuensial
  - [ ] Sistem ekonomi upah uang (`Rp`) dan item boost terintegrasi
  - [ ] Aset sprite meja kerja buatan Luigy telah lolos kurasi ke folder `assets/sprites/`

#### Kartu L3: 📑 Logbook Minggu 3: Terminal ICMP Ping, SFX & 3 Level Cerita
- **Checklist Evaluasi Dosen/Asprak**:
  - [ ] Terminal diagnostik ICMP `ping` memvalidasi RTT latensi dan status galat (RTO)
  - [ ] Skenario 3 level materi (Lab CBT, Kantor Startup, NOC Server Room) selesai
  - [ ] Audio BGM lo-fi dan SFX taktil buatan Faizun telah terpasang di bus audio
  - [ ] Progres integrasi sistem mencapai minimal 85%

#### Kartu L4: 📑 Logbook Minggu 4: Rilis Web Build, Poster Steam, Trailer & HKI
- **Checklist Evaluasi Dosen/Asprak**:
  - [ ] Game berhasil di-export ke Web HTML5 dan dapat dimainkan via browser
  - [ ] Halaman About/Credits memuat foto, nama, NIM pengembang, serta Dosen & Asprak
  - [ ] Poster promosi digital format A4 bergaya Steam Store selesai dicetak/diekspor
  - [ ] Video trailer gameplay ~5 menit telah diunggah
  - [ ] Rekapitulasi hasil Alpha Testing (lintas kelompok) dan Peer Review terlampir
  - [ ] Berkas pendaftaran HKI lengkap sebelum batas waktu Minggu ke-16
