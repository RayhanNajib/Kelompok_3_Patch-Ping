# PANDUAN LENGKAP DESAIN VISUAL, UI & ASET SPRITE
# Proyek: Patch & Ping: LAN Operations
# Target Pembaca: M. Faizun Ni'am (Desainer UI/UX, Audio & QA)
# Penyusun: Tim Pengembang (Rayhan - Lead Programmer)
# Engine Target: Godot Engine 4.3 (GL Compatibility, 1280x720)

---

## 1. Ringkasan Eksekutif & Gambaran Game

### 1.1 Apa Itu Game "Patch & Ping"?
Patch & Ping: LAN Operations adalah game simulasi teknis dan puzzle edukasi berbasis 2D Pixel Art. Game ini dirancang khusus untuk materi kurikulum PPLG (Pengembangan Perangkat Lunak dan Gim) serta Teknik Komputer dan Jaringan (TKJ), dengan fokus pada Media Transmisi Fisik dan Pengujian Konektivitas Jaringan.

Pemain berperan sebagai Teknisi Jaringan Muda (Junior Network Administrator) yang bertugas di laboratorium komputer sekolah dan pusat data (NOC). Pemain harus menyelesaikan tiket gangguan jaringan harian, merakit kabel UTP secara presisi, melakukan crimping konektor RJ-45, menguji kabel dengan LAN tester, memasang kabel ke port switch rack, dan menjalankan perintah ping untuk memulihkan koneksi klien.

### 1.2 Loop Gameplay Inti (Core Loop)
1. Terima Tiket Gangguan: Membaca deskripsi keluhan (misal: "PC-04 Lab CBT tidak dapat mengakses server ujian").
2. Investigasi Lapangan (Overworld 2D Top-Down): Teknisi berjalan ke workstation yang bermasalah dan memeriksa port switch.
3. Meja Kerja Perakitan (Workbench Zoom View):
   - Memotong dan mengupas jaket pelindung kabel UTP.
   - Mengurai dan mengurutkan 8 kawat tembaga sesuai standar EIA/TIA-568A atau EIA/TIA-568B.
   - Memasukkan kawat ke konektor RJ-45 dan menekan tang crimping.
   - Menghubungkan kabel ke LAN cable tester untuk memeriksa integritas sinyal dan mendeteksi kawat putus/silang.
4. Patching & Verifikasi Koneksi: Menancapkan kabel ke port patch panel switch rack 24-port.
5. Uji Ping ICMP: Membuka terminal diagnostik, mengetik perintah ping (atau klik tombol uji), dan melihat respon TTL / Packet Loss.
6. Penutupan Tiket: Menerima upah shift (koin), reputasi lab meningkat, membuka level berikutnya.

---

## 2. Arah Seni & Referensi Visual (Visual Style Guide)

### 2.1 Mood & Tema Visual
- Perpaduan Gaya: Retro-Industrial IT Laboratory berpadu dengan Tactical Diagnostic Interface.
- Referensi Game Utama:
  - Shenzhen I/O & TIS-100 (Zachtronics): Tampilan skematik teknis, panel kerja bersih, nuansa perangkat keras nyata tanpa ornamen fantasi berlebih.
  - Papers, Please: Sudut pandang meja kerja fisik dengan dokumen manual, alat kerja tergeletak di meja, interaksi taktil geser-tarik.
  - Uplink & PC Building Simulator: Antarmuka monitor jaringan realistis, lampu LED berkedip, status port server rack 19 inci.
- Filosofi Tampilan: Nuansa perangkat komputer tahun 90-an hingga awal 2000-an (bezel monitor melengkung, font monospaced hijau terminal CRT, pelat besi rak server abu-abu tua, aksen kabel biru terang).

### 2.2 Palet Warna Resmi (Design Tokens)

| Kategori | Nama Warna | Kode Hex | Penggunaan |
|:---|:---|:---|:---|
| Background Utama | Midnight Dark Slate | `#0F172A` | Latar belakang layar, border monitor CRT |
| Background Panel | Steel Blue Slate | `#1E293B` | Kontainer jendela UI, pelat rack server |
| Surface Elemen | Deep Slate Gray | `#334155` | Tombol default, slot soket konektor |
| Aksen Utama | Electric Terminal Cyan | `#00E5FF` | Judul aktif, kursor terminal, garis highlight |
| Status Normal | Phosphor Green CRT | `#22C55E` | LED Link Gigabit (1 Gbps), teks Ping Reply |
| Status Siaga/Fast | Amber Warning LED | `#F59E0B` | LED Link 100 Mbps, batas kupasan kabel berlebih |
| Status Eror/Gagal | Hardware Red Alarm | `#EF4444` | LED kabel silang/putus, Request Timed Out |
| Teks Primer | Pure White / Ice Slate | `#F8FAFC` | Label tombol penting, teks instruksi utama |
| Teks Sekunder | Muted Cool Gray | `#94A3B8` | Subjudul, nomor pin konektor, metadata |

