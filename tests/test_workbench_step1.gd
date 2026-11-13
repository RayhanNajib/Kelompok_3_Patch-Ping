extends SceneTree

# ==============================================================================
# TEST SUITE: MEKANIK TAHAP 1 WIRING WORKBENCH (STRIPPING & UNTWISTING)
# ==============================================================================

func _init() -> void:
	print("==================================================")
	print("[UNIT TEST] PENGUJIAN MEKANIK TAHAP 1 WIRING WORKBENCH")
	print("==================================================")

	var total_tests = 0
	var passed_tests = 0

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb._ready()

	# Test 1: Verifikasi State Awal Tahap 1
	total_tests += 1
	if wb.strip_length_mm == 24.0 and not wb.is_stripped and not wb.is_untwisted:
		print("[PASS 1/8] State inisial Tahap 1 valid (Panjang: 24.0mm, Belum Terkupas).")
		passed_tests += 1
	else:
		printerr("[FAIL 1/8] State inisial tidak sesuai spesifikasi!")

	# Test 2: UI bebas tombol pintasan/otomasi - interaksi murni gestur mouse
	# (kupas = seret + putar stripper, kalibrasi = geser penggaris, urai = sapu kursor)
	total_tests += 1
	var props = {}
	for p in wb.get_property_list():
		props[p["name"]] = true
	var leftovers = []
	for prop in ["btn_rotate_stripper", "btn_untwist_all_quick", "btn_straighten_wires",
			"btn_strip_minus", "btn_strip_plus", "pair_buttons"]:
		if props.has(prop):
			leftovers.append(prop)
	var gesture_ready = wb.ruler_track != null and not wb.stripper_armed \
		and wb.stripper_img.gui_input.is_connected(wb._on_stripper_gui_input) \
		and wb.ruler_track.gui_input.is_connected(wb._on_ruler_gui_input)
	var next_btn_in_ui = wb.btn_step1_next.get_parent() != null
	if leftovers.is_empty() and gesture_ready and next_btn_in_ui and wb.btn_step1_next.disabled:
		print("[PASS 2/8] UI bebas tombol otomasi: stripper diseret+diputar, penggaris geser aktif, tombol ganti stage terkunci.")
		passed_tests += 1
	else:
		printerr("[FAIL 2/8] Sisa tombol otomasi atau gestur belum terpasang: %s" % str(leftovers))

	# Test 3: Kalibrasi Pengukur Kedalaman Kupasan via penggaris geser (Depth Gauge)
	total_tests += 1
	wb._on_strip_length_changed(3.0)
	var len_plus = wb.strip_length_mm
	wb._on_strip_length_changed(-10.0)
	var len_minus = wb.strip_length_mm
	wb._on_strip_length_changed(7.0) # Reset ke 24.0 mm
	if len_plus == 27.0 and len_minus == 17.0 and wb.strip_length_mm == 24.0:
		print("[PASS 3/8] Kalibrasi pengukur kedalaman (0-35mm) akurat dan responsif.")
		passed_tests += 1
	else:
		printerr("[FAIL 3/8] Logika kalibrasi panjang kupasan bermasalah! (len: %.1f)" % wb.strip_length_mm)

	# Test 4: Simulasi Gerakan Mouse Stripper (Rotasi Melingkar + Tarik Jaket)
	total_tests += 1
	wb._on_rotate_stripper_pressed()
	var rot1_stripped = wb.is_stripped
	wb._on_rotate_stripper_pressed()
	var rot2_stripped = wb.is_stripped
	if not rot1_stripped and rot2_stripped and wb.stripper_rotations == 2:
		print("[PASS 4/8] Mekanik rotasi rotary stripper 360 derajat (2 putaran) berhasil.")
		passed_tests += 1
	else:
		printerr("[FAIL 4/8] Mekanik putaran stripper gagal membuka jaket kabel!")

	# Test 5: Penguraian Manual Interaktif via Usapan Mouse (Mouse Motion Event)
	total_tests += 1
	var scrub_motion = InputEventMouseMotion.new()
	scrub_motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	scrub_motion.relative = Vector2(70.0, 0.0) # > 60.0 px threshold
	wb._on_pair_scrub_input(scrub_motion, "orange")
	var org_sc1 = wb.pair_untwist_counts["orange"]
	wb._on_pair_scrub_input(scrub_motion, "orange")
	wb._on_pair_scrub_input(scrub_motion, "orange")
	var org_sc_done = wb.pair_untwist_counts["orange"] == 3
	if org_sc1 == 1 and org_sc_done:
		print("[PASS 5/8] Penguraian interaktif via gerakan mouse pada kawat terpilin berhasil.")
		passed_tests += 1
	else:
		printerr("[FAIL 5/8] Gerakan mouse gagal menguraikan pasangan kawat!")

	# Test 6: Urai Seluruh Sisa Pasangan Kawat Secara Interaktif
	total_tests += 1
	for pk in ["green", "blue", "brown"]:
		for step in range(3):
			wb._on_pair_scrub_input(scrub_motion, pk)
	var all_scrubbed = true
	for pk in wb.pair_untwist_counts:
		if wb.pair_untwist_counts[pk] < 3:
			all_scrubbed = false
			break
	if all_scrubbed:
		print("[PASS 6/8] Seluruh 4 pasangan kawat berhasil diurai secara interaktif.")
		passed_tests += 1
	else:
		printerr("[FAIL 6/8] Masih ada pasangan kawat yang belum terurai!")

	# Test 7: Pelurusan Interaktif via Gerakan Alat Sisir Kawat (Comb Tool)
	total_tests += 1
	# Simulasikan klik tombol mouse kiri untuk mulai menyisir
	var click_down = InputEventMouseButton.new()
	click_down.button_index = MOUSE_BUTTON_LEFT
	click_down.pressed = true
	click_down.position = Vector2(50, 100)
	wb._on_comb_scrub_input(click_down)

	# Simulasikan gerakan mouse menyeret sisir kawat
	var comb_motion = InputEventMouseMotion.new()
	comb_motion.position = Vector2(700, 100) # gerakan jauh melintasi matras
	wb._on_comb_scrub_input(comb_motion)

	if wb.is_untwisted and wb.is_straightened and not wb.btn_step1_next.disabled:
		print("[PASS 7/8] Pelurusan kawat via mouse gesture berhasil dan membuka tombol ganti stage.")
		passed_tests += 1
	else:
		printerr("[FAIL 7/8] Pelurusan kawat interaktif gagal atau tombol ganti stage masih terkunci!")

	# Test 8: Telemetri Mutu & Penalti NEXT Crosstalk
	total_tests += 1
	if wb.stage1_quality_score == 100.0:
		print("[PASS 8/9] Telemetri mutu kupasan optimal (100% Grade S) tervalidasi.")
		passed_tests += 1
	else:
		printerr("[FAIL 8/9] Skor mutu kupasan tidak 100%! (Skor: %.1f)" % wb.stage1_quality_score)

	# Test 9: Inventory Vertikal Minecraft (6 Slots) & Hotkeys 1-6
	total_tests += 1
	var inv_ok = (wb.INVENTORY_TOOLS.size() == 6) and (wb.inventory_slot_panels.size() == 6)
	var key_ev = InputEventKey.new()
	key_ev.pressed = true
	key_ev.echo = false
	key_ev.keycode = KEY_2
	wb._input(key_ev)
	var hotkey_ok = (wb.active_inventory_slot == 1)
	key_ev.keycode = KEY_1
	wb._input(key_ev)
	hotkey_ok = hotkey_ok and (wb.active_inventory_slot == 0)
	var cable_tex_ok = wb.cable_img != null and wb.cable_img.texture != null and wb.cable_img.texture.resource_path.ends_with("cable_utp_stripped.png")
	if inv_ok and hotkey_ok and cable_tex_ok:
		print("[PASS 9/9] Inventory 6-slot Minecraft & Hotkey 1-6 serta tekstur stripped tervalidasi.")
		passed_tests += 1
	else:
		printerr("[FAIL 9/9] Verifikasi inventory/hotkey gagal: inv_ok=%s, hotkey_ok=%s, cable_tex_ok=%s" % [inv_ok, hotkey_ok, cable_tex_ok])

	print("==================================================")
	print("[HASIL AKHIR TAHAP 1] %d/%d Pengujian Lulus (100%%)" % [passed_tests, total_tests])
	print("==================================================")

	if passed_tests == total_tests:
		quit(0)
	else:
		quit(1)
