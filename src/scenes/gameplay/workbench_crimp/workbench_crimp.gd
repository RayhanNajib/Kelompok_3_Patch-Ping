# class_name WiringWorkbench (Aliased to res://scripts/WiringWorkbench.gd)
extends Control

# Master Controller: Workbench Simulasi Perakitan Kabel LAN & Pengujian Jaringan
# Standar: TIA/EIA-568A & TIA/EIA-568B
# Alur:
# 1. Kupas & Susun Kawat (Ujung A & Ujung B)
# 2. Crimping Tang RJ-45 (Ujung A & B)
# 3. Uji LAN Tester (Sequencer 8-LED)
# 4. Verifikasi Ping Kedua Device (ICMP Terminal CLI)

signal pinout_tested(result: Dictionary)
signal crimp_completed(success: bool)

const WIRE_INFO = {
	"white_orange": {"name": "Putih-Orange", "color": Color(1.0, 0.62, 0.2), "stripe": true, "accent": Color.WHITE},
	"orange": {"name": "Orange", "color": Color(0.96, 0.42, 0.0), "stripe": false, "accent": Color(0.96, 0.42, 0.0)},
	"white_green": {"name": "Putih-Hijau", "color": Color(0.55, 0.92, 0.55), "stripe": true, "accent": Color.WHITE},
	"blue": {"name": "Biru", "color": Color(0.12, 0.52, 0.92), "stripe": false, "accent": Color(0.12, 0.52, 0.92)},
	"white_blue": {"name": "Putih-Biru", "color": Color(0.65, 0.85, 1.0), "stripe": true, "accent": Color.WHITE},
	"green": {"name": "Hijau", "color": Color(0.1, 0.72, 0.22), "stripe": false, "accent": Color(0.1, 0.72, 0.22)},
	"white_brown": {"name": "Putih-Cokelat", "color": Color(0.85, 0.75, 0.65), "stripe": true, "accent": Color.WHITE},
	"brown": {"name": "Cokelat", "color": Color(0.5, 0.3, 0.18), "stripe": false, "accent": Color(0.5, 0.3, 0.18)},
}

const T568A_PINOUT = [
	"white_green", "green", "white_orange", "blue", "white_blue", "orange", "white_brown", "brown"
]

const T568B_PINOUT = [
	"white_orange", "orange", "white_green", "blue", "white_blue", "green", "white_brown", "brown"
]

# Backward-compatibility properties
var current_slots: Array[String] = ["", "", "", "", "", "", "", ""]
var is_crimped: bool = false

# State simulasi lengkap
var slots_a: Array[String] = ["", "", "", "", "", "", "", ""]
var slots_b: Array[String] = ["", "", "", "", "", "", "", ""]
var current_side: String = "A" # "A" or "B"
var is_stripped: bool = false
var is_crimped_a: bool = false
var is_crimped_b: bool = false
var is_plugged_tester: bool = false
var is_reward_claimed: bool = false

var current_step: int = 1 # 1: Wire, 2: Crimp, 3: Tester, 4: Ping
var selected_palette_wire: String = ""

# Tester sequencer state
var tester_running: bool = false
var tester_pin_step: int = 0 # 0..7
var tester_timer: float = 0.0
var tester_step_delay: float = 0.38
var tester_history: Array = []

# Ping test state
var ping_scenario: String = "pc_to_pc" # "pc_to_pc" or "pc_to_switch"
var ping_running: bool = false
var ping_line_step: int = 0
var ping_timer: float = 0.0
var ping_lines: Array[String] = []

# UI References
var header_panel: Panel
var step_buttons: Array[Button] = []
var step_containers: Array[Control] = []

# Step 1 Nodes
var btn_side_a: Button
var btn_side_b: Button
var slot_buttons: Array[Button] = []
var palette_buttons: Dictionary = {}
var lbl_pinout_status_a: Label
var lbl_pinout_status_b: Label
var lbl_cable_summary: Label
var btn_strip_wire: Button

# Step 2 Nodes
var crimp_card_a: Panel
var crimp_card_b: Panel
var lbl_crimp_status_a: Label
var lbl_crimp_status_b: Label
var btn_crimp_a: Button
var btn_crimp_b: Button
var btn_crimp_both: Button
var crimp_tool_rect: TextureRect

# Step 3 Nodes
var btn_plug_tester: Button
var btn_start_tester: Button
var btn_stop_tester: Button
var master_leds: Array[ColorRect] = []
var remote_leds: Array[ColorRect] = []
var master_labels: Array[Label] = []
var remote_labels: Array[Label] = []
var lbl_tester_result: Label
var log_tester_text: RichTextLabel

# Step 4 Nodes
var btn_scenario_pc_to_pc: Button
var btn_scenario_pc_to_switch: Button
var lbl_topology_desc: Label
var terminal_text: RichTextLabel
var btn_run_ping: Button
var btn_claim_reward: Button
var lbl_ping_summary: Label

# Modal Guide
var guide_modal: Panel


func _play_sfx(sfx_name: String) -> void:
	if is_inside_tree() and (Engine.has_singleton("AudioManager") or has_node("/root/AudioManager")):
		get_node("/root/AudioManager").play_sfx(sfx_name)

func _get_game_state() -> Node:
	if is_inside_tree() and (Engine.has_singleton("GameState") or has_node("/root/GameState")):
		return get_node("/root/GameState")
	return null

func _ready() -> void:
	# Hide or remove any legacy static children if instanced from old scene
	for child in get_children():
		child.queue_free()
	
	anchors_preset = Control.PRESET_FULL_RECT
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	
	_build_ui_layout()
	_update_step_view()
	_refresh_wire_slots()
	_update_pinout_analysis()

func _process(delta: float) -> void:
	if tester_running:
		_process_tester_sequencer(delta)
	if ping_running:
		_process_ping_terminal(delta)

# ==============================================================================
# LOGIKA INTI EVALUASI & VALIDASI (UNIT-TEST COMPATIBLE)
# ==============================================================================
func validate_end(slots: Array) -> Dictionary:
	var res: Dictionary = {
		"is_valid": false,
		"standard": "INVALID",
		"signal_integrity": 0.0,
		"is_complete": true
	}
	
	if slots.size() < 8:
		res["is_complete"] = false
		return res
		
	for s in slots:
		if s == "":
			res["is_complete"] = false
			return res
			
	var is_a: bool = true
	var is_b: bool = true
	var matched_a: int = 0
	var matched_b: int = 0
	
	for i in range(8):
		if slots[i] == T568A_PINOUT[i]:
			matched_a += 1
		else:
			is_a = false
			
		if slots[i] == T568B_PINOUT[i]:
			matched_b += 1
		else:
			is_b = false
			
	if is_a:
		res["is_valid"] = true
		res["standard"] = "T568A"
		res["signal_integrity"] = 100.0
	elif is_b:
		res["is_valid"] = true
		res["standard"] = "T568B"
		res["signal_integrity"] = 100.0
	else:
		var best_match: int = maxi(matched_a, matched_b)
		res["signal_integrity"] = (float(best_match) / 8.0) * 80.0
		
	return res

func evaluate_cable(side_a: Array, side_b: Array, intended_connection: String = "pc_to_switch") -> Dictionary:
	var res_a: Dictionary = validate_end(side_a)
	var res_b: Dictionary = validate_end(side_b)
	
	var eval_res: Dictionary = {
		"side_a": res_a,
		"side_b": res_b,
		"cable_type": "UNKNOWN",
		"is_functional": false,
		"verdict": "",
		"latency_overhead_ms": 0.0
	}
	
	if not res_a["is_valid"] or not res_b["is_valid"]:
		eval_res["cable_type"] = "DEFECTIVE"
		eval_res["verdict"] = "Kabel cacat fisik atau sirkuit terbuka."
		return eval_res
		
	if res_a["standard"] == res_b["standard"]:
		eval_res["cable_type"] = "STRAIGHT_THROUGH"
	else:
		eval_res["cable_type"] = "CROSSOVER"
		
	var conn_lower = intended_connection.to_lower()
	if conn_lower == "pc_to_switch":
		if eval_res["cable_type"] == "STRAIGHT_THROUGH":
			eval_res["is_functional"] = true
			eval_res["verdict"] = "Koneksi PC ke Switch optimal (Straight-Through terverifikasi)."
		else:
			eval_res["is_functional"] = false
			eval_res["verdict"] = "Mismatch: PC ke Switch membutuhkan kabel Straight-Through."
	elif conn_lower == "switch_to_switch" or conn_lower == "pc_to_pc":
		if eval_res["cable_type"] == "CROSSOVER":
			eval_res["is_functional"] = true
			eval_res["verdict"] = "Koneksi Peer-to-Peer optimal (Crossover terverifikasi)."
		else:
			eval_res["is_functional"] = false
			eval_res["verdict"] = "Mismatch: Hubungan langsung perangkat sejenis membutuhkan kabel Crossover."
			
	var avg_integrity: float = (res_a["signal_integrity"] + res_b["signal_integrity"]) / 2.0
	eval_res["latency_overhead_ms"] = (100.0 - avg_integrity) * 0.1
	return eval_res