### 2.3 Standar Warna 8 Kawat TIA/EIA-568 (Wajib Presisi)

Warna kawat ini adalah elemen gameplay inti. Jangan mengubah saturasi warna kawat agar siswa tidak salah mengidentifikasi standar di dunia nyata:

1. Putih-Hijau: Garis selang-seling putih `#F1F5F9` dan hijau `#16A34A`
2. Hijau: Hijau pekat `#15803D`
3. Putih-Oranye: Garis selang-seling putih `#F1F5F9` dan oranye `#F97316`
4. Biru: Biru solid `#2563EB`
5. Putih-Biru: Garis selang-seling putih `#F1F5F9` dan biru `#3B82F6`
6. Oranye: Oranye pekat `#EA580C`
7. Putih-Cokelat: Garis selang-seling putih `#F1F5F9` dan cokelat `#92400E`
8. Cokelat: Cokelat kayu gelap `#78350F`

---

## 3. Spesifikasi Layar & Daftar Aset yang Dibutuhkan

Resolusi dasar game adalah 1280 x 720 piksel (Rasio 16:9). Seluruh sprite harus diekspor dalam format PNG dengan latar belakang transparan (RGBA).

### 3.1 Layar 1: Menu Utama (Main Menu)
Layar pertama saat game dibuka. Menggambarkan suasana meja kerja teknisi pada malam hari dengan monitor menyala.

Elemen yang dibutuhkan:
1. `menu_background.png` (1280 x 720 px):
   - Meja kayu teknisi dengan alas anti-statis hijau/biru tua.
   - Di tengah meja terdapat monitor CRT / flat retro menyala.
   - Di sudut meja terlihat gulungan kabel LAN biru, tang crimper, dan cangkir kopi.
   - Di latar belakang terlihat siluet rak server dengan lampu LED kecil.
2. `game_logo.png` (~480 x 140 px):
   - Tulisan "PATCH & PING: LAN OPERATIONS".
   - Font tebal industrial bergaya terminal/stencil.
   - Ornamen aksen konektor RJ-45 transparan pada huruf "P" atau lilitan kabel UTP di bawah teks.
3. `button_atlas.png` (9-slice ready atau ukuran tetap 280 x 48 px):
   - `btn_normal`: Pelat abu-abu gelap bergaris tepi tipis dengan lampu LED mati di kiri.
   - `btn_hover`: Garis tepi menyala cyan muda (`#00E5FF`), lampu LED menyala hijau (`#22C55E`).
   - `btn_pressed`: Turun 2 piksel ke bawah, warna sedikit lebih gelap.
4. Teks Tombol Menu:
   - Mulai Shift (Campaign Mode)
   - Meja Wiring (Free Play / Latihan)
   - Standar Pengkabelan (Buku Manual T568A/B)
   - Pengaturan
   - Keluar

### 3.2 Layar 2: Meja Kerja Perakitan (Wiring & Crimp Workbench)
Layar zoom-in saat pemain merakit dan menguji kabel.

Elemen yang dibutuhkan:
1. `workbench_mat.png` (1280 x 720 px):
   - Tekstur alas karet antistatis hijau tua atau biru industri dengan garis-garis grid pengukuran milimeter (skala 1 cm s.d. 15 cm untuk mengukur panjang kupasan kabel).
2. `utp_cable_bundle.png` (160 x 360 px):
   - Selubung kabel luar (jaket PVC abu-abu/biru) yang terkupas, dengan 8 urat kawat mencuat ke atas siap disusun.
3. `wire_single_atlas.png` (32 x 180 px per kawat):
   - Sprite individual masing-masing 8 kawat (Putih-Oranye, Oranye, Putih-Hijau, Biru, Putih-Biru, Hijau, Putih-Cokelat, Cokelat) dengan ujung tembaga berkilau.
4. `rj45_connector_macro.png` (240 x 300 px):
   - Konektor plastik transparan dari tampak atas. Terlihat 8 slot jalur tembaga tipis di dalamnya serta pengunci plastik (latch clip).
5. `crimping_tool.png` (320 x 480 px):
   - Tang crimper besi warna oranye/hitam dengan mata pisau penekan pin emas.
6. `cable_tester.png` (280 x 420 px):
   - Bodi tester plastik beige/kuning dengan 8 lampu LED indikator berjejer vertikal (angka 1 sampai 8) dan 1 LED Ground (G).
   - LED mati (`#334155`), LED menyala hijau (`#22C55E`), LED menyala merah e-ror (`#EF4444`).

### 3.3 Layar 3: Rak Server & Switch Patch Panel (Server Rack View)
Layar saat pemain menancapkan kabel hasil rakitan ke port jaringan.

Elemen yang dibutuhkan:
1. `switch_rack_faceplate.png` (960 x 180 px):
   - Panel depan switch 24-Port 1U warna hitam doff.
   - Terdapat nomor port 1 s.d. 24 yang tercetak jelas.
   - Setiap port memiliki lubang colokan RJ-45 dan dua lampu LED kecil (Link & Speed).
