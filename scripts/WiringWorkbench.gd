class_name WiringWorkbench
extends Control

# Master Controller: Workbench Simulasi Praktikum Meja Kerja Jaringan 5 Tahap
# Standar: TIA/EIA-568A & TIA/EIA-568B
# Alur Praktikum:
# 1. Kupas Jaket PVC & Urai Lilitan Kawat (Untwist Pairs)
# 2. Susun Urutan Pinout & Potong Rata 12mm (Flush Cut)
# 3. Sisipkan ke Modular Jack 8P8C & Crimp dengan Tang Crimping
# 4. Uji Kontinuitas 8-Pin dengan LAN Cable Tester (Master & Remote)
# 5. Interkoneksi Dual Laptop (Power On, Plug LAN, CMD Ping, SMB File Transfer & Claim Reward)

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

# Geometri arena tang potong Tahap 2 (px, ruang lokal cut_track)
const CUT_MIN_X = 96.0
const CUT_MAX_X = 790.0
const CUT_LINE_X = 790.0

# Nama berkas sprite kawat (pin 1-8 T568B) untuk chip baki Tahap 2
const WIRE_SPRITE = {
	"white_orange": "jumper_wire_1_putih_oranye.png",
	"orange": "jumper_wire_2_oranye.png",
	"white_green": "jumper_wire_3_putih_hijau.png",
	"blue": "jumper_wire_4_biru.png",
	"white_blue": "jumper_wire_5_putih_biru.png",
	"green": "jumper_wire_6_hijau.png",
	"white_brown": "jumper_wire_7_putih_coklat.png",
	"brown": "jumper_wire_8_coklat.png",
}

# Urutan acak baki drag Tahap 2 (sengaja bukan urutan pinout)
const WIRE_TRAY_ORDER = [
	"blue", "white_orange", "brown", "green", "orange", "white_blue", "white_brown", "white_green"
]

const T568B_PINOUT = [
	"white_orange", "orange", "white_green", "blue", "white_blue", "green", "white_brown", "brown"
]

# Backward-compatibility properties
var current_slots: Array[String] = ["", "", "", "", "", "", "", ""]
var is_crimped: bool = false

# State simulasi lengkap 5 Tahap
var slots_a: Array[String] = ["", "", "", "", "", "", "", ""]
var slots_b: Array[String] = ["", "", "", "", "", "", "", ""]
var current_side: String = "A" # "A" or "B"

# Step 1: Kupas & Urai Kawat
var is_stripped: bool = false
var is_untwisted: bool = false

# Step 2: Susun & Potong Rata
var is_cut_flush: bool = false

# Step 3: Sisip & Crimp Tang
var is_crimped_a: bool = false
var is_crimped_b: bool = false

# Step 4: Uji LAN Tester
var is_plugged_tester: bool = false
var tester_running: bool = false
var tester_speed_slow: bool = false
var tester_timer: float = 0.0
var tester_pin_step: int = 0
var tester_history: Array = []

# Step 5: Interkoneksi Dual Laptop & SMB File Transfer
var laptop1_power: bool = false
var laptop2_power: bool = false
var laptop1_state: String = "OFF" # "OFF", "BOOTING", "READY"
var laptop2_state: String = "OFF"
var laptop1_boot_timer: float = 0.0
var laptop2_boot_timer: float = 0.0
var lan_cable_plugged: bool = false
var auto_mdix_enabled: bool = true

var ping_scenario: String = "pc_to_pc" # "pc_to_pc" or "pc_to_switch"
var ping_running: bool = false
var ping_timer: float = 0.0
var ping_line_step: int = 0
var ping_lines: Array[String] = []

var file_transfer_running: bool = false
var file_transfer_progress: float = 0.0
var file_transfer_done: bool = false
var file_transfer_size_mb: float = 640.0
var file_transfer_speed_mbps: float = 112.5

var active_subtab_step5: int = 1 # 1: Ping CMD, 2: File Transfer, 3: Lab Report
var is_reward_claimed: bool = false

var current_step: int = 1 # 1: Kupas & Urai, 2: Susun & Potong, 3: Crimp Tang, 4: LAN Tester, 5: Interkoneksi & Transfer
var selected_palette_wire: String = ""
var lbl_pin_guide: Label

# UI References
var header_panel: Panel
var step_buttons: Array[Button] = []
var step_containers: Array[Control] = []

# Step 1 Mechanics Variables
var strip_length_mm: float = 24.0
const TOOLS_DIR := "res://assets/sprites/workbench/tools/"
const TEX_STRIP := [preload("res://assets/sprites/workbench/tools/tool_stripper_idle.png"),
	preload("res://assets/sprites/workbench/tools/tool_stripper_grip.png"),
	preload("res://assets/sprites/workbench/tools/tool_stripper_spin1.png"),
	preload("res://assets/sprites/workbench/tools/tool_stripper_spin2.png"),
	preload("res://assets/sprites/workbench/tools/tool_stripper_open.png")]
const TEX_COMB := [preload("res://assets/sprites/workbench/tools/tool_wire_comb_idle.png"),
	preload("res://assets/sprites/workbench/tools/tool_wire_comb_rake1.png"),
	preload("res://assets/sprites/workbench/tools/tool_wire_comb_rake2.png")]
var stripper_rotations: int = 0
var pair_untwist_counts: Dictionary = {
	"orange": 0,
	"green": 0,
	"blue": 0,
	"brown": 0
}
var is_straightened: bool = false
var stage1_quality_score: float = 100.0

# Step 1 Nodes
var lbl_step1_cable_status: Label
var btn_strip_wire: Button
var btn_untwist_wire: Button
var btn_step1_next: Button
var lbl_strip_length_val: Label
var lbl_strip_zone_status: Label
var pb_stripper_rotation: ProgressBar
var lbl_stripper_rot_status: Label
# Rombak Tahap 1: kalibrasi penggaris geser + alat diseret, tanpa tombol
var ruler_track: Control
var ruler_head: ColorRect
var cut_line: ColorRect
var cut_lbl: Label
var stripper_armed: bool = false
var strip_drag_accum: float = 0.0
var prev_strip_pos: Vector2 = Vector2.ZERO
var pair_status_labels: Dictionary = {}
var pair_progress_bars: Dictionary = {}
var pair_hint_labels: Dictionary = {}
var lbl_straighten_status: Label
var lbl_telemetry_len: Label
var lbl_telemetry_blade: Label
var lbl_telemetry_pairs: Label
var lbl_telemetry_straighten: Label
var local_sfx_player: AudioStreamPlayer
var sfx_streams: Dictionary = {}
var stripper_img: TextureRect
var cable_img: TextureRect
var pair_cards: Dictionary = {}
var pair_texture_rects: Dictionary = {}
var stage1_bundle_img: TextureRect
var _s1_slot_rows: Array = []
var _s1_ppanels: Array = []
var _s1_canvas: Control = null
# Fan kawat tahap 1: satu kanvas prosedural, kabel kusut keluar dari ujung jaket.
var _s1_wirecanvas: Control = null
var _s1_scrub_acc: float = 0.0
var _s1_last_pos: Vector2 = Vector2.ZERO
var _s1_active_idx: int = -1
const S1_SCRUB_TARGET := 74.0
const S1_END := Vector2(144, 125)
const S1_LEN := 246.0
const S1_CHIP_X := 414.0
const S1_CHIP_Y: Array = [30.0, 76.0, 122.0, 168.0]
const S1_PAIRS: Array = [
	{"key": "orange", "col": Color(0.95, 0.55, 0.18), "short": "ORA"},
	{"key": "green", "col": Color(0.30, 0.82, 0.38), "short": "HIJ"},
	{"key": "blue", "col": Color(0.22, 0.60, 0.94), "short": "BIR"},
	{"key": "brown", "col": Color(0.72, 0.50, 0.28), "short": "CKL"},
]
const S1_ANGLES: Array = [-0.38, -0.13, 0.13, 0.38]
const S1_BOW: Array = [-9.0, 13.0, -11.0, 8.0]
const S1_JIT: Array = [Vector2(3, -4), Vector2(-3, 5), Vector2(4, -3), Vector2(-3, 4)]
var _s1_wires: Control
var _s1_bundle: Control
var _s1_inset: Control
var _s1_dock: Control = null
var _s1_scale: float = 1.0
var _s1_stage: Control = null
var _s1_px_per_mm: float = 8.0
var _s1_strip_home: Vector2 = Vector2(121, 101)

# Step 1 Inventory & Tool Selection (Minecraft-Style Vertical Slots)
var active_inventory_slot: int = 1 # 0=Stripper (terkunci Opsi B), 1=Sisir Kawat (bawaan): mulai dgn alat yg dimiliki
var inventory_slot_panels: Array[Panel] = []
var lbl_active_tool_name: Label = null
var lbl_step1_instruction: Label = null
var lbl_tickets: Label = null
var lbl_toast: Label = null
const STEP_NAMES := [
	"1. KUPAS & URAI",
	"2. SUSUN & POTONG",
	"3. SISIP & CRIMP",
	"4. LAN TESTER",
	"5. INTERKONEKSI DUAL LAPTOP"
]
var highest_unlocked_stage: int = 1 # Quest berurutan: tahap 2-5 terkunci sampai tahap sebelumnya selesai
var ticket_status_changed: bool = false
const INVENTORY_TOOLS: Array[Dictionary] = [
	{"name": "Tang Pengupas", "icon": "res://assets/sprites/workbench/tools/tool_stripper_idle.png", "key": "1", "id": "stripper", "default": false},
	{"name": "Sisir Kawat", "icon": "res://assets/sprites/workbench/tools/tool_wire_comb_idle.png", "key": "2", "id": "comb", "default": true},
	{"name": "Tang Pemotong", "icon": "res://assets/sprites/workbench/tools/tool_flush_cutter_idle.png", "key": "3", "id": "cutter", "default": false},
	{"name": "Tang Crimping", "icon": "res://assets/sprites/workbench/tools/tool_crimper_idle.png", "key": "4", "id": "crimper", "default": true},
	{"name": "Plug Modular RJ45", "icon": "res://assets/sprites/workbench/rj45_plug_empty.png", "key": "5", "id": "rj45", "default": false},
	{"name": "LAN Cable Tester", "icon": "res://assets/sprites/workbench/lan_tester.png", "key": "6", "id": "tester", "default": false},
]

# Ticket economy (opsi B: mulai pegang 1 ticket). Test-safe: state lokal, sync ke GameState bila ada.
var tickets: int = 1
var owned_tools: Dictionary = {
	"stripper": false,
	"comb": true,
	"cutter": false,
	"crimper": true,
	"rj45": false,
	"tester": false,
}
var _gs: Node = null
var _gs_ready: bool = false

# Step 1 Interactive Mouse & Visual Nodes
var is_stripper_held: bool = false
var stripper_drag_start_pos: Vector2 = Vector2.ZERO
var stripper_rot_accum: float = 0.0
var prev_stripper_angle: float = 0.0
var pair_scrub_progress: Dictionary = {"orange": 0.0, "green": 0.0, "blue": 0.0, "brown": 0.0}
var pair_visual_nodes: Dictionary = {}
var is_comb_scrubbing: bool = false
var comb_scrub_progress: float = 0.0
var last_comb_mouse_pos: Vector2 = Vector2.ZERO
var cable_comb_img: TextureRect
var pb_comb_scrub: ProgressBar
var lbl_mat_gesture_hint: Label
var exposed_jacket_crop: TextureRect
var hand_tip: TextureRect
var wires_container: Control


# Step 2 Nodes
var btn_side_a: Button
var btn_side_b: Button
var slot_buttons: Array[Button] = []
var palette_buttons: Dictionary = {}
var wire_chips: Dictionary = {}
var dragging_wire: String = ""
var wire_ghost: Control
var WIRE_CHIP_SCRIPT = preload("res://scripts/WireChip.gd")
var WIRE_SLOT_SCRIPT = preload("res://scripts/WireSlot.gd")
var btn_flush_cut: Button
var btn_step2_next: Button
var lbl_pinout_status_a: Label
var lbl_pinout_status_b: Label
var lbl_cable_summary: Label
var lbl_flush_cut_hint: Label
var lbl_cut_track: Label
var cutter_drag_active: bool = false
var cutter_drag_start_x: float = 0.0
var cutter_tool_rect: TextureRect
var pinout_ref_img: TextureRect

# Step 3 Nodes
var crimp_card_a: Panel
var crimp_card_b: Panel
var lbl_crimp_status_a: Label
var lbl_crimp_status_b: Label
var btn_crimp_a: Button
var btn_crimp_b: Button
var btn_crimp_both: Button
var btn_step3_next: Button
var crimp_tool_rect: TextureRect
var lbl_crimp_gesture_hint: Label
var pb_crimp_pressure: ProgressBar
var crimp_lever_drag_active: bool = false
var crimp_lever_start_y: float = 0.0
var crimp_lever_pressure: float = 0.0
var plug_img_a: TextureRect
var plug_img_b: TextureRect
var tex_crimper_open: Texture2D
var tex_crimper_mid: Texture2D
var tex_crimper_crimped: Texture2D
var tex_plug_inserted: Texture2D
var tex_plug_crimped: Texture2D

# Step 4 Nodes
var btn_plug_tester: Button
var btn_start_tester: Button
var btn_stop_tester: Button
var btn_speed_tester: Button
var master_leds: Array[ColorRect] = []
var remote_leds: Array[ColorRect] = []
var master_labels: Array[Label] = []
var remote_labels: Array[Label] = []
var lbl_master_readout: Label = null
var lbl_remote_readout: Label = null
var s4_plug_src: TextureRect = null
var s4_plug_ghost: Control = null
var s4_plug_dragging: bool = false
var s4_tex_plug: Texture2D = null
var s4_units_hbox: Control = null
var lbl_tester_result: Label
var log_tester_text: RichTextLabel
var btn_step4_next: Button
var master_tex_rect: TextureRect
var remote_tex_rect: TextureRect
var lbl_tester_cable_link: Label

# Step 5 Nodes: Dual Laptop & Network Simulation
var btn_laptop1_power: Button
var btn_laptop2_power: Button
var btn_power_both_laptops: Button
var btn_plug_lan_cable: Button
var rect_laptop1_screen: Panel
var rect_laptop2_screen: Panel
var lbl_laptop1_screen_text: Label
var lbl_laptop2_screen_text: Label
var led_laptop1_pwr: ColorRect
var led_laptop2_pwr: ColorRect
var led_laptop1_link: ColorRect
var led_laptop1_act: ColorRect
var led_laptop2_link: ColorRect
var led_laptop2_act: ColorRect
var lbl_lan_link_status: Label
var laptop1_sprite: TextureRect
var laptop2_sprite: TextureRect
var lbl_patch_cord_cable: Label

var btn_subtab_ping: Button
var btn_subtab_transfer: Button
var btn_subtab_report: Button
var subtab_ping_panel: Control
var subtab_transfer_panel: Control
var subtab_report_panel: Control

var btn_scenario_pc_to_pc: Button
var btn_scenario_pc_to_switch: Button
var btn_toggle_auto_mdix: Button
var lbl_topology_desc: Label
var terminal_text: RichTextLabel
var btn_run_ping: Button

var lbl_transfer_file_name: Label
var lbl_transfer_file_meta: Label
var progress_bar_transfer: ProgressBar
var lbl_transfer_stats: Label
var lbl_transfer_checksum: Label
var btn_run_file_transfer: Button

var report_summary_text: RichTextLabel
var btn_claim_reward: Button
var lbl_ping_summary: Label

# Modal Guide
var guide_modal: Panel


func _setup_audio_players() -> void:
	if not local_sfx_player:
		local_sfx_player = AudioStreamPlayer.new()
		local_sfx_player.bus = "Master"
		add_child(local_sfx_player)
	var sfx_map = {
		"click": "res://assets/audio/sfx/sfx_button_click.wav",
		"hover": "res://assets/audio/sfx/sfx_button_hover.wav",
		"rotary_spin": "res://assets/audio/sfx/sfx_stripper_spin.wav",
		"gauge_tick": "res://assets/audio/sfx/sfx_gauge_tick.wav",
		"untwist": "res://assets/audio/sfx/sfx_wire_untwist.wav",
		"quick_untwist": "res://assets/audio/sfx/sfx_quick_untwist.wav",
		"stage_advance": "res://assets/audio/sfx/sfx_stage_advance.wav",
		"strip": "res://assets/audio/sfx/sfx_wire_strip.wav",
		"straighten": "res://assets/audio/sfx/sfx_wire_straighten.wav",
		"snip": "res://assets/audio/sfx/sfx_snip.wav",
		"crimp": "res://assets/audio/sfx/sfx_crimp_action.wav",
		"plug_click": "res://assets/audio/sfx/sfx_rj45_plug_click.wav",
		"tester_pass": "res://assets/audio/sfx/sfx_tester_beep_pass.wav",
		"tester_fail": "res://assets/audio/sfx/sfx_tester_buzz_fail.wav",
		"coin": "res://assets/audio/sfx/sfx_coin.wav",
		"scrub": "res://assets/audio/sfx/sfx_shower.wav"
	}
	for k in sfx_map:
		if ResourceLoader.exists(sfx_map[k]):
			sfx_streams[k] = load(sfx_map[k])

func _setup_textures() -> void:
	tex_crimper_open = load("res://assets/sprites/workbench/tools/tool_crimper_idle.png")
	tex_crimper_mid = load("res://assets/sprites/workbench/tools/tool_crimper_press1.png")
	tex_crimper_crimped = load("res://assets/sprites/workbench/tools/tool_crimper_lock.png")
	tex_plug_inserted = load("res://assets/sprites/workbench/rj45_plug_inserted.png")
	tex_plug_crimped = load("res://assets/sprites/workbench/rj45_plug_crimped.png")

func _play_sfx(sfx_name: String, pitch_scale: float = 1.0) -> void:
	if not is_inside_tree():
		return
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_sfx(sfx_name, pitch_scale)
	elif local_sfx_player and sfx_streams.has(sfx_name):
		local_sfx_player.pitch_scale = pitch_scale
		local_sfx_player.stream = sfx_streams[sfx_name]
		local_sfx_player.volume_db = -3.0
		local_sfx_player.play()

func _get_game_state() -> Node:
	if is_inside_tree() and (Engine.has_singleton("GameState") or has_node("/root/GameState")):
		return get_node("/root/GameState")
	return null

func _ready() -> void:
	for child in get_children():
		child.queue_free()
	
	var tech_font = load("res://assets/fonts/ShareTechMono-Regular.ttf")
	if tech_font:
		var th = Theme.new()
		th.default_font = tech_font
		theme = th
	_setup_audio_players()
	_setup_textures()
	_build_ui_layout()
	_build_guide_modal()
	_update_step_view()
	_select_side("A")
	_seed_from_gs()

func _process(delta: float) -> void:
	if current_step == 4 and tester_running:
		_process_tester_sequencer(delta)
	elif current_step == 5:
		if laptop1_state == "BOOTING" or laptop2_state == "BOOTING":
			_process_laptop_booting(delta)
		if ping_running:
			_process_ping_terminal(delta)
		if file_transfer_running:
			_process_file_transfer(delta)

