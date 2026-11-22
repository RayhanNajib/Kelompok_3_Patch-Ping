extends SceneTree

# ==============================================================================
# TEST: TAHAP 3 CRIMPING SQUEEZE & MOVING YELLOW INDICATOR
# ==============================================================================

func _init() -> void:
	print("\n==================================================")
	print("[UNIT TEST] PENGUJIAN CRIMPING SQUEEZE & INDIKATOR KUNING BERGERAK")
	print("==================================================")

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb._ready()

	# Pindah ke Tahap 3 dengan slot terisi
	for i in range(8):
		wb.slots_a[i] = wb.T568B_PINOUT[i]
		wb.slots_b[i] = wb.T568B_PINOUT[i]
	wb.highest_unlocked_stage = 5
	wb._switch_step(3, true)
	wb._switch_step3_substep(1)

	# 1. Verifikasi Ukuran Font & UI Bebas Overflow
	print("[TEST 1/5] Verifikasi Skala UI & Tombol Bebas Overflow")
	assert(wb.step3_subtabs.size() == 4, "Harus ada 4 subtab")
	for stab in wb.step3_subtabs:
		assert(stab.custom_minimum_size.y >= 36.0, "Subtab height minimal 36px")
	assert(wb.btn_step3_next.custom_minimum_size.y >= 44.0, "Tombol next minimal 44px")
	print("  -> PASS: Ukuran subtab dan tombol CTA kompak dan memenuhi standar keterbacaan.")

	# 2. Verifikasi Indikator Kuning Berosilasi pada Sub-step 1 (Ukur & Potong)
	print("[TEST 2/5] Verifikasi Indikator Kuning Berosilasi (Timing Minigame 1.2s)")
	assert(wb.s3_ruler_cut_line != null, "Garis potong penggaris harus ada")
	assert(wb.s3_ruler_blade_marker != null, "Indikator pisau kuning harus ada")
	assert(wb.s3_btn_cut_timing != null, "Tombol gunting timing harus ada")
	assert(wb.s3_ruler_cut_line.color.r > 0.8 and wb.s3_ruler_cut_line.color.g > 0.8, "Warna garis potong harus kuning cerah")

	# Simulasikan osilasi 0.3 detik (bergerak ke tengah)
	wb._process_step3_blade_oscillation(0.3)
	var x_mid = wb.s3_ruler_cut_line.position.x
	var lbl_mid_x = wb.s3_ruler_blade_marker.position.x
	assert(x_mid > 200.0, "Pisau harus bergeser secara dinamis")

	# Tekan tombol gunting saat berada di zona ideal
	wb.s3_cur_cut_mm = 13.0
	wb._on_step3_cut_timing_pressed()
	assert(wb.s3_cut_performed == true, "Pisau harus terkunci setelah pemotongan")
	assert(wb.crimp_results["A"]["wire_length_mm"] == 13.0, "Panjang tersimpan harus 13.0 mm")
	assert(wb.crimp_results["A"]["length_ok"] == true, "Panjang 13mm harus ideal")
	print("  -> PASS: Indikator pisau kuning bergerak osilasi dan dapat dipotong presisi.")

	# 3. Verifikasi Sub-step 2 (Urut Pinout & Interaktif 8 Blok Pin)
	print("[TEST 3/5] Verifikasi Susun Ulang Pinout (Interaktif 8 Blok Pin)")
	wb._switch_step3_substep(2)
	assert(wb.s3_pin_slot_panels.size() == 8, "Harus ada 8 slot panel pin kawat")
	assert(wb.s3_lbl_pinout_pattern_header != null, "Header panduan target pattern harus ada")
	
	# Verifikasi swap pin 0 dan pin 1
	var orig_p0 = wb.slots_a[0]
	var orig_p1 = wb.slots_a[1]
	wb._swap_step3_pins(0, 1)
	assert(wb.slots_a[0] == orig_p1, "Pin 0 harus tertukar dengan pin 1")
	assert(wb.slots_a[1] == orig_p0, "Pin 1 harus tertukar dengan pin 0")
	# Kembalikan ke posisi semula
	wb._swap_step3_pins(0, 1)
	assert(wb.slots_a[0] == orig_p0, "Pin 0 harus kembali semula")
	for i in range(8):
		wb.slots_a[i] = wb.T568B_PINOUT[i]
	wb._evaluate_step3_pinout()
	assert(wb.s3_wire_aligned == true, "Pinout T568B harus valid")
	print("  -> PASS: Susun ulang dan tukar posisi blok pin kawat 1-8 berfungsi presisi.")

	# 4. Verifikasi Sub-step 3 (Dorong Kawat Mouse Drag ke RJ-45)
	print("[TEST 4/5] Verifikasi Mouse Drag Sisip Kawat ke RJ-45")
	wb._switch_step3_substep(3)
	assert(wb.s3_insert_wires_rect != null, "Sprite kawat sisip harus ada")
	assert(wb.s3_btn_lock_insert != null, "Tombol kunci posisi sisip harus ada")
	assert(wb.s3_btn_lock_insert.disabled == true, "Tombol kunci harus disabled sebelum mentok")

	# Seret kawat hingga mentok (X = 150)
	var insert_drag = InputEventMouseMotion.new()
	insert_drag.relative = Vector2(105.0, 0)
	wb.s3_insert_dragging = true
	wb._on_step3_wire_drag_gui_input(insert_drag)
	assert(wb.s3_insert_wire_x == 150.0, "Kawat harus mentok di X=150 (100%)")
	assert(wb.s3_btn_lock_insert.disabled == false, "Tombol kunci harus aktif saat mentok 100%")
	wb._on_step3_lock_insertion_pressed()
	assert(wb.crimp_results["A"]["insert_ok"] == true, "Hasil insert harus OK")
	print("  -> PASS: Mouse drag kawat berhasil mentok 100% dan terkunci.")

	# 5. Verifikasi Sub-step 4 (Crimp Ratchet Chamber & Squeeze Down)
	print("[TEST 5/5] Verifikasi Ruang Pengepresan & Gestur Ngegencet ke Bawah")
	assert(wb.s3_crimp_upper_jaw != null, "Rahang penekan atas harus ada")
	assert(wb.s3_crimp_yellow_indicator != null, "Indikator gigi penekan kuning harus ada")
	assert(wb.s3_crimp_pin_rects.size() == 8, "Harus ada 8 pin kontak kuningan")

	# Skenario A: Drag setengah jalan (30px / ~42%), lalu lepas -> harus membal (spring back)
	wb.crimp_lever_drag_active = true
	wb.crimp_lever_start_y = 10.0
	var drag_partial = InputEventMouseMotion.new()
	drag_partial.position = Vector2(10, 40) # delta_y = 30px -> pressure = 42.8%
	wb._on_crimp_lever_gui_input(drag_partial)
	assert(wb.crimp_lever_pressure < 85.0, "Tekanan harus di bawah zona 85% lock")
	assert(wb.s3_crimp_upper_jaw.position.y > 8.0, "Rahang atas harus bergerak ke bawah saat ditarik")

	# Lepas mouse sebelum 85% -> Tuas membal
	var release_early = InputEventMouseButton.new()
	release_early.button_index = MOUSE_BUTTON_LEFT
	release_early.pressed = false
	wb._on_crimp_lever_gui_input(release_early)
	assert(wb.crimp_lever_pressure == 0.0, "Tekanan harus reset ke 0% karena tuas membal")
	assert(wb.is_crimped_a == false, "Ujung A belum boleh terkunci jika dilepas sebelum 85%")

	# Skenario B: Drag penuh ke bawah (80px / 100%) -> Ratchet lock dan crimp permanen
	wb.crimp_lever_drag_active = true
	wb.crimp_lever_start_y = 10.0
	var drag_full = InputEventMouseMotion.new()
	drag_full.position = Vector2(10, 90) # delta_y = 80px -> pressure = 100%
	wb._on_crimp_lever_gui_input(drag_full)
	assert(wb.is_crimped_a == true, "Ujung A harus terkunci permanen setelah stroke 100%")
	assert(wb.step3_active_side == "B", "Harus otomatis beralih ke Ujung B setelah Ujung A selesai")
	wb._switch_step3_side("A")
	assert(wb.s3_crimp_upper_jaw.position.y >= 30.0, "Rahang atas Ujung A yang sudah dicrimp harus berada di posisi tergencet")

	print("  -> PASS: Tuas membal jika dilepas <85% dan mengunci permanen saat drag penuh ke bawah.")
	print("==================================================")
	print("[SUKSES] SELURUH PENGUJIAN MEKANIK CRIMPING LULUS 100%!")
	print("==================================================")
	quit()