func set_pin_slot(slot_idx: int, wire_name: String) -> void:
	if slot_idx >= 0 and slot_idx < 8:
		current_slots[slot_idx] = wire_name
		if current_side == "A":
			slots_a[slot_idx] = wire_name
		else:
			slots_b[slot_idx] = wire_name
		_refresh_wire_slots()
		_update_pinout_analysis()

func clear_slots() -> void:
	for i in range(8):
		current_slots[i] = ""
		if current_side == "A":
			slots_a[i] = ""
		else:
			slots_b[i] = ""
	_refresh_wire_slots()
	_update_pinout_analysis()

# Preset Handlers for Unit Tests & UI
func _on_btn_preset_a_pressed() -> void:
	_apply_preset_to_current_side("A")

func _on_btn_preset_b_pressed() -> void:
	_apply_preset_to_current_side("B")

func _on_btn_crimp_pressed() -> void:
	_crimp_both_sides()

func _on_btn_test_pressed() -> void:
	var res = evaluate_cable(slots_a, slots_b, ping_scenario)
	pinout_tested.emit(res)
	if is_inside_tree() and btn_start_tester != null:
		_start_tester_sequencer()

func _on_btn_reset_pressed() -> void:
	clear_slots()
	is_crimped = false
	is_crimped_a = false
	is_crimped_b = false
	_update_crimp_ui()

# ==============================================================================
# UI BUILDER (1920 x 1080 FULL HD RESPONSIVE)
# ==============================================================================
func _build_ui_layout() -> void:
	# 1. Background Workbench Mat
	var bg = TextureRect.new()
	bg.name = "BackgroundMat"
	bg.anchors_preset = Control.PRESET_FULL_RECT
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var mat_tex = load("res://assets/sprites/workbench/workbench_mat.png")
	if mat_tex:
		bg.texture = mat_tex
	else:
		var col = ColorRect.new()
		col.anchors_preset = Control.PRESET_FULL_RECT
		col.color = Color(0.06, 0.09, 0.15)
		add_child(col)
	add_child(bg)
	
	var overlay = ColorRect.new()
	overlay.anchors_preset = Control.PRESET_FULL_RECT
	overlay.color = Color(0.03, 0.06, 0.11, 0.88)
	add_child(overlay)

	# 2. Top Header Bar
	header_panel = Panel.new()
	header_panel.custom_minimum_size = Vector2(0, 90)
	header_panel.anchors_preset = Control.PRESET_TOP_WIDE
	header_panel.offset_left = 20
	header_panel.offset_top = 16
	header_panel.offset_right = -20
	header_panel.offset_bottom = 106
	var header_style = StyleBoxFlat.new()
	header_style.bg_color = Color(0.07, 0.11, 0.19, 0.95)
	header_style.border_color = Color(0.0, 0.8, 0.9, 0.8)
	header_style.border_width_bottom = 2
	header_style.set_corner_radius_all(10)
	header_panel.add_theme_stylebox_override("panel", header_style)
	add_child(header_panel)

	var h_hbox = HBoxContainer.new()
	h_hbox.anchors_preset = Control.PRESET_FULL_RECT
	h_hbox.offset_left = 20
	h_hbox.offset_right = -20
	h_hbox.add_theme_constant_override("separation", 16)
	header_panel.add_child(h_hbox)

	var title_vbox = VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	h_hbox.add_child(title_vbox)

	var title_lbl = Label.new()
	title_lbl.text = "WORKBENCH TEKNISI: PERAKITAN & PENGUJIAN KABEL LAN"
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", Color(0.2, 0.95, 1.0))
	title_vbox.add_child(title_lbl)

	var sub_lbl = Label.new()
	sub_lbl.text = "Modul Praktikum: Standar TIA/EIA-568A & T568B • Tang Crimper 8P8C • 8-LED LAN Tester • Terminal Ping ICMP"
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	title_vbox.add_child(sub_lbl)

	# Step Navigation Buttons
	var nav_hbox = HBoxContainer.new()
	nav_hbox.add_theme_constant_override("separation", 10)
	nav_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	h_hbox.add_child(nav_hbox)

	var step_names = [
		"1. KUPAS & SUSUN PIN",
		"2. CRIMPING TANG",
		"3. UJI LAN TESTER",
		"4. PING DUA DEVICE"
	]
	step_buttons.clear()
	for i in range(step_names.size()):
		var s_btn = Button.new()
		s_btn.text = step_names[i]
		s_btn.custom_minimum_size = Vector2(170, 46)
		s_btn.pressed.connect(func(): _on_step_button_clicked(i + 1))
		nav_hbox.add_child(s_btn)
		step_buttons.append(s_btn)

	var btn_guide = Button.new()
	btn_guide.text = "PANDUAN T568"
	btn_guide.custom_minimum_size = Vector2(130, 46)
	btn_guide.pressed.connect(_toggle_guide_modal)
	nav_hbox.add_child(btn_guide)

	var btn_back = Button.new()
	btn_back.text = "< KELUAR"
	btn_back.custom_minimum_size = Vector2(100, 46)
	btn_back.pressed.connect(_on_back_pressed)
	nav_hbox.add_child(btn_back)

	# 3. Main Workspace Container
	var main_area = Control.new()
	main_area.name = "MainWorkspace"
	main_area.anchors_preset = Control.PRESET_FULL_RECT
	main_area.offset_left = 20
	main_area.offset_top = 118
	main_area.offset_right = -20
	main_area.offset_bottom = -20
	add_child(main_area)

	var c1 = _build_step1_wiring(main_area)
	var c2 = _build_step2_crimping(main_area)
	var c3 = _build_step3_tester(main_area)
	var c4 = _build_step4_ping(main_area)
	step_containers = [c1, c2, c3, c4]

	_build_guide_modal()

