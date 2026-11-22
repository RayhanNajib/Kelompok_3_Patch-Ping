extends SceneTree

# ==============================================================================
# PATCH & PING - UNIVERSAL STAGE DIRECT LAUNCHER
# Memungkinkan pengujian instan ke Stage 1, 2, 3, 4, atau 5 tanpa lewat overworld
# ==============================================================================

var workbench_inst: Control = null
var current_test_stage: int = 1

func _init() -> void:
	var target_stage := 1
	var target_substep := 1
	var capture_screenshot := false
	var screenshot_path := ""
	var quit_after_frame := false

	# Parse command-line user arguments: -- --stage 3 --substep 2 --screenshot path.png
	var args := OS.get_cmdline_user_args()
	print("[LAUNCHER] user_args: ", args)
	print("[LAUNCHER] cmdline_args: ", OS.get_cmdline_args())
	for i in range(args.size()):
		var arg := args[i]
		if (arg == "--stage" or arg == "-s") and i + 1 < args.size():
			target_stage = clampi(int(args[i + 1]), 1, 5)
		elif (arg == "--substep" or arg == "-sub") and i + 1 < args.size():
			target_substep = clampi(int(args[i + 1]), 1, 4)
		elif arg == "--screenshot" and i + 1 < args.size():
			capture_screenshot = true
			screenshot_path = args[i + 1]
		elif arg == "--quit":
			quit_after_frame = true

	current_test_stage = target_stage
	print("[LAUNCHER] Memulai Workbench langsung pada Tahap %d..." % target_stage)

	# Muat scene WiringWorkbench
	var wb_scene := load("res://scenes/WiringWorkbench.tscn")
	if not wb_scene:
		wb_scene = load("res://src/scenes/gameplay/workbench_crimp/workbench_crimp.tscn")
	
	if not wb_scene:
		printerr("[ERROR] Scene WiringWorkbench tidak ditemukan!")
		quit(1)
		return

	workbench_inst = wb_scene.instantiate()
	root.add_child(workbench_inst)

	# Siapkan prasyarat stage & navigasi
	_prepare_stage(workbench_inst, target_stage, target_substep)

	# Buat Quick Navigation HUD Bar di atas layar untuk kemudahan tester
	_create_quick_switcher_bar(target_stage)

	var frame_timer := create_timer(0.15)
	frame_timer.timeout.connect(func():
		_prepare_stage(workbench_inst, target_stage, target_substep)
	)

	if capture_screenshot:
		# Tunggu frame render lalu capture
		var timer := create_timer(0.35)
		timer.timeout.connect(func():
			var img := root.get_viewport().get_texture().get_image()
			if img:
				img.save_png(screenshot_path)
				print("[SCREENSHOT] Tersimpan ke: ", screenshot_path)
			if quit_after_frame:
				quit(0)
		)

func _prepare_stage(wb: Control, stage: int, substep: int = 1) -> void:
	for s in range(1, 6):
		wb._unlock_stage(s)

	if stage >= 2:
		wb.is_stripped = true
		wb.is_untwisted = true

	if stage >= 3:
		wb.is_cut_flush = true
		for i in range(8):
			wb.slots_a[i] = wb.T568B_PINOUT[i]
			wb.slots_b[i] = wb.T568B_PINOUT[i]
		wb._refresh_wire_slots()

	if stage >= 4:
		wb.is_crimped_a = true
		wb.is_crimped_b = true
		wb.is_crimped = true
		wb.crimp_results["A"]["ratchet_locked"] = true
		wb.crimp_results["A"]["insert_ok"] = true
		wb.crimp_results["A"]["jacket_locked"] = true
		wb.crimp_results["B"]["ratchet_locked"] = true
		wb.crimp_results["B"]["insert_ok"] = true
		wb.crimp_results["B"]["jacket_locked"] = true
		wb._update_crimp_ui()

	if stage >= 5:
		wb.is_plugged_tester = true

	wb._switch_step(stage, true)
	print("[LAUNCHER] Target stage: ", stage, " substep: ", substep)
	if stage == 3 and substep > 1:
		print("[LAUNCHER] Activating substep ", substep)
		wb._switch_step3_substep(substep)

func _create_quick_switcher_bar(initial_stage: int) -> void:
	var canvas_layer := CanvasLayer.new()
	canvas_layer.layer = 120 # Di atas seluruh UI workbench
	root.add_child(canvas_layer)

	var bar_panel := Panel.new()
	bar_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bar_panel.offset_left = -660
	bar_panel.offset_top = 8
	bar_panel.offset_right = -16
	bar_panel.offset_bottom = 44

	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.10, 0.14, 0.95)
	st.border_color = Color(0.25, 0.85, 1.0, 0.80)
	st.border_width_left = 1
	st.border_width_right = 1
	st.border_width_top = 1
	st.border_width_bottom = 1
	st.set_corner_radius_all(6)
	bar_panel.add_theme_stylebox_override("panel", st)
	canvas_layer.add_child(bar_panel)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.offset_left = 8
	hbox.offset_right = -8
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 6)
	bar_panel.add_child(hbox)

	var lbl := Label.new()
	lbl.text = "TEST HUD:"
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
	hbox.add_child(lbl)

	for s in range(1, 6):
		var btn := Button.new()
		btn.text = "STG %d" % s
		btn.custom_minimum_size = Vector2(62, 26)
		btn.add_theme_font_size_override("font_size", 11)
		var target_s := s
		btn.pressed.connect(func():
			_jump_to_stage(target_s)
		)
		hbox.add_child(btn)

	var btn_reload := Button.new()
	btn_reload.text = "⟳ RESET"
	btn_reload.custom_minimum_size = Vector2(68, 26)
	btn_reload.add_theme_color_override("font_color", Color(1.0, 0.5, 0.4))
	btn_reload.add_theme_font_size_override("font_size", 11)
	btn_reload.pressed.connect(func():
		_jump_to_stage(current_test_stage)
	)
	hbox.add_child(btn_reload)

func _jump_to_stage(s: int) -> void:
	current_test_stage = s
	if workbench_inst and is_instance_valid(workbench_inst):
		_prepare_stage(workbench_inst, s)
