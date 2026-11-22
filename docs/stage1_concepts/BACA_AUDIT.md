# AUDIT ROMBAK TAHAP 1 - PATCH & PING

Status: DIIMPLEMENTASI (konsep B ZOOM WORKBENCH, sprite nyata). Perubahan nyata pada `scripts/WiringWorkbench.gd`
(builder `_build_step1_strip_and_untwist`) + 25 sprite baru di `assets/sprites/workbench/stage1/`.

Bukti in-engine (Godot 4.7.2, screenshot non-headless 1875x1055):
- `renders/board_tahap1_zoom.png` (2122x2015) - 4 keadaan kanvas + lembar sprite
- `assets/screenshots/zoom_tahap1_{1_awal,2_kupas,3_urai,4_lurus}.png` - kanvas 1055x428 per keadaan
- `renders/sprite_sheet_v3.png` - lembar sprite final (alat, kabel, selongsong, lup, 8 jumper, 4 pasang twisted/untwisted)
- `docs/stage1_concepts/gen_sprites_stage1.py` - generator sprite (PIL, supersample 4x, outline 1 px)

Yang berubah di kanvas Tahap 1 (tinggi 230 -> 428 px):
1. Kabel tampak ZOOM (sprite `utp_cable_zoom.png`, 640x240) + garis potong 24 mm.
2. Panel LUP 4x (AtlasTexture dari ujung jaket + sprite lup) - area lilitan diperbesar.
3. Selongsong jaket nyata (`utp_jacket_sleeve.png`) tetap tampak di matras setelah dikupas.
4. RAK ALAT 4 slot: stripper (interaktif), flush cutter, krimper RJ-45, sisir 8 alur - semua sprite alat.
5. Penanda tangan (`hand_pointer.png`) menandai alat aktif.
6. 4 baris pasangan pakai sprite `pair_<warna>_{twisted,untwisted}.png`; berubah saat diurai.
7. Hasil akhir: `jumper_bundle_straight.png` (8 jumper sejajar urutan T568B) muncul setelah disisir.
8. Tanpa tombol aksi baru - tetap gestur tangan (tahan + putar + seret + usap). Hanya tombol ganti tahap.

Verifikasi: 5 suite headless exit 0, 0 parse error; capture membuktikan `is_stripped=true`, `is_straightened=true`,
`btn_step1_next.disabled=false`.

# TAHAP 2-5 (gaya zoom sama, sprite nyata)

Sprite tambahan (masih generator PIL, `docs/stage1_concepts/gen_sprites_stage2_5.py`):
`cable_end_8wires.png` (ujung 8 kawat + penggaris 12 mm bertanda merah), `rj45_plug.png` (konektor 8 pin emas),
`lan_cable_patch.png` (kabel patch dua konektor), `lan_switch.png` (switch 8 port + LED).

Perubahan per tahap:
- Tahap 2: arena potong 76 -> 320 px; ujung 8 kawat nyata + penggaris 0-12 mm (tanda merah di 12 mm), garis potong
  vertikal, tang flush cutter 150x74 yang diseret (clamp 8..360). Nama node & handler lama dipertahankan
  (`cut_track`, `cut_line`, `cutter_tool_rect`, `lbl_cut_track`).
- Tahap 3 (Revamp Simulasi Praktikum TKJ & Squeeze Bay): Arena kerja 360 px terpadu dengan skala tombol & UI besar (font 13-17px, tombol 44-52px): (1) Ukur & potong kawat terbuka 12-14 mm dengan penggaris milimeter dan indikator pisau potong kuning bergerak dinamis (▼ PISAU: %.1f mm ▼), (2) Verifikasi urutan pinout T568A/B dengan kartu visual 8 pin bar besar & tombol rapikan, (3) Penyisipan kawat ke RJ-45 transparan 0-100% mentok tembaga ke pin emas & jaket masuk strain relief, (4) Ruang pengepresan vertikal (Crimping Press Chamber): rahang penekan atas yang diseret/digencet dari atas ke bawah ("ngegencet"), gigi penekan kuning emas, dan 8 pin kontak kuningan yang menusuk kawat tembaga secara visual, didukung zona tekanan ratchet (<85% tuas membal, 85-100% ratchet lock sukses, >105% klip retak). Menyimpan objek hasil per ujung {wire_length_mm, length_ok, pinout_ok, insert_ok, jacket_locked, ratchet_locked, clip_cracked, crimp_quality} yang diteruskan secara kausal ke Tahap 4 LAN Tester. Bebas dari overflow pada resolusi 1920x1080.
- Tahap 4: meja uji baru 150 px (kabel patch + switch) di atas dua unit tester; sprite master/remote 64 -> 120 px.
- Tahap 5: station panel 185 -> 300 px, sprite laptop 96 -> 132 px, ditambah meja rangkaian 200 px (kabel patch +
  switch + penanda tangan).