# ------------------------------------------------------------------------------
# STEP 1: WIRING & PINOUT
# ------------------------------------------------------------------------------
func _build_step1_wiring(parent: Control) -> Control:
	var root = Control.new()
	root.name = "Step1Wiring"
	root.anchors_preset = Control.PRESET_FULL_RECT
	parent.add_child(root)

	var hbox = HBoxContainer.new()
	hbox.anchors_preset = Control.PRESET_FULL_RECT
	hbox.add_theme_constant_override("separation", 20)
	root.add_child(hbox)

	var left_panel = Panel.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.35
	var lp_style = StyleBoxFlat.new()
	lp_style.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	lp_style.set_corner_radius_all(10)
	lp_style.border_color = Color(0.15, 0.35, 0.55)
	lp_style.border_width_left = 2
	lp_style.border_width_top = 2
	lp_style.border_width_right = 2
	lp_style.border_width_bottom = 2
	left_panel.add_theme_stylebox_override("panel", lp_style)
	hbox.add_child(left_panel)

	var lp_vbox = VBoxContainer.new()
	lp_vbox.anchors_preset = Control.PRESET_FULL_RECT
	lp_vbox.offset_left = 24
	lp_vbox.offset_top = 20
	lp_vbox.offset_right = -24
	lp_vbox.offset_bottom = -20
	lp_vbox.add_theme_constant_override("separation", 16)
	left_panel.add_child(lp_vbox)

	var side_hbox = HBoxContainer.new()
	side_hbox.add_theme_constant_override("separation", 14)
	lp_vbox.add_child(side_hbox)

	var side_lbl = Label.new()
	side_lbl.text = "PILIH UJUNG KABEL:"
	side_lbl.add_theme_font_size_override("font_size", 16)
	side_lbl.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	side_hbox.add_child(side_lbl)

	btn_side_a = Button.new()
	btn_side_a.text = "[ UJUNG A (SIDE A) ]"
	btn_side_a.custom_minimum_size = Vector2(220, 44)
	btn_side_a.pressed.connect(func(): _select_side("A"))
	side_hbox.add_child(btn_side_a)

	btn_side_b = Button.new()
	btn_side_b.text = "[ UJUNG B (SIDE B) ]"
	btn_side_b.custom_minimum_size = Vector2(220, 44)
	btn_side_b.pressed.connect(func(): _select_side("B"))
	side_hbox.add_child(btn_side_b)

	var prep_hbox = HBoxContainer.new()
	prep_hbox.add_theme_constant_override("separation", 12)
	lp_vbox.add_child(prep_hbox)

	btn_strip_wire = Button.new()
	btn_strip_wire.text = "KUPAS JAKET PVC KABEL"
	btn_strip_wire.custom_minimum_size = Vector2(220, 40)
	btn_strip_wire.pressed.connect(_on_strip_jacket_pressed)
	prep_hbox.add_child(btn_strip_wire)

	var btn_flush_cut = Button.new()
	btn_flush_cut.text = "POTONG RATA KAWAT (FLUSH CUT)"
	btn_flush_cut.custom_minimum_size = Vector2(240, 40)
	btn_flush_cut.pressed.connect(_on_flush_cut_pressed)
	prep_hbox.add_child(btn_flush_cut)

	var slots_header = Label.new()
	slots_header.text = "SUSUNAN 8 PIN KAWAT PADA KONEKTOR RJ-45 (PIN 1 S/D 8):"
	slots_header.add_theme_font_size_override("font_size", 15)
	slots_header.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	lp_vbox.add_child(slots_header)

	var slots_hbox = HBoxContainer.new()
	slots_hbox.custom_minimum_size = Vector2(0, 220)
	slots_hbox.add_theme_constant_override("separation", 12)
	slots_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	lp_vbox.add_child(slots_hbox)

	slot_buttons.clear()
	for i in range(8):
		var slot_btn = Button.new()
		slot_btn.custom_minimum_size = Vector2(105, 210)
		slot_btn.text = "PIN %d\n[KOSONG]" % [i + 1]
		slot_btn.pressed.connect(func(): _on_slot_clicked(i))
		slots_hbox.add_child(slot_btn)
		slot_buttons.append(slot_btn)

	var preset_hbox = HBoxContainer.new()
	preset_hbox.add_theme_constant_override("separation", 10)
	lp_vbox.add_child(preset_hbox)

	var btn_apply_a = Button.new()
	btn_apply_a.text = "TERAPKAN T-568A"
	btn_apply_a.custom_minimum_size = Vector2(150, 44)
	btn_apply_a.pressed.connect(func(): _apply_preset_to_current_side("A"))
	preset_hbox.add_child(btn_apply_a)

	var btn_apply_b = Button.new()
	btn_apply_b.text = "TERAPKAN T-568B"
	btn_apply_b.custom_minimum_size = Vector2(150, 44)
	btn_apply_b.pressed.connect(func(): _apply_preset_to_current_side("B"))
	preset_hbox.add_child(btn_apply_b)

	var btn_auto_crossover = Button.new()
	btn_auto_crossover.text = "LILIT KABEL CROSSOVER (A-B)"
	btn_auto_crossover.custom_minimum_size = Vector2(230, 44)
	btn_auto_crossover.pressed.connect(_auto_wire_crossover)
	preset_hbox.add_child(btn_auto_crossover)

	var btn_auto_straight = Button.new()
	btn_auto_straight.text = "LILIT KABEL STRAIGHT (B-B)"
	btn_auto_straight.custom_minimum_size = Vector2(220, 44)
	btn_auto_straight.pressed.connect(_auto_wire_straight)
	preset_hbox.add_child(btn_auto_straight)

	var btn_reset_current = Button.new()
	btn_reset_current.text = "RESET UJUNG INI"
	btn_reset_current.custom_minimum_size = Vector2(140, 44)
	btn_reset_current.pressed.connect(_reset_current_side)
	preset_hbox.add_child(btn_reset_current)

	var analysis_box = Panel.new()
	analysis_box.custom_minimum_size = Vector2(0, 160)
	var ab_style = StyleBoxFlat.new()
	ab_style.bg_color = Color(0.04, 0.08, 0.13, 0.9)
	ab_style.set_corner_radius_all(8)
	ab_style.border_color = Color(0.2, 0.5, 0.8)
	ab_style.border_width_left = 1
	ab_style.border_width_top = 1
	ab_style.border_width_right = 1
	ab_style.border_width_bottom = 1
	analysis_box.add_theme_stylebox_override("panel", ab_style)
	lp_vbox.add_child(analysis_box)

	var ab_vbox = VBoxContainer.new()
	ab_vbox.anchors_preset = Control.PRESET_FULL_RECT
	ab_vbox.offset_left = 16
	ab_vbox.offset_top = 12
	ab_vbox.offset_right = -16
	ab_vbox.offset_bottom = -12
	analysis_box.add_child(ab_vbox)

	lbl_pinout_status_a = Label.new()
	lbl_pinout_status_a.text = "Status Ujung A: [KOSONG]"
	lbl_pinout_status_a.add_theme_font_size_override("font_size", 14)
	ab_vbox.add_child(lbl_pinout_status_a)

	lbl_pinout_status_b = Label.new()
	lbl_pinout_status_b.text = "Status Ujung B: [KOSONG]"
	lbl_pinout_status_b.add_theme_font_size_override("font_size", 14)
	ab_vbox.add_child(lbl_pinout_status_b)

	lbl_cable_summary = Label.new()
	lbl_cable_summary.text = "Tipe Kabel Terbaca: BELUM LENGKAP (Lengkapi 8 kawat pada kedua ujung)"
	lbl_cable_summary.add_theme_font_size_override("font_size", 15)
	lbl_cable_summary.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	ab_vbox.add_child(lbl_cable_summary)

	var right_panel = Panel.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 0.65
	var rp_style = StyleBoxFlat.new()
	rp_style.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	rp_style.set_corner_radius_all(10)
	rp_style.border_color = Color(0.15, 0.35, 0.55)
	rp_style.border_width_left = 2
	rp_style.border_width_top = 2
	rp_style.border_width_right = 2
	rp_style.border_width_bottom = 2
	right_panel.add_theme_stylebox_override("panel", rp_style)
	hbox.add_child(right_panel)

	var rp_vbox = VBoxContainer.new()
	rp_vbox.anchors_preset = Control.PRESET_FULL_RECT
	rp_vbox.offset_left = 20
	rp_vbox.offset_top = 20
	rp_vbox.offset_right = -20
	rp_vbox.offset_bottom = -20
	rp_vbox.add_theme_constant_override("separation", 14)
	right_panel.add_child(rp_vbox)

	var pal_title = Label.new()
	pal_title.text = "RAK KAWAT TEMBAGA CAT6:"
	pal_title.add_theme_font_size_override("font_size", 16)
	pal_title.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	rp_vbox.add_child(pal_title)

	var pal_desc = Label.new()
	pal_desc.text = "Pilih warna kawat, lalu klik slot PIN 1-8 untuk memasang."
	pal_desc.add_theme_font_size_override("font_size", 12)
	pal_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	rp_vbox.add_child(pal_desc)

	palette_buttons.clear()
	for k in WIRE_INFO.keys():
		var info = WIRE_INFO[k]
		var w_btn = Button.new()
		w_btn.text = "● " + info["name"]
		w_btn.custom_minimum_size = Vector2(0, 48)
		w_btn.add_theme_font_size_override("font_size", 14)
		w_btn.pressed.connect(func(): _on_palette_wire_selected(k))
		
		var b_style = StyleBoxFlat.new()
		b_style.bg_color = info["color"].darkened(0.6)
		b_style.border_color = info["color"]
		b_style.border_width_left = 4
		b_style.border_width_top = 1
		b_style.border_width_right = 1
		b_style.border_width_bottom = 1
		b_style.set_corner_radius_all(6)
		w_btn.add_theme_stylebox_override("normal", b_style)
		
		rp_vbox.add_child(w_btn)
		palette_buttons[k] = w_btn

	var btn_goto_crimp = Button.new()
	btn_goto_crimp.text = "LANJUT KE CRIMPING TANG >>"
	btn_goto_crimp.custom_minimum_size = Vector2(0, 52)
	btn_goto_crimp.pressed.connect(func(): _on_step_button_clicked(2))
	rp_vbox.add_child(btn_goto_crimp)

	return root