# ==============================================================================
# UI BUILDER: PALET INDUSTRIAL SLATE BEZEL (NO EMOJI, 100% CLEAN TECHNICAL)
# ==============================================================================
func _build_ui_layout() -> void:
	# 1. Background Workbench Mat
	var bg = TextureRect.new()
	bg.name = "BackgroundMat"
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var mat_tex = load("res://assets/sprites/workbench/workbench_mat.png")
	if mat_tex:
		bg.texture = mat_tex
	else:
		var col = ColorRect.new()
		col.set_anchors_preset(Control.PRESET_FULL_RECT)
		col.color = Color(0.06, 0.08, 0.11)
		add_child(col)
	add_child(bg)
	
	var overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.05, 0.07, 0.10, 0.92)
	add_child(overlay)

	# 2. Top Header Bar (Height 64px)
	header_panel = Panel.new()
	header_panel.custom_minimum_size = Vector2(0, 64)
	header_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header_panel.offset_left = 24
	header_panel.offset_top = 16
	header_panel.offset_right = -24
	header_panel.offset_bottom = 80
	var header_style = StyleBoxFlat.new()
	header_style.bg_color = Color(0.10, 0.12, 0.16, 0.98)
	header_style.border_color = Color(0.24, 0.28, 0.38, 1.0)
	header_style.border_width_bottom = 2
	header_style.border_width_left = 1
	header_style.border_width_right = 1
	header_style.border_width_top = 1
	header_style.set_corner_radius_all(6)
	header_panel.add_theme_stylebox_override("panel", header_style)
	add_child(header_panel)

	var h_hbox = HBoxContainer.new()
	h_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	h_hbox.offset_left = 18
	h_hbox.offset_right = -18
	h_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	h_hbox.add_theme_constant_override("separation", 16)
	header_panel.add_child(h_hbox)

	var title_lbl = Label.new()
	title_lbl.text = "MEJA KERJA KABEL UTP CAT5e"
	title_lbl.add_theme_font_size_override("font_size", 20)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	title_lbl.add_theme_constant_override("outline_size", 2)
	title_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	h_hbox.add_child(title_lbl)

	var side_info_lbl = Label.new()
	var gs = _get_game_state()
	if gs and not gs.active_quest.is_empty():
		var q_title = gs.active_quest.get("title", "Perakitan Kabel UTP")
		var q_std = gs.active_quest.get("standard_needed", "EIA/TIA-568B")
		side_info_lbl.text = "[ TIKET: %s | TARGET: %s ]" % [q_title, q_std]
	else:
		side_info_lbl.text = "[ AKTIF: UJUNG A (T568B) ]"
	side_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_info_lbl.add_theme_font_size_override("font_size", 16)
	side_info_lbl.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
	side_info_lbl.add_theme_constant_override("outline_size", 1)
	side_info_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	h_hbox.add_child(side_info_lbl)

	var btn_guide = Button.new()
	btn_guide.text = "[ SOP TEKNISI ]"
	btn_guide.custom_minimum_size = Vector2(130, 38)
	_style_industrial_button(btn_guide, Color(0.14, 0.18, 0.25), Color(0.30, 0.38, 0.50), Color(0.9, 0.95, 1.0))
	btn_guide.pressed.connect(func():
		_play_sfx("click")
		_toggle_guide_modal()
	)
	h_hbox.add_child(btn_guide)

	var btn_reset_wb = Button.new()
	btn_reset_wb.text = "[ RESET MEJA ]"
	btn_reset_wb.custom_minimum_size = Vector2(130, 38)
	_style_industrial_button(btn_reset_wb, Color(0.20, 0.14, 0.14), Color(0.55, 0.25, 0.25), Color(1.0, 0.8, 0.8))
	btn_reset_wb.pressed.connect(func():
		_play_sfx("snip")
		_on_btn_reset_pressed()
	)
	h_hbox.add_child(btn_reset_wb)

	var btn_back = Button.new()
	btn_back.text = "[ KELUAR ]"
	btn_back.custom_minimum_size = Vector2(110, 38)
	_style_industrial_button(btn_back, Color(0.18, 0.12, 0.14), Color(0.6, 0.25, 0.25), Color(1.0, 0.8, 0.8))
	btn_back.pressed.connect(func():
		_play_sfx("click")
		_on_back_pressed()
	)
	h_hbox.add_child(btn_back)

	# 3. Step Navigation Bar (Height 52px)
	var nav_panel = Panel.new()
	nav_panel.custom_minimum_size = Vector2(0, 52)
	nav_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	nav_panel.offset_left = 24
	nav_panel.offset_top = 92
	nav_panel.offset_right = -24
	nav_panel.offset_bottom = 144
	var nav_style = StyleBoxFlat.new()
	nav_style.bg_color = Color(0.08, 0.10, 0.14, 0.95)
	nav_style.border_color = Color(0.20, 0.24, 0.32, 1.0)
	nav_style.border_width_bottom = 2
	nav_style.set_corner_radius_all(6)
	nav_panel.add_theme_stylebox_override("panel", nav_style)
	add_child(nav_panel)

	var nav_hbox = HBoxContainer.new()
	nav_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	nav_hbox.offset_left = 10
	nav_hbox.offset_right = -10
	nav_hbox.add_theme_constant_override("separation", 10)
	nav_panel.add_child(nav_hbox)

	var step_names = STEP_NAMES

	step_buttons.clear()
	for i in range(step_names.size()):
		var s_btn = Button.new()
		s_btn.text = step_names[i]
		s_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s_btn.custom_minimum_size = Vector2(0, 40)
		_style_industrial_button(s_btn, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
		var idx = i + 1
		s_btn.pressed.connect(func(): _switch_step(idx))
		s_btn.set_meta("stage_idx", idx)
		nav_hbox.add_child(s_btn)
		step_buttons.append(s_btn)
	_refresh_nav_locks()

	# 4. Main Workspace Panels (Height ~910px)
	var main_workspace = Control.new()
	main_workspace.name = "MainWorkspace"
	main_workspace.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_workspace.offset_left = 24
	main_workspace.offset_top = 156
	main_workspace.offset_right = -24
	main_workspace.offset_bottom = -20
	add_child(main_workspace)

	step_containers.clear()

	# Container 1: Kupas & Urai
	var c1 = Control.new()
	c1.name = "Step1_KupasUrai"
	c1.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_workspace.add_child(c1)
	step_containers.append(c1)
	_build_step1_strip_and_untwist(c1)

	# Container 2: Susun & Potong
	var c2 = Control.new()
	c2.name = "Step2_SusunPotong"
	c2.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_workspace.add_child(c2)
	step_containers.append(c2)
	_build_step2_sort_and_cut(c2)

	# Container 3: Sisip & Crimp
	var c3 = Control.new()
	c3.name = "Step3_SisipCrimp"
	c3.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_workspace.add_child(c3)
	step_containers.append(c3)
	_build_step3_crimping(c3)

	# Container 4: Uji LAN Tester
	var c4 = Control.new()
	c4.name = "Step4_LanTester"
	c4.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_workspace.add_child(c4)
	step_containers.append(c4)
	_build_step4_tester(c4)

	# Container 5: Interkoneksi Dual Laptop
	var c5 = Control.new()
	c5.name = "Step5_DualLaptop"
	c5.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_workspace.add_child(c5)
	step_containers.append(c5)
	_build_step5_dual_laptop_interconnect(c5)


# ==============================================================================
# STEP 1: PENGUKURAN & STRIPPING JAKET PVC + UNTWISTING 4 TWISTED PAIRS
# ==============================================================================
func _build_step1_strip_and_untwist(parent: Control) -> void:
	var hbox = HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 20)
	parent.add_child(hbox)

	# =========================================================================
	# PANEL KIRI: MEJA KERJA INTERAKTIF (KUPAS & URAI) - WIDTH ~1180PX
	# =========================================================================
	var left_panel = Panel.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lp_style = StyleBoxFlat.new()
	lp_style.bg_color = Color(0.10, 0.12, 0.16, 0.98)
	lp_style.border_color = Color(0.24, 0.28, 0.38, 1.0)
	lp_style.border_width_left = 1
	lp_style.border_width_right = 1
	lp_style.border_width_top = 1
	lp_style.border_width_bottom = 2
	lp_style.set_corner_radius_all(6)
	left_panel.add_theme_stylebox_override("panel", lp_style)
	left_panel.custom_minimum_size = Vector2(1180, 0)
	hbox.add_child(left_panel)

	var lp_vbox = VBoxContainer.new()
	lp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	lp_vbox.offset_left = 16
	lp_vbox.offset_top = 14
	lp_vbox.offset_right = -16
	lp_vbox.offset_bottom = -14
	lp_vbox.add_theme_constant_override("separation", 10)
	left_panel.add_child(lp_vbox)

	# --- 0. Header Bar: Judul, Petunjuk & Status ---
	var top_row = HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 14)
	lp_vbox.add_child(top_row)

	var s1_title = Label.new()
	s1_title.text = "TAHAP 1: KUPAS & URAI KABEL UTP"
	s1_title.add_theme_font_size_override("font_size", 16)
	s1_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	s1_title.add_theme_constant_override("outline_size", 1)
	s1_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	top_row.add_child(s1_title)

	lbl_step1_instruction = Label.new()
	lbl_step1_instruction.text = "Pilih Tang Pengupas [1] lalu putar melingkar 2x untuk mengupas jaket."
	lbl_step1_instruction.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_step1_instruction.add_theme_font_size_override("font_size", 13)
	lbl_step1_instruction.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	lbl_step1_instruction.add_theme_constant_override("outline_size", 1)
	lbl_step1_instruction.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	top_row.add_child(lbl_step1_instruction)

	lbl_step1_cable_status = Label.new()
	lbl_step1_cable_status.text = "Jaket PVC Utuh"
	lbl_step1_cable_status.add_theme_font_size_override("font_size", 14)
	lbl_step1_cable_status.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
	lbl_step1_cable_status.add_theme_constant_override("outline_size", 1)
	lbl_step1_cable_status.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	top_row.add_child(lbl_step1_cable_status)

	# --- Area Kerja: Inventory Vertikal Minecraft di Kiri + Kanvas Meja Kerja ESD di Kanan ---
	var work_row = HBoxContainer.new()
	work_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	work_row.add_theme_constant_override("separation", 14)
	lp_vbox.add_child(work_row)

	# --- Inventory Vertikal Minecraft (6 Slots) ---
	var inv_panel = Panel.new()
	inv_panel.custom_minimum_size = Vector2(150, 0)
	var inv_style = StyleBoxFlat.new()
	inv_style.bg_color = Color(0.08, 0.09, 0.12, 0.98)
	inv_style.border_color = Color(0.20, 0.22, 0.28, 1.0)
	inv_style.border_width_left = 2
	inv_style.border_width_right = 2
	inv_style.border_width_top = 2
	inv_style.border_width_bottom = 2
	inv_style.set_corner_radius_all(4)
	inv_panel.add_theme_stylebox_override("panel", inv_style)
	work_row.add_child(inv_panel)

	var inv_vbox = VBoxContainer.new()
	inv_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	inv_vbox.offset_left = 6
	inv_vbox.offset_top = 8
	inv_vbox.offset_right = -6
	inv_vbox.offset_bottom = -8
	inv_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	inv_vbox.add_theme_constant_override("separation", 6)
	inv_panel.add_child(inv_vbox)

	var inv_title = Label.new()
	inv_title.text = "TOOLS [1-6]"
	inv_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inv_title.add_theme_font_size_override("font_size", 13)
	inv_title.add_theme_color_override("font_color", Color(0.70, 0.74, 0.82))
	inv_vbox.add_child(inv_title)

	# Ticket counter HUD
	lbl_tickets = Label.new()
	lbl_tickets.text = "TIKET: %d" % tickets
	lbl_tickets.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_tickets.add_theme_font_size_override("font_size", 20)
	lbl_tickets.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	inv_vbox.add_child(lbl_tickets)

	inventory_slot_panels.clear()
	for idx in range(INVENTORY_TOOLS.size()):
		var t_info = INVENTORY_TOOLS[idx]
		var owned = owned_tools.get(t_info["id"], false)
		var slot_p = Panel.new()
		slot_p.custom_minimum_size = Vector2(56, 56)
		slot_p.mouse_filter = Control.MOUSE_FILTER_STOP
		var sp_style = StyleBoxFlat.new()
		sp_style.bg_color = Color(0.14, 0.15, 0.18, 0.95) if owned else Color(0.06, 0.06, 0.08, 0.95)
		sp_style.set_corner_radius_all(3)
		var is_act = (idx == active_inventory_slot and owned)
		sp_style.border_color = Color(1.0, 0.85, 0.35, 1.0) if is_act else Color(0.24, 0.26, 0.32, 1.0)
		var bw = 3 if is_act else 1
		sp_style.border_width_left = bw
		sp_style.border_width_right = bw
		sp_style.border_width_top = bw
		sp_style.border_width_bottom = bw
		slot_p.add_theme_stylebox_override("panel", sp_style)

		# Icon
		var s_icon = TextureRect.new()
		s_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		s_icon.offset_left = 4
		s_icon.offset_top = 4
		s_icon.offset_right = -4
		s_icon.offset_bottom = -4
		s_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		s_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon_tex = load(t_info["icon"])
		if icon_tex:
			s_icon.texture = icon_tex
		if not owned:
			s_icon.modulate = Color(0.25, 0.25, 0.28, 0.6)
		slot_p.add_child(s_icon)

		# Hotkey badge
		var num_lbl = Label.new()
		num_lbl.text = t_info["key"]
		num_lbl.position = Vector2(3, 1)
		num_lbl.add_theme_font_size_override("font_size", 9)
		num_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5, 0.9))
		num_lbl.add_theme_constant_override("outline_size", 1)
		num_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_p.add_child(num_lbl)

		# Harga / status lock
		if not owned:
			var lock_lbl = Label.new()
			lock_lbl.text = "🔒1T"
			lock_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			lock_lbl.offset_left = -26
			lock_lbl.offset_top = -13
			lock_lbl.offset_right = -1
			lock_lbl.offset_bottom = -1
			lock_lbl.add_theme_font_size_override("font_size", 8)
			lock_lbl.add_theme_color_override("font_color", Color(0.95, 0.4, 0.35))
			lock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot_p.add_child(lock_lbl)

		slot_p.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
				if owned_tools.get(t_info["id"], false):
					_select_inventory_slot(idx)
				else:
					_buy_tool(idx)
		)
		inv_vbox.add_child(slot_p)
		inventory_slot_panels.append(slot_p)

	lbl_active_tool_name = Label.new()
	lbl_active_tool_name.text = "[1] Tang Pengupas"
	lbl_active_tool_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_active_tool_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_active_tool_name.custom_minimum_size = Vector2(130, 28)
	lbl_active_tool_name.add_theme_font_size_override("font_size", 12)
	lbl_active_tool_name.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	inv_vbox.add_child(lbl_active_tool_name)

	# --- Canvas Visual Matras Kerja ESD ---
	var canvas_panel = Panel.new()
	canvas_panel.custom_minimum_size = Vector2(0, 320)
	canvas_panel.resized.connect(_layout_stage1_canvas)
	canvas_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var cp_style = StyleBoxFlat.new()
	cp_style.bg_color = Color(0.06, 0.08, 0.11, 0.95)
	cp_style.border_color = Color(0.18, 0.22, 0.28, 1.0)
	cp_style.set_corner_radius_all(6)
	canvas_panel.add_theme_stylebox_override("panel", cp_style)
	work_row.add_child(canvas_panel)

	var SDIR = "res://assets/sprites/workbench/stage1/"
	_s1_canvas = canvas_panel

	# Matras Kerja ESD Background
	var mat_bg = TextureRect.new()
	mat_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var tex_mat = load("res://assets/sprites/workbench/workbench_mat.png")
	if tex_mat:
		mat_bg.texture = tex_mat
		mat_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mat_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		mat_bg.modulate = Color(1, 1, 1)
	canvas_panel.add_child(mat_bg)

	# --- Panggung berskala: 520x336 ---
	_s1_stage = Control.new()
	_s1_stage.custom_minimum_size = Vector2(520, 336)
	_s1_stage.size = Vector2(520, 336)
	_s1_stage.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas_panel.add_child(_s1_stage)

	# Kabel UTP Utama (Utuh sebelum dikupas, stripped setelah dikupas)
	cable_img = TextureRect.new()
	cable_img.position = Vector2(0, 100)
	cable_img.size = Vector2(360, 72)
	cable_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cable_img.stretch_mode = TextureRect.STRETCH_SCALE
	var tex_full = load("res://assets/sprites/workbench/cable_utp_full.png")
	if tex_full:
		cable_img.texture = tex_full
	_s1_stage.add_child(cable_img)

	# Kontainer Wires & Pasang Kawat (Visible saat terkupas)
	wires_container = Control.new()
	wires_container.position = Vector2.ZERO
	wires_container.size = Vector2(520, 336)
	_s1_wires = wires_container
	wires_container.visible = false
	wires_container.mouse_filter = Control.MOUSE_FILTER_PASS
	_s1_stage.add_child(wires_container)

	# 4 Pasangan Kawat Prosedural di kanvas
	_s1_wirecanvas = Control.new()
	_s1_wirecanvas.position = Vector2.ZERO
	_s1_wirecanvas.size = Vector2(520, 336)
	_s1_wirecanvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_s1_wirecanvas.visible = false
	_s1_wirecanvas.draw.connect(_draw_s1_wires)
	_s1_wirecanvas.gui_input.connect(_on_s1_scrub_input)
	wires_container.add_child(_s1_wirecanvas)

	# Hasil akhir: 8 kawat jumper sejajar
	var bundle_img = TextureRect.new()
	bundle_img.position = Vector2(156, 100)
	bundle_img.size = Vector2(282, 72)
	_s1_bundle = bundle_img
	bundle_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bundle_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_bundle = load(SDIR + "jumper_bundle_straight.png")
	if tex_bundle:
		bundle_img.texture = tex_bundle
	bundle_img.visible = false
	wires_container.add_child(bundle_img)
	stage1_bundle_img = bundle_img

	# Alat Sisir Kawat (Cable Comb Tool) untuk Tahap 1C
	cable_comb_img = TextureRect.new()
	cable_comb_img.position = Vector2(200, 52)
	cable_comb_img.size = Vector2(84, 168)
	cable_comb_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cable_comb_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_comb = load("res://assets/sprites/workbench/tools/tool_wire_comb_idle.png")
	if not tex_comb:
		tex_comb = load(SDIR + "tool_wire_comb.png")
	if tex_comb:
		cable_comb_img.texture = tex_comb
	cable_comb_img.visible = false
	cable_comb_img.mouse_filter = Control.MOUSE_FILTER_STOP
	cable_comb_img.gui_input.connect(_on_comb_scrub_input)
	wires_container.add_child(cable_comb_img)

	# Alat Stripper aktif
	stripper_img = TextureRect.new()
	stripper_img.position = _s1_strip_home
	stripper_img.size = Vector2(168, 68)
	stripper_img.pivot_offset = Vector2(84, 34)
	stripper_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stripper_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_stripper = load("res://assets/sprites/workbench/tools/tool_stripper_idle.png")
	if not tex_stripper:
		tex_stripper = load(SDIR + "tool_rotary_stripper.png")
	if tex_stripper:
		stripper_img.texture = tex_stripper
	stripper_img.mouse_filter = Control.MOUSE_FILTER_STOP
	stripper_img.gui_input.connect(_on_stripper_gui_input)
	stripper_img.visible = true
	_s1_stage.add_child(stripper_img)

	# --- Node Kompatibilitas Non-Visual / Headless Testing ---
	# (Memastikan test suite & callback fungsi tidak memicu null exception)
	lbl_mat_gesture_hint = Label.new()
	lbl_mat_gesture_hint.visible = false
	_s1_stage.add_child(lbl_mat_gesture_hint)

	cut_line = ColorRect.new()
	cut_line.visible = false
	_s1_stage.add_child(cut_line)

	cut_lbl = Label.new()
	cut_lbl.visible = false
	_s1_stage.add_child(cut_lbl)

	exposed_jacket_crop = TextureRect.new()
	exposed_jacket_crop.visible = false
	_s1_stage.add_child(exposed_jacket_crop)

	hand_tip = TextureRect.new()
	hand_tip.visible = false
	_s1_stage.add_child(hand_tip)

	pb_comb_scrub = ProgressBar.new()
	pb_comb_scrub.visible = false
	_s1_stage.add_child(pb_comb_scrub)

	pb_stripper_rotation = ProgressBar.new()
	pb_stripper_rotation.visible = false
	_s1_stage.add_child(pb_stripper_rotation)

	lbl_stripper_rot_status = Label.new()
	lbl_stripper_rot_status.visible = false
	_s1_stage.add_child(lbl_stripper_rot_status)

	lbl_strip_length_val = Label.new()
	lbl_strip_length_val.visible = false
	_s1_stage.add_child(lbl_strip_length_val)

	lbl_strip_zone_status = Label.new()
	lbl_strip_zone_status.visible = false
	_s1_stage.add_child(lbl_strip_zone_status)

	lbl_straighten_status = Label.new()
	lbl_straighten_status.visible = false
	_s1_stage.add_child(lbl_straighten_status)

	lbl_telemetry_len = Label.new()
	lbl_telemetry_len.visible = false
	_s1_stage.add_child(lbl_telemetry_len)

	lbl_telemetry_blade = Label.new()
	lbl_telemetry_blade.visible = false
	_s1_stage.add_child(lbl_telemetry_blade)

	lbl_telemetry_pairs = Label.new()
	lbl_telemetry_pairs.visible = false
	_s1_stage.add_child(lbl_telemetry_pairs)

	lbl_telemetry_straighten = Label.new()
	lbl_telemetry_straighten.visible = false
	_s1_stage.add_child(lbl_telemetry_straighten)

	ruler_track = Control.new()
	ruler_track.visible = false
	ruler_track.mouse_filter = Control.MOUSE_FILTER_STOP
	ruler_track.gui_input.connect(_on_ruler_gui_input)
	_s1_stage.add_child(ruler_track)

	ruler_head = ColorRect.new()
	ruler_track.add_child(ruler_head)

	# --- Bottom Action Row ---
	var btm_hbox = HBoxContainer.new()
	btm_hbox.custom_minimum_size = Vector2(0, 48)
	btm_hbox.add_theme_constant_override("separation", 14)
	lp_vbox.add_child(btm_hbox)

	var btm_spacer = Control.new()
	btm_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btm_hbox.add_child(btm_spacer)

	btn_step1_next = Button.new()
	btn_step1_next.text = "LANJUT: URUTKAN PINOUT >>"
	btn_step1_next.custom_minimum_size = Vector2(280, 46)
	btn_step1_next.disabled = true
	_style_industrial_button(btn_step1_next, Color(0.22, 0.18, 0.10), Color(0.85, 0.65, 0.20), Color(1.0, 0.90, 0.40))
	btn_step1_next.pressed.connect(func():
		_play_sfx("stage_advance")
		_advance_stage(2)
	)
	btm_hbox.add_child(btn_step1_next)

const TOOL_STAGE := {"stripper": 1, "comb": 1, "cutter": 2, "crimper": 3, "rj45": 3, "tester": 4}

func _select_inventory_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= INVENTORY_TOOLS.size():
		return
	var tid: String = INVENTORY_TOOLS[slot_idx]["id"]
	var need_stage: int = int(TOOL_STAGE.get(tid, 1))
	if need_stage > highest_unlocked_stage:
		_play_sfx("click")
		_show_lock_toast("%s dipakai di Tahap %d. Selesaikan quest dulu." % [INVENTORY_TOOLS[slot_idx]["name"], need_stage])
		return
	if not owned_tools.get(tid, false):
		_buy_tool(slot_idx)
		return
	active_inventory_slot = slot_idx
	for i in range(inventory_slot_panels.size()):
		if is_instance_valid(inventory_slot_panels[i]):
			var is_act = (i == active_inventory_slot)
			var sb: StyleBoxFlat = StyleBoxFlat.new()
			sb.bg_color = Color(0.14, 0.15, 0.18, 0.95)
			sb.set_corner_radius_all(3)
			sb.border_color = Color(1.0, 0.85, 0.35, 1.0) if is_act else Color(0.24, 0.26, 0.32, 1.0)
			var bw = 3 if is_act else 1
			sb.border_width_left = bw
			sb.border_width_right = bw
			sb.border_width_top = bw
			sb.border_width_bottom = bw
			inventory_slot_panels[i].add_theme_stylebox_override("panel", sb)

	if lbl_active_tool_name and slot_idx < INVENTORY_TOOLS.size():
		lbl_active_tool_name.text = "[%d] %s" % [slot_idx + 1, INVENTORY_TOOLS[slot_idx]["name"]]

	_play_sfx("click")
	_update_tool_state_for_stage1()

func _tool_owned(tool_id: String) -> bool:
	return owned_tools.get(tool_id, false)

