extends SceneTree

func _init() -> void:
	print("\n==================================================")
	print("[UNIT TEST] STAGE 4: SEQUENCER 2-PASS, CROSSOVER TRAY & VISUAL FIXES")
	print("==================================================")

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb._ready()
	root.add_child(wb)

	wb._switch_step(4, true)

	# 1. VERIFIKASI TRAY RAK KABEL & 3 TOMBOL
	print("[TEST 1/5] Verifikasi Tray Rak Kabel (Siswa, Ref Straight, Ref Crossover)")
	assert(wb.tray_cable_buttons.size() == 3, "Harus ada 3 tombol kabel pada tray")
	assert("KABEL SAYA" in wb.tray_cable_buttons[0].text, "Tombol 0 harus Kabel Saya")
	assert("STRAIGHT" in wb.tray_cable_buttons[1].text, "Tombol 1 harus Ref Straight")
	assert("CROSSOVER" in wb.tray_cable_buttons[2].text, "Tombol 2 harus Ref Crossover")
	print("  -> PASS: 3 Tombol tray kabel tersedia lengkap.")

	# 2. VERIFIKASI SELEKSI KABEL CROSSOVER (CROSS WIRE)
	print("[TEST 2/5] Verifikasi Pengujian Kabel Crossover (Cross Wire)")
	wb._select_tray_cable(2) # Pilih Ref Crossover
	assert(wb.s4_selected_cable_idx == 2, "Indeks kabel terpilih harus 2")
	assert(wb.s4_active_cable != null, "Active cable harus valid")
	assert(wb.s4_conn_a_plugged == false, "Kabel baru belum tercolok")

	# Colok kedua ujung
	wb._toggle_conn_a_plug()
	wb._toggle_conn_b_plug()
	assert(wb.is_plugged_tester == true, "Kedua ujung harus tercolok")

	# Simulasikan sweep pin untuk Crossover:
	# Pin 1 (P-Hi) -> RX 3
	wb._test_step_pin(0)
	assert("RX Pin 3" in wb.s4_matrix_status_labels[0].text, "Pin 1 Crossover harus mengarah ke RX 3")
	assert("[CROSS]" in wb.s4_matrix_status_labels[0].text, "Status Pin 1 harus bertag [CROSS]")

	# Pin 2 (Hi) -> RX 6
	wb._test_step_pin(1)
	assert("RX Pin 6" in wb.s4_matrix_status_labels[1].text, "Pin 2 Crossover harus mengarah ke RX 6")
	assert("[CROSS]" in wb.s4_matrix_status_labels[1].text, "Status Pin 2 harus bertag [CROSS]")

	# Pin 3 (P-Or) -> RX 1
	wb._test_step_pin(2)
	assert("RX Pin 1" in wb.s4_matrix_status_labels[2].text, "Pin 3 Crossover harus mengarah ke RX 1")
	assert("[CROSS]" in wb.s4_matrix_status_labels[2].text, "Status Pin 3 harus bertag [CROSS]")

	# Pin 4 (Bi) -> RX 4
	wb._test_step_pin(3)
	assert("RX Pin 4" in wb.s4_matrix_status_labels[3].text, "Pin 4 Crossover harus lurus ke RX 4")
	assert("[OK]" in wb.s4_matrix_status_labels[3].text, "Status Pin 4 harus bertag [OK]")

	# Pin 6 (Or) -> RX 2
	wb._test_step_pin(5)
	assert("RX Pin 2" in wb.s4_matrix_status_labels[5].text, "Pin 6 Crossover harus mengarah ke RX 2")
	assert("[CROSS]" in wb.s4_matrix_status_labels[5].text, "Status Pin 6 harus bertag [CROSS]")

	print("  -> PASS: Pemetaan sinyal Crossover (1->3, 2->6, 3->1, 6->2) valid 100%.")

	# 3. VERIFIKASI STOP OTOMATIS SETELAH 2 PUTARAN (NO ENDLESS LOOP)
	print("[TEST 3/5] Verifikasi Sequencer Berhenti Otomatis Setelah 2 Putaran")
	wb._set_tester_power_switch("ON")
	assert(wb.tester_running == true, "Tester harus menyala")
	assert(wb.s4_rotations_count == 0, "Putaran awal harus 0")

	# Simulasikan 16 tick sekuenser (2 putaran pin 1-8)
	for rot in range(2):
		for p in range(8):
			wb.tester_timer = 1.0 # Pemicu tick delay
			wb._process_tester_sequencer(0.1)

	assert(wb.s4_rotations_count >= 2, "Putaran harus mencapai 2")
	assert(wb.tester_running == false, "Tester HARUS BERHENTI setelah 2 putaran (bukan looping selamanya)")
	assert(wb.s4_power_mode == "OFF", "Mode power harus OFF setelah selesai")
	assert("SELESAI (2x PUTARAN)" in wb.btn_start_tester.text, "Label power button harus mengindikasikan 2x putaran selesai")
	assert(wb.btn_step4_next.disabled == false, "Tombol next Stage 5 harus terbuka")
	print("  -> PASS: Sequencer berhenti tepat 2 putaran dan tombol next aktif.")

	# 4. VERIFIKASI POSISI KONEKTOR TERCLAMPING DI DALAM KANVAS
	print("[TEST 4/5] Verifikasi Clamping Posisi Konektor Dalam Kanvas")
	assert(wb.s4_conn_a_pos.x >= 0.0, "Posisi X Connector A tidak boleh negatif (di luar kanvas)")
	assert(wb.s4_conn_b_pos.x >= 0.0, "Posisi X Connector B tidak boleh negatif")
	var cw = wb.s4_cable_canvas.size.x if wb.s4_cable_canvas.size.x > 100.0 else 600.0
	assert(wb.s4_conn_b_pos.x + 96.0 <= cw + 2.0, "Konektor B tidak boleh tembus margin kanan")
	print("  -> PASS: Clamping posisi konektor berada di dalam kanvas meja kerja.")

	# 5. VERIFIKASI BEBAS EMOJI PADA SELURUH KOMPONEN TAHAP 4
	print("[TEST 5/5] Verifikasi Ketiadaan Emoji (Clean Industrial Style)")
	var texts_to_check = [
		wb.btn_plug_master.text,
		wb.btn_plug_remote.text,
		wb.btn_start_tester.text,
		wb.s4_matrix_status_labels[0].text,
		wb.s4_matrix_status_labels[1].text
	]
	var emojis = ["✦", "🔌", "⚡", "✔", "⏻", "🔁", "✖", "⚠", "✓", "⮂"]
	for t in texts_to_check:
		for em in emojis:
			assert(not (em in t), "Teks '%s' tidak boleh mengandung emoji '%s'" % [t, em])
	print("  -> PASS: Seluruh tombol dan label 100% bebas emoji.")

	print("\n==================================================")
	print("[SUKSES] SEMUA PENGUJIAN TAHAP 4 REVISI LULUS 100%!")
	print("==================================================")
	quit(0)
