# ALUR KERJA KOLABORASI (TRELLO & GITHUB PRIVATE)
# Patch & Ping: LAN Operations

Dokumen ini mengatur alur koordinasi tim pengembang dan pembagian akses sesuai instruksi penugasan Tugas Akhir PPLG.

---

## 1. Aturan Akses Repositori & Papan Tugas (STRICT RULES)

| Platform | Visibilitas / Hak Akses | Pihak yang Diundang (Members) | Keterangan & Alasan |
|:---|:---|:---|:---|
| **Trello Board** | **Terbuka untuk Tim & Pembina** | • M. Rayhan Najib<br>• Luigy Liem<br>• M. Faizun Ni'am<br>• **Dosen Pengampu Matakuliah PPLG**<br>• **Asisten Praktikum (Asprak)** | Dosen dan Asprak dapat memantau kartu tugas (Cards), kemajuan mingguan, dan bukti screenshot pengerjaan secara transparan. |
| **GitHub Repository** | **PRIVATE (Hanya Tim Pengembang)** | • M. Rayhan Najib (`RayhanNajib`)<br>• Luigy Liem<br>• M. Faizun Ni'am | **DILARANG MENGUNDANG DOSEN DAN ASPRAK KE GITHUB**. Repositori kode sumber murni untuk tim teknis agar branching dan commit bersih. |

---

## 2. Struktur Kolom Trello Board

Trello board dibagi ke dalam 6 kolom Kanban baku:
1. **[Backlog / Spec]**: Berisi dokumen GDD, daftar tiket kurikulum Jarkom, dan aset rujukan.
2. **[To Do (Minggu Ini)]**: Tugas sprint mingguan yang belum dikerjakan.
3. **[In Progress]**: Tugas yang sedang aktif dikerjakan oleh anggota terkait (maksimal 1 tugas per orang agar fokus).
4. **[Ready for Review / QA]**: Modul atau aset yang siap diuji oleh Faizun (QA) atau diintegrasikan oleh Rayhan.
5. **[Done / Verified]**: Tugas yang selesai dan terbukti berfungsi dengan lampiran screenshot/video pendek.
6. **[Weekly Reports / Dosen View]**: Berisi kartu rekap laporan mingguan (Minggu 1, Minggu 2, Minggu 3) untuk memudahkan dosen/asprak memberi nilai.

---

## 3. Timeline Tiga (3) Minggu & Deliverables Mingguan

### MINGGU 1: Arsitektur Dasar & Asset Foundation
- **Rayhan (Lead Dev)**: Setup Godot 4 engine project, konfigurasi Web export, sistem scene controller, global state (`GameManager`, `TicketManager`), dan prototipe overworld top-down 2D.
- **Luigy (Art/UI)**: Menyiapkan palet warna retro industrial, tileset lab komputer/server room, dan rancangan mockup macro meja kerja crimping (8 helai tembaga, kabel UTP, konektor RJ-45).
- **Faizun (Audio/QA)**: Riset SFX mekanis (suara tang crimping, gunting kabel, klik RJ-45), draf BGM lo-fi lab, dan penyusunan instrumen skenario pengujian.
- **Luaran Laporan Minggu 1**: Screenshot overworld berjalan di Godot 4, kartu Trello terisi, dan folder `assets_raw_ai/` terisolasi.

### MINGGU 2: Core Gameplay Loop & Interactive Mechanics
- **Rayhan (Lead Dev)**: Mengembangkan mini-game meja kerja: logika drag/sort 8 pin kabel (T568A vs T568B), logika crimping, logika cable tester 8 LED, serta interaksi rack switch 24-port.
- **Luigy (Art/UI)**: Produksi sprite animasi kupas kabel, konektor RJ-45 transparan bertekstur emas, rak server switch dengan LED menyala, dan desain HUD status bar.
- **Faizun (Audio/QA)**: Integrasi audio penuh (BGM loop, SFX tindakan), playtesting Level 1 & 2, pelaporan bug visual/audio pada Trello.
- **Luaran Laporan Minggu 2**: Video gameplay 1 menit (crimping kabel sampai colok ke switch) dan log commit GitHub teratur.

### MINGGU 3: Integrasi ICMP, Polish, Poster Steam & Alpha Testing
- **Rayhan (Lead Dev)**: Pembuatan virtual terminal laptop teknisi (parsing perintah `ping <IP>`, kalkulasi RTT latency, packet loss simulation), Level 3 (NOC server loop), sistem evaluasi bintang 1-3, dan scene About/Credits.
- **Luigy (Art/UI)**: Finalisasi UI polished, grafis toko alat (*IT Store*), dan penyusunan poster resmi A4 bergaya Steam Store page.
- **Faizun (Audio/QA)**: Eksekusi pengujian alpha (Alpha Testing) ke kelompok lain menggunakan form evaluasi, rekap umpan balik perbaikan, dan pengisian form peer review internal.
- **Luaran Laporan Minggu 3**: Web Build HTML5 siap main di browser, file PDF poster A4, berkas hasil alpha testing, dan draf pendaftaran HKI.