func _buy_tool(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= INVENTORY_TOOLS.size():
		return
	var t_info: Dictionary = INVENTORY_TOOLS[slot_idx]
	var tool_id: String = t_info["id"]
	if owned_tools.get(tool_id, false):
		return
	if tickets < 1:
		_play_sfx("click")
		_show_lock_toast("Tiket habis. Selesaikan quest untuk dapat tiket lagi.")
		return
	tickets -= 1
	owned_tools[tool_id] = true
	var gs = _get_game_state()
	if gs and gs.has_method("buy_tool"):
		gs.buy_tool(tool_id)
	if gs and gs.has_method("spend_tickets"):
		pass # purchase synced via buy_tool; local ticket already decremented
	_play_sfx("coin")
	_refresh_inventory_slots()
	_refresh_ticket_hud()
	_select_inventory_slot(slot_idx)
	_show_lock_toast("%s dibeli!" % t_info["name"])

func _refresh_ticket_hud() -> void:
	if lbl_tickets and is_instance_valid(lbl_tickets):
		lbl_tickets.text = "TIKET: %d" % tickets

func _refresh_inventory_slots() -> void:
	for i in range(inventory_slot_panels.size()):
		if not is_instance_valid(inventory_slot_panels[i]):
			continue
		if i >= INVENTORY_TOOLS.size():
			continue
		var t_info: Dictionary = INVENTORY_TOOLS[i]
		var owned: bool = owned_tools.get(t_info["id"], false)
		var is_act: bool = (i == active_inventory_slot and owned)
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = Color(0.14, 0.15, 0.18, 0.95) if owned else Color(0.06, 0.06, 0.08, 0.95)
		sb.set_corner_radius_all(3)
		sb.border_color = Color(1.0, 0.85, 0.35, 1.0) if is_act else Color(0.24, 0.26, 0.32, 1.0)
		var bw: int = 3 if is_act else 1
		sb.border_width_left = bw
		sb.border_width_right = bw
		sb.border_width_top = bw
		sb.border_width_bottom = bw
		inventory_slot_panels[i].add_theme_stylebox_override("panel", sb)

func _seed_from_gs() -> void:
	var gs = _get_game_state()
	if gs and gs.has_method("add_tickets"):
		if "tickets" in gs:
			tickets = gs.tickets
		if "owned_tools" in gs:
			for k in owned_tools.keys():
				if gs.owned_tools.has(k):
					owned_tools[k] = gs.owned_tools[k]
	_refresh_ticket_hud()
	_refresh_inventory_slots()

func _show_lock_toast(msg: String) -> void:
	lbl_toast = Label.new()
	lbl_toast.text = msg
	lbl_toast.add_theme_font_size_override("font_size", 14)
	lbl_toast.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	lbl_toast.add_theme_constant_override("outline_size", 2)
	lbl_toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	lbl_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	lbl_toast.position = Vector2(0, 90)
	lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(lbl_toast)
	if is_inside_tree():
		var tw = lbl_toast.create_tween()
		tw.tween_interval(1.4)
		tw.tween_callback(lbl_toast.queue_free)

func _update_tool_state_for_stage1() -> void:
	if stripper_img and is_instance_valid(stripper_img):
		stripper_img.visible = (active_inventory_slot == 0 and not is_stripped)
	if cable_comb_img and is_instance_valid(cable_comb_img):
		cable_comb_img.visible = (active_inventory_slot == 1 and is_untwisted and not is_straightened)
	if lbl_step1_instruction:
		if not is_stripped:
			if active_inventory_slot == 0:
				lbl_step1_instruction.text = "Tang Pengupas aktif: Putar stripper melingkar 2x, lalu tarik jaket ke kanan."
			else:
				lbl_step1_instruction.text = "Pilih Tang Pengupas [1] untuk mengupas jaket kabel UTP."
		elif not is_untwisted:
			lbl_step1_instruction.text = "Jaket terkupas! Usap 4 pasangan kawat dengan mouse untuk mengurai lilitan."
		elif not is_straightened:
			if active_inventory_slot == 1:
				lbl_step1_instruction.text = "Sisir Kawat aktif: Sapukan sisir melintasi kawat ke kanan."
			else:
				lbl_step1_instruction.text = "Pilih Sisir Kawat [2] lalu sisir kawat hingga lurus sejajar."
		else:
			lbl_step1_instruction.text = "8 Kawat lurus & sejajar sempurna! Klik 'LANJUT: URUTKAN PINOUT'."

func _on_strip_length_changed(delta: float) -> void:
	if is_stripped:
		return
	strip_length_mm = clamp(strip_length_mm + delta, 10.0, 35.0)
	_update_strip_length_display()
	_update_step1_telemetry()
	_play_sfx("gauge_tick", 1.08 if delta > 0 else 0.92)
	
	if lbl_strip_length_val and is_inside_tree():
		var tw = create_tween()
		tw.tween_property(lbl_strip_length_val, "scale", Vector2(1.15, 1.15), 0.06)
		tw.tween_property(lbl_strip_length_val, "scale", Vector2(1.0, 1.0), 0.06)

func _update_strip_length_display() -> void:
	if lbl_strip_length_val:
		lbl_strip_length_val.text = "%.1f mm" % strip_length_mm
	if lbl_strip_zone_status:
		if strip_length_mm >= 20.0 and strip_length_mm <= 25.0:
			lbl_strip_zone_status.text = "[IDEAL: 20-25 mm]"
			lbl_strip_zone_status.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
		elif strip_length_mm < 20.0:
			lbl_strip_zone_status.text = "[TERLALU PENDEK: < 20 mm]"
			lbl_strip_zone_status.add_theme_color_override("font_color", Color(0.95, 0.30, 0.30))
		else:
			lbl_strip_zone_status.text = "[TERLALU PANJANG: > 25 mm]"
			lbl_strip_zone_status.add_theme_color_override("font_color", Color(0.95, 0.60, 0.20))
	_update_ruler_head()
	if cut_line:
		cut_line.position.x = 404.0 + (strip_length_mm - 24.0) * 8.0
	if cut_lbl:
		cut_lbl.text = "GARIS POTONG %.0f mm" % strip_length_mm

const RULER_MIN_MM := 10.0
const RULER_MAX_MM := 35.0
const STRIPPER_DOCK_POS := Vector2(121, 101)

func _on_ruler_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	var w = maxf(1.0, ruler_track.size.x - 28.0)
	var ratio = clampf((event.position.x - 14.0) / w, 0.0, 1.0)
	var target = RULER_MIN_MM + ratio * (RULER_MAX_MM - RULER_MIN_MM)
	_on_strip_length_changed(roundf(target * 2.0) / 2.0 - strip_length_mm)

func _update_ruler_head() -> void:
	if not ruler_head or not ruler_track:
		return
	var w = maxf(1.0, ruler_track.size.x - 28.0)
	var ratio = clampf((strip_length_mm - RULER_MIN_MM) / (RULER_MAX_MM - RULER_MIN_MM), 0.0, 1.0)
	ruler_head.position.x = 14.0 + ratio * w

func _on_rotate_stripper_pressed() -> void:
	if is_stripped:
		return
	stripper_rotations += 1
	if stripper_img:
		stripper_img.texture = TEX_STRIP[mini(stripper_rotations + 1, 3)]
	var pct = clamp(float(stripper_rotations) / 2.0 * 100.0, 0.0, 100.0)
	if pb_stripper_rotation:
		pb_stripper_rotation.value = pct
	if pb_comb_scrub:
		pb_comb_scrub.value = pct
	if lbl_stripper_rot_status:
		lbl_stripper_rot_status.text = "%d / 2 Putaran (%d%%)" % [stripper_rotations, int(pct)]
	
	_play_sfx("rotary_spin", 1.0)

	# Animation: crank rock halus (bukan spin 360 penuh) + scale pulse pada alat stripper
	if stripper_img and is_inside_tree():
		var tw = create_tween()
		tw.set_parallel(true)
		tw.tween_property(stripper_img, "rotation", stripper_img.rotation + 0.32, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(stripper_img, "scale", Vector2(1.18, 1.18), 0.11)
		tw.chain().tween_property(stripper_img, "scale", Vector2(1.0, 1.0), 0.11)

	if stripper_rotations >= 2:
		if stripper_img:
			stripper_img.texture = TEX_STRIP[4]
		is_stripped = true
		if lbl_step1_cable_status:
			lbl_step1_cable_status.text = "Jaket Terkupas %.1f mm" % strip_length_mm
			lbl_step1_cable_status.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
		
		# Reveal wires container & transisi tekstur kabel UTP ke stripped tanpa artefak prosedural
		if wires_container:
			wires_container.visible = true
		if cable_img:
			var tex_stripped = load("res://assets/sprites/workbench/cable_utp_stripped.png")
			if tex_stripped:
				cable_img.texture = tex_stripped
			cable_img.visible = true
		if _s1_wirecanvas:
			_s1_wirecanvas.visible = true
			_s1_wirecanvas.queue_redraw()
		if exposed_jacket_crop:
			exposed_jacket_crop.visible = false
		if stripper_img and is_inside_tree():
			var tw_s = create_tween()
			tw_s.tween_property(stripper_img, "position:x", stripper_img.position.x + 85.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw_s.parallel().tween_property(stripper_img, "modulate:a", 0.0, 0.28)
		_update_tool_state_for_stage1()
		
		if lbl_mat_gesture_hint:
			lbl_mat_gesture_hint.text = "[MOUSE] Tahan KIRI sambil usap bolak-balik tiap pasang kawat."
			lbl_mat_gesture_hint.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
		if pb_comb_scrub:
			pb_comb_scrub.value = 0.0

		_play_sfx("strip", 1.0)

		# Aktifkan 4 kartu kawat untuk digosok (scrub) memakai mouse
		for pk in pair_visual_nodes:
			pair_visual_nodes[pk].mouse_filter = Control.MOUSE_FILTER_STOP
		_update_step1_telemetry()

func _on_stripper_gui_input(event: InputEvent) -> void:
	if is_stripped:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_stripper_held = true
				stripper_drag_start_pos = event.position
				prev_strip_pos = event.position
				strip_drag_accum = 0.0
				prev_stripper_angle = 0.0
				_play_sfx("click")
				Input.set_default_cursor_shape(Input.CURSOR_DRAG)
				if lbl_mat_gesture_hint:
					lbl_mat_gesture_hint.text = "[TERTAHAN] Seret alat keluar rak dulu."
					lbl_mat_gesture_hint.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
			else:
				is_stripper_held = false
				Input.set_default_cursor_shape(Input.CURSOR_ARROW)
				if not is_stripped and lbl_mat_gesture_hint:
					lbl_mat_gesture_hint.text = "[MOUSE] Tahan tuas stripper, putar x2, tarik kanan."
					lbl_mat_gesture_hint.add_theme_color_override("font_color", Color(0.86, 0.88, 0.90))

	elif event is InputEventMouseMotion and is_stripper_held:
		var move_delta: Vector2 = event.position - prev_strip_pos
		prev_strip_pos = event.position
		if not stripper_armed:
			# Fase 1 - seret alat keluar dari rak sampai lepas landas
			strip_drag_accum += move_delta.length()
			if stripper_img:
				stripper_img.position += move_delta
			if strip_drag_accum >= 6.0:
				stripper_armed = true
				if stripper_img:
					stripper_img.texture = TEX_STRIP[1]
				if stripper_img:
					stripper_img.position = STRIPPER_DOCK_POS
					stripper_img.rotation = 0.0
				if lbl_mat_gesture_hint:
					lbl_mat_gesture_hint.text = "[ALAT SIAP DI KABEL]: Putar mouse MELINGKAR 2x memotong jaket PVC, lalu tarik ke kanan."
					lbl_mat_gesture_hint.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
			return
		var drag_dist_x = event.position.x - stripper_drag_start_pos.x
		if drag_dist_x > 45.0:
			if not is_stripped:
				stripper_rotations = 2
				_on_rotate_stripper_pressed()
			_on_stripper_pulled_away()
		else:
			var center = stripper_img.size / 2.0
			var cur_angle = (event.position - center).angle()
			if prev_stripper_angle != 0.0:
				var diff = abs(wrapf(cur_angle - prev_stripper_angle, -PI, PI))
				stripper_rot_accum += diff
				if stripper_rot_accum >= PI * 0.6:
					stripper_rot_accum = 0.0
					_on_rotate_stripper_pressed()
			prev_stripper_angle = cur_angle

func _on_stripper_pulled_away() -> void:
	if not is_stripped:
		stripper_rotations = 2
		_on_rotate_stripper_pressed()
	
	if stripper_img and is_inside_tree():
		var tw = create_tween()
		tw.set_parallel(true)
		tw.tween_property(stripper_img, "position:x", stripper_img.position.x + 90.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(stripper_img, "modulate:a", 0.0, 0.25)
		if exposed_jacket_crop and is_inside_tree():
			var tw_j2 = create_tween()
			tw_j2.tween_property(exposed_jacket_crop, "position:x", exposed_jacket_crop.position.x + 18.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_pair_scrub_input(event: InputEvent, pair_key: String) -> void:
	if not is_stripped or not pair_untwist_counts.has(pair_key):
		return
	if pair_untwist_counts[pair_key] >= 3:
		return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		else:
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
			
	elif event is InputEventMouseMotion:
		if not (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
			return
		var dist = event.relative.length()
		pair_scrub_progress[pair_key] += dist
		if pair_scrub_progress[pair_key] >= 34.0:
			pair_scrub_progress[pair_key] = 0.0
			_on_untwist_pair_pressed(pair_key)
			if lbl_mat_gesture_hint:
				lbl_mat_gesture_hint.text = "[MENGURAI %s]: Terurai %d/3 lilitan..." % [pair_key.to_upper(), pair_untwist_counts[pair_key]]
				lbl_mat_gesture_hint.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))

func _on_untwist_pair_pressed(pair_key: String) -> void:
	if not is_stripped or not pair_untwist_counts.has(pair_key):
		return
	pair_untwist_counts[pair_key] = clamp(pair_untwist_counts[pair_key] + 1, 0, 3)
	var cnt = pair_untwist_counts[pair_key]
	var stat = pair_status_labels.get(pair_key, null)
	var pb = pair_progress_bars.get(pair_key, null)
	var hint = pair_hint_labels.get(pair_key, null)

	if pb:
		pb.value = cnt

	if cnt < 3:
		if stat: stat.text = "Renggang (%d/3)" % cnt
		if hint: hint.text = "Usap Mouse (%d/3)" % cnt
	else:
		if stat:
			stat.text = "Terurai"
			stat.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
		if hint:
			hint.text = "[TERURAI]"
			hint.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
		if pair_visual_nodes.has(pair_key):
			pair_visual_nodes[pair_key].remove_theme_stylebox_override("panel")
		if pair_texture_rects.has(pair_key) and is_instance_valid(pair_texture_rects[pair_key]):
			var un_tex = load("res://assets/sprites/workbench/wire_pair_%s_untwisted.png" % pair_key)
			if un_tex:
				pair_texture_rects[pair_key].texture = un_tex
		_set_pair_mat_sprite(pair_key)

	var pitch_map = {"orange": 0.95, "green": 1.05, "blue": 1.15, "brown": 0.85}
	_play_sfx("untwist", pitch_map.get(pair_key, 1.0))

	# Animation: subtle horizontal wobble on pair card
	if pair_cards.has(pair_key) and is_inside_tree():
		var card = pair_cards[pair_key]
		var orig_x = card.position.x
		var tw = create_tween()
		tw.tween_property(card, "position:x", orig_x - 3.0, 0.04)
		tw.tween_property(card, "position:x", orig_x + 3.0, 0.04)
		tw.tween_property(card, "position:x", orig_x, 0.04)

	_check_all_pairs_untwisted()
	_update_step1_telemetry()
	if _s1_wirecanvas:
		_s1_wirecanvas.queue_redraw()

func _on_untwist_all_quick_pressed() -> void:
	if not is_stripped:
		return
	for pk in pair_untwist_counts:
		pair_untwist_counts[pk] = 3
		if pair_status_labels.has(pk):
			pair_status_labels[pk].text = "Terurai"
			pair_status_labels[pk].add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
		if pair_texture_rects.has(pk) and is_instance_valid(pair_texture_rects[pk]):
			var un_tex = load("res://assets/sprites/workbench/wire_pair_%s_untwisted.png" % pk)
			if un_tex:
				pair_texture_rects[pk].texture = un_tex
		_set_pair_mat_sprite(pk)
	
	_play_sfx("quick_untwist", 1.0)

	# Animation: cascade cards bounce
	if is_inside_tree():
		for pk in pair_cards:
			var card = pair_cards[pk]
			var orig_y = card.position.y
			var tw = create_tween()
			tw.tween_property(card, "position:y", orig_y - 2.0, 0.05)
			tw.tween_property(card, "position:y", orig_y, 0.05)

	_check_all_pairs_untwisted()
	_update_step1_telemetry()

func _check_all_pairs_untwisted() -> void:
	var all_done = true
	var done_count = 0
	for pk in pair_untwist_counts:
		if pair_untwist_counts[pk] >= 3:
			done_count += 1
		else:
			all_done = false
	if all_done:
		if lbl_straighten_status:
			lbl_straighten_status.text = "[SIAP LURUSKAN]"
			lbl_straighten_status.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
		if cable_comb_img:
			cable_comb_img.visible = true
			cable_comb_img.position = Vector2(200, 6)
		if pb_comb_scrub:
			pb_comb_scrub.value = 0.0
		if lbl_mat_gesture_hint:
			lbl_mat_gesture_hint.text = "[MOUSE] Tahan klik kiri, sapu sisir kanan."
			lbl_mat_gesture_hint.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))

func _on_comb_scrub_input(event: InputEvent) -> void:
	if is_straightened:
		return
	var all_untwisted = true
	for pk in pair_untwist_counts:
		if pair_untwist_counts[pk] < 3:
			all_untwisted = false
			break
	if not all_untwisted:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_comb_scrubbing = true
				last_comb_mouse_pos = event.position
				Input.set_default_cursor_shape(Input.CURSOR_DRAG)
			else:
				is_comb_scrubbing = false
				Input.set_default_cursor_shape(Input.CURSOR_ARROW)

	elif event is InputEventMouseMotion:
		var cur_pos = event.position
		var delta_dist = (cur_pos - last_comb_mouse_pos).length()
		last_comb_mouse_pos = cur_pos
		
		if delta_dist > 1.0:
			comb_scrub_progress = clamp(comb_scrub_progress + delta_dist * 0.5, 0.0, 100.0)
			if cable_comb_img:
				cable_comb_img.texture = TEX_COMB[1 + int(comb_scrub_progress / 12.0) % 2]
			
			if pb_comb_scrub:
				pb_comb_scrub.value = comb_scrub_progress
			
			if cable_comb_img:
				var min_x = 200.0
				var max_x = 440.0
				cable_comb_img.position.x = min_x + (max_x - min_x) * (comb_scrub_progress / 100.0)
				cable_comb_img.position.y = 6.0 + randf_range(-1.5, 1.5)

			if int(comb_scrub_progress) % 15 == 0:
				_play_sfx("scrub", 1.0)

			if lbl_mat_gesture_hint:
				lbl_mat_gesture_hint.text = "[MENYISIR KAWAT]: Progres Kelurusan %d%%..." % int(comb_scrub_progress)
				lbl_mat_gesture_hint.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))

			if comb_scrub_progress >= 100.0:
				_on_straighten_wires_pressed()

func _on_straighten_wires_pressed() -> void:
	is_untwisted = true
	is_straightened = true
	comb_scrub_progress = 100.0
	btn_step1_next.disabled = false

	# Calculate stage 1 quality score based on strip length
	if strip_length_mm >= 20.0 and strip_length_mm <= 25.0:
		stage1_quality_score = 100.0
	elif strip_length_mm < 20.0:
		stage1_quality_score = max(50.0, 100.0 - (20.0 - strip_length_mm) * 6.0)
	else:
		stage1_quality_score = max(50.0, 100.0 - (strip_length_mm - 25.0) * 5.0)

	if lbl_step1_cable_status:
		lbl_step1_cable_status.text = "8 Kawat Lurus & Rata"
		lbl_step1_cable_status.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	if lbl_straighten_status:
		lbl_straighten_status.text = "[SEJAJAR RATA]"
		lbl_straighten_status.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	if lbl_telemetry_straighten:
		lbl_telemetry_straighten.text = "Kelurusan: Sejajar Rata"
		lbl_telemetry_straighten.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	if lbl_mat_gesture_hint:
		lbl_mat_gesture_hint.text = "[SELESAI]: 8 kawat lurus & sejajar."
		lbl_mat_gesture_hint.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	if pb_comb_scrub:
		pb_comb_scrub.value = 100.0
	if cable_comb_img:
		cable_comb_img.position.x = 440.0
		cable_comb_img.visible = false
	for pk in pair_visual_nodes:
		pair_visual_nodes[pk].visible = false
	if _s1_wirecanvas:
		_s1_wirecanvas.visible = false
	if stage1_bundle_img:
		stage1_bundle_img.visible = true
	_update_tool_state_for_stage1()

	_play_sfx("straighten", 1.0)

	# Animation: green pulse on cable graphic
	if cable_img and is_inside_tree():
		var tw = create_tween()
		tw.tween_property(cable_img, "modulate", Color(1.2, 2.0, 1.2), 0.15)
		tw.tween_property(cable_img, "modulate", Color.WHITE, 0.15)

	_update_step1_telemetry()

func _set_pair_mat_sprite(pair_key: String) -> void:
	var tr = pair_texture_rects.get(pair_key + "_mat", null)
	if tr and is_instance_valid(tr):
		var tex = load("res://assets/sprites/workbench/stage1/pair_%s_untwisted.png" % pair_key)
		if tex:
			tr.texture = tex

# ---------- Tahap 1: kanvas prosedural 4 pasangan kusut ----------
func _s1_prog(i: int) -> float:
	var k: String = S1_PAIRS[i]["key"]
	return clampf(float(pair_untwist_counts.get(k, 0)) / 3.0, 0.0, 1.0)

func _s1_path(i: int, t: float) -> Vector3:
	# Vector3(x, y, un-used); arah tegak lurus dihitung terpisah
	var pv := _s1_prog(i)
	var spare := 1.0 - pv * 0.72
	var ang: float = float(S1_ANGLES[i]) * spare
	var bow: float = float(S1_BOW[i]) * (1.0 - pv) * spare * 0.5
	var jit: Vector2 = S1_JIT[i] * (1.0 - pv)
	var nx := cos(ang)
	var ny := sin(ang)
	var bo := sin(PI * t) * bow
	return Vector3(
		S1_END.x + nx * S1_LEN * t - ny * bo + jit.x * t,
		S1_END.y + ny * S1_LEN * t + nx * bo + jit.y * t,
		ang)

func _s1_wire(i: int, side: int, t: float) -> Vector2:
	var pt := _s1_path(i, t)
	var pv := _s1_prog(i)
	var amp := 15.0 * (1.0 - pv * 0.88)
	var frq := (1.0 - pv) * 5.0
	var off := sin(t * frq * TAU + i * 1.7) * amp * float(side)
	# tegak lurus terhadap sudut jalur
	var nx := -sin(pt.z)
	var ny := cos(pt.z)
	return Vector2(pt.x + nx * off, pt.y + ny * off)

func _draw_s1_wires() -> void:
	if _s1_wirecanvas == null:
		return
	var cv := _s1_wirecanvas
	# Jaket PVC = sprite `utp_cable_uncut.png` (cable_img), bukan gambar prosedural.
	# Di sini hanya urat/kawat yang keluar dari ujung jaket.
	var font := ThemeDB.fallback_font

	# Pasangan belum selesai: gambar lilitan; selesai: dua garis lurus
	for i in range(4):
		var col: Color = S1_PAIRS[i]["col"]
		var done := _s1_prog(i) >= 1.0
		if done:
			var a: float = float(S1_ANGLES[i]) * 0.28
			var nx := cos(a)
			var ny := sin(a)
			var px := -ny
			var py := nx
			for s in [1, -1]:
				var off := float(s) * 3.0
				var c2 := Color(0.95, 0.95, 0.95) if s > 0 else col
				var prev := Vector2.ZERO
				for n in range(21):
					var t := float(n) / 20.0
					var pv2 := Vector2(S1_END.x + nx * S1_LEN * t + px * off,
						S1_END.y + ny * S1_LEN * t + py * off)
					if n > 0:
						cv.draw_line(prev, pv2, c2, 5.5, true)
					prev = pv2
		else:
			for s in [1, -1]:
				var c3 := Color(0.95, 0.95, 0.95) if s > 0 else col
				var prev2 := Vector2.ZERO
				for n in range(49):
					var t2 := float(n) / 48.0
					var wp := _s1_wire(i, s, t2)
					if n > 0:
						cv.draw_line(prev2, wp, c3, 5.5, true)
					prev2 = wp

	# Busur progres pasangan yang sedang diusap
	if _s1_active_idx >= 0 and _s1_prog(_s1_active_idx) < 1.0:
		var w := _s1_wire(_s1_active_idx, 1, 0.55)
		var pv3 := _s1_prog(_s1_active_idx)
		var col2: Color = S1_PAIRS[_s1_active_idx]["col"]
		cv.draw_arc(w, 22.0, -PI * 0.5, -PI * 0.5 + pv3 * TAU, 32, col2, 4.0, true)
		cv.draw_arc(w, 22.0, 0.0, TAU, 32, Color(1, 1, 1, 0.18), 1.5, true)

	# Floating chips & overlay guides removed for clean pixel-art canvas view
	pass

func _s1_find_pair(mx: float, my: float) -> int:
	var best := -1
	var bd := 16.0
	for i in range(4):
		if _s1_prog(i) >= 1.0:
			continue
		for n in range(41):
			var t := float(n) / 40.0
			var w := _s1_wire(i, 1, t)
			var d := Vector2(w.x - mx, w.y - my).length()
			if d < bd:
				bd = d
				best = i
	return best

func _on_s1_scrub_input(event: InputEvent) -> void:
	if not is_stripped or is_straightened:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var i := _s1_find_pair(event.position.x, event.position.y)
				if i >= 0:
					_s1_active_idx = i
					_s1_scrub_acc = 0.0
					_s1_last_pos = event.position
					Input.set_default_cursor_shape(Input.CURSOR_DRAG)
					_s1_wirecanvas.queue_redraw()
			else:
				_s1_active_idx = -1
				_s1_scrub_acc = 0.0
				Input.set_default_cursor_shape(Input.CURSOR_ARROW)
				_s1_wirecanvas.queue_redraw()
	elif event is InputEventMouseMotion:
		if _s1_active_idx < 0:
			return
		var cur: Vector2 = event.position
		_s1_scrub_acc += (cur - _s1_last_pos).length()
		_s1_last_pos = cur
		if _s1_scrub_acc >= S1_SCRUB_TARGET:
			_s1_scrub_acc = 0.0
			var key: String = S1_PAIRS[_s1_active_idx]["key"]
			if pair_untwist_counts.get(key, 0) < 3:
				_on_untwist_pair_pressed(key)
				_s1_wirecanvas.queue_redraw()
			if pair_untwist_counts.get(key, 0) >= 3:
				_s1_active_idx = -1
				Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _update_step1_telemetry() -> void:
	if lbl_telemetry_len:
		if strip_length_mm >= 20.0 and strip_length_mm <= 25.0:
			lbl_telemetry_len.text = "Kupas: %.1f mm [OK]" % strip_length_mm
			lbl_telemetry_len.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
		elif strip_length_mm < 20.0:
			lbl_telemetry_len.text = "Kupas: %.1f mm [PENDEK]" % strip_length_mm
			lbl_telemetry_len.add_theme_color_override("font_color", Color(0.95, 0.30, 0.30))
		else:
			lbl_telemetry_len.text = "Kupas: %.1f mm [PANJANG]" % strip_length_mm
			lbl_telemetry_len.add_theme_color_override("font_color", Color(0.95, 0.60, 0.20))

	if lbl_telemetry_pairs:
		var done_count = 0
		for pk in pair_untwist_counts:
			if pair_untwist_counts[pk] >= 3:
				done_count += 1
		lbl_telemetry_pairs.text = "Urai: %d/4 pasang" % done_count
		if done_count == 4:
			lbl_telemetry_pairs.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))

# --- Compatibility Methods for Unit & Headless Tests ---
func _on_strip_jacket_pressed() -> void:
	strip_length_mm = 24.0
	stripper_rotations = 2
	is_stripped = true
	if cable_img:
		var tex_stripped = load("res://assets/sprites/workbench/cable_utp_stripped.png")
		if tex_stripped:
			cable_img.texture = tex_stripped
		cable_img.visible = true
	if wires_container:
		wires_container.visible = true
	if pb_stripper_rotation:
		pb_stripper_rotation.value = 100.0
	if pb_comb_scrub:
		pb_comb_scrub.value = 0.0
	if _s1_wirecanvas:
		_s1_wirecanvas.visible = true
		_s1_wirecanvas.queue_redraw()
	if lbl_step1_cable_status:
		lbl_step1_cable_status.text = "Jaket Terkupas 24.0 mm"
		lbl_step1_cable_status.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	_update_tool_state_for_stage1()
	_update_step1_telemetry()
	_play_sfx("strip")

func _on_untwist_wires_pressed() -> void:
	_on_untwist_all_quick_pressed()
	_on_straighten_wires_pressed()

