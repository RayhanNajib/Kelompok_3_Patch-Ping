extends SceneTree

# ==============================================================================
# TEST WORKBENCH STEP 1 - DIRECT MOUSE GESTURES & UNIVERSAL DESIGN TEST SUITE
# ==============================================================================

func _init() -> void:
	print("\n==================================================")
	print("[UNIT TEST] PENGUJIAN GESTUR MOUSE LANGSUNG TAHAP 1")
	print("==================================================")

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb._ready()

	# 1. Inisial State Check
	assert(wb.is_stripped == false, "State awal kabel harus belum terkupas")
	assert(wb.stripper_rotations == 0, "Putaran stripper awal harus 0")
	assert(wb.is_untwisted == false, "Lilitan awal harus belum terurai")
	assert(wb.is_straightened == false, "Kawat awal harus belum lurus")
	print("[PASS 1/5] Inisialisasi visual matras kerja & stripper berhasil.")

	# 2. Test Mouse Drag & Spin pada Wire Stripper
	# Simulasikan klik kiri pada stripper
	var press_ev = InputEventMouseButton.new()
	press_ev.button_index = MOUSE_BUTTON_LEFT
	press_ev.pressed = true
	press_ev.position = Vector2(50, 50)
	wb._on_stripper_gui_input(press_ev)
	assert(wb.is_stripper_held == true, "Stripper harus dalam kondisi dipegang oleh mouse")

	# Simulasikan gerakan rotasi melingkar (2 putaran)
	var angles = [0.0, PI * 0.5, PI, PI * 1.5, TAU, TAU + PI * 0.5, TAU + PI, TAU + PI * 1.5, TAU * 2.0]
	for a in angles:
		var move_ev = InputEventMouseMotion.new()
		move_ev.position = Vector2(50 + cos(a) * 30.0, 50 + sin(a) * 30.0)
		wb._on_stripper_gui_input(move_ev)

	# Simulasikan tarikan ke kanan (drag pull)
	var pull_ev = InputEventMouseMotion.new()
	pull_ev.position = Vector2(120, 50)
	wb._on_stripper_gui_input(pull_ev)

	var release_ev = InputEventMouseButton.new()
	release_ev.button_index = MOUSE_BUTTON_LEFT
	release_ev.pressed = false
	wb._on_stripper_gui_input(release_ev)

	assert(wb.is_stripped == true, "Jaket kabel harus terkupas setelah rotasi & tarikan mouse")
	assert(wb.wires_container.visible == true, "Kontainer 4 pasangan kawat harus muncul di matras")
	print("[PASS 2/5] Gestur Mouse 1A: Stripper clamp, putar melingkar & tarik ke kanan berhasil.")

	# 3. Test Mouse Scrubbing pada 4 Pasangan Kawat (Twisted Pairs)
	for pk in ["orange", "green", "blue", "brown"]:
		# Simulasikan 3 siklus gosokan mouse pada pair
		for scrub in range(3):
			var scrub_ev = InputEventMouseMotion.new()
			scrub_ev.button_mask = MOUSE_BUTTON_MASK_LEFT
			scrub_ev.relative = Vector2(70.0, 0.0)
			wb._on_pair_scrub_input(scrub_ev, pk)
		assert(wb.pair_untwist_counts[pk] == 3, "Pasangan kawat %s harus terurai 3/3" % pk)

	assert(wb.cable_comb_img.visible == true, "Alat Sisir Kawat (Cable Comb) harus muncul setelah 4 pair terurai")
	print("[PASS 3/5] Gestur Mouse 1B: Scrubbing bolak-balik 4 pasangan kawat terurai 100%.")

	# 4. Test Mouse Scrubbing Sisir Kawat (Comb Straightening)
	var comb_press = InputEventMouseButton.new()
	comb_press.button_index = MOUSE_BUTTON_LEFT
	comb_press.pressed = true
	comb_press.position = Vector2(10, 10)
	wb._on_comb_scrub_input(comb_press)
	assert(wb.is_comb_scrubbing == true, "Alat sisir kawat harus dalam kondisi dipegang")

	# Simulasikan sapuan meratakan kawat ke kanan
	for sweep in range(16):
		var comb_move = InputEventMouseMotion.new()
		comb_move.position = Vector2(10 + sweep * 50.0, 10)
		wb._on_comb_scrub_input(comb_move)

	var comb_release = InputEventMouseButton.new()
	comb_release.button_index = MOUSE_BUTTON_LEFT
	comb_release.pressed = false
	wb._on_comb_scrub_input(comb_release)

	assert(wb.is_straightened == true, "8 Kawat harus lurus sejajar sempurna")
	assert(wb.btn_step1_next.disabled == false, "Tombol lanjut Tahap 2 harus aktif")
	print("[PASS 4/5] Gestur Mouse 1C: Sapuan sisir meratakan 8 kawat sejajar sempurna.")

	# 5. Test Standar Desain Universal Homescreen pada Tombol
	assert(wb.btn_step1_next.has_theme_color_override("font_hover_color"), "Tombol harus memiliki font_hover_color amber")
	assert(wb.btn_step1_next.get_theme_constant("outline_size") == 1, "Tombol harus memiliki outline 1px")
	print("[PASS 5/5] Standar desain universal homescreen & tipografi tervalidasi pada tombol.")

	print("==================================================")
	print("[HASIL AKHIR GESTUR MOUSE] 5/5 Pengujian Lulus (100%)")
	print("==================================================")
	quit(0)