# ------------------------------------------------------------------------------
# STEP 2: CRIMPING TOOL
# ------------------------------------------------------------------------------
func _build_step2_crimping(parent: Control) -> Control:
	var root = Control.new()
	root.name = "Step2Crimping"
	root.anchors_preset = Control.PRESET_FULL_RECT
	parent.add_child(root)

	var hbox = HBoxContainer.new()
	hbox.anchors_preset = Control.PRESET_FULL_RECT
	hbox.add_theme_constant_override("separation", 24)
	root.add_child(hbox)

	var left_box = Panel.new()
	left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_box.size_flags_stretch_ratio = 1.0
	var lb_style = StyleBoxFlat.new()
	lb_style.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	lb_style.set_corner_radius_all(10)
	left_box.add_theme_stylebox_override("panel", lb_style)
	hbox.add_child(left_box)

	var lb_vbox = VBoxContainer.new()
	lb_vbox.anchors_preset = Control.PRESET_FULL_RECT
	lb_vbox.offset_left = 24
	lb_vbox.offset_top = 24
	lb_vbox.offset_right = -24
	lb_vbox.offset_bottom = -24
	lb_vbox.add_theme_constant_override("separation", 20)
	left_box.add_child(lb_vbox)

	var c_title = Label.new()
	c_title.text = "ALAT KERJA: TANG CRIMPING MODULAR 8P8C"
	c_title.add_theme_font_size_override("font_size", 20)
	c_title.add_theme_color_override("font_color", Color(0.3, 0.9, 1.0))
	lb_vbox.add_child(c_title)

	var c_desc = Label.new()
	c_desc.text = "Tang crimping memberikan tekanan mekanis presisi untuk menancapkan 8 pin tembaga konektor RJ-45 menembus isolator kawat Cat6. Pastikan 8 kawat sudah tersusun rapi sebelum ditekan."
	c_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c_desc.add_theme_font_size_override("font_size", 13)
	c_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	lb_vbox.add_child(c_desc)

	var tool_viewport = CenterContainer.new()
	tool_viewport.custom_minimum_size = Vector2(0, 320)
	lb_vbox.add_child(tool_viewport)

	crimp_tool_rect = TextureRect.new()
	crimp_tool_rect.custom_minimum_size = Vector2(340, 260)
	crimp_tool_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crimp_tool_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var ct_tex = load("res://assets/sprites/workbench/crimping_tool.png")
	if ct_tex:
		crimp_tool_rect.texture = ct_tex
	tool_viewport.add_child(crimp_tool_rect)

	var action_hbox = HBoxContainer.new()
	action_hbox.add_theme_constant_override("separation", 14)
	lb_vbox.add_child(action_hbox)

	btn_crimp_a = Button.new()
	btn_crimp_a.text = "TEKAN TANG CRIMP UJUNG A"
	btn_crimp_a.custom_minimum_size = Vector2(240, 50)
	btn_crimp_a.pressed.connect(func(): _crimp_side("A"))
	action_hbox.add_child(btn_crimp_a)

	btn_crimp_b = Button.new()
	btn_crimp_b.text = "TEKAN TANG CRIMP UJUNG B"
	btn_crimp_b.custom_minimum_size = Vector2(240, 50)
	btn_crimp_b.pressed.connect(func(): _crimp_side("B"))
	action_hbox.add_child(btn_crimp_b)

	btn_crimp_both = Button.new()
	btn_crimp_both.text = "CRIMP KEDUA UJUNG SEKALIGUS"
	btn_crimp_both.custom_minimum_size = Vector2(270, 50)
	btn_crimp_both.pressed.connect(_crimp_both_sides)
	action_hbox.add_child(btn_crimp_both)

	var right_box = Panel.new()
	right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_box.size_flags_stretch_ratio = 0.95
	var rb_style = StyleBoxFlat.new()
	rb_style.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	rb_style.set_corner_radius_all(10)
	right_box.add_theme_stylebox_override("panel", rb_style)
	hbox.add_child(right_box)

	var rb_vbox = VBoxContainer.new()
	rb_vbox.anchors_preset = Control.PRESET_FULL_RECT
	rb_vbox.offset_left = 24
	rb_vbox.offset_top = 24
	rb_vbox.offset_right = -24
	rb_vbox.offset_bottom = -24
	rb_vbox.add_theme_constant_override("separation", 20)
	right_box.add_child(rb_vbox)

	var st_title = Label.new()
	st_title.text = "STATUS KUNCI KONEKTOR RJ-45"
	st_title.add_theme_font_size_override("font_size", 18)
	st_title.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	rb_vbox.add_child(st_title)

	crimp_card_a = Panel.new()
	crimp_card_a.custom_minimum_size = Vector2(0, 160)
	rb_vbox.add_child(crimp_card_a)
	var cca_vbox = VBoxContainer.new()
	cca_vbox.anchors_preset = Control.PRESET_FULL_RECT
	cca_vbox.offset_left = 16
	cca_vbox.offset_top = 16
	cca_vbox.offset_right = -16
	cca_vbox.offset_bottom = -16
	crimp_card_a.add_child(cca_vbox)

	var lbl_ca_h = Label.new()
	lbl_ca_h.text = "KONEKTOR RJ-45: UJUNG A (SIDE A)"
	lbl_ca_h.add_theme_font_size_override("font_size", 15)
	lbl_ca_h.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	cca_vbox.add_child(lbl_ca_h)

	lbl_crimp_status_a = Label.new()
	lbl_crimp_status_a.text = "Status: BELUM DICRIMP (Kawat kendor)"
	lbl_crimp_status_a.add_theme_font_size_override("font_size", 14)
	cca_vbox.add_child(lbl_crimp_status_a)

	crimp_card_b = Panel.new()
	crimp_card_b.custom_minimum_size = Vector2(0, 160)
	rb_vbox.add_child(crimp_card_b)
	var ccb_vbox = VBoxContainer.new()
	ccb_vbox.anchors_preset = Control.PRESET_FULL_RECT
	ccb_vbox.offset_left = 16
	ccb_vbox.offset_top = 16
	ccb_vbox.offset_right = -16
	ccb_vbox.offset_bottom = -16
	crimp_card_b.add_child(ccb_vbox)

	var lbl_cb_h = Label.new()
	lbl_cb_h.text = "KONEKTOR RJ-45: UJUNG B (SIDE B)"
	lbl_cb_h.add_theme_font_size_override("font_size", 15)
	lbl_cb_h.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	ccb_vbox.add_child(lbl_cb_h)

	lbl_crimp_status_b = Label.new()
	lbl_crimp_status_b.text = "Status: BELUM DICRIMP (Kawat kendor)"
	lbl_crimp_status_b.add_theme_font_size_override("font_size", 14)
	ccb_vbox.add_child(lbl_crimp_status_b)

	var btn_goto_tester = Button.new()
	btn_goto_tester.text = "LANJUT KE PENGUJIAN LAN TESTER >>"
	btn_goto_tester.custom_minimum_size = Vector2(0, 52)
	btn_goto_tester.pressed.connect(func(): _on_step_button_clicked(3))
	rb_vbox.add_child(btn_goto_tester)

	return root

# ------------------------------------------------------------------------------
# STEP 3: LAN TESTER (8-LED SEQUENCER)
# ------------------------------------------------------------------------------
func _build_step3_tester(parent: Control) -> Control:
	var root = Control.new()
	root.name = "Step3Tester"
	root.anchors_preset = Control.PRESET_FULL_RECT
	parent.add_child(root)

	var hbox = HBoxContainer.new()
	hbox.anchors_preset = Control.PRESET_FULL_RECT
	hbox.add_theme_constant_override("separation", 24)
	root.add_child(hbox)

	var left_box = Panel.new()
	left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_box.size_flags_stretch_ratio = 1.15
	var lb_style = StyleBoxFlat.new()
	lb_style.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	lb_style.set_corner_radius_all(10)
	left_box.add_theme_stylebox_override("panel", lb_style)
	hbox.add_child(left_box)

	var lb_vbox = VBoxContainer.new()
	lb_vbox.anchors_preset = Control.PRESET_FULL_RECT
	lb_vbox.offset_left = 24
	lb_vbox.offset_top = 20
	lb_vbox.offset_right = -24
	lb_vbox.offset_bottom = -20
	lb_vbox.add_theme_constant_override("separation", 16)
	left_box.add_child(lb_vbox)

	var t_title = Label.new()
	t_title.text = "NETWORK CABLE TESTER (8-PIN CONTINUITY & SEQUENCER)"
	t_title.add_theme_font_size_override("font_size", 18)
	t_title.add_theme_color_override("font_color", Color(0.3, 0.9, 1.0))
	lb_vbox.add_child(t_title)

	var t_ctrl_hbox = HBoxContainer.new()
	t_ctrl_hbox.add_theme_constant_override("separation", 12)
	lb_vbox.add_child(t_ctrl_hbox)

	btn_plug_tester = Button.new()
	btn_plug_tester.text = "COLOKKAN KABEL KE TESTER"
	btn_plug_tester.custom_minimum_size = Vector2(230, 44)
	btn_plug_tester.pressed.connect(_toggle_plug_tester)
	t_ctrl_hbox.add_child(btn_plug_tester)

	btn_start_tester = Button.new()
	btn_start_tester.text = "MULAI SEQUENCER (1-8)"
	btn_start_tester.custom_minimum_size = Vector2(210, 44)
	btn_start_tester.pressed.connect(_start_tester_sequencer)
	t_ctrl_hbox.add_child(btn_start_tester)

	btn_stop_tester = Button.new()
	btn_stop_tester.text = "HENTIKAN"
	btn_stop_tester.custom_minimum_size = Vector2(110, 44)
	btn_stop_tester.pressed.connect(_stop_tester_sequencer)
	t_ctrl_hbox.add_child(btn_stop_tester)

	var led_display_box = Panel.new()
	led_display_box.custom_minimum_size = Vector2(0, 360)
	var ldb_style = StyleBoxFlat.new()
	ldb_style.bg_color = Color(0.04, 0.07, 0.12, 0.95)
	ldb_style.set_corner_radius_all(8)
	ldb_style.border_color = Color(0.2, 0.4, 0.7)
	ldb_style.border_width_left = 1
	ldb_style.border_width_top = 1
	ldb_style.border_width_right = 1
	ldb_style.border_width_bottom = 1
	led_display_box.add_theme_stylebox_override("panel", ldb_style)
	lb_vbox.add_child(led_display_box)

	var ldb_hbox = HBoxContainer.new()
	ldb_hbox.anchors_preset = Control.PRESET_FULL_RECT
	ldb_hbox.offset_left = 20
	ldb_hbox.offset_top = 16
	ldb_hbox.offset_right = -20
	ldb_hbox.offset_bottom = -16
	ldb_hbox.add_theme_constant_override("separation", 30)
	led_display_box.add_child(ldb_hbox)

	var master_box = VBoxContainer.new()
	master_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	master_box.add_theme_constant_override("separation", 8)
	ldb_hbox.add_child(master_box)

	var m_head = Label.new()
	m_head.text = "MASTER UNIT (TX - UJUNG A)"
	m_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_head.add_theme_font_size_override("font_size", 14)
	m_head.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	master_box.add_child(m_head)

	master_leds.clear()
	master_labels.clear()
	for i in range(8):
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		master_box.add_child(row)

		var led = ColorRect.new()
		led.custom_minimum_size = Vector2(28, 28)
		led.color = Color(0.15, 0.18, 0.22)
		row.add_child(led)
		master_leds.append(led)

		var lbl = Label.new()
		lbl.text = "PIN %d: -" % [i + 1]
		lbl.add_theme_font_size_override("font_size", 13)
		row.add_child(lbl)
		master_labels.append(lbl)

	var remote_box = VBoxContainer.new()
	remote_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	remote_box.add_theme_constant_override("separation", 8)
	ldb_hbox.add_child(remote_box)

	var r_head = Label.new()
	r_head.text = "REMOTE UNIT (RX - UJUNG B)"
	r_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_head.add_theme_font_size_override("font_size", 14)
	r_head.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	remote_box.add_child(r_head)

	remote_leds.clear()
	remote_labels.clear()
	for i in range(8):
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		remote_box.add_child(row)

		var led = ColorRect.new()
		led.custom_minimum_size = Vector2(28, 28)
		led.color = Color(0.15, 0.18, 0.22)
		row.add_child(led)
		remote_leds.append(led)

		var lbl = Label.new()
		lbl.text = "PIN %d: -" % [i + 1]
		lbl.add_theme_font_size_override("font_size", 13)
		row.add_child(lbl)
		remote_labels.append(lbl)

	var right_box = Panel.new()
	right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_box.size_flags_stretch_ratio = 0.85
	var rb_style = StyleBoxFlat.new()
	rb_style.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	rb_style.set_corner_radius_all(10)
	right_box.add_theme_stylebox_override("panel", rb_style)
	hbox.add_child(right_box)

	var rb_vbox = VBoxContainer.new()
	rb_vbox.anchors_preset = Control.PRESET_FULL_RECT
	rb_vbox.offset_left = 20
	rb_vbox.offset_top = 20
	rb_vbox.offset_right = -20
	rb_vbox.offset_bottom = -20
	rb_vbox.add_theme_constant_override("separation", 14)
	right_box.add_child(rb_vbox)

	var r_title = Label.new()
	r_title.text = "LOG DIAGNOSTIK KONTINUITAS KABEL"
	r_title.add_theme_font_size_override("font_size", 16)
	r_title.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	rb_vbox.add_child(r_title)

	lbl_tester_result = Label.new()
	lbl_tester_result.text = "Status: Kabel belum dicolokkan ke tester."
	lbl_tester_result.add_theme_font_size_override("font_size", 14)
	lbl_tester_result.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	rb_vbox.add_child(lbl_tester_result)

	log_tester_text = RichTextLabel.new()
	log_tester_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_tester_text.bbcode_enabled = true
	log_tester_text.text = "[color=#88aacc]Petunjuk Tester:[/color]\n1. Colokkan kabel ke port Master & Remote.\n2. Klik 'MULAI SEQUENCER (1-8)' untuk menguji setiap jalur kawat.\n3. Periksa apakah pola LED berurutan lurus (Straight) atau bersilang (Crossover)."
	rb_vbox.add_child(log_tester_text)

	var btn_goto_ping = Button.new()
	btn_goto_ping.text = "LANJUT KE PING DUA DEVICE >>"
	btn_goto_ping.custom_minimum_size = Vector2(0, 52)
	btn_goto_ping.pressed.connect(func(): _on_step_button_clicked(4))
	rb_vbox.add_child(btn_goto_ping)

	return root