# ==============================================================================
# STEP 2: SUSUN URUTAN PINOUT & POTONG RATA (FLUSH CUT 12MM)
# ==============================================================================
func _build_step2_sort_and_cut(parent: Control) -> void:
	var hbox = HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 18)
	parent.add_child(hbox)

	# Panel Kiri: Interaksi Slot Kawat & Palet
	var left_panel = Panel.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.3
	var lp_style = StyleBoxFlat.new()
	lp_style.bg_color = Color(0.10, 0.12, 0.16, 0.98)
	lp_style.border_color = Color(0.24, 0.27, 0.34, 1.0)
	lp_style.border_width_left = 1
	lp_style.border_width_right = 1
	lp_style.border_width_top = 1
	lp_style.border_width_bottom = 2
	lp_style.set_corner_radius_all(8)
	left_panel.add_theme_stylebox_override("panel", lp_style)
	hbox.add_child(left_panel)

	var lp_vbox = VBoxContainer.new()
	lp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	lp_vbox.offset_left = 18
	lp_vbox.offset_top = 14
	lp_vbox.offset_right = -18
	lp_vbox.offset_bottom = -14
	lp_vbox.add_theme_constant_override("separation", 10)
	left_panel.add_child(lp_vbox)

	# Baris Tab Ujung A vs Ujung B
	var side_hbox = HBoxContainer.new()
	side_hbox.add_theme_constant_override("separation", 12)
	lp_vbox.add_child(side_hbox)

	btn_side_a = Button.new()
	btn_side_a.text = "[ UJUNG KABEL A (AKTIF) ]"
	btn_side_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_side_a.custom_minimum_size = Vector2(0, 36)
	_style_industrial_button(btn_side_a, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
	btn_side_a.pressed.connect(func(): _select_side("A"))
	side_hbox.add_child(btn_side_a)

	btn_side_b = Button.new()
	btn_side_b.text = "[ UJUNG KABEL B ]"
	btn_side_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_side_b.custom_minimum_size = Vector2(0, 36)
	_style_industrial_button(btn_side_b, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
	btn_side_b.pressed.connect(func(): _select_side("B"))
	side_hbox.add_child(btn_side_b)

	# 8 Slot Pin Kawat
	var slots_hbox = HBoxContainer.new()
	slots_hbox.custom_minimum_size = Vector2(0, 96)
	slots_hbox.add_theme_constant_override("separation", 8)
	lp_vbox.add_child(slots_hbox)

	slot_buttons.clear()
	for i in range(8):
		var slot_btn = Button.new()
		slot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot_btn.text = "Pin %d
[KOSONG]" % (i + 1)
		slot_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		var slot_idx = i
		slot_btn.set_script(WIRE_SLOT_SCRIPT)
		slot_btn.slot_index = slot_idx
		_style_industrial_button(slot_btn, Color(0.07, 0.09, 0.12), Color(0.20, 0.24, 0.32), Color(0.65, 0.72, 0.82))
		slots_hbox.add_child(slot_btn)
		slot_buttons.append(slot_btn)

	# Inisialisasi Tombol Preset Headless (untuk kompabilitas pengujian otomatis)
	var btn_p_b = Button.new()
	btn_p_b.pressed.connect(_on_btn_preset_b_pressed)
	var btn_p_a = Button.new()
	btn_p_a.pressed.connect(_on_btn_preset_a_pressed)
	var btn_auto_straight = Button.new()
	btn_auto_straight.pressed.connect(_auto_wire_straight)
	var btn_auto_cross = Button.new()
	btn_auto_cross.pressed.connect(_auto_wire_crossover)

	# Baris Panduan Interaksi Manual & Reset Pin
	var preset_hbox = HBoxContainer.new()
	preset_hbox.add_theme_constant_override("separation", 8)
	lp_vbox.add_child(preset_hbox)

	lbl_pin_guide = Label.new()
	lbl_pin_guide.text = "[DRAG] Seret kawat dari baki atas ke slot PIN yang warnanya cocok."
	lbl_pin_guide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_pin_guide.add_theme_font_size_override("font_size", 11)
	lbl_pin_guide.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	preset_hbox.add_child(lbl_pin_guide)

	var btn_reset_side = Button.new()
	btn_reset_side.text = "[ KOSONGKAN SLOT ]"
	btn_reset_side.custom_minimum_size = Vector2(160, 32)
	_style_industrial_button(btn_reset_side, Color(0.18, 0.12, 0.14), Color(0.45, 0.22, 0.22), Color(1.0, 0.75, 0.75))
	btn_reset_side.pressed.connect(_reset_current_side)
	preset_hbox.add_child(btn_reset_side)

	# Baki kawat (drag source) - urutan acak, bukan urutan pinout
	var tray_lbl = Label.new()
	tray_lbl.text = "BAKI KAWAT - SERET KE SLOT DI BAWAH:"
	tray_lbl.add_theme_font_size_override("font_size", 12)
	tray_lbl.add_theme_color_override("font_color", Color(0.70, 0.76, 0.85))
	lp_vbox.add_child(tray_lbl)

	var tray_hbox = HBoxContainer.new()
	tray_hbox.custom_minimum_size = Vector2(0, 104)
	tray_hbox.add_theme_constant_override("separation", 10)
	lp_vbox.add_child(tray_hbox)

	palette_buttons.clear()
	wire_chips.clear()
	for w_key in WIRE_TRAY_ORDER:
		var chip = Panel.new()
		chip.set_script(WIRE_CHIP_SCRIPT)
		chip.wire_key = w_key
		chip.wire_label = WIRE_INFO[w_key]["name"]
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.custom_minimum_size = Vector2(0, 100)
		var chip_sb = StyleBoxFlat.new()
		chip_sb.bg_color = Color(0.09, 0.11, 0.15)
		chip_sb.border_color = WIRE_INFO[w_key]["color"].darkened(0.25)
		chip_sb.set_border_width_all(2)
		chip_sb.set_corner_radius_all(6)
		chip.add_theme_stylebox_override("panel", chip_sb)
		var chip_vbox = VBoxContainer.new()
		chip_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		chip_vbox.offset_left = 6
		chip_vbox.offset_top = 6
		chip_vbox.offset_right = -6
		chip_vbox.offset_bottom = -10
		chip_vbox.add_theme_constant_override("separation", 4)
		chip_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(chip_vbox)
		var chip_spr = TextureRect.new()
		chip_spr.custom_minimum_size = Vector2(0, 42)
		chip_spr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chip_spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		chip_spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		chip_spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var chip_tex = load("res://assets/sprites/workbench/stage1/" + WIRE_SPRITE[w_key])
		if chip_tex:
			chip_spr.texture = chip_tex
		chip_vbox.add_child(chip_spr)
		var chip_lbl = Label.new()
		chip_lbl.text = WIRE_INFO[w_key]["name"]
		chip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		chip_lbl.add_theme_font_size_override("font_size", 12)
		chip_lbl.add_theme_color_override("font_color", WIRE_INFO[w_key]["color"].lightened(0.45))
		chip_lbl.clip_text = false
		chip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip_vbox.add_child(chip_lbl)
		chip.connect("press_started", _on_wire_drag_started)
		tray_hbox.add_child(chip)
		wire_chips[w_key] = chip

	# Headless Button Fallback untuk Flush Cut
	btn_flush_cut = Button.new()
	btn_flush_cut.pressed.connect(_on_flush_cut_pressed)

	# Stasiun Pemotong Rata (Flush Cut Station) dengan Gestur Mouse Swipe
	var cut_station_panel = Panel.new()
	cut_station_panel.custom_minimum_size = Vector2(0, 320)
	var csp_style = StyleBoxFlat.new()
	csp_style.bg_color = Color(0.08, 0.10, 0.14, 0.98)
	csp_style.border_color = Color(0.25, 0.30, 0.40)
	csp_style.border_width_left = 1
	csp_style.border_width_right = 1
	csp_style.border_width_top = 1
	csp_style.border_width_bottom = 2
	csp_style.set_corner_radius_all(6)
	cut_station_panel.add_theme_stylebox_override("panel", csp_style)
	lp_vbox.add_child(cut_station_panel)

	var csp_vbox = VBoxContainer.new()
	csp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	csp_vbox.offset_left = 12
	csp_vbox.offset_top = 8
	csp_vbox.offset_right = -12
	csp_vbox.offset_bottom = -8
	csp_vbox.add_theme_constant_override("separation", 6)
	cut_station_panel.add_child(csp_vbox)

	var cut_hdr = HBoxContainer.new()
	cut_hdr.add_theme_constant_override("separation", 10)
	csp_vbox.add_child(cut_hdr)

	var cut_title = Label.new()
	cut_title.text = "[TANG POTONG FLUSH CUT 12 MM]:"
	cut_title.add_theme_font_size_override("font_size", 12)
	cut_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	cut_hdr.add_child(cut_title)

	lbl_flush_cut_hint = Label.new()
	lbl_flush_cut_hint.text = "[MOUSE]: Seret tang potong kiri ke kanan."
	lbl_flush_cut_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_flush_cut_hint.add_theme_font_size_override("font_size", 11)
	lbl_flush_cut_hint.add_theme_color_override("font_color", Color(0.70, 0.76, 0.85))
	cut_hdr.add_child(lbl_flush_cut_hint)

	# Panel swipe garis potong
	var cut_track = Panel.new()
	cut_track.custom_minimum_size = Vector2(900, 264)
	cut_track.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var ct_style = StyleBoxFlat.new()
	ct_style.bg_color = Color(0.04, 0.06, 0.08)
	ct_style.border_color = Color(0.40, 0.25, 0.25) if not is_cut_flush else Color(0.20, 0.50, 0.25)
	ct_style.border_width_left = 1
	ct_style.border_width_right = 1
	ct_style.border_width_top = 1
	ct_style.border_width_bottom = 1
	ct_style.set_corner_radius_all(4)
	cut_track.add_theme_stylebox_override("panel", ct_style)
	csp_vbox.add_child(cut_track)

	# Arena zoom: ujung 8 kawat nyata + penggaris 12 mm + tang potong sungguhan
	var cut_wires = TextureRect.new()
	cut_wires.position = Vector2(120, 60)
	cut_wires.size = Vector2(720, 182)
	cut_wires.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cut_wires.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_cut_end = load("res://assets/sprites/workbench/stage1/cable_end_8wires.png")
	if tex_cut_end:
		cut_wires.texture = tex_cut_end
	cut_wires.mouse_filter = Control.MOUSE_FILTER_PASS
	cut_track.add_child(cut_wires)

	var cut_ruler_lbl = Label.new()
	cut_ruler_lbl.position = Vector2(120, 24)
	cut_ruler_lbl.size = Vector2(720, 18)
	cut_ruler_lbl.text = "PENGGARIS 0-12 mm (merah = batas potong)"
	cut_ruler_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cut_ruler_lbl.add_theme_font_size_override("font_size", 11)
	cut_ruler_lbl.add_theme_color_override("font_color", Color(0.72, 0.82, 0.95))
	cut_ruler_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cut_track.add_child(cut_ruler_lbl)

	var cut_line = ColorRect.new()
	cut_line.size = Vector2(3, 216)
	cut_line.position = Vector2(CUT_LINE_X, 40)
	cut_line.color = Color(0.88, 0.28, 0.28, 0.85) if not is_cut_flush else Color(0.25, 0.90, 0.35, 0.85)
	cut_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cut_track.add_child(cut_line)

	cutter_tool_rect = TextureRect.new()
	cutter_tool_rect.size = Vector2(220, 104)
	cutter_tool_rect.position = Vector2(CUT_MIN_X, 96)
	cutter_tool_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cutter_tool_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_cutter = load("res://assets/sprites/workbench/stage1/tool_flush_cutter.png")
	if not tex_cutter:
		tex_cutter = load("res://assets/sprites/workbench/tool_flush_cutter.png")
	if tex_cutter:
		cutter_tool_rect.texture = tex_cutter
	cutter_tool_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	cutter_tool_rect.gui_input.connect(_on_cutter_track_gui_input)
	cut_track.add_child(cutter_tool_rect)

	var cut_track_lbl = Label.new()
	cut_track_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	cut_track_lbl.offset_left = 520
	cut_track_lbl.offset_top = 222
	cut_track_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	cut_track_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	cut_track_lbl.offset_bottom = -2
	cut_track_lbl.text = "--- GARIS POTONG 12 MM (SERET TANG) --->" if not is_cut_flush else "[OK] DIPOTONG RATA 12 MM"
	cut_track_lbl.add_theme_font_size_override("font_size", 11)
	cut_track_lbl.add_theme_color_override("font_color", Color(1.0, 0.66, 0.55) if not is_cut_flush else Color(0.25, 0.90, 0.35))
	cut_track.add_child(cut_track_lbl)
	lbl_cut_track = cut_track_lbl

	cut_track.gui_input.connect(_on_cutter_track_gui_input)

	# Tombol Navigasi ke Step 3 (Terkunci sampai urutan lengkap dan kawat dipotong rata)
	btn_step2_next = Button.new()
	btn_step2_next.text = "LANJUT: SISIP & CRIMP RJ-45 >>"
	btn_step2_next.custom_minimum_size = Vector2(0, 44)
	btn_step2_next.disabled = true
	_style_industrial_button(btn_step2_next, Color(0.18, 0.24, 0.16), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	btn_step2_next.pressed.connect(func(): _advance_stage(3))
	_add_cta_spacer(lp_vbox)
	lp_vbox.add_child(btn_step2_next)

	# Panel Kanan: Analisis Real-Time & Diagram
	var right_panel = Panel.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rp_style = StyleBoxFlat.new()
	rp_style.bg_color = Color(0.08, 0.10, 0.13, 0.98)
	rp_style.border_color = Color(0.22, 0.25, 0.32, 1.0)
	rp_style.border_width_left = 1
	rp_style.border_width_right = 1
	rp_style.border_width_top = 1
	rp_style.border_width_bottom = 2
	rp_style.set_corner_radius_all(8)
	right_panel.add_theme_stylebox_override("panel", rp_style)
	# layout v2: panel kanan dihapus - arena pakai lebar penuh

	var rp_vbox = VBoxContainer.new()
	rp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	rp_vbox.offset_left = 18
	rp_vbox.offset_top = 14
	rp_vbox.offset_right = -18
	rp_vbox.offset_bottom = -14
	rp_vbox.add_theme_constant_override("separation", 10)
	right_panel.add_child(rp_vbox)

	var s2_title = Label.new()
	s2_title.text = "URUTAN PINOUT KABEL"
	s2_title.add_theme_font_size_override("font_size", 15)
	s2_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	rp_vbox.add_child(s2_title)

	lbl_pinout_status_a = Label.new()
	lbl_pinout_status_a.text = "Status Ujung A: BELUM LENGKAP"
	lbl_pinout_status_a.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	rp_vbox.add_child(lbl_pinout_status_a)

	lbl_pinout_status_b = Label.new()
	lbl_pinout_status_b.text = "Status Ujung B: BELUM LENGKAP"
	lbl_pinout_status_b.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	rp_vbox.add_child(lbl_pinout_status_b)

	lbl_cable_summary = Label.new()
	lbl_cable_summary.text = "Tipe Kabel Terbaca: BELUM LENGKAP"
	lbl_cable_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_cable_summary.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))

	# layout v2: status pinout + tipe kabel jadi chip di baris tab Ujung A/B
	for _lb in [lbl_pinout_status_a, lbl_pinout_status_b, lbl_cable_summary]:
		if _lb.get_parent():
			_lb.get_parent().remove_child(_lb)
		_lb.add_theme_font_size_override("font_size", 11)
		_lb.autowrap_mode = TextServer.AUTOWRAP_OFF
		side_hbox.add_child(_lb)

	var ref_text = RichTextLabel.new()
	ref_text.bbcode_enabled = true
	ref_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ref_text.text = """[b][color=#FFB826]Potong rata 12 mm:[/color][/b] ujung 8 kawat mentok ke dasar pin emas, jaket masuk klem plastik."""
	rp_vbox.add_child(ref_text)

	pinout_ref_img = TextureRect.new()
	pinout_ref_img.custom_minimum_size = Vector2(0, 48)
	pinout_ref_img.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	pinout_ref_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_pinout = load("res://assets/sprites/workbench/wire_pinout_t568b.png")
	if tex_pinout:
		pinout_ref_img.texture = tex_pinout
	# layout v2: referensi pinout + aturan potong pindah ke arena kiri (panel kanan dibuang)
	var ref_row = HBoxContainer.new()
	ref_row.add_theme_constant_override("separation", 14)
	ref_row.custom_minimum_size = Vector2(0, 132)
	lp_vbox.add_child(ref_row)
	lp_vbox.move_child(ref_row, slots_hbox.get_index() + 1)
	pinout_ref_img.custom_minimum_size = Vector2(640, 128)
	pinout_ref_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pinout_ref_img.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pinout_ref_img.visible = false
	ref_row.add_child(pinout_ref_img)
	var ref_lbl = RichTextLabel.new()
	ref_lbl.bbcode_enabled = true
	ref_lbl.scroll_active = false
	ref_lbl.fit_content = true
	ref_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ref_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ref_lbl.add_theme_font_size_override("normal_font_size", 15)
	ref_lbl.add_theme_color_override("default_color", Color(0.92, 0.96, 1.0))
	var ref_bb := "[b][color=#FFC24D]T568B[/color][/b]  "
	for pi in range(8):
		var wire: String = T568B_PINOUT[pi]
		var wc: Color = WIRE_INFO[wire]["color"].lightened(0.35)
		ref_bb += "[color=#%s]%d[/color][color=#C8D2E4] %s[/color]%s" % [
			wc.to_html(false), pi + 1, WIRE_INFO[wire]["name"],
			"   " if pi < 7 else ""
		]
	ref_lbl.text = ref_bb
	ref_row.add_child(ref_lbl)
	if ref_text.get_parent():
		ref_text.get_parent().remove_child(ref_text)
	ref_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ref_row.add_child(ref_text)

func _layout_stage1_canvas() -> void:
	# Satu-satunya sumber layout: skala panggung desain 520x292 agar PAS di kanvas.
	# Tidak ada koordinat absolut yang bisa meledak keluar kanvas (bug HUD kepotong/mengambang).
	if _s1_stage == null or _s1_canvas == null:
		return
	var w: float = _s1_canvas.size.x
	var h: float = _s1_canvas.size.y
	if w < 100.0 or h < 60.0:
		return
	var dw: float = _s1_stage.custom_minimum_size.x
	var dh: float = _s1_stage.custom_minimum_size.y
	# 8px margin kiri/kanan, 6px atas/bawah
	var s: float = minf((w - 16.0) / dw, (h - 12.0) / dh)
	s = clampf(s, 0.5, 2.6)
	_s1_scale = s
	_s1_stage.scale = Vector2(s, s)
	_s1_stage.position = Vector2(
		roundf((w - dw * s) * 0.5),
		roundf((h - dh * s) * 0.5))
	_s1_canvas.clip_contents = true

func _on_cutter_track_gui_input(event: InputEvent) -> void:
	if _get_side_standard(slots_a) == "BELUM LENGKAP" or _get_side_standard(slots_b) == "BELUM LENGKAP":
		return
	if is_cut_flush:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				cutter_drag_active = true
				cutter_drag_start_x = event.position.x
			else:
				cutter_drag_active = false
	elif event is InputEventMouseMotion and cutter_drag_active:
		var delta_x = event.position.x - cutter_drag_start_x
		if cutter_tool_rect:
			cutter_tool_rect.position.x = clampf(CUT_MIN_X + delta_x, CUT_MIN_X, CUT_MAX_X)
		if delta_x > 75.0:
			cutter_drag_active = false
			_on_flush_cut_pressed()

func _on_flush_cut_pressed() -> void:
	if _get_side_standard(slots_a) == "BELUM LENGKAP" or _get_side_standard(slots_b) == "BELUM LENGKAP":
		if lbl_flush_cut_hint:
			lbl_flush_cut_hint.text = "[TERTAHAN] Urutkan dulu pinout Ujung A & B, baru boleh potong."
			lbl_flush_cut_hint.add_theme_color_override("font_color", Color(1.0, 0.55, 0.4))
		return
	is_cut_flush = true
	if cutter_tool_rect:
		cutter_tool_rect.position.x = CUT_MAX_X
	if btn_flush_cut:
		btn_flush_cut.text = "[OK] DIPOTONG RATA 12 MM"
		btn_flush_cut.add_theme_color_override("font_color", Color(0.3, 1.0, 0.4))
	if lbl_cut_track:
		lbl_cut_track.text = "[OK] DIPOTONG RATA 12 MM"
		lbl_cut_track.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	if lbl_flush_cut_hint:
		lbl_flush_cut_hint.text = "[SELESAI]: Kawat rata, siap masuk RJ-45."
		lbl_flush_cut_hint.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	_play_sfx("cut_flush")
	_play_sfx("snip")
	_update_pinout_analysis()

# ==============================================================================
# STEP 3: SISIPKAN KE MODULAR JACK 8P8C & CRIMPING DENGAN TANG
# ==============================================================================
func _build_step3_crimping(parent: Control) -> void:
	var hbox = HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 18)
	parent.add_child(hbox)

	# Panel Kiri: Kontrol & Status Crimping Dua Ujung
	var left_panel = Panel.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.1
	var lp_style = StyleBoxFlat.new()
	lp_style.bg_color = Color(0.10, 0.12, 0.16, 0.98)
	lp_style.border_color = Color(0.24, 0.27, 0.34, 1.0)
	lp_style.border_width_left = 1
	lp_style.border_width_right = 1
	lp_style.border_width_top = 1
	lp_style.border_width_bottom = 2
	lp_style.set_corner_radius_all(8)
	left_panel.add_theme_stylebox_override("panel", lp_style)
	hbox.add_child(left_panel)

	var lp_vbox = VBoxContainer.new()
	lp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	lp_vbox.offset_left = 20
	lp_vbox.offset_top = 16
	lp_vbox.offset_right = -20
	lp_vbox.offset_bottom = -16
	lp_vbox.add_theme_constant_override("separation", 12)
	left_panel.add_child(lp_vbox)

	var c_title = Label.new()
	c_title.text = "TAHAP 3: SISIP & CRIMP RJ-45 (8P8C)"
	c_title.add_theme_font_size_override("font_size", 16)
	c_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	lp_vbox.add_child(c_title)

	# Card Ujung A
	crimp_card_a = Panel.new()
	crimp_card_a.custom_minimum_size = Vector2(0, 85)
	var ca_style = StyleBoxFlat.new()
	ca_style.bg_color = Color(0.07, 0.09, 0.12)
	ca_style.border_color = Color(0.22, 0.26, 0.34)
	ca_style.border_width_left = 2
	ca_style.border_width_right = 1
	ca_style.border_width_top = 1
	ca_style.border_width_bottom = 1
	ca_style.set_corner_radius_all(6)
	crimp_card_a.add_theme_stylebox_override("panel", ca_style)
	lp_vbox.add_child(crimp_card_a)

	var ca_hbox = HBoxContainer.new()
	ca_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	ca_hbox.offset_left = 14
	ca_hbox.offset_right = -14
	ca_hbox.add_theme_constant_override("separation", 12)
	crimp_card_a.add_child(ca_hbox)

	plug_img_a = TextureRect.new()
	plug_img_a.custom_minimum_size = Vector2(40, 48)
	plug_img_a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plug_img_a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if tex_plug_inserted:
		plug_img_a.texture = tex_plug_inserted
	ca_hbox.add_child(plug_img_a)

	var ca_vbox = VBoxContainer.new()
	ca_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ca_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	ca_hbox.add_child(ca_vbox)

	var ca_lbl = Label.new()
	ca_lbl.text = "KONEKTOR RJ-45: UJUNG A"
	ca_lbl.add_theme_font_size_override("font_size", 14)
	ca_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	ca_vbox.add_child(ca_lbl)

	lbl_crimp_status_a = Label.new()
	lbl_crimp_status_a.text = "Status: Belum Dicrimp"
	lbl_crimp_status_a.add_theme_font_size_override("font_size", 12)
	lbl_crimp_status_a.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	ca_vbox.add_child(lbl_crimp_status_a)

	# Tombol Crimp Ujung A (interaktif)
	btn_crimp_a = Button.new()
	btn_crimp_a.text = "CRIMP UJUNG A"
	btn_crimp_a.custom_minimum_size = Vector2(120, 34)
	btn_crimp_a.pressed.connect(func(): _crimp_side("A"))
	btn_crimp_a.visible = false # drag tuas = satu-satunya jalur
	_style_industrial_button(btn_crimp_a, Color(0.12, 0.15, 0.20), Color(0.30, 0.62, 0.30), Color(0.85, 1.0, 0.85))
	ca_hbox.add_child(btn_crimp_a)

	# Card Ujung B
	crimp_card_b = Panel.new()
	crimp_card_b.custom_minimum_size = Vector2(0, 85)
	var cb_style = StyleBoxFlat.new()
	cb_style.bg_color = Color(0.07, 0.09, 0.12)
	cb_style.border_color = Color(0.22, 0.26, 0.34)
	cb_style.border_width_left = 2
	cb_style.border_width_right = 1
	cb_style.border_width_top = 1
	cb_style.border_width_bottom = 1
	cb_style.set_corner_radius_all(6)
	crimp_card_b.add_theme_stylebox_override("panel", cb_style)
	lp_vbox.add_child(crimp_card_b)

	var cb_hbox = HBoxContainer.new()
	cb_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	cb_hbox.offset_left = 14
	cb_hbox.offset_right = -14
	cb_hbox.add_theme_constant_override("separation", 12)
	crimp_card_b.add_child(cb_hbox)

	plug_img_b = TextureRect.new()
	plug_img_b.custom_minimum_size = Vector2(40, 48)
	plug_img_b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plug_img_b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if tex_plug_inserted:
		plug_img_b.texture = tex_plug_inserted
	cb_hbox.add_child(plug_img_b)

	var cb_vbox = VBoxContainer.new()
	cb_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cb_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	cb_hbox.add_child(cb_vbox)

	var cb_lbl = Label.new()
	cb_lbl.text = "KONEKTOR RJ-45: UJUNG B"
	cb_lbl.add_theme_font_size_override("font_size", 14)
	cb_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	cb_vbox.add_child(cb_lbl)

	lbl_crimp_status_b = Label.new()
	lbl_crimp_status_b.text = "Status: Belum Dicrimp"
	lbl_crimp_status_b.add_theme_font_size_override("font_size", 12)
	lbl_crimp_status_b.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	cb_vbox.add_child(lbl_crimp_status_b)

	# Tombol Crimp Ujung B (interaktif)
	btn_crimp_b = Button.new()
	btn_crimp_b.text = "CRIMP UJUNG B"
	btn_crimp_b.custom_minimum_size = Vector2(120, 34)
	btn_crimp_b.pressed.connect(func(): _crimp_side("B"))
	btn_crimp_b.visible = false
	_style_industrial_button(btn_crimp_b, Color(0.12, 0.15, 0.20), Color(0.30, 0.62, 0.30), Color(0.85, 1.0, 0.85))
	cb_hbox.add_child(btn_crimp_b)

	# Tombol Headless Crimp Kedua Ujung Sekaligus (untuk unit test)
	btn_crimp_both = Button.new()
	btn_crimp_both.pressed.connect(_crimp_both_sides)
	btn_crimp_both.visible = false

	# Tombol Navigasi ke Step 4 (Terkunci sampai kedua ujung dicrimp)
	btn_step3_next = Button.new()
	btn_step3_next.text = "LANJUT: UJI LAN TESTER (STEP 4) >>"
	btn_step3_next.custom_minimum_size = Vector2(0, 44)
	btn_step3_next.disabled = true
	_style_industrial_button(btn_step3_next, Color(0.18, 0.24, 0.16), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	btn_step3_next.pressed.connect(func(): _advance_stage(4))
	_add_cta_spacer(lp_vbox)
	lp_vbox.add_child(btn_step3_next)

	# Panel Kanan: Visual Tang Crimping & Panduan SOP
	var right_panel = Panel.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rp_style = StyleBoxFlat.new()
	rp_style.bg_color = Color(0.08, 0.10, 0.13, 0.98)
	rp_style.border_color = Color(0.22, 0.25, 0.32, 1.0)
	rp_style.border_width_left = 1
	rp_style.border_width_right = 1
	rp_style.border_width_top = 1
	rp_style.border_width_bottom = 2
	rp_style.set_corner_radius_all(8)
	right_panel.add_theme_stylebox_override("panel", rp_style)
	# layout v2: panel kanan dihapus - arena pakai lebar penuh

	var rp_vbox = VBoxContainer.new()
	rp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	rp_vbox.offset_left = 18
	rp_vbox.offset_top = 14
	rp_vbox.offset_right = -18
	rp_vbox.offset_bottom = -14
	rp_vbox.add_theme_constant_override("separation", 10)
	right_panel.add_child(rp_vbox)

	var tool_title = Label.new()
	tool_title.text = "TANG CRIMPING 8P8C"
	tool_title.add_theme_font_size_override("font_size", 15)
	tool_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	# layout v2: judul alat tidak dipakai (arena punya label sendiri)

	# Arena zoom: konektor RJ-45 nyata + 8 kawat + tang crimping
	# layout v2: arena + tang + tuas ratchet disusun satu baris di panel kiri
	var crimp_row = HBoxContainer.new()
	crimp_row.add_theme_constant_override("separation", 12)
	crimp_row.custom_minimum_size = Vector2(0, 252)
	lp_vbox.add_child(crimp_row)
	lp_vbox.move_child(crimp_row, btn_step3_next.get_index())
	var crimp_arena = Panel.new()
	crimp_arena.custom_minimum_size = Vector2(560, 250)
	crimp_arena.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cra_style = StyleBoxFlat.new()
	cra_style.bg_color = Color(0.05, 0.07, 0.10)
	cra_style.border_color = Color(0.26, 0.30, 0.38)
	cra_style.set_corner_radius_all(6)
	crimp_arena.add_theme_stylebox_override("panel", cra_style)
	crimp_row.add_child(crimp_arena)

	var cra_lbl = Label.new()
	cra_lbl.position = Vector2(12, 6)
	cra_lbl.size = Vector2(560, 18)
	cra_lbl.text = "ARENA ZOOM: SISIP 8 KAWAT, TEKAN TUAS"
	cra_lbl.add_theme_font_size_override("font_size", 11)
	cra_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	crimp_arena.add_child(cra_lbl)

	var cra_wires = TextureRect.new()
	cra_wires.position = Vector2(6, 74)
	cra_wires.size = Vector2(330, 150)
	cra_wires.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cra_wires.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_cra_w = load("res://assets/sprites/workbench/stage1/cable_end_8wires.png")
	if tex_cra_w:
		cra_wires.texture = tex_cra_w
	crimp_arena.add_child(cra_wires)

	var cra_plug = TextureRect.new()
	cra_plug.position = Vector2(320, 44)
	cra_plug.size = Vector2(190, 130)
	cra_plug.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cra_plug.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_cra_p = load("res://assets/sprites/workbench/stage1/rj45_plug.png")
	if tex_cra_p:
		cra_plug.texture = tex_cra_p
	crimp_arena.add_child(cra_plug)

	var cra_tool = TextureRect.new()
	cra_tool.position = Vector2(300, 148)
	cra_tool.size = Vector2(240, 84)
	cra_tool.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cra_tool.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cra_tool.modulate = Color(1, 1, 1, 0.95)
	var tex_cra_t = load("res://assets/sprites/workbench/tools/tool_crimper_idle.png")
	if tex_cra_t:
		cra_tool.texture = tex_cra_t
	crimp_arena.add_child(cra_tool)

	crimp_tool_rect = TextureRect.new()
	crimp_tool_rect.custom_minimum_size = Vector2(230, 150)
	crimp_tool_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	crimp_tool_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	crimp_tool_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_crimp_main = load("res://assets/sprites/workbench/tools/tool_crimper_idle.png")
	if tex_crimp_main:
		crimp_tool_rect.texture = tex_crimp_main
	elif tex_crimper_open:
		crimp_tool_rect.texture = tex_crimper_open
	else:
		var crimp_tex = load("res://assets/sprites/workbench/tools/tool_crimper_idle.png")
		if crimp_tex:
			crimp_tool_rect.texture = crimp_tex
	crimp_row.add_child(crimp_tool_rect)

	# Stasiun Tuas Penekanan Ratchet Tang Crimping
	var crimp_lever_box = Panel.new()
	crimp_lever_box.custom_minimum_size = Vector2(500, 150)
	crimp_lever_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var clb_style = StyleBoxFlat.new()
	clb_style.bg_color = Color(0.06, 0.08, 0.11)
	clb_style.border_color = Color(0.24, 0.28, 0.36)
	clb_style.border_width_left = 1
	clb_style.border_width_right = 1
	clb_style.border_width_top = 1
	clb_style.border_width_bottom = 2
	clb_style.set_corner_radius_all(6)
	crimp_lever_box.add_theme_stylebox_override("panel", clb_style)
	crimp_row.add_child(crimp_lever_box)

	var clb_vbox = VBoxContainer.new()
	clb_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	clb_vbox.offset_left = 12
	clb_vbox.offset_top = 8
	clb_vbox.offset_right = -12
	clb_vbox.offset_bottom = -8
	clb_vbox.add_theme_constant_override("separation", 6)
	clb_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	crimp_lever_box.add_child(clb_vbox)

	var clb_hdr = HBoxContainer.new()
	clb_hdr.mouse_filter = Control.MOUSE_FILTER_PASS
	clb_hdr.add_theme_constant_override("separation", 10)
	clb_vbox.add_child(clb_hdr)

	var clb_title = Label.new()
	clb_title.text = "TUAS CRIMPER:"
	clb_title.add_theme_font_size_override("font_size", 12)
	clb_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	clb_hdr.add_child(clb_title)

	lbl_crimp_gesture_hint = Label.new()
	lbl_crimp_gesture_hint.text = "seret tuas ke bawah"
	lbl_crimp_gesture_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_crimp_gesture_hint.add_theme_font_size_override("font_size", 11)
	lbl_crimp_gesture_hint.add_theme_color_override("font_color", Color(0.70, 0.76, 0.85))
	clb_hdr.add_child(lbl_crimp_gesture_hint)

	pb_crimp_pressure = ProgressBar.new()
	pb_crimp_pressure.custom_minimum_size = Vector2(0, 24)
	pb_crimp_pressure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pb_crimp_pressure.max_value = 100.0
	pb_crimp_pressure.value = 0.0
	var pb_c_bg = StyleBoxFlat.new()
	pb_c_bg.bg_color = Color(0.04, 0.05, 0.07)
	pb_c_bg.border_color = Color(0.20, 0.24, 0.30)
	pb_c_bg.set_corner_radius_all(4)
	var pb_c_fg = StyleBoxFlat.new()
	pb_c_fg.bg_color = Color(0.85, 0.65, 0.20)
	pb_c_fg.set_corner_radius_all(4)
	pb_crimp_pressure.add_theme_stylebox_override("background", pb_c_bg)
	pb_crimp_pressure.add_theme_stylebox_override("fill", pb_c_fg)
	clb_vbox.add_child(pb_crimp_pressure)

	crimp_lever_box.gui_input.connect(_on_crimp_lever_gui_input)

	var crimp_info = RichTextLabel.new()
	crimp_info.bbcode_enabled = true
	crimp_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	crimp_info.text = """[b][color=#FFB826]Crimping:[/color][/b] 8 kontak emas menusuk kawat; jaket terjepit strain relief.
[color=#EF4444]Gagal:[/color] kontak putus = kawat kurang mentok • kabel lepas = jaket tak masuk konektor."""
	# layout v2: catatan crimping jadi strip ringkas di bawah baris arena
	crimp_info.custom_minimum_size = Vector2(0, 44)
	crimp_info.add_theme_constant_override("line_separation", 6)
	crimp_info.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	lp_vbox.add_child(crimp_info)
	lp_vbox.move_child(crimp_info, btn_step3_next.get_index())

# ==============================================================================
# STEP 4: UJI LAN TESTER (SEQUENCER 8-LED CONTINUITY CHECK)
# ==============================================================================
func _build_step4_tester(parent: Control) -> void:
	var hbox = HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 18)
	parent.add_child(hbox)

	# Panel Kiri: Unit Master & Remote Tester
	var left_panel = Panel.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.2
	var lp_style = StyleBoxFlat.new()
	lp_style.bg_color = Color(0.10, 0.12, 0.16, 0.98)
	lp_style.border_color = Color(0.24, 0.27, 0.34, 1.0)
	lp_style.border_width_left = 1
	lp_style.border_width_right = 1
	lp_style.border_width_top = 1
	lp_style.border_width_bottom = 2
	lp_style.set_corner_radius_all(8)
	left_panel.add_theme_stylebox_override("panel", lp_style)
	hbox.add_child(left_panel)

	var lp_vbox = VBoxContainer.new()
	lp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	lp_vbox.offset_left = 18
	lp_vbox.offset_top = 14
	lp_vbox.offset_right = -18
	lp_vbox.offset_bottom = -14
	lp_vbox.add_theme_constant_override("separation", 10)
	left_panel.add_child(lp_vbox)

	var t_title = Label.new()
	t_title.text = "TAHAP 4: UJI LAN TESTER"
	t_title.add_theme_font_size_override("font_size", 16)
	t_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	lp_vbox.add_child(t_title)

	# Meja uji nyata: kabel patch RJ-45 + switch
	var test_bench = Panel.new()
	test_bench.custom_minimum_size = Vector2(0, 150)
	var tb_style = StyleBoxFlat.new()
	tb_style.bg_color = Color(0.05, 0.07, 0.10)
	tb_style.border_color = Color(0.26, 0.30, 0.38)
	tb_style.set_corner_radius_all(6)
	test_bench.add_theme_stylebox_override("panel", tb_style)
	lp_vbox.add_child(test_bench)

	var tb_lbl2 = Label.new()
	tb_lbl2.position = Vector2(12, 4)
	tb_lbl2.size = Vector2(620, 18)
	tb_lbl2.text = "MEJA UJI: SERET STEKER RJ-45 KE PORT UNIT TESTER (klik steker lagi = cabut)"
	tb_lbl2.add_theme_font_size_override("font_size", 11)
	tb_lbl2.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	test_bench.add_child(tb_lbl2)

	var tb_cable = TextureRect.new()
	tb_cable.position = Vector2(20, 30)
	tb_cable.size = Vector2(430, 110)
	tb_cable.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tb_cable.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_tb_c = load("res://assets/sprites/workbench/stage1/lan_cable_patch.png")
	if tex_tb_c:
		tb_cable.texture = tex_tb_c
	test_bench.add_child(tb_cable)

	var tb_sw = TextureRect.new()
	tb_sw.position = Vector2(470, 34)
	tb_sw.size = Vector2(230, 104)
	tb_sw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tb_sw.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_tb_s = load("res://assets/sprites/workbench/tools/lan_switch_link.png")
	if tex_tb_s:
		tb_sw.texture = tex_tb_s
	test_bench.add_child(tb_sw)

	# Steker RJ-45 yang bisa DISERET (drag) ke unit tester.
	s4_tex_plug = load("res://assets/sprites/workbench/stage1/rj45_plug.png")
	var tb_plug = TextureRect.new()
	tb_plug.position = Vector2(168, 78)
	tb_plug.size = Vector2(110, 66)
	tb_plug.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tb_plug.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if s4_tex_plug:
		tb_plug.texture = s4_tex_plug
	tb_plug.mouse_filter = Control.MOUSE_FILTER_STOP
	tb_plug.tooltip_text = "SERET steker ini ke MASTER UNIT / REMOTE TERMINATOR"
	tb_plug.gui_input.connect(_on_s4_plug_input)
	test_bench.add_child(tb_plug)
	s4_plug_src = tb_plug

	var tb_plug_hint = Label.new()
	tb_plug_hint.position = Vector2(300, 112)
	tb_plug_hint.size = Vector2(330, 32)
	tb_plug_hint.text = "SERET STEKER -> PORT UNIT TESTER (bukan klik tombol)"
	tb_plug_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tb_plug_hint.add_theme_font_size_override("font_size", 10)
	tb_plug_hint.add_theme_color_override("font_color", Color(0.6, 0.85, 1.0))
	test_bench.add_child(tb_plug_hint)

	# Baris Dua Tester Unit
	var tester_units_hbox = HBoxContainer.new()
	tester_units_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tester_units_hbox.add_theme_constant_override("separation", 14)
	lp_vbox.add_child(tester_units_hbox)
	s4_units_hbox = tester_units_hbox

	# Unit Master
	var master_panel = Panel.new()
	master_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mp_style = StyleBoxFlat.new()
	mp_style.bg_color = Color(0.06, 0.08, 0.11)
	mp_style.border_color = Color(0.22, 0.26, 0.34)
	mp_style.border_width_top = 2
	mp_style.border_width_left = 1
	mp_style.border_width_right = 1
	mp_style.border_width_bottom = 1
	mp_style.set_corner_radius_all(6)
	master_panel.add_theme_stylebox_override("panel", mp_style)
	tester_units_hbox.add_child(master_panel)

	var mp_vbox = VBoxContainer.new()
	mp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	mp_vbox.offset_left = 12
	mp_vbox.offset_top = 10
	mp_vbox.offset_right = -12
	mp_vbox.offset_bottom = -10
	mp_vbox.add_theme_constant_override("separation", 4)
	master_panel.add_child(mp_vbox)

	var mp_lbl = Label.new()
	mp_lbl.text = "MASTER UNIT (TX)"
	mp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_lbl.add_theme_font_size_override("font_size", 14)
	mp_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	mp_vbox.add_child(mp_lbl)

	master_tex_rect = TextureRect.new()
	master_tex_rect.custom_minimum_size = Vector2(0, 260)
	master_tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	master_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_m = load("res://assets/sprites/workbench/tools/lan_tester_master_0.png")
	if not tex_m:
		tex_m = load("res://assets/sprites/workbench/tools/lan_tester_master_0.png")
	if tex_m:
		master_tex_rect.texture = tex_m
	mp_vbox.add_child(master_tex_rect)

	master_leds.clear()
	master_labels.clear()
	# LED menyatu DI SPRITE (frame bertukar = kedip), tanpa baris indikator terpisah di bawah.
	lbl_master_readout = Label.new()
	lbl_master_readout.text = "PIN -- MENUNGGU UJI"
	lbl_master_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_master_readout.add_theme_font_size_override("font_size", 12)
	lbl_master_readout.add_theme_color_override("font_color", Color(0.75, 0.82, 0.92))
	mp_vbox.add_child(lbl_master_readout)

	# Unit Remote
	var remote_panel = Panel.new()
	remote_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rem_style = StyleBoxFlat.new()
	rem_style.bg_color = Color(0.06, 0.08, 0.11)
	rem_style.border_color = Color(0.22, 0.26, 0.34)
	rem_style.border_width_top = 2
	rem_style.border_width_left = 1
	rem_style.border_width_right = 1
	rem_style.border_width_bottom = 1
	rem_style.set_corner_radius_all(6)
	remote_panel.add_theme_stylebox_override("panel", rem_style)
	tester_units_hbox.add_child(remote_panel)

	var rem_vbox = VBoxContainer.new()
	rem_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	rem_vbox.offset_left = 12
	rem_vbox.offset_top = 10
	rem_vbox.offset_right = -12
	rem_vbox.offset_bottom = -10
	rem_vbox.add_theme_constant_override("separation", 4)
	remote_panel.add_child(rem_vbox)

	var rem_lbl = Label.new()
	rem_lbl.text = "REMOTE TERMINATOR (RX)"
	rem_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rem_lbl.add_theme_font_size_override("font_size", 14)
	rem_lbl.add_theme_color_override("font_color", Color(0.2, 0.8, 1.0))
	rem_vbox.add_child(rem_lbl)

	remote_tex_rect = TextureRect.new()
	remote_tex_rect.custom_minimum_size = Vector2(0, 260)
	remote_tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	remote_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_r = load("res://assets/sprites/workbench/tools/lan_remote_0.png")
	if not tex_r:
		tex_r = load("res://assets/sprites/workbench/lan_tester.png")
	if tex_r:
		remote_tex_rect.texture = tex_r
	rem_vbox.add_child(remote_tex_rect)

	remote_leds.clear()
	remote_labels.clear()
	# LED menyatu DI SPRITE: baca frame lan_remote_N.png (N = jumlah LED menyala).
	lbl_remote_readout = Label.new()
	lbl_remote_readout.text = "PIN -- MENUNGGU UJI"
	lbl_remote_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_remote_readout.add_theme_font_size_override("font_size", 12)
	lbl_remote_readout.add_theme_color_override("font_color", Color(0.75, 0.82, 0.92))
	rem_vbox.add_child(lbl_remote_readout)

	lbl_tester_cable_link = Label.new()
	lbl_tester_cable_link.text = "[ KABEL BELUM DICOLOK KE TESTER ]"
	lbl_tester_cable_link.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_tester_cable_link.add_theme_font_size_override("font_size", 11)
	lbl_tester_cable_link.add_theme_color_override("font_color", Color(0.65, 0.70, 0.80))
	lp_vbox.add_child(lbl_tester_cable_link)

	# Kontrol Tombol Tester
	var ctrl_hbox = HBoxContainer.new()
	ctrl_hbox.add_theme_constant_override("separation", 10)
	lp_vbox.add_child(ctrl_hbox)

	btn_plug_tester = Button.new()
	btn_plug_tester.text = "[+] COLOKKAN / SERET STEKER"
	btn_plug_tester.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_industrial_button(btn_plug_tester, Color(0.14, 0.18, 0.25), Color(0.35, 0.45, 0.60), Color(0.9, 0.95, 1.0))
	btn_plug_tester.pressed.connect(_toggle_plug_tester)
	btn_plug_tester.visible = false # wajib drag steker ke port
	ctrl_hbox.add_child(btn_plug_tester)

	btn_start_tester = Button.new()
	btn_start_tester.text = "[>] RUN TEST (SWEEP)"
	btn_start_tester.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_start_tester.disabled = true
	_style_industrial_button(btn_start_tester, Color(0.16, 0.22, 0.18), Color(0.28, 0.65, 0.35), Color(0.85, 1.0, 0.85))
	btn_start_tester.pressed.connect(_start_tester_cycle)
	ctrl_hbox.add_child(btn_start_tester)

	btn_speed_tester = Button.new()
	btn_speed_tester.text = "SPEED: NORMAL"
	btn_speed_tester.custom_minimum_size = Vector2(130, 0)
	_style_industrial_button(btn_speed_tester, Color(0.12, 0.15, 0.20), Color(0.25, 0.30, 0.40), Color(0.8, 0.85, 0.95))
	btn_speed_tester.pressed.connect(_toggle_tester_speed)
	ctrl_hbox.add_child(btn_speed_tester)

	# Tombol Navigasi ke Step 5 (Terkunci sampai hasil pengujian tester lulus)
	btn_step4_next = Button.new()
	btn_step4_next.text = "LANJUT: INTERKONEKSI DUAL LAPTOP (STEP 5) >>"
	btn_step4_next.custom_minimum_size = Vector2(0, 44)
	btn_step4_next.disabled = true
	_style_industrial_button(btn_step4_next, Color(0.18, 0.24, 0.16), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	btn_step4_next.pressed.connect(func(): _advance_stage(5))
	_add_cta_spacer(lp_vbox)
	lp_vbox.add_child(btn_step4_next)

	# Panel Kanan: Log Hasil Tester & Panduan
	var right_panel = Panel.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rp_style = StyleBoxFlat.new()
	rp_style.bg_color = Color(0.08, 0.10, 0.13, 0.98)
	rp_style.border_color = Color(0.22, 0.25, 0.32, 1.0)
	rp_style.border_width_left = 1
	rp_style.border_width_right = 1
	rp_style.border_width_top = 1
	rp_style.border_width_bottom = 2
	rp_style.set_corner_radius_all(8)
	right_panel.add_theme_stylebox_override("panel", rp_style)
	# layout v2: panel kanan dihapus - arena pakai lebar penuh

	var rp_vbox = VBoxContainer.new()
	rp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	rp_vbox.offset_left = 18
	rp_vbox.offset_top = 14
	rp_vbox.offset_right = -18
	rp_vbox.offset_bottom = -14
	rp_vbox.add_theme_constant_override("separation", 10)
	right_panel.add_child(rp_vbox)

	var log_title = Label.new()
	log_title.text = "LOG HASIL DIAGNOSTIK LAN TESTER"
	log_title.add_theme_font_size_override("font_size", 15)
	log_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	rp_vbox.add_child(log_title)

	lbl_tester_result = Label.new()
	lbl_tester_result.text = "Status: Belum diuji. Colok kabel, lalu RUN TEST."
	lbl_tester_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_tester_result.add_theme_color_override("font_color", Color(0.75, 0.82, 0.92))
	rp_vbox.add_child(lbl_tester_result)

	log_tester_text = RichTextLabel.new()
	log_tester_text.bbcode_enabled = true
	log_tester_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_tester_text.text = """[color=#94A3B8]Baca LED:[/color] 1-8 sejajar = straight • 1-3/2-6 bertukar = crossover • mati/lompat = miswire."""
	# layout v2: log tester jadi strip ringkas di panel kiri
	log_tester_text.custom_minimum_size = Vector2(0, 76)
	log_tester_text.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	lp_vbox.add_child(log_tester_text)
	lp_vbox.move_child(log_tester_text, btn_step4_next.get_index())

	if lbl_tester_result.get_parent():
		lbl_tester_result.get_parent().remove_child(lbl_tester_result)
	lbl_tester_result.add_theme_font_size_override("font_size", 11)
	lbl_tester_result.autowrap_mode = TextServer.AUTOWRAP_OFF
	lp_vbox.add_child(lbl_tester_result)
	lp_vbox.move_child(lbl_tester_result, log_tester_text.get_index())

# ==============================================================================
# STEP 5: INTERKONEKSI DUAL LAPTOP, CMD PING, SMB FILE TRANSFER & REWARD
# ==============================================================================
func _build_step5_dual_laptop_interconnect(parent: Control) -> void:
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	parent.add_child(vbox)

	# 1. Baris Atas: Visual Stasiun Dua Laptop & Kabel Interkoneksi
	var station_panel = Panel.new()
	station_panel.custom_minimum_size = Vector2(0, 366)
	var sp_style = StyleBoxFlat.new()
	sp_style.bg_color = Color(0.10, 0.12, 0.16, 0.98)
	sp_style.border_color = Color(0.24, 0.27, 0.34, 1.0)
	sp_style.border_width_left = 1
	sp_style.border_width_right = 1
	sp_style.border_width_top = 1
	sp_style.border_width_bottom = 2
	sp_style.set_corner_radius_all(8)
	station_panel.add_theme_stylebox_override("panel", sp_style)
	vbox.add_child(station_panel)

	# Meja rangkaian nyata: kabel patch RJ-45 + switch antar dua laptop
	var net_bench = Panel.new()
	net_bench.custom_minimum_size = Vector2(0, 188)
	var nb_style = StyleBoxFlat.new()
	nb_style.bg_color = Color(0.05, 0.07, 0.10)
	nb_style.border_color = Color(0.26, 0.30, 0.38)
	nb_style.set_corner_radius_all(6)
	net_bench.add_theme_stylebox_override("panel", nb_style)
	vbox.add_child(net_bench)

	var nb_lbl = Label.new()
	nb_lbl.position = Vector2(12, 6)
	nb_lbl.size = Vector2(900, 18)
	nb_lbl.text = "MEJA RANGKAIAN: SERET KONEKTOR RJ-45 KE PORT"
	nb_lbl.add_theme_font_size_override("font_size", 11)
	nb_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	net_bench.add_child(nb_lbl)

	var nb_cable = TextureRect.new()
	nb_cable.position = Vector2(30, 40)
	nb_cable.size = Vector2(430, 130)
	nb_cable.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	nb_cable.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_nb_c = load("res://assets/sprites/workbench/stage1/lan_cable_patch.png")
	if tex_nb_c:
		nb_cable.texture = tex_nb_c
	net_bench.add_child(nb_cable)

	var nb_sw = TextureRect.new()
	nb_sw.position = Vector2(500, 30)
	nb_sw.size = Vector2(300, 150)
	nb_sw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	nb_sw.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_nb_s = load("res://assets/sprites/workbench/stage1/lan_switch.png")
	if tex_nb_s:
		nb_sw.texture = tex_nb_s
	net_bench.add_child(nb_sw)

	var nb_hint = TextureRect.new()
	nb_hint.position = Vector2(840, 46)
	nb_hint.size = Vector2(52, 52)
	nb_hint.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	nb_hint.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_nb_h = load("res://assets/sprites/workbench/stage1/hand_pointer.png")
	if tex_nb_h:
		nb_hint.texture = tex_nb_h
	net_bench.add_child(nb_hint)

	var st_hbox = HBoxContainer.new()
	st_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	st_hbox.offset_left = 16
	st_hbox.offset_top = 10
	st_hbox.offset_right = -16
	st_hbox.offset_bottom = -10
	st_hbox.add_theme_constant_override("separation", 16)
	station_panel.add_child(st_hbox)

	# --- Laptop 01 (NOC Master) ---
	var lp1_box = Panel.new()
	lp1_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lp1_style = StyleBoxFlat.new()
	lp1_style.bg_color = Color(0.06, 0.08, 0.11)
	lp1_style.border_color = Color(0.22, 0.26, 0.34)
	lp1_style.border_width_left = 1
	lp1_style.border_width_right = 1
	lp1_style.border_width_top = 1
	lp1_style.border_width_bottom = 1
	lp1_style.set_corner_radius_all(6)
	lp1_box.add_theme_stylebox_override("panel", lp1_style)
	st_hbox.add_child(lp1_box)

	var lp1_vbox = VBoxContainer.new()
	lp1_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	lp1_vbox.offset_left = 10
	lp1_vbox.offset_top = 8
	lp1_vbox.offset_right = -10
	lp1_vbox.offset_bottom = -8
	lp1_vbox.add_theme_constant_override("separation", 4)
	lp1_box.add_child(lp1_vbox)

	var lp1_hdr = HBoxContainer.new()
	lp1_vbox.add_child(lp1_hdr)

	led_laptop1_pwr = ColorRect.new()
	led_laptop1_pwr.custom_minimum_size = Vector2(10, 10)
	led_laptop1_pwr.color = Color(0.8, 0.2, 0.2) # Merah (Off)
	lp1_hdr.add_child(led_laptop1_pwr)

	var lp1_title = Label.new()
	lp1_title.text = "LAPTOP 01 (NOC MASTER - 192.168.1.10)"
	lp1_title.tooltip_text = lp1_title.text
	lp1_title.clip_text = true
	lp1_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lp1_title.add_theme_font_size_override("font_size", 12)
	lp1_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	lp1_hdr.add_child(lp1_title)

	btn_laptop1_power = Button.new()
	btn_laptop1_power.text = "POWER"
	btn_laptop1_power.custom_minimum_size = Vector2(70, 24)
	_style_industrial_button(btn_laptop1_power, Color(0.15, 0.18, 0.24), Color(0.35, 0.40, 0.50), Color(0.9, 0.95, 1.0))
	btn_laptop1_power.pressed.connect(func(): _toggle_laptop_power(1))
	lp1_hdr.add_child(btn_laptop1_power)

	laptop1_sprite = TextureRect.new()
	laptop1_sprite.custom_minimum_size = Vector2(0, 175)
	laptop1_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	laptop1_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	laptop1_sprite.texture = load("res://assets/sprites/workbench/station_laptop_noc.png")
	lp1_vbox.add_child(laptop1_sprite)

	rect_laptop1_screen = Panel.new()
	rect_laptop1_screen.custom_minimum_size = Vector2(0, 68)
	var scr1_style = StyleBoxFlat.new()
	scr1_style.bg_color = Color(0.04, 0.05, 0.07)
	scr1_style.border_color = Color(0.16, 0.20, 0.26)
	scr1_style.border_width_left = 1
	scr1_style.border_width_right = 1
	scr1_style.border_width_top = 1
	scr1_style.border_width_bottom = 1
	rect_laptop1_screen.add_theme_stylebox_override("panel", scr1_style)
	lp1_vbox.add_child(rect_laptop1_screen)

	lbl_laptop1_screen_text = Label.new()
	lbl_laptop1_screen_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl_laptop1_screen_text.offset_left = 8
	lbl_laptop1_screen_text.offset_top = 6
	lbl_laptop1_screen_text.offset_right = -8
	lbl_laptop1_screen_text.offset_bottom = -6
	lbl_laptop1_screen_text.text = "[ MONITOR STANDBY - TEKAN TOMBOL POWER ]"
	lbl_laptop1_screen_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_laptop1_screen_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_laptop1_screen_text.add_theme_font_size_override("font_size", 11)
	lbl_laptop1_screen_text.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
	rect_laptop1_screen.add_child(lbl_laptop1_screen_text)

	var port1_hbox = HBoxContainer.new()
	port1_hbox.add_theme_constant_override("separation", 6)
	lp1_vbox.add_child(port1_hbox)

	var p1_lbl = Label.new()
	p1_lbl.text = "PORT RJ-45 (eth0):"
	p1_lbl.add_theme_font_size_override("font_size", 11)
	p1_lbl.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	port1_hbox.add_child(p1_lbl)

	led_laptop1_link = ColorRect.new()
	led_laptop1_link.custom_minimum_size = Vector2(10, 10)
	led_laptop1_link.color = Color(0.2, 0.2, 0.2)
	port1_hbox.add_child(led_laptop1_link)

	var p1_lnk_lbl = Label.new()
	p1_lnk_lbl.text = "LINK"
	p1_lnk_lbl.add_theme_font_size_override("font_size", 10)
	p1_lnk_lbl.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	port1_hbox.add_child(p1_lnk_lbl)

	led_laptop1_act = ColorRect.new()
	led_laptop1_act.custom_minimum_size = Vector2(10, 10)
	led_laptop1_act.color = Color(0.2, 0.2, 0.2)
	port1_hbox.add_child(led_laptop1_act)

	var p1_act_lbl = Label.new()
	p1_act_lbl.text = "ACT"
	p1_act_lbl.add_theme_font_size_override("font_size", 10)
	p1_act_lbl.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	port1_hbox.add_child(p1_act_lbl)

	# --- Bagian Tengah: Kabel & Kontrol Global ---
	var mid_box = VBoxContainer.new()
	mid_box.custom_minimum_size = Vector2(230, 0)
	mid_box.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_box.add_theme_constant_override("separation", 8)
	st_hbox.add_child(mid_box)

	btn_plug_lan_cable = Button.new()
	btn_plug_lan_cable.text = "[+] COLOKKAN KABEL LAN"
	btn_plug_lan_cable.custom_minimum_size = Vector2(0, 38)
	_style_industrial_button(btn_plug_lan_cable, Color(0.14, 0.18, 0.25), Color(0.35, 0.45, 0.60), Color(0.9, 0.95, 1.0))
	btn_plug_lan_cable.pressed.connect(_toggle_plug_lan_cable)
	mid_box.add_child(btn_plug_lan_cable)

	btn_power_both_laptops = Button.new()
	btn_power_both_laptops.text = "[+] NYALAKAN KEDUA LAPTOP"
	btn_power_both_laptops.custom_minimum_size = Vector2(0, 34)
	_style_industrial_button(btn_power_both_laptops, Color(0.12, 0.16, 0.22), Color(0.25, 0.32, 0.44), Color(0.85, 0.90, 1.0))
	btn_power_both_laptops.pressed.connect(_power_on_both_laptops)
	mid_box.add_child(btn_power_both_laptops)

	lbl_lan_link_status = Label.new()
	lbl_lan_link_status.text = "LINK STATUS: NO CARRIER"
	lbl_lan_link_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_lan_link_status.add_theme_font_size_override("font_size", 11)
	lbl_lan_link_status.add_theme_color_override("font_color", Color(0.8, 0.3, 0.3))
	mid_box.add_child(lbl_lan_link_status)

	# --- Laptop 02 (Field Server) ---
	var lp2_box = Panel.new()
	lp2_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lp2_style = StyleBoxFlat.new()
	lp2_style.bg_color = Color(0.06, 0.08, 0.11)
	lp2_style.border_color = Color(0.22, 0.26, 0.34)
	lp2_style.border_width_left = 1
	lp2_style.border_width_right = 1
	lp2_style.border_width_top = 1
	lp2_style.border_width_bottom = 1
	lp2_style.set_corner_radius_all(6)
	lp2_box.add_theme_stylebox_override("panel", lp2_style)
	st_hbox.add_child(lp2_box)

	var lp2_vbox = VBoxContainer.new()
	lp2_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	lp2_vbox.offset_left = 10
	lp2_vbox.offset_top = 8
	lp2_vbox.offset_right = -10
	lp2_vbox.offset_bottom = -8
	lp2_vbox.add_theme_constant_override("separation", 4)
	lp2_box.add_child(lp2_vbox)

	var lp2_hdr = HBoxContainer.new()
	lp2_vbox.add_child(lp2_hdr)

	led_laptop2_pwr = ColorRect.new()
	led_laptop2_pwr.custom_minimum_size = Vector2(10, 10)
	led_laptop2_pwr.color = Color(0.8, 0.2, 0.2) # Merah (Off)
	lp2_hdr.add_child(led_laptop2_pwr)

	var lp2_title = Label.new()
	lp2_title.text = "LAPTOP 02 (FIELD SERVER - 192.168.1.20)"
	lp2_title.tooltip_text = lp2_title.text
	lp2_title.clip_text = true
	lp2_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lp2_title.add_theme_font_size_override("font_size", 12)
	lp2_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	lp2_hdr.add_child(lp2_title)

	btn_laptop2_power = Button.new()
	btn_laptop2_power.text = "POWER"
	btn_laptop2_power.custom_minimum_size = Vector2(70, 24)
	_style_industrial_button(btn_laptop2_power, Color(0.15, 0.18, 0.24), Color(0.35, 0.40, 0.50), Color(0.9, 0.95, 1.0))
	btn_laptop2_power.pressed.connect(func(): _toggle_laptop_power(2))
	lp2_hdr.add_child(btn_laptop2_power)

	laptop2_sprite = TextureRect.new()
	laptop2_sprite.custom_minimum_size = Vector2(0, 175)
	laptop2_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	laptop2_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	laptop2_sprite.texture = load("res://assets/sprites/workbench/station_laptop_noc.png")
	lp2_vbox.add_child(laptop2_sprite)

	rect_laptop2_screen = Panel.new()
	rect_laptop2_screen.custom_minimum_size = Vector2(0, 68)
	var scr2_style = StyleBoxFlat.new()
	scr2_style.bg_color = Color(0.04, 0.05, 0.07)
	scr2_style.border_color = Color(0.16, 0.20, 0.26)
	scr2_style.border_width_left = 1
	scr2_style.border_width_right = 1
	scr2_style.border_width_top = 1
	scr2_style.border_width_bottom = 1
	rect_laptop2_screen.add_theme_stylebox_override("panel", scr2_style)
	lp2_vbox.add_child(rect_laptop2_screen)

	lbl_laptop2_screen_text = Label.new()
	lbl_laptop2_screen_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl_laptop2_screen_text.offset_left = 8
	lbl_laptop2_screen_text.offset_top = 6
	lbl_laptop2_screen_text.offset_right = -8
	lbl_laptop2_screen_text.offset_bottom = -6
	lbl_laptop2_screen_text.text = "[ MONITOR STANDBY - TEKAN TOMBOL POWER ]"
	lbl_laptop2_screen_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_laptop2_screen_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_laptop2_screen_text.add_theme_font_size_override("font_size", 11)
	lbl_laptop2_screen_text.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
	rect_laptop2_screen.add_child(lbl_laptop2_screen_text)

	var port2_hbox = HBoxContainer.new()
	port2_hbox.add_theme_constant_override("separation", 6)
	lp2_vbox.add_child(port2_hbox)

	var p2_lbl = Label.new()
	p2_lbl.text = "PORT RJ-45 (eth0):"
	p2_lbl.add_theme_font_size_override("font_size", 11)
	p2_lbl.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	port2_hbox.add_child(p2_lbl)

	led_laptop2_link = ColorRect.new()
	led_laptop2_link.custom_minimum_size = Vector2(10, 10)
	led_laptop2_link.color = Color(0.2, 0.2, 0.2)
	port2_hbox.add_child(led_laptop2_link)

	var p2_lnk_lbl = Label.new()
	p2_lnk_lbl.text = "LINK"
	p2_lnk_lbl.add_theme_font_size_override("font_size", 10)
	p2_lnk_lbl.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	port2_hbox.add_child(p2_lnk_lbl)

	led_laptop2_act = ColorRect.new()
	led_laptop2_act.custom_minimum_size = Vector2(10, 10)
	led_laptop2_act.color = Color(0.2, 0.2, 0.2)
	port2_hbox.add_child(led_laptop2_act)

	var p2_act_lbl = Label.new()
	p2_act_lbl.text = "ACT"
	p2_act_lbl.add_theme_font_size_override("font_size", 10)
	p2_act_lbl.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	port2_hbox.add_child(p2_act_lbl)

	# 2. Baris Sub-Tab Navigasi Step 5 (CMD Ping, File Transfer SMB, Laporan Reward)
	var subnav_hbox = HBoxContainer.new()
	subnav_hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(subnav_hbox)

	btn_subtab_ping = Button.new()
	btn_subtab_ping.text = "[ TAB 1: COMMAND PROMPT (CMD PING ICMP) ]"
	btn_subtab_ping.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_subtab_ping.custom_minimum_size = Vector2(0, 36)
	_style_industrial_button(btn_subtab_ping, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
	btn_subtab_ping.pressed.connect(func(): _switch_subtab_step5(1))
	subnav_hbox.add_child(btn_subtab_ping)

	btn_subtab_transfer = Button.new()
	btn_subtab_transfer.text = "[ TAB 2: TRANSFER BERKAS JARINGAN (SMB SHARE) ]"
	btn_subtab_transfer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_subtab_transfer.custom_minimum_size = Vector2(0, 36)
	_style_industrial_button(btn_subtab_transfer, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
	btn_subtab_transfer.pressed.connect(func(): _switch_subtab_step5(2))
	subnav_hbox.add_child(btn_subtab_transfer)

	btn_subtab_report = Button.new()
	btn_subtab_report.text = "[ TAB 3: LAPORAN PRAKTIKUM & KLAIM REWARD ]"
	btn_subtab_report.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_subtab_report.custom_minimum_size = Vector2(0, 36)
	_style_industrial_button(btn_subtab_report, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
	btn_subtab_report.pressed.connect(func(): _switch_subtab_step5(3))
	subnav_hbox.add_child(btn_subtab_report)

	# 3. Kontainer Konten Sub-Tab
	var subtab_content = Panel.new()
	subtab_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sc_style = StyleBoxFlat.new()
	sc_style.bg_color = Color(0.08, 0.10, 0.13, 0.98)
	sc_style.border_color = Color(0.22, 0.25, 0.32, 1.0)
	sc_style.border_width_left = 1
	sc_style.border_width_right = 1
	sc_style.border_width_top = 1
	sc_style.border_width_bottom = 2
	sc_style.set_corner_radius_all(8)
	subtab_content.add_theme_stylebox_override("panel", sc_style)
	vbox.add_child(subtab_content)

	# --- Subtab 1: Command Prompt (Ping) ---
	subtab_ping_panel = Control.new()
	subtab_ping_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	subtab_content.add_child(subtab_ping_panel)

	var ping_vbox = VBoxContainer.new()
	ping_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	ping_vbox.offset_left = 16
	ping_vbox.offset_top = 12
	ping_vbox.offset_right = -16
	ping_vbox.offset_bottom = -12
	ping_vbox.add_theme_constant_override("separation", 10)
	subtab_ping_panel.add_child(ping_vbox)

	var scn_hbox = HBoxContainer.new()
	scn_hbox.add_theme_constant_override("separation", 10)
	ping_vbox.add_child(scn_hbox)

	btn_scenario_pc_to_pc = Button.new()
	btn_scenario_pc_to_pc.text = "Topologi: Laptop ke Laptop (Peer-to-Peer)"
	btn_scenario_pc_to_pc.clip_text = true
	btn_scenario_pc_to_pc.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn_scenario_pc_to_pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_industrial_button(btn_scenario_pc_to_pc, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
	btn_scenario_pc_to_pc.pressed.connect(func(): _select_ping_scenario("pc_to_pc"))
	scn_hbox.add_child(btn_scenario_pc_to_pc)

	btn_scenario_pc_to_switch = Button.new()
	btn_scenario_pc_to_switch.text = "Topologi: Laptop ke Core Switch NOC"
	btn_scenario_pc_to_switch.clip_text = true
	btn_scenario_pc_to_switch.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn_scenario_pc_to_switch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_industrial_button(btn_scenario_pc_to_switch, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
	btn_scenario_pc_to_switch.pressed.connect(func(): _select_ping_scenario("pc_to_switch"))
	scn_hbox.add_child(btn_scenario_pc_to_switch)

	btn_toggle_auto_mdix = Button.new()
	btn_toggle_auto_mdix.text = "Auto-MDIX: AKTIF"
	btn_toggle_auto_mdix.custom_minimum_size = Vector2(160, 0)
	_style_industrial_button(btn_toggle_auto_mdix, Color(0.14, 0.18, 0.24), Color(0.30, 0.40, 0.55), Color(0.9, 0.95, 1.0))
	btn_toggle_auto_mdix.pressed.connect(_toggle_auto_mdix)
	scn_hbox.add_child(btn_toggle_auto_mdix)

	lbl_topology_desc = Label.new()
	lbl_topology_desc.text = "Peer-to-Peer: Laptop 01 <-> Laptop 02 langsung. Butuh CROSSOVER bila Auto-MDIX nonaktif."
	lbl_topology_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_topology_desc.add_theme_font_size_override("font_size", 12)
	lbl_topology_desc.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	ping_vbox.add_child(lbl_topology_desc)

	terminal_text = RichTextLabel.new()
	terminal_text.bbcode_enabled = true
	terminal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var term_bg = StyleBoxFlat.new()
	term_bg.bg_color = Color(0.04, 0.05, 0.07, 0.98)
	term_bg.border_color = Color(0.18, 0.22, 0.28, 1.0)
	term_bg.border_width_left = 1
	term_bg.border_width_right = 1
	term_bg.border_width_top = 1
	term_bg.border_width_bottom = 1
	term_bg.set_corner_radius_all(4)
	terminal_text.add_theme_stylebox_override("normal", term_bg)
	terminal_text.text = "[color=#00ff66]teknisi@noc-station:~$ [/color]Ketik perintah atau klik tombol di bawah untuk menjalankan pengujian ICMP ping.
"
	ping_vbox.add_child(terminal_text)

	var pctrl_hbox = HBoxContainer.new()
	pctrl_hbox.add_theme_constant_override("separation", 12)
	ping_vbox.add_child(pctrl_hbox)

	btn_run_ping = Button.new()
	btn_run_ping.text = "[>] JALANKAN PING ICMP (ping 192.168.1.20 -n 4)"
	btn_run_ping.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_run_ping.custom_minimum_size = Vector2(0, 40)
	_style_industrial_button(btn_run_ping, Color(0.14, 0.22, 0.16), Color(0.28, 0.65, 0.35), Color(0.85, 1.0, 0.85))
	btn_run_ping.pressed.connect(_start_ping_test)
	pctrl_hbox.add_child(btn_run_ping)

	lbl_ping_summary = Label.new()
	lbl_ping_summary.text = "Status: Menunggu pengujian konektivitas..."
	lbl_ping_summary.add_theme_font_size_override("font_size", 12)
	lbl_ping_summary.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	pctrl_hbox.add_child(lbl_ping_summary)

	# --- Subtab 2: SMB File Transfer ---
	subtab_transfer_panel = Control.new()
	subtab_transfer_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	subtab_transfer_panel.visible = false
	subtab_content.add_child(subtab_transfer_panel)

	var tr_vbox = VBoxContainer.new()
	tr_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr_vbox.offset_left = 20
	tr_vbox.offset_top = 16
	tr_vbox.offset_right = -20
	tr_vbox.offset_bottom = -16
	tr_vbox.add_theme_constant_override("separation", 12)
	subtab_transfer_panel.add_child(tr_vbox)

	var tr_title = Label.new()
	tr_title.text = "SIMULASI PENGIRIMAN BERKAS JARINGAN (SMB 3.1.1 FILE SHARE)"
	tr_title.add_theme_font_size_override("font_size", 15)
	tr_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	tr_vbox.add_child(tr_title)

	var file_meta_panel = Panel.new()
	file_meta_panel.custom_minimum_size = Vector2(0, 75)
	var fmp_style = StyleBoxFlat.new()
	fmp_style.bg_color = Color(0.06, 0.08, 0.11)
	fmp_style.border_color = Color(0.20, 0.24, 0.30)
	fmp_style.border_width_left = 1
	fmp_style.border_width_right = 1
	fmp_style.border_width_top = 1
	fmp_style.border_width_bottom = 1
	fmp_style.set_corner_radius_all(6)
	file_meta_panel.add_theme_stylebox_override("panel", fmp_style)
	tr_vbox.add_child(file_meta_panel)

	var fmp_vbox = VBoxContainer.new()
	fmp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	fmp_vbox.offset_left = 14
	fmp_vbox.offset_top = 8
	fmp_vbox.offset_right = -14
	fmp_vbox.offset_bottom = -8
	fmp_vbox.add_theme_constant_override("separation", 4)
	file_meta_panel.add_child(fmp_vbox)

	lbl_transfer_file_name = Label.new()
	lbl_transfer_file_name.text = "Berkas: noc_core_firmware_v2.iso (Ukuran: 640.0 MB)"
	lbl_transfer_file_name.add_theme_font_size_override("font_size", 14)
	lbl_transfer_file_name.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	fmp_vbox.add_child(lbl_transfer_file_name)

	lbl_transfer_file_meta = Label.new()
	lbl_transfer_file_meta.text = "Laptop 01 -> smb://192.168.1.20/NOC_Share/ | SMB 3.1.1"
	lbl_transfer_file_meta.add_theme_font_size_override("font_size", 12)
	lbl_transfer_file_meta.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	fmp_vbox.add_child(lbl_transfer_file_meta)

	progress_bar_transfer = ProgressBar.new()
	progress_bar_transfer.custom_minimum_size = Vector2(0, 32)
	progress_bar_transfer.max_value = 100.0
	progress_bar_transfer.value = 0.0
	var pb_bg = StyleBoxFlat.new()
	pb_bg.bg_color = Color(0.05, 0.06, 0.09)
	pb_bg.border_color = Color(0.20, 0.24, 0.32)
	pb_bg.set_corner_radius_all(4)
	var pb_fg = StyleBoxFlat.new()
	pb_fg.bg_color = Color(0.22, 0.65, 0.35)
	pb_fg.set_corner_radius_all(4)
	progress_bar_transfer.add_theme_stylebox_override("background", pb_bg)
	progress_bar_transfer.add_theme_stylebox_override("fill", pb_fg)
	tr_vbox.add_child(progress_bar_transfer)

	var stat_hbox = HBoxContainer.new()
	tr_vbox.add_child(stat_hbox)

	lbl_transfer_stats = Label.new()
	lbl_transfer_stats.text = "Status: Siap mengirim berkas melalui kanal fisik kabel LAN."
	lbl_transfer_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_transfer_stats.add_theme_font_size_override("font_size", 12)
	lbl_transfer_stats.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	stat_hbox.add_child(lbl_transfer_stats)

	lbl_transfer_checksum = Label.new()
	lbl_transfer_checksum.text = "Checksum SHA-256: [PENDING]"
	lbl_transfer_checksum.add_theme_font_size_override("font_size", 12)
	lbl_transfer_checksum.add_theme_color_override("font_color", Color(0.65, 0.70, 0.80))
	stat_hbox.add_child(lbl_transfer_checksum)

	btn_run_file_transfer = Button.new()
	btn_run_file_transfer.text = "[>] MULAI PENGIRIMAN BERKAS VIA JARINGAN"
	btn_run_file_transfer.custom_minimum_size = Vector2(0, 42)
	_style_industrial_button(btn_run_file_transfer, Color(0.14, 0.20, 0.28), Color(0.35, 0.50, 0.70), Color(0.9, 0.95, 1.0))
	btn_run_file_transfer.pressed.connect(_start_file_transfer)
	tr_vbox.add_child(btn_run_file_transfer)

	# --- Subtab 3: Lab Report & Claim Reward ---
	subtab_report_panel = Control.new()
	subtab_report_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	subtab_report_panel.visible = false
	subtab_content.add_child(subtab_report_panel)

	var rep_vbox = VBoxContainer.new()
	rep_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	rep_vbox.offset_left = 20
	rep_vbox.offset_top = 16
	rep_vbox.offset_right = -20
	rep_vbox.offset_bottom = -16
	rep_vbox.add_theme_constant_override("separation", 12)
	subtab_report_panel.add_child(rep_vbox)

	var r_title = Label.new()
	r_title.text = "LAPORAN EVALUASI PRAKTIKUM MEJA KERJA TEKNISI JARINGAN"
	r_title.add_theme_font_size_override("font_size", 15)
	r_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	rep_vbox.add_child(r_title)

	report_summary_text = RichTextLabel.new()
	report_summary_text.bbcode_enabled = true
	report_summary_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var rpt_bg = StyleBoxFlat.new()
	rpt_bg.bg_color = Color(0.06, 0.08, 0.11)
	rpt_bg.border_color = Color(0.20, 0.24, 0.30)
	rpt_bg.border_width_left = 1
	rpt_bg.border_width_right = 1
	rpt_bg.border_width_top = 1
	rpt_bg.border_width_bottom = 1
	rpt_bg.set_corner_radius_all(6)
	report_summary_text.add_theme_stylebox_override("normal", rpt_bg)
	rep_vbox.add_child(report_summary_text)

	btn_claim_reward = Button.new()
	btn_claim_reward.text = "[ KLAIM REWARD PRAKTIKUM: +1 TIKET / +100 EXP ]"
	btn_claim_reward.custom_minimum_size = Vector2(0, 46)
	btn_claim_reward.disabled = true
	_style_industrial_button(btn_claim_reward, Color(0.18, 0.24, 0.16), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	btn_claim_reward.pressed.connect(_on_claim_reward_pressed)
	rep_vbox.add_child(btn_claim_reward)

# ==============================================================================
# LOGIKA PRAKTIKUM STEP 5: DUAL LAPTOP, PING, & FILE TRANSFER
# ==============================================================================
func _toggle_laptop_power(laptop_id: int) -> void:
	if laptop_id == 1:
		laptop1_power = not laptop1_power
		if laptop1_power:
			laptop1_state = "BOOTING"
			laptop1_boot_timer = 0.0
			led_laptop1_pwr.color = Color(0.2, 0.9, 0.3) # Hijau
			lbl_laptop1_screen_text.text = "[ BIOS POST: Memeriksa RAM 16GB... RTL8111 NIC OK ]"
			lbl_laptop1_screen_text.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
			_play_sfx("boot")
		else:
			laptop1_state = "OFF"
			led_laptop1_pwr.color = Color(0.8, 0.2, 0.2) # Merah
			lbl_laptop1_screen_text.text = "[ MONITOR STANDBY - TEKAN TOMBOL POWER ]"
			lbl_laptop1_screen_text.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
			led_laptop1_link.color = Color(0.2, 0.2, 0.2)
			led_laptop1_act.color = Color(0.2, 0.2, 0.2)
	else:
		laptop2_power = not laptop2_power
		if laptop2_power:
			laptop2_state = "BOOTING"
			laptop2_boot_timer = 0.0
			led_laptop2_pwr.color = Color(0.2, 0.9, 0.3)
			lbl_laptop2_screen_text.text = "[ BIOS POST: Memeriksa Storage... RTL8111 NIC OK ]"
			lbl_laptop2_screen_text.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
			_play_sfx("boot")
		else:
			laptop2_state = "OFF"
			led_laptop2_pwr.color = Color(0.8, 0.2, 0.2)
			lbl_laptop2_screen_text.text = "[ MONITOR STANDBY - TEKAN TOMBOL POWER ]"
			lbl_laptop2_screen_text.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
			led_laptop2_link.color = Color(0.2, 0.2, 0.2)
			led_laptop2_act.color = Color(0.2, 0.2, 0.2)
	
	_update_lan_link_status()

func _power_on_both_laptops() -> void:
	if not laptop1_power:
		_toggle_laptop_power(1)
	if not laptop2_power:
		_toggle_laptop_power(2)

func _process_laptop_booting(delta: float) -> void:
	if laptop1_state == "BOOTING":
		laptop1_boot_timer += delta
		if laptop1_boot_timer >= 1.2:
			laptop1_state = "READY"
			lbl_laptop1_screen_text.text = "DESKTOP NOC MASTER
IP: 192.168.1.10/24 | OS: Industrial Slate OS"
			lbl_laptop1_screen_text.add_theme_color_override("font_color", Color(0.3, 1.0, 0.4))
			_update_lan_link_status()

	if laptop2_state == "BOOTING":
		laptop2_boot_timer += delta
		if laptop2_boot_timer >= 1.2:
			laptop2_state = "READY"
			lbl_laptop2_screen_text.text = "DESKTOP FIELD SERVER
IP: 192.168.1.20/24 | Service: SMB 3.1.1 Aktif"
			lbl_laptop2_screen_text.add_theme_color_override("font_color", Color(0.3, 1.0, 0.4))
			_update_lan_link_status()

func _toggle_plug_lan_cable() -> void:
	lan_cable_plugged = not lan_cable_plugged
	if lan_cable_plugged:
		btn_plug_lan_cable.text = "[-] CABUT KABEL LAN"
		btn_plug_lan_cable.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		_play_sfx("plug")
	else:
		btn_plug_lan_cable.text = "[+] COLOKKAN KABEL LAN"
		btn_plug_lan_cable.remove_theme_color_override("font_color")
		_play_sfx("unplug")
	_update_lan_link_status()

func _update_lan_link_status() -> void:
	if not lan_cable_plugged:
		lbl_lan_link_status.text = "LINK STATUS: NO CARRIER (KABEL DICABUT)"
		lbl_lan_link_status.add_theme_color_override("font_color", Color(0.8, 0.3, 0.3))
		led_laptop1_link.color = Color(0.2, 0.2, 0.2)
		led_laptop2_link.color = Color(0.2, 0.2, 0.2)
		return

	if laptop1_state != "READY" or laptop2_state != "READY":
		lbl_lan_link_status.text = "LINK STATUS: MENUNGGU PERANGKAT BOOT SELESAI"
		lbl_lan_link_status.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))
		led_laptop1_link.color = Color(0.2, 0.2, 0.2)
		led_laptop2_link.color = Color(0.2, 0.2, 0.2)
		return

	if not (is_crimped_a and is_crimped_b):
		lbl_lan_link_status.text = "LINK FAULT: KONEKTOR BELUM DICRIMP"
		lbl_lan_link_status.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		led_laptop1_link.color = Color(0.8, 0.2, 0.2)
		led_laptop2_link.color = Color(0.8, 0.2, 0.2)
		return

	var c_type = _get_cable_type()
	if c_type == "CROSSOVER" or (c_type == "STRAIGHT" and auto_mdix_enabled):
		lbl_lan_link_status.text = "LINK UP: 1000 Mbps FULL DUPLEX [OK]"
		lbl_lan_link_status.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		led_laptop1_link.color = Color(0.2, 1.0, 0.4)
		led_laptop2_link.color = Color(0.2, 1.0, 0.4)
	elif c_type == "STRAIGHT" and not auto_mdix_enabled:
		lbl_lan_link_status.text = "LINK DOWN: BUTUH CROSSOVER (AUTO-MDIX NONAKTIF)"
		lbl_lan_link_status.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
		led_laptop1_link.color = Color(0.8, 0.3, 0.2)
		led_laptop2_link.color = Color(0.8, 0.3, 0.2)
	else:
		lbl_lan_link_status.text = "LINK FAULT: SUSUNAN KAWAT CACAT (MISWIRE)"
		lbl_lan_link_status.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
		led_laptop1_link.color = Color(0.8, 0.2, 0.2)
		led_laptop2_link.color = Color(0.8, 0.2, 0.2)

func _toggle_auto_mdix() -> void:
	auto_mdix_enabled = not auto_mdix_enabled
	if auto_mdix_enabled:
		btn_toggle_auto_mdix.text = "Auto-MDIX: AKTIF"
		btn_toggle_auto_mdix.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	else:
		btn_toggle_auto_mdix.text = "Auto-MDIX: NONAKTIF"
		btn_toggle_auto_mdix.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))
	_update_lan_link_status()

func _switch_subtab_step5(subtab_idx: int) -> void:
	active_subtab_step5 = subtab_idx
	subtab_ping_panel.visible = (subtab_idx == 1)
	subtab_transfer_panel.visible = (subtab_idx == 2)
	subtab_report_panel.visible = (subtab_idx == 3)

	var active_color = Color(1.0, 0.75, 0.18)
	var idle_color = Color(0.70, 0.75, 0.85)

	btn_subtab_ping.add_theme_color_override("font_color", active_color if subtab_idx == 1 else idle_color)
	btn_subtab_transfer.add_theme_color_override("font_color", active_color if subtab_idx == 2 else idle_color)
	btn_subtab_report.add_theme_color_override("font_color", active_color if subtab_idx == 3 else idle_color)

	if subtab_idx == 3:
		_refresh_lab_report()

func _start_file_transfer() -> void:
	if file_transfer_running:
		return
	
	if not lan_cable_plugged:
		lbl_transfer_stats.text = "[ERROR] Kabel LAN belum dicolokkan ke port RJ-45 kedua laptop!"
		lbl_transfer_stats.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")
		return

	if laptop1_state != "READY" or laptop2_state != "READY":
		lbl_transfer_stats.text = "[ERROR] Perangkat belum siap! Nyalakan kedua laptop terlebih dahulu."
		lbl_transfer_stats.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")
		return

	if not (is_crimped_a and is_crimped_b):
		lbl_transfer_stats.text = "[ERROR] Sinyal fisik terputus: Konektor RJ-45 belum dicrimp!"
		lbl_transfer_stats.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")
		return

	var c_type = _get_cable_type()
	if c_type == "MISWIRE" or (c_type == "STRAIGHT" and not auto_mdix_enabled):
		lbl_transfer_stats.text = "[ERROR] Negosiasi Gigabit gagal: Jenis kabel tidak kompatibel!"
		lbl_transfer_stats.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")
		return

	file_transfer_running = true
	file_transfer_progress = 0.0
	file_transfer_done = false
	btn_run_file_transfer.disabled = true
	lbl_transfer_checksum.text = "Checksum SHA-256: [MENGHITUNG STREAM HASH...]"
	_play_sfx("transfer_start")

func _process_file_transfer(delta: float) -> void:
	file_transfer_progress += delta * 24.0 # ~4.1 detik untuk 100%
	if file_transfer_progress >= 100.0:
		file_transfer_progress = 100.0
		file_transfer_running = false
		file_transfer_done = true
		btn_run_file_transfer.disabled = false
		progress_bar_transfer.value = 100.0
		lbl_transfer_stats.text = "[OK] PENGIRIMAN BERKAS BERHASIL 100%! Data diterima utuh oleh Laptop 02."
		lbl_transfer_stats.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		lbl_transfer_checksum.text = "Checksum SHA-256: [VALID MATCH: a8f4c2e19b7d8c03]"
		lbl_transfer_checksum.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		led_laptop1_act.color = Color(0.2, 0.2, 0.2)
		led_laptop2_act.color = Color(0.2, 0.2, 0.2)
		_play_sfx("test_pass")
		_refresh_lab_report()
	else:
		progress_bar_transfer.value = file_transfer_progress
		var transferred_mb = (file_transfer_progress / 100.0) * file_transfer_size_mb
		lbl_transfer_stats.text = "Mengirim: %.1f MB / %.1f MB (%.1f%%) | Throughput: 112.5 MB/s Gigabit Full-Duplex" % [transferred_mb, file_transfer_size_mb, file_transfer_progress]
		# Blink activity LED
		var blink = int(file_transfer_progress * 4) % 2 == 0
		led_laptop1_act.color = Color(1.0, 0.75, 0.2) if blink else Color(0.2, 0.2, 0.2)
		led_laptop2_act.color = Color(1.0, 0.75, 0.2) if blink else Color(0.2, 0.2, 0.2)

func _refresh_lab_report() -> void:
	var c_type = _get_cable_type()
	var std_a = _get_side_standard(slots_a)
	var std_b = _get_side_standard(slots_b)
	
	var is_crimp_ok = (is_crimped_a and is_crimped_b)
	var is_cable_valid = (c_type == "STRAIGHT" or c_type == "CROSSOVER")
	var is_ping_ok = (lbl_ping_summary.text.begins_with("VERIFIKASI PING BERHASIL"))
	var is_transfer_ok = file_transfer_done
	
	var score = 0
	if is_stripped and is_untwisted: score += 15
	if is_cut_flush: score += 15
	if is_crimp_ok: score += 20
	if is_cable_valid: score += 20
	if is_ping_ok: score += 15
	if is_transfer_ok: score += 15

	var grade = "E (Tidak Lulus)"
	if score >= 95: grade = "A+ (Sempurna)"
	elif score >= 85: grade = "A (Sangat Baik)"
	elif score >= 75: grade = "B (Baik)"
	elif score >= 60: grade = "C (Cukup)"

	report_summary_text.text = """[b][color=#FFB826]HASIL EVALUASI PRAKTIKUM MEJA KERJA JARINGAN:[/color][/b]
• [b]Pengupasan & Penguraian Kawat:[/b] %s
• [b]Penataan Pinout Ujung A:[/b] %s
• [b]Penataan Pinout Ujung B:[/b] %s
• [b]Tipe Kabel Teridentifikasi:[/b] %s
• [b]Pemotongan Rata 12mm & Crimping 8P8C:[/b] %s
• [b]Interkoneksi Ping ICMP:[/b] %s
• [b]Pengiriman Berkas SMB (640 MB):[/b] %s

[color=#FFB826]------------------------------------------------------------[/color]
[b]Skor Total Evaluasi:[/b] %d / 100
[b]Predikat Kelulusan:[/b] [color=#55ff88]%s[/color]""" % [
		"LULUS [OK]" if (is_stripped and is_untwisted) else "BELUM LENGKAP",
		std_a,
		std_b,
		c_type,
		"TERKUNCI PERMANEN [OK]" if is_crimp_ok else "BELUM DICRIMP",
		"0% PACKET LOSS [OK]" if is_ping_ok else "BELUM DIUJI / GAGAL",
		"SUKSES 100% [OK]" if is_transfer_ok else "BELUM DIUJI",
		score,
		grade
	]

	if score >= 75 and not is_reward_claimed:
		btn_claim_reward.disabled = false
		btn_claim_reward.text = "[ KLAIM REWARD PRAKTIKUM: +1 TIKET / +100 EXP ]"

# ==============================================================================
# BANTUAN STYLE INDUSTRIAL & HELPER METHODS
# ==============================================================================
func _style_industrial_button(btn: Button, bg_col: Color, border_col: Color, txt_col: Color) -> void:
	var tex_n = load("res://assets/sprites/ui/btn_slate_normal.png")
	var tex_h = load("res://assets/sprites/ui/btn_slate_hover.png")
	var tex_p = load("res://assets/sprites/ui/btn_slate_pressed.png")
	
	if tex_n and tex_h and tex_p:
		var norm = StyleBoxTexture.new()
		norm.texture = tex_n
		norm.texture_margin_left = 18.0
		norm.texture_margin_top = 8.0
		norm.texture_margin_right = 24.0
		norm.texture_margin_bottom = 8.0
		
		var hov = StyleBoxTexture.new()
		hov.texture = tex_h
		hov.texture_margin_left = 18.0
		hov.texture_margin_top = 8.0
		hov.texture_margin_right = 24.0
		hov.texture_margin_bottom = 8.0
		
		var pressed = StyleBoxTexture.new()
		pressed.texture = tex_p
		pressed.texture_margin_left = 18.0
		pressed.texture_margin_top = 8.0
		pressed.texture_margin_right = 24.0
		pressed.texture_margin_bottom = 8.0
		
		var dis = norm.duplicate() as StyleBoxTexture
		dis.modulate_color = Color(0.4, 0.45, 0.5, 0.5)

		# Custom accent tinting
		if border_col.r > 0.5 and border_col.g < 0.3:
			norm.modulate_color = Color(1.2, 0.75, 0.75, 1.0)
		elif border_col.g > 0.5 and border_col.r < 0.4:
			norm.modulate_color = Color(0.8, 1.2, 0.8, 1.0)
		elif border_col == Color(1.0, 0.75, 0.18):
			norm.modulate_color = Color(1.2, 1.1, 0.85, 1.0)

		btn.add_theme_stylebox_override("normal", norm)
		btn.add_theme_stylebox_override("hover", hov)
		btn.add_theme_stylebox_override("focus", hov)
		btn.add_theme_stylebox_override("pressed", pressed)
		btn.add_theme_stylebox_override("disabled", dis)
	else:
		var norm = StyleBoxFlat.new()
		norm.bg_color = bg_col
		norm.border_color = border_col
		norm.border_width_left = 1
		norm.border_width_right = 1
		norm.border_width_top = 1
		norm.border_width_bottom = 2
		norm.set_corner_radius_all(4)
		
		var hov = StyleBoxFlat.new()
		hov.bg_color = bg_col.lightened(0.18)
		hov.border_color = Color(1.0, 0.85, 0.45, 1.0)
		hov.border_width_left = 1
		hov.border_width_right = 1
		hov.border_width_top = 1
		hov.border_width_bottom = 2
		hov.set_corner_radius_all(4)
		
		var pressed = norm.duplicate()
		pressed.bg_color = bg_col.darkened(0.12)
		pressed.border_width_top = 2
		pressed.border_width_bottom = 1

		var dis = StyleBoxFlat.new()
		dis.bg_color = Color(0.08, 0.09, 0.12, 0.6)
		dis.border_color = Color(0.18, 0.20, 0.25, 0.6)
		dis.set_corner_radius_all(4)

		btn.add_theme_stylebox_override("normal", norm)
		btn.add_theme_stylebox_override("hover", hov)
		btn.add_theme_stylebox_override("focus", hov)
		btn.add_theme_stylebox_override("pressed", pressed)
		btn.add_theme_stylebox_override("disabled", dis)

	# Homescreen typography colors
	btn.add_theme_color_override("font_color", Color(0.86, 0.88, 0.90) if txt_col == Color.WHITE else txt_col)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.45))
	btn.add_theme_color_override("font_focus_color", Color(1.0, 0.85, 0.45))
	btn.add_theme_color_override("font_pressed_color", Color(0.70, 0.72, 0.75))
	btn.add_theme_color_override("font_disabled_color", Color(0.40, 0.45, 0.52))

	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))

	if not btn.mouse_entered.is_connected(_on_generic_btn_hover.bind(btn)):
		btn.mouse_entered.connect(_on_generic_btn_hover.bind(btn))
	if not btn.mouse_exited.is_connected(_on_generic_btn_exit.bind(btn)):
		btn.mouse_exited.connect(_on_generic_btn_exit.bind(btn))

