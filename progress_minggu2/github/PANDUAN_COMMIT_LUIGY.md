# Panduan Commit GitHub — untuk Luigy (Art/UI) — Minggu 2

Repo: **private**, owner `RayhanNajib`, branch utama `main`, remote `origin`.
Lokasi lokal: `C:\Users\WA\Documents\Patch_And_Ping_Game`.

> Tugas Luigy minggu ini: commit **aset art/UI** ke repo. Jangan ubah kode
> gameplay Rayhan (scripts/WiringWorkbench.gd dll) kecuali diminta.

---

## 1. File & folder apa saja yang LUIGY commit

### Wajib commit (hasil karya art/UI)
```
workspace_luigy_art/            <- hasil kerja Luigy (README, palet, submissions)
├── palette_and_specs.md
├── README.md
└── submissions/                <- taruh sprite final di sini
```
```
assets/sprites/                 <- SEMUA sprite game (ini domain Luigy)
├── characters/                 <- karakter + sub/folder hd2d
├── environment/                <- latar kosan/dunia
├── items/                      <- objek (alat, ganti baju, dsb)
├── portraits/                  <- potret dialog
├── rack/                       <- rak server switch + LED
├── ui/                         <- HUD, ikon, credits
└── workbench/                  <- sprite workbench tahap 1-5 + tools
```
```
assets/fonts/                   <- font Silver/Stardew/m5x7
assets/styles/                  <- stylebox/tema tombol
assets/shaders/                 <- shader shading kosan (kalau diubah)
```

### Ikut commit karena terkait tampilan (koordinasi dgn Rayhan)
```
*.tscn                         <- scene UI / kosan / workbench (jika diubah node-nya)
scripts/ (HANYA file UI: main_menu.gd, hud, splash)  <- kalau Luigy ubah
```

### TIDAK perlu di-commit manual (auto-generated)
```
*.import                        <- otomatis dibuat Godot, TAPI tetap harus ikut commit
assets/screenshots/*.png        <- dokumen bukti, boleh dikecualikan (lihat §4)
```
Catatan: **`.import` JANGAN dihapus dari git** — itu penanda import Godot
yang bikin aset terbaca. Biarkan ikut ter-commit bersama file aslinya.

---

## 2. Struktur folder submission (workspace_luigy_art/submissions)
Sebelum commit, rapikan hasil karyamu sebagai berikut (jangan commit file `.gitkeep` kosong):
```
submissions/
├── minggu2/
│   ├── kupas_kabel_anim/       <- frame animasi kupas kabel (01.png, 02.png, ...)
│   ├── rj45_transparan/        <- sprite RJ-45 emas transparan
│   ├── rak_switch_led/         <- sprite rak server + LED menyala
│   └── hud_status_bar/         <- HUD status bar
```

---

## 3. Cara commit — langkah demi langkah

### Opsi A — Git Bash (terminal, disarankan)
```bash
cd "/c/Users/WA/Documents/Patch_And_Ping_Game"

# 1. Pastikan di branch main & tarik update terakhir
git checkout main
git pull origin main

# 2. Lihat apa yang berubah
git status

# 3. Tambahkan HANYA file art/UI milikmu (jangan `git add .` dulu)
git add workspace_luigy_art assets/sprites assets/fonts assets/styles assets/shaders
#   kalau ikut modifikasi tscn / script UI:
#   git add nama_file.tscn scripts/main_menu.gd

# 4. Commit dengan pesan format proyek
git commit -m "art: [M2] sprite X + deskripsi singkat"

# 5. Push
git push origin main
```

### Opsi B — GitHub Desktop (untuk pemula)
1. Buka GitHub Desktop → pilih repository **Patch_And_Ping_Game**.
2. Klik `Fetch origin` → `Pull` (ambil update terakhir).
3. Centang checkbox hanya file/folder art/UI milikmu.
4. Isi `Summary` + `Description` (format di §5).
5. Klik `Commit to main` → `Push origin`.

### Opsi C — VS Code (extension Git bawaan)
1. Buka folder proyek di VS Code.
2. Tab **Source Control** (ikon cabang).
3. Stage file art milikmu (klik `+` di tiap file / folder).
4. Tulis pesan commit → tombol ✓ Commit → `Sync Changes`.

---

## 4. JANGAN commit

- [ ] **Secret/kredensial**: API key, token, password → laporkan ke Rayhan, jangan di-commit.
- [ ] File build besar: `.godot/`, file `.exe`, `*.apk` (sementara abaikan via `.gitignore`).
- [ ] Folder `assets/screenshots/` yang menumpuk — boleh diminimalkan; simpan bukti di Trello saja, bukan di repo.
- [ ] Perubahan kode gameplay orang lain tanpa konfirmasi (hindari konflik).

---

## 5. Format commit message (ikuti proyek)

Proyek pakai **Conventional Commits**:
```
art: <perubahan>            <- aset visual, sprite, UI
ui:  <perubahan>            <- tata letak, tema, HUD
docs:<perubahan>            <- markdown panduan
feat:<fitur baru>
fix: <perbaikan bug>
```
Contoh:
```
art: [M2] sprite kupas kabel animasi 6 frame
ui:  [M2] HUD status bar chip strip atas
fix: [M2] kontras ikon ganti baju kosan
```
Selalu tambah tag `[M2]` agar gampang dilacak sebagai progress Minggu 2.

---

## 6. Alur ringkas Minggu 2

1. Rapikan aset ke `workspace_luigy_art/submissions/minggu2/`.
2. Tarik update (`git pull`) sebelum kerja.
3. Commit art/UI sesuai §1 & §3.
4. Push. **Target luaran**: video gameplay 1 menit (lihat `../README.md`).
5. Konfirmasi ke Rayhan kalau ada knot/sprite yang perlu diganti agar sinkron dgn kode.