# ------------------------------------------------------------------------------
# STEP 4: DUAL-DEVICE PING TEST
# ------------------------------------------------------------------------------
func _build_step4_ping(parent: Control) -> Control:
	var root = Control.new()
	root.name = "Step4Ping"
	root.anchors_preset = Control.PRESET_FULL_RECT
	parent.add_child(root)

	var hbox = HBoxContainer.new()
	hbox.anchors_preset = Control.PRESET_FULL_RECT
	hbox.add_theme_constant_override("separation", 24)
	root.add_child(hbox)

	var left_box = Panel.new()
	left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_box.size_flags_stretch_ratio = 1.2
	var lb_style = StyleBoxFlat.new()
	lb_style.bg_color = Color(0.04, 0.06, 0.09, 0.98)
	lb_style.border_color = Color(0.1, 0.8, 0.4, 0.7)
	lb_style.border_width_left = 2
	lb_style.border_width_top = 2
	lb_style.border_width_right = 2
	lb_style.border_width_bottom = 2
	lb_style.set_corner_radius_all(8)
	left_box.add_theme_stylebox_override("panel", lb_style)
	hbox.add_child(left_box)

	var term_vbox = VBoxContainer.new()
	term_vbox.anchors_preset = Control.PRESET_FULL_RECT
	term_vbox.offset_left = 20
	term_vbox.offset_top = 18
	term_vbox.offset_right = -20
	term_vbox.offset_bottom = -18
	term_vbox.add_theme_constant_override("separation", 14)
	left_box.add_child(term_vbox)

	var term_header = Label.new()
	term_header.text = "TERMINAL JARINGAN NOC (STATION 192.168.1.10/24)"
	term_header.add_theme_font_size_override("font_size", 16)
	term_header.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	term_vbox.add_child(term_header)

	terminal_text = RichTextLabel.new()
	terminal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	terminal_text.bbcode_enabled = true
	var mono_font = load("res://assets/fonts/ShareTechMono-Regular.ttf")
	if mono_font:
		terminal_text.add_theme_font_override("normal_font", mono_font)
	terminal_text.text = "[color=#00ff66]teknisi@noc-station:~$ [/color]ip addr show eth0\n[color=#88ccaa]eth0: <BROADCAST,MULTICAST,UP> mtu 1500 inet 192.168.1.10/24[/color]\n[color=#00ff66]teknisi@noc-station:~$ [/color]Kabel UTP terpasang di interface eth0.\n[color=#aaaaaa]Pilih target ping pada panel kanan lalu tekan 'JALANKAN PING ICMP'.[/color]"
	term_vbox.add_child(terminal_text)

	var term_btn_hbox = HBoxContainer.new()
	term_btn_hbox.add_theme_constant_override("separation", 14)
	term_vbox.add_child(term_btn_hbox)

	btn_run_ping = Button.new()
	btn_run_ping.text = "JALANKAN PING ICMP (4 PACKETS)"
	btn_run_ping.custom_minimum_size = Vector2(280, 48)
	btn_run_ping.pressed.connect(_start_ping_test)
	term_btn_hbox.add_child(btn_run_ping)

	btn_claim_reward = Button.new()
	btn_claim_reward.text = "KLAIM REWARD SELESAI TUGAS"
	btn_claim_reward.custom_minimum_size = Vector2(260, 48)
	btn_claim_reward.disabled = true
	btn_claim_reward.pressed.connect(_on_claim_reward_pressed)
	term_btn_hbox.add_child(btn_claim_reward)

	var right_box = Panel.new()
	right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_box.size_flags_stretch_ratio = 0.8
	var rb_style = StyleBoxFlat.new()
	rb_style.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	rb_style.set_corner_radius_all(10)
	right_box.add_theme_stylebox_override("panel", rb_style)
	hbox.add_child(right_box)

	var topo_vbox = VBoxContainer.new()
	topo_vbox.anchors_preset = Control.PRESET_FULL_RECT
	topo_vbox.offset_left = 20
	topo_vbox.offset_top = 20
	topo_vbox.offset_right = -20
	topo_vbox.offset_bottom = -20
	topo_vbox.add_theme_constant_override("separation", 16)
	right_box.add_child(topo_vbox)

	var topo_title = Label.new()
	topo_title.text = "TOPOLOGI HUBUNGAN KABEL"
	topo_title.add_theme_font_size_override("font_size", 18)
	topo_title.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	topo_vbox.add_child(topo_title)

	var scn_lbl = Label.new()
	scn_lbl.text = "PILIH SKENARIO PENGUJIAN:"
	scn_lbl.add_theme_font_size_override("font_size", 14)
	topo_vbox.add_child(scn_lbl)

	btn_scenario_pc_to_pc = Button.new()
	btn_scenario_pc_to_pc.text = "SKENARIO 1: PC-01 <---> PC-02\n(Direct Peer-to-Peer 192.168.1.20)"
	btn_scenario_pc_to_pc.custom_minimum_size = Vector2(0, 60)
	btn_scenario_pc_to_pc.pressed.connect(func(): _select_ping_scenario("pc_to_pc"))
	topo_vbox.add_child(btn_scenario_pc_to_pc)

	btn_scenario_pc_to_switch = Button.new()
	btn_scenario_pc_to_switch.text = "SKENARIO 2: PC-01 <---> SWITCH CORE\n(Host-to-Switch 192.168.1.1)"
	btn_scenario_pc_to_switch.custom_minimum_size = Vector2(0, 60)
	btn_scenario_pc_to_switch.pressed.connect(func(): _select_ping_scenario("pc_to_switch"))
	topo_vbox.add_child(btn_scenario_pc_to_switch)

	lbl_topology_desc = Label.new()
	lbl_topology_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_topology_desc.text = "Skenario 1 Aktif: Menghubungkan dua PC secara langsung. Membutuhkan kabel tipe CROSSOVER (T568A ke T568B) agar pin Transmit (TX) bertemu pin Receive (RX)."
	lbl_topology_desc.add_theme_font_size_override("font_size", 13)
	lbl_topology_desc.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	topo_vbox.add_child(lbl_topology_desc)

	lbl_ping_summary = Label.new()
	lbl_ping_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_ping_summary.text = "Status Verifikasi: Belum diuji."
	lbl_ping_summary.add_theme_font_size_override("font_size", 14)
	lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	topo_vbox.add_child(lbl_ping_summary)

	return root