func _on_generic_btn_hover(btn: Button = null) -> void:
	_play_sfx("hover")
	if btn and is_instance_valid(btn) and not btn.disabled:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
		btn.pivot_offset = btn.size / 2.0
		if is_inside_tree():
			var tw = btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(1.025, 1.025), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_generic_btn_exit(btn: Button = null) -> void:
	if btn and is_instance_valid(btn):
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		if is_inside_tree():
			var tw = btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _switch_step(step_idx: int, force: bool = false) -> void:
	if step_idx > highest_unlocked_stage and not force:
		_show_lock_toast("Tahap %d terkunci. Selesaikan tahap sebelumnya dulu." % step_idx)
		_play_sfx("click")
		return
	current_step = step_idx
	for i in range(step_containers.size()):
		step_containers[i].visible = (i == step_idx - 1)
	
	if step_idx == 1:
		_layout_stage1_canvas.call_deferred()

	_play_sfx("stage_advance")
	_refresh_nav_locks()
	_current_step_highlight()

func _current_step_highlight() -> void:
	for i in range(step_buttons.size()):
		var b = step_buttons[i]
		if not is_instance_valid(b) or b.disabled:
			continue
		if i == current_step - 1:
			_style_industrial_button(b, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
		else:
			_style_industrial_button(b, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))



