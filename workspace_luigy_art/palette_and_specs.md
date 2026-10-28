# PANDUAN PALET WARNA & SPESIFIKASI DIMENSI SPRITE
# Patch & Ping: LAN Operations

Agar gaya visual game konsisten antara overworld dan zoom workbench, gunakan patokan palet dan dimensi di bawah ini.

---

## 1. Standar 8 Warna Kawat Kabel TIA/EIA-568 (WAJIB AKURAT)

Warna kawat tembaga harus sangat kontras dan mudah dibedakan oleh pemain di layar monitor:

| Pin No | Standar T568A | Standar T568B | Kode Hex Rekomendasi | Visual Guide |
|:--:|:---|:---|:--:|:---|
| 1 | Putih - Hijau | Putih - Oranye | `#e2e8f0` bercorak `#16a34a` / `#f97316` | Garis selang-seling putih & warna |
| 2 | Hijau | Oranye | `#15803d` / `#ea580c` | Warna solid penuh |
| 3 | Putih - Oranye | Putih - Hijau | `#e2e8f0` bercorak `#f97316` / `#16a34a` | Garis selang-seling putih & warna |
| 4 | Biru | Biru | `#2563eb` (Solid Blue) | Warna solid penuh |
| 5 | Putih - Biru | Putih - Biru | `#e2e8f0` bercorak `#3b82f6` | Garis selang-seling putih & biru |
| 6 | Oranye | Hijau | `#ea580c` / `#15803d` | Warna solid penuh |
| 7 | Putih - Cokelat| Putih - Cokelat| `#e2e8f0` bercorak `#92400e` | Garis selang-seling putih & cokelat |
| 8 | Cokelat | Cokelat | `#78350f` (Solid Brown) | Warna solid penuh |

---

## 2. Palet Warna Indikator LED & Perangkat Rack

- **LED Link Aktif (Gigabit 1 Gbps)**: `#22c55e` (Emerald Green - Solid Glow).
- **LED Link Fast Ethernet (100 Mbps)**: `#f59e0b` (Amber Yellow - Solid Glow).
- **LED Activity (Data Transmit/Receive)**: Berkedip cepat antara Hijau dan Abu-Abu.
- **LED Collision / Cable Fault / Loop**: `#ef4444` (Bright Red - Rapid Strobe).
- **Port RJ-45 Housing Plastik Transparan**: `#94a3b8` dengan opacity 70% dan highlight putih tipis di tepi.
- **Pin Konektor Emas (Gold Pins)**: `#fbbf24` (Shimmering Gold).

---

## 3. Spesifikasi Dimensi & Grid Sprite

| Bagian Scene | Target Grid / Dimensi | Format Ekspor | Keterangan |
|:---|:---|:---|:---|
| **Overworld Tilemap** | 16 × 16 px (atau 32 × 32 px) | PNG Transparan | Tile lantai lab, rak dinding, kabel tray di plafon. |
| **Karakter Teknisi** | 24 × 32 px per frame | Sprite Sheet PNG | 4 arah gerak (atas, bawah, kiri, kanan), 4 frame walk loop. |
| **Workbench Meja Kerja** | 640 × 360 px (Center Stage) | PNG Canvas | Meja kerja kayu/besi dengan alas anti-statis hijau. |
| **Kabel UTP Close-Up** | 128 × 256 px | PNG Transparan | Ujung kabel dengan 8 konduktor tembaga mencuat rapi. |
| **Konektor RJ-45 Macro** | 160 × 200 px | PNG Transparan | Memperlihatkan rongga 8 pin tembaga di dalam bodi plastik. |
| **Cable Tester Unit** | 180 × 280 px | PNG Transparan | Unit master dan remote dengan 8 lampu LED vertikal. |
| **Switch Port Rack 24P** | 640 × 140 px | PNG Transparan | Faceplate rack switch 1U dengan nomor port 1 sampai 24. |
| **UI Icon / Items** | 32 × 32 px & 64 × 64 px | PNG Transparan | Ikon tang crimper, konektor emas, spool kabel, kopi. |