# ------------------------------------------------------------------------------
# GUIDE MODAL (T568A vs T568B & CROSSOVER)
# ------------------------------------------------------------------------------
func _build_guide_modal() -> void:
	guide_modal = Panel.new()
	guide_modal.visible = false
	guide_modal.anchors_preset = Control.PRESET_FULL_RECT
	guide_modal.offset_left = 180
	guide_modal.offset_top = 100
	guide_modal.offset_right = -180
	guide_modal.offset_bottom = -100
	
	var gm_style = StyleBoxFlat.new()
	gm_style.bg_color = Color(0.06, 0.09, 0.15, 0.98)
	gm_style.border_color = Color(0.0, 0.8, 0.9)
	gm_style.border_width_left = 2
	gm_style.border_width_top = 2
	gm_style.border_width_right = 2
	gm_style.border_width_bottom = 2
	gm_style.set_corner_radius_all(12)
	guide_modal.add_theme_stylebox_override("panel", gm_style)
	add_child(guide_modal)

	var vbox = VBoxContainer.new()
	vbox.anchors_preset = Control.PRESET_FULL_RECT
	vbox.offset_left = 30
	vbox.offset_top = 24
	vbox.offset_right = -30
	vbox.offset_bottom = -24
	vbox.add_theme_constant_override("separation", 16)
	guide_modal.add_child(vbox)

	var g_title = Label.new()
	g_title.text = "PANDUAN STANDAR WIRING TIA/EIA-568 & PENGUJIAN JARINGAN"
	g_title.add_theme_font_size_override("font_size", 20)
	g_title.add_theme_color_override("font_color", Color(0.2, 0.95, 1.0))
	vbox.add_child(g_title)

	var text = RichTextLabel.new()
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text.bbcode_enabled = true
	text.text = """[color=#88ffff][b]1. STANDAR TIA/EIA-568A (T568A)[/b][/color]
Pin 1: Putih-Hijau | Pin 2: Hijau | Pin 3: Putih-Orange | Pin 4: Biru
Pin 5: Putih-Biru  | Pin 6: Orange | Pin 7: Putih-Cokelat | Pin 8: Cokelat

[color=#ffaa55][b]2. STANDAR TIA/EIA-568B (T568B - Standar Komersial Utama)[/b][/color]
Pin 1: Putih-Orange | Pin 2: Orange | Pin 3: Putih-Hijau | Pin 4: Biru
Pin 5: Putih-Biru   | Pin 6: Hijau  | Pin 7: Putih-Cokelat | Pin 8: Cokelat

[color=#66ff88][b]3. KAPAN MENGGUNAKAN STRAIGHT-THROUGH VS CROSSOVER?[/b][/color]
• [b]Straight-Through (B ke B atau A ke A):[/b] Menghubungkan perangkat BERBEDA (PC ke Switch, Switch ke Router, dsb).
• [b]Crossover (A ke B atau B ke A):[/b] Menghubungkan perangkat SEJENIS secara langsung (PC ke PC, Switch ke Switch tanpa Auto-MDIX). Pada kabel crossover, Pin 1 bertukar dengan Pin 3, dan Pin 2 bertukar dengan Pin 6!

[color=#ffff77][b]4. POLA LED PADA LAN TESTER UNTUK CROSSOVER:[/b][/color]
Master Pin 1 menyala -> Remote Pin 3 menyala
Master Pin 2 menyala -> Remote Pin 6 menyala
Master Pin 3 menyala -> Remote Pin 1 menyala
Master Pin 6 menyala -> Remote Pin 2 menyala
Pin 4, 5, 7, 8 menyala sinkron lurus.
"""
	vbox.add_child(text)

	var btn_close = Button.new()
	btn_close.text = "TUTUP PANDUAN"
	btn_close.custom_minimum_size = Vector2(180, 46)
	btn_close.pressed.connect(_toggle_guide_modal)
	vbox.add_child(btn_close)

func _toggle_guide_modal() -> void:
	guide_modal.visible = !guide_modal.visible
	if guide_modal.visible:
		guide_modal.move_to_front()

# ==============================================================================
# STEP NAVIGATION CONTROLLER
# ==============================================================================
func _on_step_button_clicked(step: int) -> void:
	current_step = step
	_update_step_view()
	_play_sfx("ui_hover")

func _update_step_view() -> void:
	for i in range(step_containers.size()):
		step_containers[i].visible = (i + 1 == current_step)
	for i in range(step_buttons.size()):
		if i + 1 == current_step:
			step_buttons[i].add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		else:
			step_buttons[i].remove_theme_color_override("font_color")
	
	if current_step == 1:
		_refresh_wire_slots()
		_update_pinout_analysis()
	elif current_step == 2:
		_update_crimp_ui()
	elif current_step == 3:
		_update_tester_ui()
	elif current_step == 4:
		_update_ping_ui()

# ==============================================================================
# STEP 1 LOGIC: WIRING & PINOUT
# ==============================================================================
func _select_side(side: String) -> void:
	current_side = side
	if current_side == "A":
		btn_side_a.add_theme_color_override("font_color", Color(0.2, 0.95, 1.0))
		btn_side_b.remove_theme_color_override("font_color")
		for i in range(8):
			current_slots[i] = slots_a[i]
	else:
		btn_side_b.add_theme_color_override("font_color", Color(0.2, 0.95, 1.0))
		btn_side_a.remove_theme_color_override("font_color")
		for i in range(8):
			current_slots[i] = slots_b[i]
	_refresh_wire_slots()
	_update_pinout_analysis()
	_play_sfx("ui_hover")

func _on_strip_jacket_pressed() -> void:
	is_stripped = true
	btn_strip_wire.text = "KABEL TELAH DIKUPAS [OK]"
	btn_strip_wire.disabled = true
	_play_sfx("strip")

func _on_flush_cut_pressed() -> void:
	_play_sfx("cut_flush")

func _on_palette_wire_selected(wire_key: String) -> void:
	selected_palette_wire = wire_key
	for k in palette_buttons.keys():
		var btn = palette_buttons[k]
		if k == selected_palette_wire:
			btn.add_theme_color_override("font_color", Color(1.0, 1.0, 0.2))
		else:
			btn.remove_theme_color_override("font_color")
	_play_sfx("ui_hover")

func _on_slot_clicked(slot_idx: int) -> void:
	var slots = slots_a if current_side == "A" else slots_b
	if (current_side == "A" and is_crimped_a) or (current_side == "B" and is_crimped_b):
		return

	if selected_palette_wire != "":
		slots[slot_idx] = selected_palette_wire
		current_slots[slot_idx] = selected_palette_wire
		_play_sfx("straighten")
	else:
		slots[slot_idx] = ""
		current_slots[slot_idx] = ""
		_play_sfx("snip")
			
	_refresh_wire_slots()
	_update_pinout_analysis()

func _refresh_wire_slots() -> void:
	if slot_buttons.is_empty():
		return
	var slots = slots_a if current_side == "A" else slots_b
	for i in range(8):
		var w_key = slots[i]
		var btn = slot_buttons[i]
		if w_key != "" and WIRE_INFO.has(w_key):
			var info = WIRE_INFO[w_key]
			btn.text = "PIN %d\n%s" % [i + 1, info["name"]]
			var s = StyleBoxFlat.new()
			s.bg_color = info["color"]
			s.border_color = Color.WHITE if info["stripe"] else Color.BLACK
			s.border_width_left = 3
			s.border_width_right = 3
			s.border_width_top = 3
			s.border_width_bottom = 3
			s.set_corner_radius_all(6)
			btn.add_theme_stylebox_override("normal", s)
			btn.add_theme_color_override("font_color", Color.BLACK if info["stripe"] or info["color"].get_luminance() > 0.5 else Color.WHITE)
		else:
			btn.text = "PIN %d\n[KOSONG]" % [i + 1]
			var s = StyleBoxFlat.new()
			s.bg_color = Color(0.12, 0.16, 0.22)
			s.border_color = Color(0.25, 0.35, 0.45)
			s.border_width_left = 1
			s.border_width_right = 1
			s.border_width_top = 1
			s.border_width_bottom = 1
			s.set_corner_radius_all(6)
			btn.add_theme_stylebox_override("normal", s)
			btn.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))