func _refresh_nav_locks() -> void:
	for i in range(step_buttons.size()):
		var b = step_buttons[i]
		if not is_instance_valid(b):
			continue
		var idx: int = int(b.get_meta("stage_idx", i + 1))
		var locked: bool = idx > highest_unlocked_stage
		b.disabled = locked
		b.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN if locked else Control.CURSOR_POINTING_HAND
		if locked:
			b.text = "🔒 " + str(idx) + ". TERKUNCI"
			_style_industrial_button(b, Color(0.10, 0.10, 0.12), Color(0.18, 0.18, 0.22), Color(0.45, 0.45, 0.50))
		else:
			b.text = STEP_NAMES[idx - 1] if idx - 1 < STEP_NAMES.size() else b.text
			if b.text.begins_with("🔒"):
				b.text = STEP_NAMES[idx - 1]

func _unlock_stage(stage: int) -> bool:
	if stage >= highest_unlocked_stage:
		highest_unlocked_stage = stage + 1
		_refresh_nav_locks()
		if stage < STEP_NAMES.size():
			_show_lock_toast("✅ Quest Tahap %d selesai! Tahap %d terbuka." % [stage, stage + 1])
		return true
	return false

func _complete_stage(stage: int) -> void:
	if stage >= highest_unlocked_stage:
		tickets += 1
		var gs = _get_game_state()
		if gs and gs.has_method("add_tickets"):
			gs.add_tickets(1)
		_unlock_stage(stage)
		_refresh_ticket_hud()

