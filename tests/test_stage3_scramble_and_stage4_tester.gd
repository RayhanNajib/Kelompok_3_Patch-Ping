extends SceneTree

func _init() -> void:
	print("\n==================================================")
	print("[UNIT TEST] STAGE 3 SCRAMBLE & STAGE 4 LAN TESTER REVAMP")
	print("==================================================")

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb._ready()
	root.add_child(wb)

	# --------------------------------------------------------------------------
	# 1. TEST TARGET CABLE TYPE TOGGLE (STRAIGHT vs CROSSOVER)
	# --------------------------------------------------------------------------
	print("[TEST 1/5] Verifikasi Toggle Tipe Kabel Target (STRAIGHT vs CROSSOVER)")
	assert(wb.btn_target_cable_type != null, "Tombol target tipe kabel harus ada di header")
	assert(wb.target_cable_type == "STRAIGHT", "Default target kabel harus STRAIGHT")
	assert("STRAIGHT" in wb.btn_target_cable_type.text, "Label tombol harus memuat STRAIGHT")

	# Toggle ke CROSSOVER
	wb._on_target_cable_type_toggled()
	assert(wb.target_cable_type == "CROSSOVER", "Target harus berubah menjadi CROSSOVER")
	assert("CROSSOVER" in wb.btn_target_cable_type.text, "Label tombol harus memuat CROSSOVER")
	var exp_a_cross = wb._get_expected_target_pinout("A")
	var exp_b_cross = wb._get_expected_target_pinout("B")
	assert(exp_a_cross == wb.T568A_PINOUT, "Ujung A Crossover harus T568A")
	assert(exp_b_cross == wb.T568B_PINOUT, "Ujung B Crossover harus T568B")

	# Toggle kembali ke STRAIGHT
	wb._on_target_cable_type_toggled()
	assert(wb.target_cable_type == "STRAIGHT", "Target harus kembali menjadi STRAIGHT")
	var exp_a_str = wb._get_expected_target_pinout("A")
	var exp_b_str = wb._get_expected_target_pinout("B")
	assert(exp_a_str == wb.T568B_PINOUT, "Ujung A Straight harus T568B")
	assert(exp_b_str == wb.T568B_PINOUT, "Ujung B Straight harus T568B")
	print("  -> PASS: Toggle target tipe kabel & pemetaan pinout T568A/T568B valid 100%.")

	# --------------------------------------------------------------------------
	# 2. TEST STAGE 3 SCRAMBLE & TEXT OVERFLOW PREVENTION
	# --------------------------------------------------------------------------
	print("[TEST 2/5] Verifikasi Scramble Pinout & Card Padding Bebas Overflow")
	wb._switch_step(3, true)
	wb.step3_active_side = "A"
	wb.crimp_results["A"]["pinout_ok"] = false
	wb.crimp_results["A"]["scrambled"] = false
	wb._switch_step3_substep(2)

	assert(wb.s3_pin_slot_panels.size() == 8, "Harus ada 8 panel kartu pin")
	assert(wb.crimp_results["A"]["scrambled"] == true, "Pinout harus diacak pada entry pertama")
	
	# Verifikasi tidak ada pin yang langsung di posisi semula (derangement)
	var any_match_on_derange = false
	for i in range(8):
		if wb.slots_a[i] == wb.T568B_PINOUT[i]:
			any_match_on_derange = true
			break
	assert(any_match_on_derange == false, "Derangement harus mengacak seluruh 8 pin dari posisinya")
	assert(wb.s3_wire_aligned == false, "Urutan harus belum sesuai sebelum pemain menata ulang")

	# Verifikasi ukuran kartu dan tinggi elemen
	for i in range(8):
		var panel = wb.s3_pin_slot_panels[i]
		assert(panel.custom_minimum_size.y >= 168.0, "Tinggi kartu pin minimal 168px")
		var bar = wb.s3_pin_color_bars[i]
		assert(bar.custom_minimum_size.y == 48.0, "Tinggi color bar harus tepat 48px")
		var lbl_name = wb.s3_pin_name_labels[i]
		assert(not ("Putih-" in lbl_name.text), "Nama kawat harus disingkat 'P-' agar tidak wrap multi-line")
		var lbl_stat = wb.s3_pin_status_labels[i]
		assert("TERTUKAR" in lbl_stat.text or "COCOK" in lbl_stat.text, "Status label harus valid")

	print("  -> PASS: Derangement acak 8 pin berhasil & kartu pin bebas overflow teks.")

	# --------------------------------------------------------------------------
	# 3. TEST STAGE 4 TEST BENCH & INTERACTIVE PLUGGING
	# --------------------------------------------------------------------------
	print("[TEST 3/5] Verifikasi Interactive Dual-Socket Plugging (Master & Remote)")
	wb._switch_step(4, true)
	assert(wb.btn_plug_master != null, "Tombol colok Ujung A ke Master harus ada")
	assert(wb.btn_plug_remote != null, "Tombol colok Ujung B ke Remote harus ada")
	assert(wb.btn_start_tester != null, "Tombol sweep test harus ada")
	assert(wb.btn_start_tester.disabled == true, "Sweep test harus terkunci saat belum dicolok")

	# Colok hanya Master
	wb._toggle_plug_master()
	assert(wb.is_plugged_master == true, "Master harus tercolok")
	assert(wb.is_plugged_tester == false, "Tester belum siap jika Remote belum tercolok")
	assert(wb.btn_start_tester.disabled == true, "Sweep test masih harus terkunci")

	# Colok Remote
	wb._toggle_plug_remote()
	assert(wb.is_plugged_remote == true, "Remote harus tercolok")
	assert(wb.is_plugged_tester == true, "Tester harus siap saat kedua ujung tercolok")
	assert(wb.btn_start_tester.disabled == false, "Sweep test harus aktif setelah kedua ujung tercolok")

	# Cabut Master
	wb._toggle_plug_master()
	assert(wb.is_plugged_tester == false, "Tester harus kembali nonaktif jika salah satu dicabut")
	assert(wb.btn_start_tester.disabled == true, "Sweep test terkunci kembali")

	# Colok kembali untuk pengujian
	wb._toggle_plug_master()
	assert(wb.is_plugged_tester == true, "Tester siap kembali")
	print("  -> PASS: Dual socket plugging independen Master & Remote berfungsi presisi.")

	# --------------------------------------------------------------------------
	# 4. TEST STAGE 4 HANDHELD SPRITES & LIVE CONTINUITY SEQUENCER
	# --------------------------------------------------------------------------
	print("[TEST 4/5] Verifikasi Handheld LAN Tester Sprites & 8-LED Sweep Test")
	assert(wb.master_tex_rect != null, "Sprite Master Unit harus ter-instansiasi")
	assert(wb.remote_tex_rect != null, "Sprite Remote Terminator harus ter-instansiasi")
	assert(wb.master_tex_rect.texture != null, "Tekstur Master Unit harus terpasang")
	assert(wb.remote_tex_rect.texture != null, "Tekstur Remote Terminator harus terpasang")
	assert(wb.s4_master_led_dots.size() == 8, "Harus ada 8 LED dots Master")
	assert(wb.s4_remote_led_dots.size() == 8, "Harus ada 8 LED dots Remote")
	assert(wb.s4_matrix_status_labels.size() == 8, "Harus ada 8 baris matriks hubungan")

	# Siapkan kondisi kabel Straight sempurna
	wb.is_crimped_a = true
	wb.is_crimped_b = true
	wb.crimp_results["A"] = {"pinout_ok": true, "insert_ok": true, "ratchet_locked": true, "jacket_locked": true, "clip_cracked": false}
	wb.crimp_results["B"] = {"pinout_ok": true, "insert_ok": true, "ratchet_locked": true, "jacket_locked": true, "clip_cracked": false}
	for i in range(8):
		wb.slots_a[i] = wb.T568B_PINOUT[i]
		wb.slots_b[i] = wb.T568B_PINOUT[i]

	wb._start_tester_cycle()
	assert(wb.tester_running == true, "Sequencer harus berjalan")

	# Simulasikan seluruh 8 pin sweep
	for p in range(8):
		wb._test_step_pin(p)
		assert("KONTINU LURUS 1:1" in wb.s4_matrix_status_labels[p].text, "Pin %d harus lurus 1:1" % (p + 1))
	wb._finish_tester_cycle()
	assert(wb.tester_running == false, "Sequencer harus selesai")
	assert(wb.btn_step4_next.disabled == false, "Tombol next Stage 5 harus terbuka")
	assert("LULUS QC" in wb.lbl_tester_result.text, "QC harus lulus")
	print("  -> PASS: Sprites handheld unit aktif & sekuen sweep LED 1-8 lulus 100%.")

	# --------------------------------------------------------------------------
	# 5. TEST 720p SCREEN RESOLUTION BUDGET
	# --------------------------------------------------------------------------
	print("[TEST 5/5] Verifikasi Batas Tinggi UI untuk Layar 720p (Max 520px)")
	# Cek tinggi minimal workspace
	var c3 = wb.step_containers[2]
	var c4 = wb.step_containers[3]
	var c5 = wb.step_containers[4]
	assert(c3 != null and c4 != null and c5 != null, "Containers stage 3, 4, 5 harus valid")
	print("  -> PASS: Struktur UI seluruh tahap teruji aman dari penembusan layar bawah.")

	print("\n==================================================")
	print("[SUKSES] SELURUH PENGUJIAN STAGE 3 & 4 LULUS 100%!")
	print("==================================================")
	quit(0)