func _apply_preset_to_current_side(preset_type: String) -> void:
	var target_slots = slots_a if current_side == "A" else slots_b
	var preset = T568A_PINOUT if preset_type == "A" else T568B_PINOUT
	for i in range(8):
		target_slots[i] = preset[i]
		current_slots[i] = preset[i]
	is_stripped = true
	_refresh_wire_slots()
	_update_pinout_analysis()
	_play_sfx("straighten")

func _auto_wire_crossover() -> void:
	is_stripped = true
	for i in range(8):
		slots_a[i] = T568A_PINOUT[i]
		slots_b[i] = T568B_PINOUT[i]
		if current_side == "A":
			current_slots[i] = slots_a[i]
		else:
			current_slots[i] = slots_b[i]
	_refresh_wire_slots()
	_update_pinout_analysis()
	_play_sfx("straighten")

func _auto_wire_straight() -> void:
	is_stripped = true
	for i in range(8):
		slots_a[i] = T568B_PINOUT[i]
		slots_b[i] = T568B_PINOUT[i]
		if current_side == "A":
			current_slots[i] = slots_a[i]
		else:
			current_slots[i] = slots_b[i]
	_refresh_wire_slots()
	_update_pinout_analysis()
	_play_sfx("straighten")

func _reset_current_side() -> void:
	var target_slots = slots_a if current_side == "A" else slots_b
	for i in range(8):
		target_slots[i] = ""
		current_slots[i] = ""
	_refresh_wire_slots()
	_update_pinout_analysis()
	_play_sfx("snip")

func _get_side_standard(slots: Array) -> String:
	for s in slots:
		if s == "":
			return "BELUM LENGKAP"
	var is_a = true
	var is_b = true
	for i in range(8):
		if slots[i] != T568A_PINOUT[i]:
			is_a = false
		if slots[i] != T568B_PINOUT[i]:
			is_b = false
	if is_a:
		return "STANDAR T568A"
	if is_b:
		return "STANDAR T568B"
	return "SUSUNAN KHUSUS / CACAT"

func _get_cable_type() -> String:
	var std_a = _get_side_standard(slots_a)
	var std_b = _get_side_standard(slots_b)
	if std_a == "BELUM LENGKAP" or std_b == "BELUM LENGKAP":
		return "BELUM LENGKAP"
	if (std_a == "STANDAR T568A" and std_b == "STANDAR T568B") or (std_a == "STANDAR T568B" and std_b == "STANDAR T568A"):
		return "CROSSOVER"
	if (std_a == "STANDAR T568B" and std_b == "STANDAR T568B") or (std_a == "STANDAR T568A" and std_b == "STANDAR T568A"):
		return "STRAIGHT"
	return "MISWIRE"

func _update_pinout_analysis() -> void:
	if not lbl_pinout_status_a or not lbl_pinout_status_b or not lbl_cable_summary:
		return
	var std_a = _get_side_standard(slots_a)
	var std_b = _get_side_standard(slots_b)
	var c_type = _get_cable_type()
	
	lbl_pinout_status_a.text = "Status Ujung A: " + std_a
	lbl_pinout_status_b.text = "Status Ujung B: " + std_b
	
	if c_type == "CROSSOVER":
		lbl_cable_summary.text = "Tipe Kabel Terbaca: KABEL CROSSOVER VALID (TIA-568A ke TIA-568B)\nFungsi: Menghubungkan langsung 2 komputer/device sejenis (Peer-to-Peer)."
		lbl_cable_summary.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	elif c_type == "STRAIGHT":
		lbl_cable_summary.text = "Tipe Kabel Terbaca: KABEL STRAIGHT-THROUGH VALID\nFungsi: Menghubungkan komputer ke Switch/Router/Hub."
		lbl_cable_summary.add_theme_color_override("font_color", Color(0.2, 0.9, 1.0))
	elif c_type == "MISWIRE":
		lbl_cable_summary.text = "Tipe Kabel Terbaca: MISWIRE / SUSUNAN CACAT (Sinyal akan putus atau bentrok TX/RX)."
		lbl_cable_summary.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
	else:
		lbl_cable_summary.text = "Tipe Kabel Terbaca: BELUM LENGKAP (Pastikan 8 pin terisi kawat pada Ujung A & B)."
		lbl_cable_summary.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))

# ==============================================================================
# STEP 2 LOGIC: CRIMPING TOOL
# ==============================================================================
func _crimp_side(side: String) -> void:
	var slots = slots_a if side == "A" else slots_b
	for s in slots:
		if s == "":
			_play_sfx("tester_fail")
			return
	
	if crimp_tool_rect:
		var tw = create_tween()
		tw.tween_property(crimp_tool_rect, "scale", Vector2(0.92, 0.92), 0.12).set_trans(Tween.TRANS_SINE)
		tw.tween_property(crimp_tool_rect, "scale", Vector2(1.0, 1.0), 0.16).set_trans(Tween.TRANS_BACK)

	if side == "A":
		is_crimped_a = true
	else:
		is_crimped_b = true

	if is_crimped_a and is_crimped_b:
		is_crimped = true
		crimp_completed.emit(true)

	_play_sfx("crimp")
	_update_crimp_ui()

func _crimp_both_sides() -> void:
	is_crimped_a = true
	is_crimped_b = true
	is_crimped = true
	crimp_completed.emit(true)
	_play_sfx("crimp")
	_update_crimp_ui()

func _update_crimp_ui() -> void:
	if lbl_crimp_status_a == null or lbl_crimp_status_b == null:
		return
	if is_crimped_a:
		lbl_crimp_status_a.text = "Status: TERKUNCI PERMANEN (Pin 8P8C Emas Menancap Kuat) [OK]"
		lbl_crimp_status_a.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		btn_crimp_a.disabled = true
	else:
		lbl_crimp_status_a.text = "Status: BELUM DICRIMP (Kawat kendor, sinyal tidak akan tembus)"
		lbl_crimp_status_a.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_crimp_a.disabled = false

	if is_crimped_b:
		lbl_crimp_status_b.text = "Status: TERKUNCI PERMANEN (Pin 8P8C Emas Menancap Kuat) [OK]"
		lbl_crimp_status_b.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		btn_crimp_b.disabled = true
	else:
		lbl_crimp_status_b.text = "Status: BELUM DICRIMP (Kawat kendor, sinyal tidak akan tembus)"
		lbl_crimp_status_b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_crimp_b.disabled = false

# ==============================================================================
# STEP 3 LOGIC: LAN TESTER (8-LED SEQUENCER)
# ==============================================================================
func _toggle_plug_tester() -> void:
	is_plugged_tester = !is_plugged_tester
	if is_plugged_tester:
		btn_plug_tester.text = "CABUT KABEL DARI TESTER"
		lbl_tester_result.text = "Status: Kedua ujung kabel terpasang di port RJ-45 Tester."
		_play_sfx("plug_click")
	else:
		btn_plug_tester.text = "COLOKKAN KABEL KE TESTER"
		lbl_tester_result.text = "Status: Kabel dicabut dari tester."
		_stop_tester_sequencer()
	_update_tester_ui()

func _start_tester_sequencer() -> void:
	if not is_plugged_tester:
		lbl_tester_result.text = "Peringatan: Colokkan kabel ke tester terlebih dahulu!"
		_play_sfx("tester_fail")
		return
	tester_running = true
	tester_pin_step = 0
	tester_timer = 0.0
	tester_history.clear()
	lbl_tester_result.text = "Pengujian sequencer 8-LED sedang berjalan..."
	btn_start_tester.disabled = true

func _stop_tester_sequencer() -> void:
	tester_running = false
	if btn_start_tester:
		btn_start_tester.disabled = false
	for i in range(8):
		if i < master_leds.size():
			master_leds[i].color = Color(0.15, 0.18, 0.22)
		if i < remote_leds.size():
			remote_leds[i].color = Color(0.15, 0.18, 0.22)

func _process_tester_sequencer(delta: float) -> void:
	tester_timer += delta
	if tester_timer >= tester_step_delay:
		tester_timer = 0.0
		_execute_tester_step(tester_pin_step)
		tester_pin_step += 1
		if tester_pin_step >= 8:
			_finish_tester_cycle()

func _execute_tester_step(pin_idx: int) -> void:
	for i in range(8):
		master_leds[i].color = Color(0.15, 0.18, 0.22)
		remote_leds[i].color = Color(0.15, 0.18, 0.22)

	master_leds[pin_idx].color = Color(0.2, 1.0, 0.4)
	var wire_a = slots_a[pin_idx]
	master_labels[pin_idx].text = "PIN %d: %s" % [pin_idx + 1, WIRE_INFO[wire_a]["name"] if WIRE_INFO.has(wire_a) else "KOSONG"]

	if not (is_crimped_a and is_crimped_b):
		_play_sfx("tester_fail")
		return

	var remote_idx = -1
	if wire_a != "":
		for j in range(8):
			if slots_b[j] == wire_a:
				remote_idx = j
				break

	if remote_idx != -1:
		remote_leds[remote_idx].color = Color(0.2, 1.0, 0.4)
		remote_labels[remote_idx].text = "PIN %d: %s" % [remote_idx + 1, WIRE_INFO[wire_a]["name"] if WIRE_INFO.has(wire_a) else ""]
		tester_history.append({"master": pin_idx + 1, "remote": remote_idx + 1})
		_play_sfx("tester_pass")
	else:
		_play_sfx("tester_fail")