func _advance_stage(next_idx: int) -> void:
	_complete_stage(current_step)
	_switch_step(next_idx, true)

func _update_step_view() -> void:
	_switch_step(current_step)

func _select_side(side: String) -> void:
	current_side = side
	if side == "A":
		btn_side_a.text = "[ UJUNG KABEL A (AKTIF) ]"
		_style_industrial_button(btn_side_a, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
		btn_side_b.text = "[ UJUNG KABEL B ]"
		_style_industrial_button(btn_side_b, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
		for i in range(8):
			current_slots[i] = slots_a[i]
	else:
		btn_side_b.text = "[ UJUNG KABEL B (AKTIF) ]"
		_style_industrial_button(btn_side_b, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
		btn_side_a.text = "[ UJUNG KABEL A ]"
		_style_industrial_button(btn_side_a, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
		for i in range(8):
			current_slots[i] = slots_b[i]
	
	_refresh_wire_slots()
	_update_pinout_analysis()

func _refresh_wire_slots() -> void:
	_refresh_wire_tray()
	if slot_buttons.size() < 8:
		return
	var target_slots = slots_a if current_side == "A" else slots_b
	for i in range(8):
		var w_name = target_slots[i]
		if w_name != "" and WIRE_INFO.has(w_name):
			slot_buttons[i].text = "Pin %d
%s" % [i + 1, WIRE_INFO[w_name]["name"]]
			var col = WIRE_INFO[w_name]["color"]
			_style_industrial_button(slot_buttons[i], Color(0.10, 0.13, 0.18), col, Color.WHITE)
		else:
			var want: String = T568B_PINOUT[i]
			slot_buttons[i].text = "PIN %d
%s" % [i + 1, WIRE_INFO[want]["name"].to_upper()]
			_style_industrial_button(slot_buttons[i], Color(0.06, 0.08, 0.11), WIRE_INFO[want]["color"].darkened(0.60), WIRE_INFO[want]["color"].lightened(0.45))

func _slot_at_viewport_point(vp_point: Vector2) -> int:
	var canvas_pt: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * vp_point
	for i in range(slot_buttons.size()):
		if slot_buttons[i] and slot_buttons[i].get_global_rect().has_point(canvas_pt):
			return i
	return -1

func _make_wire_ghost(keys: String) -> void:
	if wire_ghost and is_instance_valid(wire_ghost):
		wire_ghost.queue_free()
	var ghost := TextureRect.new()
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghost.size = Vector2(180, 70)
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.modulate = Color(1, 1, 1, 0.85)
	var tex = load("res://assets/sprites/workbench/stage1/" + WIRE_SPRITE[keys])
	if tex:
		ghost.texture = tex
	add_child(ghost)
	wire_ghost = ghost

func _end_wire_drag(slot_idx: int) -> void:
	var key := dragging_wire
	dragging_wire = ""
	if wire_ghost and is_instance_valid(wire_ghost):
		wire_ghost.queue_free()
		wire_ghost = null
	if key != "" and slot_idx >= 0:
		_on_wire_dropped(key, slot_idx)
	_refresh_wire_tray()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_1, KEY_KP_1]:
			_select_inventory_slot(0)
		elif event.keycode in [KEY_2, KEY_KP_2]:
			_select_inventory_slot(1)
		elif event.keycode in [KEY_3, KEY_KP_3]:
			_select_inventory_slot(2)
		elif event.keycode in [KEY_4, KEY_KP_4]:
			_select_inventory_slot(3)
		elif event.keycode in [KEY_5, KEY_KP_5]:
			_select_inventory_slot(4)
		elif event.keycode in [KEY_6, KEY_KP_6]:
			_select_inventory_slot(5)

	if s4_plug_dragging:
		if event is InputEventMouseMotion:
			if s4_plug_ghost and is_instance_valid(s4_plug_ghost):
				s4_plug_ghost.global_position = event.position - s4_plug_ghost.size * 0.5
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_end_s4_plug_drag(event.position)
		return
	if dragging_wire == "":
		return
	if event is InputEventMouseMotion:
		if wire_ghost and is_instance_valid(wire_ghost):
			wire_ghost.global_position = event.position - wire_ghost.size * 0.5
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_end_wire_drag(_slot_at_viewport_point(event.position))

func _refresh_wire_tray() -> void:
	if wire_chips.is_empty():
		return
	var target_slots = slots_a if current_side == "A" else slots_b
	for key in wire_chips:
		var chip: Control = wire_chips[key]
		var used := target_slots.has(key)
		chip.modulate = Color(1, 1, 1, 0.22) if used else Color(1, 1, 1, 1)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE if used else Control.MOUSE_FILTER_STOP

func _on_wire_drag_started(wire_key: String) -> void:
	dragging_wire = wire_key
	_make_wire_ghost(wire_key)
	if lbl_pin_guide:
		lbl_pin_guide.text = "Seret %s ke slot PIN yang cocok." % WIRE_INFO[wire_key]["name"]
		lbl_pin_guide.add_theme_color_override("font_color", Color(0.85, 0.90, 1.0))

func _on_wire_dropped(wire_key: String, slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= 8:
		return
	var expected: String = T568B_PINOUT[slot_idx]
	if wire_key != expected:
		_play_sfx("tester_fail")
		if lbl_pin_guide:
			lbl_pin_guide.text = "PIN %d butuh %s, bukan %s." % [slot_idx + 1, WIRE_INFO[expected]["name"], WIRE_INFO[wire_key]["name"]]
			lbl_pin_guide.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
		if slot_idx < slot_buttons.size():
			var sb: Button = slot_buttons[slot_idx]
			sb.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
		return
	set_pin_slot(slot_idx, wire_key)
	if lbl_pin_guide:
		lbl_pin_guide.text = "PIN %d terisi %s." % [slot_idx + 1, WIRE_INFO[wire_key]["name"]]
		lbl_pin_guide.add_theme_color_override("font_color", Color(0.35, 0.95, 0.50))

func _on_slot_clicked(slot_idx: int) -> void:
	if selected_palette_wire == "":
		return
	set_pin_slot(slot_idx, selected_palette_wire)

func set_pin_slot(slot_idx: int, wire_name: String) -> void:
	if slot_idx < 0 or slot_idx >= 8:
		return
	if current_side == "A":
		slots_a[slot_idx] = wire_name
		current_slots[slot_idx] = wire_name
	else:
		slots_b[slot_idx] = wire_name
		current_slots[slot_idx] = wire_name
	
	_refresh_wire_slots()
	_update_pinout_analysis()
	_play_sfx("wire_snap")

func clear_slots() -> void:
	_reset_current_side()

func _select_palette_wire(wire_key: String) -> void:
	selected_palette_wire = wire_key
	_play_sfx("ui_hover")

func _on_btn_preset_b_pressed() -> void:
	_apply_preset_to_current_side("B")

func _on_btn_preset_a_pressed() -> void:
	_apply_preset_to_current_side("A")

func _on_btn_crimp_pressed() -> void:
	is_cut_flush = true
	_crimp_both_sides()

func _on_btn_test_pressed() -> void:
	_toggle_plug_tester()
	_start_tester_cycle()

func _on_btn_reset_pressed() -> void:
	_reset_current_side()

func _apply_preset_to_current_side(preset_type: String) -> void:
	var target = T568B_PINOUT if preset_type == "B" else T568A_PINOUT
	var target_slots = slots_a if current_side == "A" else slots_b
	for i in range(8):
		target_slots[i] = target[i]
		current_slots[i] = target[i]
	_refresh_wire_slots()
	_update_pinout_analysis()
	_play_sfx("straighten")

func _auto_wire_crossover() -> void:
	is_stripped = true
	is_untwisted = true
	is_cut_flush = true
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
	is_untwisted = true
	is_cut_flush = true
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
	is_crimped = false
	if current_side == "A":
		is_crimped_a = false
	else:
		is_crimped_b = false
	var target_slots = slots_a if current_side == "A" else slots_b
	for i in range(8):
		target_slots[i] = ""
		current_slots[i] = ""
	_refresh_wire_slots()
	_update_pinout_analysis()
	_reset_step1_state()
	_play_sfx("snip")

func _reset_step1_state() -> void:
	strip_length_mm = 24.0
	stripper_rotations = 0
	is_stripped = false
	is_untwisted = false
	is_straightened = false
	stage1_quality_score = 100.0
	for k in pair_untwist_counts:
		pair_untwist_counts[k] = 0
		if pair_status_labels.has(k):
			pair_status_labels[k].text = "Rapat"
			pair_status_labels[k].add_theme_color_override("font_color", Color(0.65, 0.70, 0.80))
		if pair_progress_bars.has(k):
			pair_progress_bars[k].value = 0.0
		if pair_hint_labels.has(k):
			pair_hint_labels[k].text = "Usap Mouse Di Sini"
			pair_hint_labels[k].add_theme_color_override("font_color", Color(0.55, 0.62, 0.72))
		if pair_texture_rects.has(k) and is_instance_valid(pair_texture_rects[k]):
			var tw_tex = load("res://assets/sprites/workbench/wire_pair_%s_twisted.png" % k)
			if tw_tex:
				pair_texture_rects[k].texture = tw_tex
	stripper_armed = false
	strip_drag_accum = 0.0
	if stripper_img:
		stripper_img.position = STRIPPER_DOCK_POS
		stripper_img.rotation = 0.0
		stripper_img.modulate.a = 1.0
	if pb_stripper_rotation:
		pb_stripper_rotation.value = 0.0
	if lbl_stripper_rot_status:
		lbl_stripper_rot_status.text = "0 / 2 Putaran (0%)"
	if lbl_step1_cable_status:
		lbl_step1_cable_status.text = "Jaket PVC Utuh"
		lbl_step1_cable_status.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
	_update_ruler_head()
	comb_scrub_progress = 0.0
	if pb_comb_scrub:
		pb_comb_scrub.value = 0.0
	if lbl_straighten_status:
		lbl_straighten_status.text = "[BELUM LURUS]"
		lbl_straighten_status.add_theme_color_override("font_color", Color(0.60, 0.65, 0.75))
	if btn_step1_next:
		btn_step1_next.disabled = true
	if cable_img:
		var tex_full = load("res://assets/sprites/workbench/cable_utp_full.png")
		if tex_full:
			cable_img.texture = tex_full
		cable_img.visible = true
	if wires_container:
		wires_container.visible = false
	if _s1_wirecanvas:
		_s1_wirecanvas.visible = false
		_s1_wirecanvas.queue_redraw()
		_s1_active_idx = -1
		_s1_scrub_acc = 0.0
	if stage1_bundle_img:
		stage1_bundle_img.visible = false
	_select_inventory_slot(0)
	_update_strip_length_display()
	_update_step1_telemetry()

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
	
	lbl_pinout_status_a.text = "A: " + std_a
	lbl_pinout_status_b.text = "B: " + std_b
	
	if c_type == "CROSSOVER":
		lbl_cable_summary.text = "Kabel: CROSSOVER (PC ke PC)"
		lbl_cable_summary.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	elif c_type == "STRAIGHT":
		lbl_cable_summary.text = "Kabel: STRAIGHT (PC ke Switch)"
		lbl_cable_summary.add_theme_color_override("font_color", Color(0.2, 0.9, 1.0))
	elif c_type == "MISWIRE":
		lbl_cable_summary.text = "Kabel: MISWIRE (sinyal putus)"
		lbl_cable_summary.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
	else:
		lbl_cable_summary.text = "Kabel: belum lengkap"
		lbl_cable_summary.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))

	if btn_step2_next:
		var all_filled = (std_a != "BELUM LENGKAP" and std_b != "BELUM LENGKAP")
		var was_locked: bool = btn_step2_next.disabled
		var ready_now: bool = all_filled and is_cut_flush
		btn_step2_next.disabled = not ready_now
		if was_locked and ready_now:
			_cta_pulse(btn_step2_next)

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

func _on_crimp_lever_gui_input(event: InputEvent) -> void:
	if is_crimped_a and is_crimped_b:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				crimp_lever_drag_active = true
				crimp_lever_start_y = event.position.y
				crimp_lever_pressure = 0.0
			else:
				crimp_lever_drag_active = false
				crimp_lever_pressure = 0.0
				if pb_crimp_pressure:
					pb_crimp_pressure.value = 0.0
				if crimp_tool_rect:
					crimp_tool_rect.scale = Vector2(1.0, 1.0)
					if tex_crimper_open:
						crimp_tool_rect.texture = tex_crimper_open
	elif event is InputEventMouseMotion and crimp_lever_drag_active:
		var delta_y = event.position.y - crimp_lever_start_y
		if delta_y > 0.0:
			crimp_lever_pressure = clampf(delta_y / 30.0 * 100.0, 0.0, 100.0)
			if pb_crimp_pressure:
				pb_crimp_pressure.value = crimp_lever_pressure
			if crimp_tool_rect:
				crimp_tool_rect.scale = Vector2(1.0, 1.0 - (crimp_lever_pressure / 100.0) * 0.15)
				if crimp_lever_pressure >= 85.0 and tex_crimper_crimped:
					crimp_tool_rect.texture = tex_crimper_crimped
				elif crimp_lever_pressure >= 25.0 and tex_crimper_mid:
					crimp_tool_rect.texture = tex_crimper_mid
				elif tex_crimper_open:
					crimp_tool_rect.texture = tex_crimper_open
			if int(crimp_lever_pressure) % 25 == 0 and crimp_lever_pressure > 0.0 and crimp_lever_pressure < 100.0:
				_play_sfx("gauge_tick")
			if crimp_lever_pressure >= 100.0:
				crimp_lever_drag_active = false
				if crimp_tool_rect:
					crimp_tool_rect.scale = Vector2(1.0, 1.0)
					if tex_crimper_crimped:
						crimp_tool_rect.texture = tex_crimper_crimped
				if not is_crimped_a:
					_crimp_side("A")
					if lbl_crimp_gesture_hint:
						lbl_crimp_gesture_hint.text = "[OK] UJUNG A TERCRIMP! Tarik tuas sekali lagi untuk Ujung B."
						lbl_crimp_gesture_hint.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
				elif not is_crimped_b:
					_crimp_side("B")
					if lbl_crimp_gesture_hint:
						lbl_crimp_gesture_hint.text = "[OK] KEDUA UJUNG SELESAI DICRIMP! Lanjut ke Step 4 LAN Tester."
						lbl_crimp_gesture_hint.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
				else:
					_crimp_both_sides()
				if pb_crimp_pressure:
					pb_crimp_pressure.value = 100.0

func _update_crimp_ui() -> void:
	if lbl_crimp_status_a == null or lbl_crimp_status_b == null:
		return
	if is_crimped_a:
		lbl_crimp_status_a.text = "Status: TERCRIMP PERMANEN [OK] (Pin emas menancap kawat)"
		lbl_crimp_status_a.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		if plug_img_a and tex_plug_crimped:
			plug_img_a.texture = tex_plug_crimped
		if btn_crimp_a: btn_crimp_a.disabled = true
	if is_crimped_b:
		lbl_crimp_status_b.text = "Status: TERCRIMP PERMANEN [OK] (Pin emas menancap kawat)"
		lbl_crimp_status_b.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		if plug_img_b and tex_plug_crimped:
			plug_img_b.texture = tex_plug_crimped
		if btn_crimp_b: btn_crimp_b.disabled = true
	if is_crimped_a and is_crimped_b:
		if crimp_tool_rect and tex_crimper_crimped:
			crimp_tool_rect.texture = tex_crimper_crimped
		if btn_crimp_both: btn_crimp_both.disabled = true
		if btn_step3_next:
			var s3_locked: bool = btn_step3_next.disabled
			btn_step3_next.disabled = false
			if s3_locked:
				_cta_pulse(btn_step3_next)

func _on_s4_plug_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if is_plugged_tester:
		_toggle_plug_tester() # klik steker saat terpasang = cabut
		return
	_start_s4_plug_drag()

func _start_s4_plug_drag() -> void:
	if not is_plugged_tester and lbl_tester_cable_link and btn_plug_tester and btn_plug_tester.disabled:
		if lbl_tester_cable_link:
			lbl_tester_cable_link.text = "[ TERTAHAN ] Crimp dulu konektor sebelum uji."
		return
	s4_plug_dragging = true
	if s4_plug_ghost and is_instance_valid(s4_plug_ghost):
		s4_plug_ghost.queue_free()
	var ghost := TextureRect.new()
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghost.size = Vector2(130, 78)
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.modulate = Color(1, 1, 1, 0.9)
	if s4_tex_plug:
		ghost.texture = s4_tex_plug
	add_child(ghost)
	s4_plug_ghost = ghost
	if s4_plug_src and is_instance_valid(s4_plug_src):
		s4_plug_src.modulate = Color(1, 1, 1, 0.25)
	if lbl_tester_cable_link:
		lbl_tester_cable_link.text = "[ SERET ] Jatuhkan steker ke MASTER UNIT / REMOTE TERMINATOR."

func _end_s4_plug_drag(vp_point: Vector2) -> void:
	s4_plug_dragging = false
	if s4_plug_ghost and is_instance_valid(s4_plug_ghost):
		s4_plug_ghost.queue_free()
		s4_plug_ghost = null
	if s4_plug_src and is_instance_valid(s4_plug_src):
		s4_plug_src.modulate = Color(1, 1, 1, 1)
	if is_plugged_tester:
		return
	var canvas_pt: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * vp_point
	var hit := false
	for tr in [master_tex_rect, remote_tex_rect]:
		if tr != null and is_instance_valid(tr) and tr.get_global_rect().has_point(canvas_pt):
			hit = true
			break
	if hit:
		_toggle_plug_tester()
	elif lbl_tester_cable_link:
		lbl_tester_cable_link.text = "[ LEPAS ] Jatuhkan tepat di unit tester."

func _blink_tester_sprites(master_frame: int, remote_frame: int) -> void:
	# Kedip di SPRITE: tukar frame unit (0..8 = jumlah LED menyala), lalu pulsa cahaya.
	if master_tex_rect and is_instance_valid(master_tex_rect) and master_frame >= 0:
		var mtex = load("res://assets/sprites/workbench/tools/lan_tester_master_%d.png" % clampi(master_frame, 0, 8))
		if mtex:
			master_tex_rect.texture = mtex
	if remote_tex_rect and is_instance_valid(remote_tex_rect) and remote_frame >= 0:
		var rtex = load("res://assets/sprites/workbench/tools/lan_remote_%d.png" % clampi(remote_frame, 0, 8))
		if rtex:
			remote_tex_rect.texture = rtex
	for tr in [master_tex_rect, remote_tex_rect]:
		if tr == null or not is_instance_valid(tr):
			continue
		if remote_frame < 0 and tr == remote_tex_rect:
			continue
		tr.modulate = Color(1.6, 1.6, 1.6)
		var tw = create_tween()
		tw.tween_property(tr, "modulate", Color.WHITE, 0.3)

func _set_tester_final(kind: String) -> void:
	if master_tex_rect and is_instance_valid(master_tex_rect):
		var mtex = load("res://assets/sprites/workbench/tools/lan_tester_master_%s.png" % kind)
		if mtex:
			master_tex_rect.texture = mtex
	if remote_tex_rect and is_instance_valid(remote_tex_rect):
		var rtex = load("res://assets/sprites/workbench/tools/lan_remote_%s.png" % kind)
		if rtex:
			remote_tex_rect.texture = rtex

func _add_cta_spacer(v: VBoxContainer) -> void:
	# ponytail: dorong CTA ke dasar panel; hapus saat action-bar redesign dipakai
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.size_flags_stretch_ratio = 0.25
	v.add_child(sp)

func _cta_pulse(btn: Control) -> void:
	# ponytail: pulse sekali saat CTA terbuka; hapus jika sudah pakai action-bar baru
	if btn == null or not is_instance_valid(btn):
		return
	btn.pivot_offset = btn.size * 0.5
	var tw := create_tween()
	tw.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.12).set_trans(Tween.TRANS_SINE)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_SINE)

