# ATURAN ISOLASI ASET GENERATOR AI (RAW AI ASSETS)
# Patch & Ping: LAN Operations

Sesuai instruksi baku penugasan dan standar profesional software engineering, **DILARANG KERAS MENCAMPURKAN ASET MENTAH HASIL GENERATE AI / PYTHON SCRIPT KE DALAM FOLDER ASET UTAMA ENGINE (`assets/`)**.

---

## 1. Kebijakan Direktori Ini

1. **Folder ini (`assets_raw_ai/`) adalah zona karantina**:
   - Seluruh prompt teks untuk image generation (Midjourney, DALL-E, Stable Diffusion) dicatat di `assets_raw_ai/prompts_and_scripts/`.
   - Seluruh skrip Python untuk sintesis audio, ekstraksi data, atau otomasi disimpan di `assets_raw_ai/prompts_and_scripts/`.
   - Gambar mentah beresolusi tinggi atau output generator AI disimpan di `assets_raw_ai/raw_images/`.
   - Audio mentah sebelum dinormalisasi atau di-loop disimpan di `assets_raw_ai/raw_audio/`.
2. **Proses Kurasi Menuju `assets/` Game**:
   - Hanya aset yang telah **diedit secara manual, di-crop, disesuaikan palet warnanya, dioptimasi resolusinya, dan disetujui oleh Luigy (Art) atau Faizun (Audio)** yang boleh dipindahkan ke direktori produksi `assets/`.
   - Tindakan ini menjamin game memiliki integritas visual yang rapi, tidak bernuansa acak, dan dapat dipertanggungjawabkan di hadapan Dosen Pengampu PPLG.