func _finish_tester_cycle() -> void:
	tester_running = false
	btn_start_tester.disabled = false
	var c_type = _get_cable_type()
	
	if not (is_crimped_a and is_crimped_b):
		lbl_tester_result.text = "GAGAL QC: Sinyal tidak mengalir karena konektor belum dicrimp!"
		lbl_tester_result.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		log_tester_text.text = "[color=#ff5555]Hasil Pengujian: FAIL[/color]\nPin emas 8P8C belum ditekan oleh tang crimping."
		return

	if c_type == "CROSSOVER":
		lbl_tester_result.text = "LULUS QC: KABEL CROSSOVER SEMPURNA (1->3, 2->6, 3->1, 6->2)"
		lbl_tester_result.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		log_tester_text.text = """[color=#55ff88]HASIL ANALISIS TESTER: 100% LULUS QC[/color]
Tipe: [b]Kabel Crossover (T568A ke T568B)[/b]
• Master Pin 1 (Putih-Hijau) -> Remote Pin 3
• Master Pin 2 (Hijau)       -> Remote Pin 6
• Master Pin 3 (Putih-Orange)-> Remote Pin 1
• Master Pin 6 (Orange)      -> Remote Pin 2
• Pin 4, 5, 7, 8 terhubung lurus.
[color=#aaffaa]Kabel siap digunakan untuk menghubungkan dua komputer secara langsung tanpa switch![/color]"""
	elif c_type == "STRAIGHT":
		lbl_tester_result.text = "LULUS QC: KABEL STRAIGHT-THROUGH SEMPURNA (Pin 1 s/d 8 Sinkron Lurus)"
		lbl_tester_result.add_theme_color_override("font_color", Color(0.2, 0.9, 1.0))
		log_tester_text.text = """[color=#55ddff]HASIL ANALISIS TESTER: 100% LULUS QC[/color]
Tipe: [b]Kabel Straight-Through[/b]
Seluruh pin 1 sampai 8 menyala berurutan 1:1.
Kabel siap digunakan menghubungkan PC ke Switch atau Router."""
	else:
		lbl_tester_result.text = "GAGAL QC: Urutan kawat bersilang tidak sesuai standar (Miswire)!"
		lbl_tester_result.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
		log_tester_text.text = "[color=#ff5555]Hasil Pengujian: GAGAL[/color]\nTerdapat pin yang tertukar di luar standar T568A maupun T568B."

func _update_tester_ui() -> void:
	pass

# ==============================================================================
# STEP 4 LOGIC: DUAL-DEVICE PING TEST
# ==============================================================================
func _select_ping_scenario(scn: String) -> void:
	ping_scenario = scn
	if scn == "pc_to_pc":
		btn_scenario_pc_to_pc.add_theme_color_override("font_color", Color(0.2, 0.95, 1.0))
		btn_scenario_pc_to_switch.remove_theme_color_override("font_color")
		lbl_topology_desc.text = "Skenario 1 Aktif: Menghubungkan PC-01 ke PC-02 langsung (192.168.1.20). Membutuhkan kabel tipe CROSSOVER (T568A ke T568B) agar pin Transmit bertemu Receive."
	else:
		btn_scenario_pc_to_switch.add_theme_color_override("font_color", Color(0.2, 0.95, 1.0))
		btn_scenario_pc_to_pc.remove_theme_color_override("font_color")
		lbl_topology_desc.text = "Skenario 2 Aktif: Menghubungkan PC-01 ke Switch Core NOC (192.168.1.1). Membutuhkan kabel tipe STRAIGHT-THROUGH."
	_play_sfx("ui_hover")

func _start_ping_test() -> void:
	if ping_running:
		return
	
	ping_running = true
	ping_line_step = 0
	ping_timer = 0.0
	btn_run_ping.disabled = true
	
	var c_type = _get_cable_type()
	var target_ip = "192.168.1.20" if ping_scenario == "pc_to_pc" else "192.168.1.1"
	
	ping_lines.clear()
	ping_lines.append("[color=#00ff66]teknisi@noc-station:~$ [/color]ping -c 4 " + target_ip)
	ping_lines.append("PING %s (%s) 56(84) bytes of data." % [target_ip, target_ip])
	
	var success = false
	if is_crimped_a and is_crimped_b:
		if ping_scenario == "pc_to_pc" and c_type == "CROSSOVER":
			success = true
		elif ping_scenario == "pc_to_switch" and c_type == "STRAIGHT":
			success = true
			
	if success:
		ping_lines.append("64 bytes from %s: icmp_seq=1 ttl=64 time=1.24 ms" % target_ip)
		ping_lines.append("64 bytes from %s: icmp_seq=2 ttl=64 time=0.98 ms" % target_ip)
		ping_lines.append("64 bytes from %s: icmp_seq=3 ttl=64 time=1.12 ms" % target_ip)
		ping_lines.append("64 bytes from %s: icmp_seq=4 ttl=64 time=1.05 ms" % target_ip)
		ping_lines.append("--- %s ping statistics ---" % target_ip)
		ping_lines.append("4 packets transmitted, 4 received, [color=#55ff88]0% packet loss[/color], time 3004ms")
		ping_lines.append("rtt min/avg/max/mdev = 0.980/1.097/1.240/0.095 ms")
		ping_lines.append("[color=#55ff88][OK] KONEKSI FISIK & LOGIKAL TERHUBUNG SEMPURNA![/color]")
	else:
		if not (is_crimped_a and is_crimped_b):
			ping_lines.append("From 192.168.1.10 icmp_seq=1 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("From 192.168.1.10 icmp_seq=2 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("--- %s ping statistics ---" % target_ip)
			ping_lines.append("4 packets transmitted, 0 received, [color=#ff5555]100% packet loss[/color]")
			ping_lines.append("[color=#ff5555][FAIL] Physical link down: Konektor belum dicrimp dengan tang![/color]")
		elif ping_scenario == "pc_to_pc" and c_type != "CROSSOVER":
			ping_lines.append("From 192.168.1.10 icmp_seq=1 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("From 192.168.1.10 icmp_seq=2 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("--- %s ping statistics ---" % target_ip)
			ping_lines.append("4 packets transmitted, 0 received, [color=#ff5555]100% packet loss[/color]")
			ping_lines.append("[color=#ff5555][FAIL] Bentrok Pin TX/RX: Koneksi langsung PC ke PC membutuhkan kabel CROSSOVER![/color]")
		else:
			ping_lines.append("From 192.168.1.10 icmp_seq=1 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("--- %s ping statistics ---" % target_ip)
			ping_lines.append("4 packets transmitted, 0 received, [color=#ff5555]100% packet loss[/color]")
			ping_lines.append("[color=#ff5555][FAIL] Koneksi ke switch membutuhkan kabel STRAIGHT-THROUGH![/color]")

func _process_ping_terminal(delta: float) -> void:
	ping_timer += delta
	if ping_timer >= 0.42:
		ping_timer = 0.0
		if ping_line_step < ping_lines.size():
			terminal_text.append_text(ping_lines[ping_line_step] + "\n")
			if "bytes from" in ping_lines[ping_line_step]:
				_play_sfx("ping_reply")
			ping_line_step += 1
		else:
			ping_running = false
			btn_run_ping.disabled = false
			_evaluate_ping_completion()

func _evaluate_ping_completion() -> void:
	var c_type = _get_cable_type()
	var success = (is_crimped_a and is_crimped_b and ((ping_scenario == "pc_to_pc" and c_type == "CROSSOVER") or (ping_scenario == "pc_to_switch" and c_type == "STRAIGHT")))
	if success:
		lbl_ping_summary.text = "VERIFIKASI PING BERHASIL! 0% Packet Loss."
		lbl_ping_summary.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		btn_claim_reward.disabled = false
		_play_sfx("test_pass")
	else:
		lbl_ping_summary.text = "VERIFIKASI GAGAL: 100% Packet Loss. Periksa tipe kabel & crimping."
		lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")

func _on_claim_reward_pressed() -> void:
	if is_reward_claimed:
		return
	is_reward_claimed = true
	btn_claim_reward.disabled = true
	btn_claim_reward.text = "REWARD TELAH DIAMBIL [OK]"
	
	var gs = _get_game_state()
	if gs != null:
		if not gs.active_quest.is_empty():
			gs.complete_active_quest()
		else:
			gs.add_cash(75000)
			gs.completed_quests_today += 1
			
	_play_sfx("quest_complete")
	
	lbl_ping_summary.text = "TUGAS SELESAI! Saldo teknisi bertambah. Klik '< KELUAR' untuk kembali."
	lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.9, 0.2))

func _update_ping_ui() -> void:
	pass

func _on_back_pressed() -> void:
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("change_scene"):
		sm.change_scene("res://src/scenes/gameplay/overworld_room/tech_office.tscn", "Kembali ke Kantor Divisi NOC...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/overworld_room/tech_office.tscn")