func _zoom_tester(focus: bool) -> void:
	# Zoom pindah ke LAN tester saat steker terpasang.
	var tr = s4_units_hbox
	if tr == null or not is_instance_valid(tr):
		return
	tr.pivot_offset = tr.size * 0.5
	var target := Vector2.ONE
	if focus:
		var lim := 1.28
		var pc := tr.get_parent_control()
		if pc != null and tr.size.x > 0.0:
			lim = clampf((pc.size.x - 8.0) / tr.size.x, 1.0, 1.28)
		target = Vector2(lim, lim)
	var tw = create_tween()
	tw.tween_property(tr, "scale", target, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _toggle_plug_tester() -> void:
	is_plugged_tester = not is_plugged_tester
	_zoom_tester(is_plugged_tester)
	if is_plugged_tester:
		if btn_plug_tester:
			btn_plug_tester.text = "[-] CABUT KABEL DARI TESTER"
			btn_plug_tester.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		if btn_start_tester:
			btn_start_tester.disabled = false
		if lbl_tester_result:
			lbl_tester_result.text = "Kabel terpasang pada Master & Remote unit. Siap memulai pengujian."
		if lbl_tester_cable_link:
			lbl_tester_cable_link.text = "=== KABEL UTP TERHUBUNG KE PORT RJ45 MASTER & REMOTE ==="
			lbl_tester_cable_link.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
		_play_sfx("plug")
	else:
		if btn_plug_tester:
			btn_plug_tester.text = "[+] COLOKKAN / SERET STEKER"
			btn_plug_tester.remove_theme_color_override("font_color")
		if btn_start_tester:
			btn_start_tester.disabled = true
		if lbl_tester_result:
			lbl_tester_result.text = "Kabel dicabut dari tester."
		if lbl_tester_cable_link:
			lbl_tester_cable_link.text = "[ KABEL BELUM DICOLOK KE TESTER ]"
			lbl_tester_cable_link.add_theme_color_override("font_color", Color(0.65, 0.70, 0.80))
		_blink_tester_sprites(0, 0)
		_play_sfx("unplug")

func _toggle_tester_speed() -> void:
	tester_speed_slow = not tester_speed_slow
	if tester_speed_slow:
		btn_speed_tester.text = "SPEED: SLOW (S)"
	else:
		btn_speed_tester.text = "SPEED: NORMAL"
	_play_sfx("ui_click")

func _start_tester_cycle() -> void:
	if not is_plugged_tester:
		return
	tester_running = true
	tester_pin_step = 0
	tester_timer = 0.0
	tester_history.clear()
	if btn_start_tester:
		btn_start_tester.disabled = true
	if log_tester_text:
		log_tester_text.text = "[color=#00ff66]Memulai sekuen pengujian kontinuitas 8 pin...[/color]\n"
	_play_sfx("tester_start")

func _process_tester_sequencer(delta: float) -> void:
	tester_timer += delta
	var delay = 0.45 if tester_speed_slow else 0.22
	if tester_timer >= delay:
		tester_timer = 0.0
		_test_step_pin(tester_pin_step)
		tester_pin_step += 1
		if tester_pin_step >= 8:
			_finish_tester_cycle()

func _test_step_pin(pin_idx: int) -> void:
	_blink_tester_sprites(pin_idx + 1, -1)
	var wire_a = slots_a[pin_idx]
	if lbl_master_readout:
		lbl_master_readout.text = "PIN %d: %s" % [pin_idx + 1, WIRE_INFO[wire_a]["name"] if WIRE_INFO.has(wire_a) else "--"]
	
	var remote_idx = -1
	if is_crimped_a and is_crimped_b and wire_a != "":
		for j in range(8):
			if slots_b[j] == wire_a:
				remote_idx = j
				break

	if remote_idx != -1:
		_blink_tester_sprites(pin_idx + 1, remote_idx + 1)
		if lbl_remote_readout:
			lbl_remote_readout.text = "PIN %d: %s" % [remote_idx + 1, WIRE_INFO[wire_a]["name"] if WIRE_INFO.has(wire_a) else "--"]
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
		_set_tester_final("fail")
		log_tester_text.text = "[color=#ff5555]Hasil Pengujian: GAGAL (FAIL)[/color]
Pin emas 8P8C belum ditekan oleh tang crimping."
		return

	if c_type == "CROSSOVER":
		lbl_tester_result.text = "LULUS QC: KABEL CROSSOVER SEMPURNA (1->3, 2->6, 3->1, 6->2)"
		lbl_tester_result.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		log_tester_text.text = """[color=#55ff88]LULUS QC 100%: Crossover (T568A ke T568B)[/color]
1->3 • 2->6 • 3->1 • 6->2 • pin 4,5,7,8 lurus. Siap pakai tanpa switch."""
		_set_tester_final("ok")
		if btn_step4_next:
			var s4_ready: bool = btn_step4_next.disabled
			btn_step4_next.disabled = false
			if s4_ready:
				_cta_pulse(btn_step4_next)
	elif c_type == "STRAIGHT":
		lbl_tester_result.text = "LULUS QC: KABEL STRAIGHT-THROUGH SEMPURNA (Pin 1 s/d 8 Sinkron Lurus)"
		lbl_tester_result.add_theme_color_override("font_color", Color(0.2, 0.9, 1.0))
		log_tester_text.text = """[color=#55ddff]LULUS QC 100%: Straight-Through[/color]
Pin 1-8 berurutan 1:1. Siap pakai ke Switch atau Router."""
		_set_tester_final("ok")
		if btn_step4_next:
			var s4_ready: bool = btn_step4_next.disabled
			btn_step4_next.disabled = false
			if s4_ready:
				_cta_pulse(btn_step4_next)
	else:
		lbl_tester_result.text = "GAGAL QC: Urutan kawat bersilang tidak sesuai standar (Miswire)!"
		lbl_tester_result.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
		_set_tester_final("fail")
		log_tester_text.text = "[color=#ff5555]Hasil Pengujian: GAGAL[/color]
Terdapat pin yang tertukar di luar standar T568A maupun T568B."
		if btn_step4_next:
			btn_step4_next.disabled = true

func _select_ping_scenario(scn: String) -> void:
	ping_scenario = scn
	if scn == "pc_to_pc":
		btn_scenario_pc_to_pc.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
		btn_scenario_pc_to_switch.remove_theme_color_override("font_color")
		lbl_topology_desc.text = "Peer-to-Peer: Laptop 01 -> 192.168.1.20. Butuh CROSSOVER (T568A->T568B) bila Auto-MDIX nonaktif."
	else:
		btn_scenario_pc_to_switch.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
		btn_scenario_pc_to_pc.remove_theme_color_override("font_color")
		lbl_topology_desc.text = "Switch NOC: Laptop 01 -> 192.168.1.1. Butuh STRAIGHT-THROUGH."
	_play_sfx("ui_hover")

func _start_ping_test() -> void:
	if ping_running:
		return
	
	if not lan_cable_plugged:
		terminal_text.append_text("[color=#ff5555]connect: Network is unreachable (Kabel LAN belum terhubung ke port RJ-45).[/color]
")
		lbl_ping_summary.text = "VERIFIKASI GAGAL: Media Disconnected."
		lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")
		return

	if laptop1_state != "READY" or laptop2_state != "READY":
		terminal_text.append_text("[color=#ff5555]connect: Device power off (Kedua laptop harus dalam kondisi hidup & desktop ready).[/color]
")
		lbl_ping_summary.text = "VERIFIKASI GAGAL: Perangkat mati."
		lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")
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
		if ping_scenario == "pc_to_pc":
			if c_type == "CROSSOVER" or (c_type == "STRAIGHT" and auto_mdix_enabled):
				success = true
		elif ping_scenario == "pc_to_switch" and c_type == "STRAIGHT":
			success = true
			
	if success:
		ping_lines.append("64 bytes from %s: icmp_seq=1 ttl=64 time=0.42 ms" % target_ip)
		ping_lines.append("64 bytes from %s: icmp_seq=2 ttl=64 time=0.38 ms" % target_ip)
		ping_lines.append("64 bytes from %s: icmp_seq=3 ttl=64 time=0.35 ms" % target_ip)
		ping_lines.append("64 bytes from %s: icmp_seq=4 ttl=64 time=0.40 ms" % target_ip)
		ping_lines.append("--- %s ping statistics ---" % target_ip)
		ping_lines.append("4 packets transmitted, 4 received, [color=#55ff88]0% packet loss[/color], time 3004ms")
		ping_lines.append("rtt min/avg/max/mdev = 0.350/0.387/0.420/0.025 ms")
		ping_lines.append("[color=#55ff88][OK] KONEKSI FISIK & LOGIKAL TERHUBUNG SEMPURNA![/color]")
	else:
		if not (is_crimped_a and is_crimped_b):
			ping_lines.append("From 192.168.1.10 icmp_seq=1 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("From 192.168.1.10 icmp_seq=2 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("--- %s ping statistics ---" % target_ip)
			ping_lines.append("4 packets transmitted, 0 received, [color=#ff5555]100% packet loss[/color]")
			ping_lines.append("[color=#ff5555][FAIL] Physical link down: Konektor belum dicrimp dengan tang![/color]")
		elif ping_scenario == "pc_to_pc" and c_type != "CROSSOVER" and not auto_mdix_enabled:
			ping_lines.append("From 192.168.1.10 icmp_seq=1 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("From 192.168.1.10 icmp_seq=2 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("--- %s ping statistics ---" % target_ip)
			ping_lines.append("4 packets transmitted, 0 received, [color=#ff5555]100% packet loss[/color]")
			ping_lines.append("[color=#ff5555][FAIL] Bentrok Pin TX/RX: Koneksi PC-PC tanpa Auto-MDIX butuh kabel CROSSOVER![/color]")
		else:
			ping_lines.append("From 192.168.1.10 icmp_seq=1 [color=#ff5555]Destination Host Unreachable[/color]")
			ping_lines.append("--- %s ping statistics ---" % target_ip)
			ping_lines.append("4 packets transmitted, 0 received, [color=#ff5555]100% packet loss[/color]")
			ping_lines.append("[color=#ff5555][FAIL] Koneksi ke switch membutuhkan kabel STRAIGHT-THROUGH![/color]")

func _process_ping_terminal(delta: float) -> void:
	ping_timer += delta
	if ping_timer >= 0.38:
		ping_timer = 0.0
		if ping_line_step < ping_lines.size():
			terminal_text.append_text(ping_lines[ping_line_step] + "
")
			if "bytes from" in ping_lines[ping_line_step]:
				_play_sfx("ping_reply")
				led_laptop1_act.color = Color(1.0, 0.75, 0.2)
				led_laptop2_act.color = Color(1.0, 0.75, 0.2)
			ping_line_step += 1
		else:
			ping_running = false
			btn_run_ping.disabled = false
			led_laptop1_act.color = Color(0.2, 0.2, 0.2)
			led_laptop2_act.color = Color(0.2, 0.2, 0.2)
			_evaluate_ping_completion()

func _evaluate_ping_completion() -> void:
	var c_type = _get_cable_type()
	var success = (is_crimped_a and is_crimped_b and ((ping_scenario == "pc_to_pc" and (c_type == "CROSSOVER" or (c_type == "STRAIGHT" and auto_mdix_enabled))) or (ping_scenario == "pc_to_switch" and c_type == "STRAIGHT")))
	if success:
		lbl_ping_summary.text = "VERIFIKASI PING BERHASIL! 0% Packet Loss."
		lbl_ping_summary.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		_play_sfx("test_pass")
		_refresh_lab_report()
		if btn_claim_reward:
			btn_claim_reward.disabled = false
	else:
		lbl_ping_summary.text = "VERIFIKASI GAGAL: 100% Packet Loss. Periksa tipe kabel & crimping."
		lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")
		if btn_claim_reward:
			btn_claim_reward.disabled = true

func _on_claim_reward_pressed() -> void:
	if is_reward_claimed:
		_on_back_pressed()
		return
	is_reward_claimed = true
	if btn_claim_reward:
		btn_claim_reward.disabled = false
		btn_claim_reward.text = "[ REWARD TERKLAIM - KEMBALI KE KANTOR NOC >> ]"
	
	var gs = _get_game_state()
	if gs != null:
		if not gs.active_quest.is_empty():
			_unlock_stage(5)          # buka progres tahap tanpa +1 tiket
			gs.complete_active_quest()  # +N tiket dari quest + kosongkan active_quest
			tickets = gs.tickets
			_refresh_ticket_hud()
		else:
			_complete_stage(5)          # main lewat workbench: +1 tiket lokal + GameState
	_play_sfx("quest_complete")

	lbl_ping_summary.text = "PRAKTIKUM SELESAI! +1 Tiket diterima. Klik tombol di atas untuk kembali ke kantor."
	lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.9, 0.2))

# ==============================================================================
# MODAL PANDUAN SOP TEKNISI
# ==============================================================================
func _build_guide_modal() -> void:
	guide_modal = Panel.new()
	guide_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	guide_modal.offset_left = 60
	guide_modal.offset_top = 40
	guide_modal.offset_right = -60
	guide_modal.offset_bottom = -40
	guide_modal.visible = false
	
	var gm_style = StyleBoxFlat.new()
	gm_style.bg_color = Color(0.08, 0.10, 0.14, 0.98)
	gm_style.border_color = Color(0.24, 0.27, 0.34, 1.0)
	gm_style.border_width_left = 2
	gm_style.border_width_right = 2
	gm_style.border_width_top = 2
	gm_style.border_width_bottom = 2
	gm_style.set_corner_radius_all(10)
	guide_modal.add_theme_stylebox_override("panel", gm_style)
	add_child(guide_modal)

	var g_vbox = VBoxContainer.new()
	g_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	g_vbox.offset_left = 24
	g_vbox.offset_top = 20
	g_vbox.offset_right = -24
	g_vbox.offset_bottom = -20
	g_vbox.add_theme_constant_override("separation", 14)
	guide_modal.add_child(g_vbox)

	var g_title = Label.new()
	g_title.text = "PANDUAN SOP STANDAR MEJA KERJA TEKNISI JARINGAN"
	g_title.add_theme_font_size_override("font_size", 18)
	g_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	g_vbox.add_child(g_title)

	var g_text = RichTextLabel.new()
	g_text.bbcode_enabled = true
	g_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	g_text.text = """[b][color=#FFB826]ALUR 5 TAHAP PRAKTIKUM MEJA KERJA:[/color][/b]
1. [b]Tahap 1 - Kupas & Urai Kawat:[/b] Kupas jaket luar PVC 25 mm dengan wire stripper, lalu uraikan 4 pasang lilitan kawat tembaga secara rapi.
2. [b]Tahap 2 - Susun Urutan Pinout & Potong Rata:[/b] Atur 8 kawat sesuai standar TIA/EIA-568A atau TIA/EIA-568B, lalu potong kawat secara rata tegak lurus sepanjang 12 mm.
3. [b]Tahap 3 - Penyisipan RJ-45 & Crimping:[/b] Masukkan 8 kawat hingga mentok ke ujung pin emas modular jack 8P8C, lalu jepit kuat dengan tang crimping hingga klem jaket terkunci.
4. [b]Tahap 4 - Uji LAN Tester:[/b] Colokkan kedua ujung kabel ke Master & Remote unit tester, lalu jalankan pengujian sekuen 8 LED untuk memverifikasi kontinuitas jalur sinyal.
5. [b]Tahap 5 - Interkoneksi Dual Laptop & Transfer SMB:[/b] Nyalakan kedua laptop, colokkan kabel LAN ke kedua port RJ-45, lakukan uji ping ICMP di Command Prompt, dan kirim berkas 640 MB melalui SMB share hingga tuntas 100%."""
	g_vbox.add_child(g_text)

	var btn_close_guide = Button.new()
	btn_close_guide.text = "[ TUTUP PANDUAN ]"
	btn_close_guide.custom_minimum_size = Vector2(0, 42)
	_style_industrial_button(btn_close_guide, Color(0.16, 0.20, 0.28), Color(0.35, 0.42, 0.55), Color(0.9, 0.94, 1.0))
	btn_close_guide.pressed.connect(_toggle_guide_modal)
	g_vbox.add_child(btn_close_guide)

func _toggle_guide_modal() -> void:
	guide_modal.visible = not guide_modal.visible
	_play_sfx("ui_click")

# ==============================================================================
# LOGIKA TEST HARNESS API (TEST_WIRING_LOGIC & TEST_E2E_GAME_LOOP)
# ==============================================================================
func validate_end(slots: Array) -> Dictionary:
	var is_complete = true
	for s in slots:
		if s == "":
			is_complete = false
			break
			
	var is_a = true
	var is_b = true
	for i in range(8):
		if i >= slots.size() or slots[i] != T568A_PINOUT[i]:
			is_a = false
		if i >= slots.size() or slots[i] != T568B_PINOUT[i]:
			is_b = false
			
	var std = "UNKNOWN"
	var is_valid = false
	var signal_integrity = 0.0
	
	if is_complete:
		if is_b:
			std = "T568B"
			is_valid = true
			signal_integrity = 100.0
		elif is_a:
			std = "T568A"
			is_valid = true
			signal_integrity = 100.0
			
	return {
		"is_valid": is_valid,
		"is_complete": is_complete,
		"standard": std,
		"signal_integrity": signal_integrity
	}

func evaluate_cable(side_a: Array, side_b: Array, intended_connection: String = "pc_to_switch") -> Dictionary:
	var val_a = validate_end(side_a)
	var val_b = validate_end(side_b)
	
	if not val_a["is_complete"] or not val_b["is_complete"]:
		return {
			"is_functional": false,
			"cable_type": "INCOMPLETE",
			"type": "INCOMPLETE",
			"success": false,
			"reason": "PIN_INCOMPLETE"
		}
		
	var std_a = val_a["standard"]
	var std_b = val_b["standard"]
	var c_type = "MISWIRE"
	
	if (std_a == "T568A" and std_b == "T568B") or (std_a == "T568B" and std_b == "T568A"):
		c_type = "CROSSOVER"
	elif (std_a == "T568B" and std_b == "T568B") or (std_a == "T568A" and std_b == "T568A"):
		c_type = "STRAIGHT_THROUGH"
		
	var functional = false
	if intended_connection == "pc_to_switch":
		functional = (c_type == "STRAIGHT_THROUGH")
	elif intended_connection == "switch_to_switch" or intended_connection == "pc_to_pc":
		functional = (c_type == "CROSSOVER")
		
	return {
		"is_functional": functional,
		"success": functional,
		"cable_type": c_type,
		"type": c_type,
		"side_a": std_a,
		"side_b": std_b,
		"reason": "OK" if functional else "WRONG_CABLE_TYPE"
	}

func _on_back_pressed() -> void:
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("change_scene"):
		sm.change_scene("res://src/scenes/gameplay/overworld_room/tech_office.tscn", "Kembali ke Kantor Divisi NOC...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/overworld_room/tech_office.tscn")
