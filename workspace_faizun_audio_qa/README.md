# WORKSPACE AUDIO & QA (M. FAIZUN NI'AM)
# Patch & Ping: LAN Operations
> **Penanggung Jawab**: M. Faizun Ni'am (NIM: 240533600539) — Audio Composer, Level Designer & QA Lead  

Selamat datang di ruang kerja Audio & QA! Folder ini adalah sentral kerja Faizun untuk memproduksi aset suara, merancang skenario tiket masalah tiap level, serta mengawal pengujian kualitas (Quality Assurance) game.

---

## 1. Daftar Tanggung Jawab Utama Faizun

1. **Perancangan Audio & Efek Suara (Sound Design)**:
   - Membuat BGM lo-fi synthwave untuk menu utama dan ambient atmosferik ruang server (suara desing kipas server berpadu melodi tenang).
   - Menyiapkan SFX mekanis taktil: gunting kabel, gesekan kawat, penekanan tang crimper berbunyi *klik-snap*, bip sekuensial tester 1-8, bunyi klik RJ-45 mengunci ke port switch, nada chime sukses ICMP ping, serta buzzer gagal timeout.
2. **Perancangan Skenario Tiket Level (Level Design)**:
   - Menyusun variasi narasi tiket gangguan pada Level 1 (Lab CBT), Level 2 (Kantor Startup), dan Level 3 (NOC Server).
   - Menentukan parameter objektif tiap tiket: IP target ping, standar pengkabelan (Straight vs Crossover), batas toleransi waktu shift, dan besaran reward upah koin.
3. **Quality Assurance & Alpha Testing Lead**:
   - Melakukan playtesting internal berkala untuk memastikan tidak ada bug game-breaking atau animasi freeze.
   - Mengkoordinasikan sesi uji coba alpha (Alpha Testing) dengan kelompok mahasiswa lain menggunakan berkas `docs/ALPHA_TEST_FORM.md`.
   - Mengumpulkan data hasil pengujian dan membuat kartu tiket bug perbaikan di Trello.

---

## 2. Format & Standar File Audio

- **Format Standar**:
  - File Efek Suara (SFX): `.wav` (16-bit, 44.1 kHz, Mono/Stereo).
  - File Musik (BGM): `.ogg` (Vorbis compressed, seamless loop point ditandai rapi).
- **Struktur Folder Penyerahan**:
  - Simpan draf audio yang baru dibuat di `workspace_faizun_audio_qa/audio_drafts/`.
  - Setelah draf disetujui, Rayhan akan memindahkannya ke direktori engine `assets/audio/bgm/` dan `assets/audio/sfx/`.