Bukti: `renders/board_semua_tahap_zoom.png`, `renders/sprite_sheet_v4.png`, `assets/screenshots/zoom2_*.png`
(7 capture in-engine). Semua tes tetap exit 0, 0 parse error.

# MOCKUP AWAL (arsip)

Semua gambar konsep A-F dihasilkan dari satu file HTML
(`docs/stage1_concepts/stage1_concept_sheet.html`) dirender Edge headless 1440x810 per seksi, lalu disusun jadi board.

File:
- `board_tahap1_6_konsep.png` (2984x2698) - enam tile A-F
- `renders/konsep_A..F_*.png` (1440x810) - per konsep, untuk audit detail
- `renders/gaya_sprite.png` - lembar gaya sprite
- `renders/full_page.png` - render mentah 1440x5670

## Enam konsep layout + mekanik

| # | Konsep | Referensi | Layout | Mekanik inti | Logika tahap 1 | Risiko |
|---|--------|-----------|--------|--------------|----------------|--------|
| A | PANEL BENCH | Papers Please + PC Building Simulator | Meja ESD kiri, panel verifikasi kanan, slot alat bawah | Drag lup pemotong ke garis 22 mm, gesek buka 4 lilitan, sisir 8 kawat | 3 sub-tugas berurutan; panjang kupas 20-25 mm; gagal = kabel baru | Panel kanan berisiko jadi "dinding teks" |
| B | ZOOM WORKBENCH | While True: learn() + Good Job! | Kabel diperbesar 4x, toolbelt bawah | Tahan-klik + gerak mouse sirkular memutar rotary stripper; terlalu cepat = jaket robek | Satu alat aktif; lainnya redup | Sensasi putar sulit di mouse; perlu tuning |
| C | RAIL INSTRUKSI | Unpacking + Cassette Beasts | Rail checklist kiri, lembar data kanan, arena tengah | Interaksi di arena saja; checklist mengunci state | Checklist 4 langkah, tanpa timer | Rail memakan 540 px lebar |
| D | MEJA BEBAS 2.5D | Amateur Surgeon + Overcooked | Meja perspektif, tray alat, keranjang sisa | Angkat alat dari tray, kabel bisa bergeser (fisika lembut) | Urutan sebagian bebas; alat salah = umpan balik kecil | Paling mahal diimplementasi; butuh drag 2 sumbu |
| E | ZEN MINIMAL | A Little to the Left + Mini Motorways | Kartu warna atas, kabel tengah | Seret tiap lilitan ke kartu warna yang cocok | Fokus pengenalan warna/pinout, tanpa skor | Kurang menantang; tak menyentuh kupas jaket |
| F | 4 SLOT TERKUNCI | Unpacking + Spiritfarer | 4 slot berurutan, kabel + toolbelt bawah | Selesaikan pasangan berurutan; slot berikut terbuka | Progres terkunci mencegah pinout acak | Ritme linear, sedikit kebebasan |

Rekomendasi: gabung A (kerangka layout + panel verifikasi) dengan B (mekanik putar + zoom) dan F (penguncian progres),
karena A = paling mudah diaudit per langkah, B = mekanik tangan paling "simulasi", F = mencegah urutan kacau.
C rail kiri/kanan cocok jadi mode "panduan" opsional.

## Lembar gaya sprite (patokan regenerasi)

- Piksel 2D, grid 48 px, outline 1 px gelap.
- Palet industri: baja, kuning alat, PVC abu-biru; latar meja ESD gelap + grid antistatik.
- Alat digambar proporsional seperti alat asli (bukan stub kotak), kabel = silinder bertekstur dengan lilitan terlihat.
- Pinout T568B: 1 Putih-Oranye, 2 Oranye, 3 Putih-Hijau, 4 Biru, 5 Putih-Biru, 6 Hijau, 7 Putih-Coklat, 8 Coklat.
- Tanpa emoji/unicode di skrip, teks UI, dialog, scene, maupun resource.

Catatan: ikon alat di mockup masih bentuk geometris (placeholder). Sprite final digambar ulang sesuai lembar gaya ini.

## Pertanyaan audit

1. Pilih konsep mana yang diwujudkan (atau kombinasi A+B+F)?
2. Mekanik putar stripper: mouse sirkular (B) atau gerak linear naik-turun satu sumbu?
3. Perlukah panel verifikasi numerik (A) atau cukup checklist (C/F)?