2. `patch_cable_plugged.png` (48 x 96 px):
   - Kepala kabel RJ-45 yang menancap pada port switch dengan kabel lengkung menjuntai ke bawah.

### 3.4 Layar 4: Topologi Lab & Terminal Diagnostik (Overworld & HUD)
1. `tileset_lab_computer.png` (Grid 32 x 32 px):
   - Ubin lantai keramik abu-abu lab sekolah.
   - Meja komputer panjang dengan monitor tabung dan CPU tower.
   - Rak server 42U tinggi dengan kabel tray di atasnya.
2. `terminal_window.png` (540 x 320 px):
   - Jendela pop-up terminal CLI hitam transparan untuk simulasi pengetikan `ping 192.168.1.1` dan pembacaan log status koneksi.

---

## 4. Prompt Generator AI Siap Pakai

Jika Faizun ingin memanfaatkan bantuan AI (seperti Midjourney v6, Stable Diffusion XL, DALL-E 3, atau Recraft) untuk menghasilkan draf dasar aset sebelum di-touch up menjadi pixel-art bersih, gunakan kumpulan prompt di bawah ini.

### Prompt A: Background Menu Utama (Workbench Room)
```text
Clean 16-bit pixel art main menu title screen background, cozy retro IT networking laboratory at night, wooden workbench desk with anti-static rubber mat, glowing vintage CRT computer monitor in center displaying network diagnostic terminal, tangled blue and yellow Cat6 ethernet patch cables on table, professional RJ-45 crimping tool and wire stripper lying on desk, dual-unit LAN cable tester with glowing green LEDs, 19-inch server rack cabinet in the dark background with soft blinking green status lights, sharp pixel edges, high contrast, cyberpunk industrial tech aesthetic, no blur, 1280x720 aspect ratio --ar 16:9
```

### Prompt B: Logo Game "Patch & Ping"
```text
16-bit pixel art title logo typography for game named "PATCH & PING: LAN OPERATIONS", bold geometric stencil block letters, industrial network technician theme, clear plastic RJ-45 ethernet connector integrated into the letter styling, subtle blue ethernet cable wrapping under the typography, electric cyan and neon green highlights on dark slate metal plate, isolated on pure black background, crisp pixel boundaries, zero anti-aliasing --no text artifacts
```

### Prompt C: UI Kit Tombol & Panel Server Rack
```text
Pixel art UI kit game asset sprite sheet, server rack 1U faceplate push buttons, network hardware mechanical switches, dark slate metallic panels with glowing cyan borders, rectangular toggle buttons with status LED circles, LAN cable tester 8-pin LED indicator array in green red and amber, 9-slice inventory dialog frames, crisp 32-bit pixel art asset pack, clean outlines, transparent background
```

### Prompt D: Props Meja Kerja & Alat Jaringan (Top-Down / 45-Degree)
```text
Pixel art sprite sheet of network technician tools and items, isolated on solid white background: heavy duty RJ-45 modular crimping plier with orange handles, digital LAN cable continuity tester master and remote unit, clear polycarbonate RJ-45 male plugs showing 8 gold pins, bundle of 8 colored copper wires fanned out neatly, UTP cable jacket stripper ring, coil of blue Cat5e ethernet patch cord, ceramic technical coffee mug, sharp pixel art game sprites
```

### Prompt E: Macro View Meja UTP Crimp (Workbench Mat)
```text
Top-down view 16-bit pixel art workbench mat for electronics repair, dark green ESD anti-static textured mat with printed millimeter grid ruler along the edges, center workstation area prepared for assembling ethernet cables, metallic wire guide clamps on sides, clean minimalist technical game background, 1280x720 resolution --ar 16:9
```

---

## 5. Standar Ekspor & Penyerahan Berkas

Untuk memastikan integrasi ke Godot Engine 4.3 berjalan mulus tanpa distorsi visual:

1. Format File: Seluruh aset visual wajib berformat `.png` 32-bit (RGBA, Transparan).
2. Pengaturan Tekstur (Texture Filter): Jangan gunakan filter Gaussian blur atau smoothing. Engine Godot dikonfigurasi menggunakan mode `Nearest` (Pixel Snap).
3. Struktur Folder Penyerahan:
   - Simpan draf kerja awal di: `workspace_faizun_audio_qa/guidelines/` atau `assets_raw_ai/sprites_raw/`.
   - File sprite final yang sudah bersih dan dipotong (cropped) akan dimasukkan ke folder engine resmi:
     - `assets/sprites/ui/` (tombol, panel, logo, HUD).
     - `assets/sprites/workbench/` (alas meja kerja, konektor makro, tester, tang).
     - `assets/sprites/overworld/` (tileset ruangan lab, meja PC, rak server).
4. Penamaan Berkas: Gunakan huruf kecil dan garis bawah (snake_case). Contoh: `btn_start_normal.png`, `rj45_connector_macro.png`, `cable_tester_base.png`.
