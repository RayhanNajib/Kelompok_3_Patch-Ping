# Patch & Ping: LAN Operations
> **Simulator Pengkabelan Terstruktur TIA/EIA-568 & Diagnostik ICMP**  
> Proyek Tugas Akhir Pengembangan Perangkat Lunak Gim (PPLG) — S1 Pendidikan Teknik Informatika FT Universitas Negeri Malang  

---

## 1. Identitas Proyek & Sub-Materi Kurikulum

- **Sub-Materi Silabus**: **Media Transmisi Fisik dan Pengujian Konektivitas Jaringan Lokal (ICMP)**
- **Target Engine**: Godot Engine 4.x (Target Build Utama: Web HTML5 Export)
- **Resolusi Permainan**: 1280 × 720 (16:9 Aspect Ratio, Crisp Pixel Art)
- **Tim Pengembang**:
  1. **Muhammad Rayhan Najib** (NIM: `240533600012`) — *Lead Programmer & System Architect*
  2. **Luigy Liem** (NIM: `240533600468`) — *Lead 2D Pixel Artist & UI/UX Designer*
  3. **M. Faizun Ni'am** (NIM: `240533600539`) — *Audio Composer, Level Designer & QA Lead*
- **Dosen Pengampu & Pembina**: Dosen Pengampu Matakuliah PPLG & Asisten Praktikum Game Dev

---

## 2. Struktur Direktori Proyek

Proyek ini menerapkan tata kelola direktori terstruktur dan isolasi aset:

```
Patch_And_Ping_Game/
├── project.godot                     # File konfigurasi utama Godot 4 (GL Compatibility Web)
├── assets/                           # ASET RESMI PRODUKSI (Terkurasi & Siap Pakai)
│   ├── sprites/                      # Overworld, Workbench Close-Up, Rack Switch, UI
│   ├── audio/                        # BGM (OGG Loop) dan SFX (WAV 16-bit 44.1kHz)
│   └── fonts/                        # Pixel font & monospaced CLI font
├── assets_raw_ai/                    # ZONA ISOLASI: Raw generator AI / script / prompt
├── src/                              # SOURCE CODE TERSTRUKTUR (GDScript Static Typing)
│   ├── autoload/                     # Global Managers (Game, Audio, Economy, Ticket)
│   ├── scenes/
│   │   ├── main_menu/                # Splash & Main Menu
│   │   ├── level_select/             # Peta 3 Level Progresi
│   │   ├── gameplay/                 # Overworld, Workbench Crimping, Rack, Terminal Ping
│   │   ├── result_screen/            # Layar Evaluasi Skor Bintang & Reward
│   │   └── about_credits/            # Halaman Foto & Profil Tim + Dosen & Asprak
│   └── ui/                           # HUD, Ticket Panel, IT Supply Store
├── workspace_luigy_art/              # Workspace khusus Luigy Liem (Art & UI)
├── workspace_faizun_audio_qa/        # Workspace khusus M. Faizun Ni'am (Audio & QA)
├── build/web/                        # Target export build HTML5
└── docs/                             # Dokumen resmi proyek
    ├── GDD.md                        # Game Design Document lengkap
    ├── POSTER_SPEC_A4.md             # Spesifikasi poster A4 gaya Steam Store
    ├── TRELLO_GITHUB_WORKFLOW.md     # Alur Trello (Dosen+Asprak) & GitHub Private
    ├── ALPHA_TEST_FORM.md            # Instrumen uji coba alpha kelompok lain
    └── PEER_REVIEW_FORM.md           # Lembar penilaian rekan sejawat internal
```

---

## 3. Kebijakan Repositori & Kolaborasi (STRICT)

- **Trello Board**: Terbuka dan **wajib mengundang Dosen Pengampu & Asisten Praktikum** serta seluruh anggota tim untuk pelaporan kartu tugas mingguan.
- **GitHub Repository**: Berstatus **PRIVATE dan HANYA untuk Tim Pengembang** (Rayhan, Luigy, Faizun). Dosen dan Asisten Praktikum tidak diundang di GitHub.
