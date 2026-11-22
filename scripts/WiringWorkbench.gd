class_name WiringWorkbench
extends Control

const LANSimulator = preload("res://scripts/LANSimulator.gd")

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

# Step 3: Sisip & Crimp Tang (Simulasi Praktikum TKJ)
var is_crimped_a: bool = false
var is_crimped_b: bool = false
var step3_active_side: String = "A" # "A" or "B"
var step3_substep: int = 1 # 1: Ukur/Potong, 2: Urut Pinout, 3: Sisip ke RJ-45, 4: Crimp Ratchet
var crimp_results: Dictionary = {
	"A": {
		"cut_performed": false,
		"wire_length_mm": 13.0,
		"length_ok": true,
		"pinout_ok": false,
		"scrambled": false,
		"insert_wire_x": 150.0,
		"insert_depth": 1.0,
		"insert_ok": true,
		"jacket_locked": true,
		"ratchet_locked": false,
		"clip_cracked": false,
		"crimp_quality": 100.0,
		"is_crimped": false,
		"status_text": "Belum Diproses"
	},
	"B": {
		"cut_performed": false,
		"wire_length_mm": 13.0,
		"length_ok": true,
		"pinout_ok": false,
		"scrambled": false,
		"insert_wire_x": 150.0,
		"insert_depth": 1.0,
		"insert_ok": true,
		"jacket_locked": true,
		"ratchet_locked": false,
		"clip_cracked": false,
		"crimp_quality": 100.0,
		"is_crimped": false,
		"status_text": "Belum Diproses"
	}
}

# Step 4: Uji LAN Tester
var target_cable_type: String = "STRAIGHT" # "STRAIGHT" or "CROSSOVER"
var btn_target_cable_type: Button = null

var is_plugged_tester: bool = false
var is_plugged_master: bool = false
var is_plugged_remote: bool = false
var btn_plug_master: Button = null
var btn_plug_remote: Button = null
var btn_start_tester: Button = null
var lbl_master_socket_status: Label = null
var lbl_remote_socket_status: Label = null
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
var _toast_node: Control = null
var _is_advancing_stage: bool = false
var _victory_overlay_triggered: bool = false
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
	{"name": "Tang Pemotong", "icon": "res://assets/sprites/workbench/tools/tool_flush_cutter_idle.png", "key": "2", "id": "cutter", "default": false},
	{"name": "Tang Crimping", "icon": "res://assets/sprites/workbench/tools/tool_crimper_idle.png", "key": "3", "id": "crimper", "default": false},
	{"name": "LAN Cable Tester", "icon": "res://assets/sprites/workbench/lan_tester.png", "key": "4", "id": "tester", "default": false},
	{"name": "Switch Hub Gigabit", "icon": "res://assets/sprites/workbench/tools/lan_switch_idle.png", "key": "5", "id": "switch", "default": false},
]

# Ticket economy (opsi B: mulai pegang 1 ticket). Test-safe: state lokal, sync ke GameState bila ada.
var tickets: int = 1
var owned_tools: Dictionary = {
	"stripper": false,
	"cutter": false,
	"crimper": false,
	"tester": false,
	"switch": false,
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
var crimp_lever_box: Panel

# Step 3 Stepper & Interactive Nodes
var step3_btn_side_a: Button
var step3_btn_side_b: Button
var step3_subtabs: Array[Button] = []
var step3_view_panels: Array[Control] = []

# Sub-step 1: Ukur/Potong (Oscillating Blade Timing Mini-game)
var s3_cut_osc_time: float = 0.0
var s3_cut_performed: bool = false
var s3_cur_cut_mm: float = 13.0
var s3_btn_cut_timing: Button
var s3_btn_cut_retry: Button
var s3_lbl_length_readout: Label
var s3_ruler_cut_line: ColorRect
var s3_ruler_blade_marker: Label
var s3_ruler_bottom_marker: Label
var s3_trim_wires_rect: TextureRect

# Sub-step 2: Urut Pinout (Interactive Wire Pin Reordering, drag/swap blocks)
var s3_dragged_pin_idx: int = -1
var s3_selected_pin_idx: int = -1
var s3_wire_align_offset: float = 0.0
var s3_wire_align_dragging: bool = false
var s3_wire_aligned: bool = false
var s3_pinout_preview_box: HBoxContainer
var s3_lbl_pinout_eval: Label
var s3_lbl_pinout_pattern_header: Label
var s3_btn_fix_pinout: Button = null
var s3_pin_slot_panels: Array[Panel] = []
var s3_pin_color_bars: Array[ColorRect] = []
var s3_pin_name_labels: Array[Label] = []
var s3_pin_status_labels: Array[Label] = []

# Sub-step 3: Sisip RJ-45 (Direct Mouse Drag Insertion, no slider)
var s3_insert_wire_x: float = 50.0
var s3_insert_dragging: bool = false
var s3_insert_locked: bool = false
var s3_lbl_insert_depth: Label
var s3_insert_wires_rect: TextureRect
var s3_insert_plug_rect: TextureRect
var s3_lbl_insert_feedback: Label
var s3_btn_lock_insert: Button

# Sub-step 4: Crimp Ratchet
var s3_lbl_crimp_pressure_readout: Label
var s3_lbl_ratchet_state: Label
var s3_btn_crack_recovery: Button
var s3_crimp_upper_jaw: Panel
var s3_crimp_yellow_indicator: ColorRect
var s3_crimp_pin_rects: Array[ColorRect] = []
var s3_btn_crimp_press_down: Button = null

# Telemetry Readouts
var s3_telem_side: Label
var s3_telem_length: Label
var s3_telem_pinout: Label
var s3_telem_insert: Label
var s3_telem_jacket: Label
var s3_telem_status: Label
var s3_lbl_sop_guidance: RichTextLabel
var s3_btn_sub_action: Button
var s3_btn_reset_connector: Button

# ==============================================================================
# Step 4 Nodes & State: Authentic TKJ LAN Cable Continuity Tester
# "Ambil - Seret - Colok - Uji - Diagnosis"
# ==============================================================================
var stage4Result: Dictionary = {
	"passed": false,
	"cableType": "unknown",
	"matchesTarget": false,
	"diagnosisCorrect": false,
	"notes": [],
	"score": 0,
	"attempts": 0,
	"rotationsObserved": 0
}

var s4_active_cable: LANSimulator.CableModel = null
var s4_cables: Array = []
var s4_selected_cable_idx: int = 0
var s4_conn_a_plugged: bool = false
var s4_conn_b_plugged: bool = false
var s4_conn_a_orientation: int = 0 # 0 = klip bawah (benar), 1 = klip atas
var s4_conn_b_orientation: int = 0
var s4_conn_a_loose: bool = false
var s4_conn_b_loose: bool = false
var s4_power_mode: String = "OFF" # "OFF", "ON", "SLOW"
var s4_sweep_paused: bool = false
var s4_rotations_count: int = 0
var s4_difficulty_mode: String = "PRAKTIKUM" # "PRAKTIKUM", "BELAJAR", "UJIAN"

var s4_player_cable_type: String = "STRAIGHT"
var s4_player_diagnosis: String = "SEMPURNA"
var s4_wiggling_side: String = ""
var s4_wiggle_intensity: float = 0.0
var s4_wiggle_timer: float = 0.0

var s4_cable_canvas: Control = null
var s4_zoom_modal: Control = null
var s4_power_switch_slider: HSlider = null
var btn_s4_power_toggle: Button = null
var btn_s4_power_off: Button = null
var btn_s4_power_on: Button = null
var btn_s4_power_slow: Button = null
var led_s4_power_indicator: ColorRect = null
var lbl_s4_power_status: Label = null

var s4_tx_status_lbl: Label = null
var s4_rx_status_lbl: Label = null
var btn_s4_plug_a: Button = null
var btn_s4_plug_b: Button = null
var btn_s4_rot_a: Button = null
var btn_s4_rot_b: Button = null
var btn_s4_wiggle_a: Button = null
var btn_s4_wiggle_b: Button = null

var s4_conn_node_a: Panel = null
var s4_conn_node_b: Panel = null
var s4_conn_a_pos: Vector2 = Vector2(40, 95)
var s4_conn_b_pos: Vector2 = Vector2(400, 95)
var s4_dragging_conn: String = ""
var s4_drag_start_mpos: Vector2 = Vector2.ZERO
var s4_drag_start_cpos: Vector2 = Vector2.ZERO
var s4_snap_hover_master: bool = false
var s4_snap_hover_remote: bool = false

var tray_cable_buttons: Array[Button] = []
var btn_s4_difficulty: Button = null
var btn_s4_zoom: Button = null
var btn_s4_freeze: Button = null
var lbl_s4_rotation_counter: Label = null
var s4_opt_type_btns: Array[Button] = []
var s4_opt_diag_btns: Array[Button] = []
var btn_step4_verify_qc: Button = null
var lbl_s4_qc_feedback: RichTextLabel = null
var lbl_tester_result: Label = null
var s4_loose_warning_lbl: Label = null
var s4_active_stream_lbl: Label = null
var s4_active_status_lbl: Label = null

var btn_step4_next: Button = null
var master_tex_rect: TextureRect = null
var remote_tex_rect: TextureRect = null
var s4_master_led_dots: Array[ColorRect] = []
var s4_remote_led_dots: Array[ColorRect] = []
var s4_matrix_status_labels: Array[Label] = []
var s4_matrix_row_panels: Array[Panel] = []
var s4_matrix_wire_chips: Array[ColorRect] = []
var s4_matrix_arrow_labels: Array[Label] = []
var s4_matrix_rx_labels: Array[Label] = []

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

# ==============================================================================
# Step 5 Phase Machine & Advanced Mechanics State
# ==============================================================================
enum Stage5Phase {
	PHASE1_PHYSICAL_CABLE = 1,
	PHASE2_IP_CONFIG = 2,
	PHASE3_PING_TEST = 3,
	PHASE4_FILE_SHARE_SETUP = 4,
	PHASE5_FILE_TRANSFER = 5,
	PHASE6_EVAL_REWARD = 6
}
var s5_current_phase: int = 1
var s5_guide_mode: String = "PEMANDU" # "PEMANDU" (ghost text) atau "MANDIRI"

# Phase 1: Physical Cable & Ports
var s5_cable_canvas: Control = null
var s5_conn_a_pos: Vector2 = Vector2(80, 60)
var s5_conn_b_pos: Vector2 = Vector2(380, 60)
var s5_conn_a_plugged: bool = false
var s5_conn_b_plugged: bool = false
var s5_dragging_conn: String = ""
var s5_drag_start_mpos: Vector2 = Vector2.ZERO
var s5_drag_start_cpos: Vector2 = Vector2.ZERO
var s5_snap_hover_lp1: bool = false
var s5_snap_hover_lp2: bool = false
var s5_conn_node_a: Panel = null
var s5_conn_node_b: Panel = null
var s5_nic_info_lbl1: Label = null
var s5_nic_info_lbl2: Label = null
var btn_s5_p1_next: Button = null

# Phase 2: IPv4 Configuration
var s5_ip_lp1: String = "192.168.1.10"
var s5_mask_lp1: String = "255.255.255.0"
var s5_ip_lp2: String = "192.168.1.20"
var s5_mask_lp2: String = "255.255.255.0"
var s5_ip_configured: bool = false
var s5_line_ip_lp1: LineEdit = null
var s5_line_mask_lp1: LineEdit = null
var s5_line_ip_lp2: LineEdit = null
var s5_line_mask_lp2: LineEdit = null
var lbl_s5_ip_status: Label = null
var btn_s5_p2_next: Button = null

# Phase 3: Ping Troubleshooting Steps & Ghost Typing
var s5_ping_step: int = 1 # 1: Loopback, 2: Local NIC, 3: Remote Target
var s5_ping_step1_done: bool = false
var s5_ping_step2_done: bool = false
var s5_ping_step3_done: bool = false
var s5_firewall_lp2: bool = false # Toggle Windows Firewall on Laptop 2
var btn_s5_firewall_toggle: Button = null
var s5_ghost_target: String = "ping 127.0.0.1"
var s5_typed_text: String = ""
var s5_caret_timer: float = 0.0
var s5_caret_visible: bool = true
var s5_ghost_label: Label = null
var s5_input_label: Label = null
var s5_caret_label: Label = null
var s5_btn_autofill: Button = null
var s5_btn_submit_cmd: Button = null
var s5_ping_packet_t: float = 0.0
var s5_ping_packet_active: bool = false
var s5_ping_queue: Array = []
var s5_ping_packet_timer: float = 0.0
var s5_mid_visual_box: Panel = null
var s5_flying_file_badge: Panel = null
var s5_flying_file_lbl: Label = null
var s5_lbl_ping_step_hints: Label = null
var s5_diag_panel: Panel = null
var s5_lbl_diag_text: Label = null
var btn_s5_p3_next: Button = null

# Phase 4: Folder Sharing & Run Dialog
var s5_folder_shared: bool = false
var s5_share_discovery: bool = true
var s5_run_ghost_target: String = "\\\\192.168.1.20\\Data_Praktikum"
var s5_run_typed_text: String = ""
var s5_run_input_lbl: Label = null
var s5_run_ghost_lbl: Label = null
var s5_run_caret_lbl: Label = null
var s5_btn_run_autofill: Button = null
var s5_btn_run_submit: Button = null
var btn_s5_share_toggle: Button = null
var btn_s5_discovery_toggle: Button = null
var lbl_s5_run_status: Label = null
var btn_s5_p4_next: Button = null

# Phase 5: File Transfer Selection
var s5_transfer_file_idx: int = 0
var s5_transfer_files: Array[Dictionary] = [
	{"name": "laporan_praktikum.docx", "size_mb": 4.0, "icon": "DOC"},
	{"name": "dokumentasi_kabel.jpg", "size_mb": 12.0, "icon": "IMG"},
	{"name": "backup_firmware_switch.bin", "size_mb": 120.0, "icon": "BIN"}
]
var s5_transfer_stalled: bool = false
var btn_s5_transfer_retry: Button = null
var btn_s5_p5_next: Button = null

# Phase Containers & Buttons
var s5_phase_buttons: Array[Button] = []
var s5_phase_panels: Array[Control] = []
var s5_star_lbl: Label = null
var s5_eval_feedback_lbl: RichTextLabel = null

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
	_connect_gs_signals()

func _process(delta: float) -> void:
	if current_step == 3 and step3_substep == 1 and not s3_cut_performed:
		_process_step3_blade_oscillation(delta)
	elif current_step == 4 and tester_running:
		_process_tester_sequencer(delta)
	elif current_step == 5:
		if laptop1_state == "BOOTING" or laptop2_state == "BOOTING":
			_process_laptop_booting(delta)
		if ping_running:
			_process_ping_terminal(delta)
		if file_transfer_running:
			_process_file_transfer(delta)
		_process_s5_animations(delta)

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

	# 2. Top Header Bar (Height 46px - Elevated & Compact)
	header_panel = Panel.new()
	header_panel.custom_minimum_size = Vector2(0, 46)
	header_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header_panel.offset_left = 20
	header_panel.offset_top = 6
	header_panel.offset_right = -20
	header_panel.offset_bottom = 52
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
	h_hbox.offset_left = 14
	h_hbox.offset_right = -14
	h_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	h_hbox.add_theme_constant_override("separation", 14)
	header_panel.add_child(h_hbox)

	var title_lbl = Label.new()
	title_lbl.text = "MEJA KERJA KABEL UTP CAT5e"
	title_lbl.add_theme_font_size_override("font_size", 18)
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
		var q_title_l = q_title.to_lower()
		var q_std_l = q_std.to_lower()
		if "cross" in q_title_l or "cross" in q_std_l:
			target_cable_type = "CROSSOVER"
		else:
			target_cable_type = "STRAIGHT"
	else:
		side_info_lbl.text = "[ MEJA TEKNISI: ELEKTRIKAL & JARINGAN ]"
	side_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_info_lbl.add_theme_font_size_override("font_size", 13)
	side_info_lbl.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
	side_info_lbl.add_theme_constant_override("outline_size", 1)
	side_info_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	h_hbox.add_child(side_info_lbl)

	btn_target_cable_type = Button.new()
	btn_target_cable_type.custom_minimum_size = Vector2(230, 32)
	btn_target_cable_type.add_theme_font_size_override("font_size", 11)
	_update_target_cable_type_ui()
	btn_target_cable_type.pressed.connect(_on_target_cable_type_toggled)
	h_hbox.add_child(btn_target_cable_type)

	var btn_guide = Button.new()
	btn_guide.text = "[ SOP TEKNISI ]"
	btn_guide.custom_minimum_size = Vector2(120, 32)
	_style_industrial_button(btn_guide, Color(0.14, 0.18, 0.25), Color(0.30, 0.38, 0.50), Color(0.9, 0.95, 1.0))
	btn_guide.pressed.connect(func():
		_play_sfx("click")
		_toggle_guide_modal()
	)
	h_hbox.add_child(btn_guide)

	var btn_reset_wb = Button.new()
	btn_reset_wb.text = "[ RESET MEJA ]"
	btn_reset_wb.custom_minimum_size = Vector2(120, 32)
	_style_industrial_button(btn_reset_wb, Color(0.20, 0.14, 0.14), Color(0.55, 0.25, 0.25), Color(1.0, 0.8, 0.8))
	btn_reset_wb.pressed.connect(func():
		_play_sfx("snip")
		_on_btn_reset_pressed()
	)
	h_hbox.add_child(btn_reset_wb)

	var btn_back = Button.new()
	btn_back.text = "[ KELUAR ]"
	btn_back.custom_minimum_size = Vector2(100, 32)
	_style_industrial_button(btn_back, Color(0.18, 0.12, 0.14), Color(0.6, 0.25, 0.25), Color(1.0, 0.8, 0.8))
	btn_back.pressed.connect(func():
		_play_sfx("click")
		_on_back_pressed()
	)
	h_hbox.add_child(btn_back)

	# 3. Step Navigation Bar (Height 38px - Elevated & Compact)
	var nav_panel = Panel.new()
	nav_panel.custom_minimum_size = Vector2(0, 38)
	nav_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	nav_panel.offset_left = 20
	nav_panel.offset_top = 56
	nav_panel.offset_right = -20
	nav_panel.offset_bottom = 94
	var nav_style = StyleBoxFlat.new()
	nav_style.bg_color = Color(0.08, 0.10, 0.14, 0.95)
	nav_style.border_color = Color(0.20, 0.24, 0.32, 1.0)
	nav_style.border_width_bottom = 2
	nav_style.set_corner_radius_all(6)
	nav_panel.add_theme_stylebox_override("panel", nav_style)
	add_child(nav_panel)

	var nav_hbox = HBoxContainer.new()
	nav_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	nav_hbox.offset_left = 8
	nav_hbox.offset_right = -8
	nav_hbox.add_theme_constant_override("separation", 8)
	nav_panel.add_child(nav_hbox)

	var step_names = STEP_NAMES

	step_buttons.clear()
	for i in range(step_names.size()):
		var s_btn = Button.new()
		s_btn.text = step_names[i]
		s_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s_btn.custom_minimum_size = Vector2(0, 32)
		s_btn.add_theme_font_size_override("font_size", 12)
		_style_industrial_button(s_btn, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
		var idx = i + 1
		s_btn.pressed.connect(func(): _switch_step(idx))
		s_btn.set_meta("stage_idx", idx)
		nav_hbox.add_child(s_btn)
		step_buttons.append(s_btn)
	_refresh_nav_locks()

	# 4. Main Workspace Panels (Safe Clearance above Windows Taskbar: elevated 58px top, 82px bottom)
	var main_workspace = Control.new()
	main_workspace.name = "MainWorkspace"
	main_workspace.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_workspace.offset_left = 20
	main_workspace.offset_top = 98
	main_workspace.offset_right = -20
	main_workspace.offset_bottom = -82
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
			lock_lbl.text = "[1T]"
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
				_select_inventory_slot(idx)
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

const TOOL_STAGE := {"stripper": 1, "cutter": 2, "crimper": 3, "tester": 4, "switch": 5}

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
	var gs = _get_game_state()
	# GameState adalah sumber tunggal tiket & kepemilikan; workbench cuma cermin.
	if gs and gs.has_method("buy_tool"):
		if not gs.buy_tool(tool_id):
			_play_sfx("click")
			_show_lock_toast("Tiket habis. Selesaikan quest untuk dapat tiket lagi.")
			return
		owned_tools[tool_id] = true
		tickets = int(gs.tickets)
	elif tickets < 1:
		_play_sfx("click")
		_show_lock_toast("Tiket habis. Selesaikan quest untuk dapat tiket lagi.")
		return
	else:
		tickets -= 1
		owned_tools[tool_id] = true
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
		_sync_from_gs()
		if not gs.active_quest.is_empty():
			var q_stage = int(gs.active_quest.get("stage", 1))
			highest_unlocked_stage = max(highest_unlocked_stage, q_stage)
			_switch_step(q_stage)
	_refresh_nav_locks()
	_refresh_ticket_hud()
	_refresh_inventory_slots()

# Cermin state dari GameState (sumber tunggal). Dipanggil tiap signal berubah.
func _sync_from_gs(_new_value = null) -> void:
	var gs = _get_game_state()
	if gs == null:
		return
	if "tickets" in gs:
		tickets = int(gs.tickets)
	if "owned_tools" in gs:
		for k in owned_tools.keys():
			if gs.owned_tools.has(k):
				owned_tools[k] = gs.owned_tools[k]
	if "unlocked_stage" in gs:
		highest_unlocked_stage = max(highest_unlocked_stage, int(gs.unlocked_stage))
	_refresh_ticket_hud()
	_refresh_inventory_slots()

func _connect_gs_signals() -> void:
	var gs = _get_game_state()
	if gs == null:
		return
	if gs.has_signal("tickets_changed") and not gs.tickets_changed.is_connected(_sync_from_gs):
		gs.tickets_changed.connect(_sync_from_gs)
	if gs.has_signal("status_changed") and not gs.status_changed.is_connected(_sync_from_gs):
		gs.status_changed.connect(_sync_from_gs)

# Toast tunggal: satu instance dipakai ulang, fade in/hold/fade out, ukuran besar.
# Tidak pernah menumpuk karena node lama dihapus dulu sebelum yang baru dibuat.
func _show_lock_toast(msg: String) -> void:
	if is_instance_valid(_toast_node):
		_toast_node.queue_free()
		_toast_node = null

	var holder = Control.new()
	holder.set_anchors_preset(Control.PRESET_CENTER_TOP)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.modulate.a = 0.0
	add_child(holder)
	_toast_node = holder

	var panel = PanelContainer.new()
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.10, 0.94)
	sb.border_color = Color(1.0, 0.78, 0.25, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", sb)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(panel)

	var lbl = Label.new()
	lbl.text = msg
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(560, 0)
	lbl.add_theme_font_size_override("font_size", 28)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.50))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	panel.add_child(lbl)

	# Posisi: tengah-atas, aman dari HUD.
	holder.position = Vector2(get_viewport_rect().size.x * 0.5 - 300.0, 120.0)

	var tw = holder.create_tween()
	tw.tween_property(holder, "modulate:a", 1.0, 0.22)
	tw.tween_interval(2.0)
	tw.tween_property(holder, "modulate:a", 0.0, 0.45)
	tw.tween_callback(func():
		if is_instance_valid(holder):
			holder.queue_free()
		if _toast_node == holder:
			_toast_node = null
	)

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
		slot_btn.pressed.connect(func(): _on_slot_clicked(slot_idx))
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
	btn_reset_side.custom_minimum_size = Vector2(190, 34)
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
	cut_station_panel.custom_minimum_size = Vector2(0, 230)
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
	cut_track.custom_minimum_size = Vector2(900, 180)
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
	cut_wires.position = Vector2(120, 24)
	cut_wires.size = Vector2(720, 140)
	cut_wires.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cut_wires.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_cut_end = load("res://assets/sprites/workbench/stage1/cable_end_8wires.png")
	if tex_cut_end:
		cut_wires.texture = tex_cut_end
	cut_wires.mouse_filter = Control.MOUSE_FILTER_PASS
	cut_track.add_child(cut_wires)

	var cut_ruler_lbl = Label.new()
	cut_ruler_lbl.position = Vector2(120, 4)
	cut_ruler_lbl.size = Vector2(720, 18)
	cut_ruler_lbl.text = "PENGGARIS 0-12 mm (merah = batas potong)"
	cut_ruler_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cut_ruler_lbl.add_theme_font_size_override("font_size", 11)
	cut_ruler_lbl.add_theme_color_override("font_color", Color(0.72, 0.82, 0.95))
	cut_ruler_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cut_track.add_child(cut_ruler_lbl)

	var cut_line = ColorRect.new()
	cut_line.size = Vector2(4, 146)
	cut_line.position = Vector2(CUT_LINE_X, 20)
	cut_line.color = Color(1.0, 0.85, 0.20, 0.9) if not is_cut_flush else Color(0.25, 0.90, 0.35, 0.9)
	cut_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cut_track.add_child(cut_line)

	cutter_tool_rect = TextureRect.new()
	cutter_tool_rect.size = Vector2(220, 104)
	cutter_tool_rect.position = Vector2(CUT_MIN_X, 50)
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
	cut_track_lbl.offset_top = 150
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
	ref_row.custom_minimum_size = Vector2(0, 48)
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
# STEP 3: SISIPKAN KE MODULAR JACK 8P8C & CRIMPING DENGAN TANG (REVAMP TKJ)
# ==============================================================================
func _build_step3_crimping(parent: Control) -> void:
	var hbox = HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 14)
	parent.add_child(hbox)

	var left_panel = Panel.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	lp_vbox.offset_top = 12
	lp_vbox.offset_right = -18
	lp_vbox.offset_bottom = -12
	lp_vbox.add_theme_constant_override("separation", 8)
	left_panel.add_child(lp_vbox)

	# 1. Baris Header & Selector Ujung Kabel (A / B)
	var hdr_row = HBoxContainer.new()
	hdr_row.custom_minimum_size = Vector2(0, 36)
	hdr_row.add_theme_constant_override("separation", 12)
	lp_vbox.add_child(hdr_row)

	var c_title = Label.new()
	c_title.text = "TAHAP 3: SISIP & CRIMP RJ-45 (8P8C) // STANDAR PRAKTIKUM TKJ"
	c_title.add_theme_font_size_override("font_size", 15)
	c_title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	hdr_row.add_child(c_title)

	var hdr_sp = Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(hdr_sp)

	step3_btn_side_a = Button.new()
	step3_btn_side_a.text = "[ UJUNG A (KONEKTOR 1) ]"
	step3_btn_side_a.custom_minimum_size = Vector2(190, 36)
	step3_btn_side_a.add_theme_font_size_override("font_size", 13)
	_style_industrial_button(step3_btn_side_a, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
	step3_btn_side_a.pressed.connect(func(): _switch_step3_side("A"))
	hdr_row.add_child(step3_btn_side_a)

	step3_btn_side_b = Button.new()
	step3_btn_side_b.text = "[ UJUNG B (KONEKTOR 2) ]"
	step3_btn_side_b.custom_minimum_size = Vector2(190, 36)
	step3_btn_side_b.add_theme_font_size_override("font_size", 13)
	_style_industrial_button(step3_btn_side_b, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
	step3_btn_side_b.pressed.connect(func(): _switch_step3_side("B"))
	hdr_row.add_child(step3_btn_side_b)

	# 2. Mini-Stepper Bar (4 Sub-langkah Praktikum)
	var subtabs_bar = HBoxContainer.new()
	subtabs_bar.custom_minimum_size = Vector2(0, 38)
	subtabs_bar.add_theme_constant_override("separation", 8)
	lp_vbox.add_child(subtabs_bar)

	step3_subtabs.clear()
	var subtab_names = [
		"1. UKUR & POTONG (12-14 mm)",
		"2. URUT PINOUT (TIA/EIA-568)",
		"3. SISIPKAN KE RJ-45",
		"4. CRIMP RATCHET (Tang 8P8C)"
	]
	for idx in range(subtab_names.size()):
		var stab = Button.new()
		stab.text = subtab_names[idx]
		stab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stab.custom_minimum_size = Vector2(0, 36)
		stab.add_theme_font_size_override("font_size", 13)
		var s_idx = idx + 1
		stab.pressed.connect(func(): _switch_step3_substep(s_idx))
		_style_industrial_button(stab, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
		subtabs_bar.add_child(stab)
		step3_subtabs.append(stab)

	# 3. Baris Kerja Utama: Arena Visual Kiri (Zoom) & Panel Telemetri Kanan
	var mid_work_row = HBoxContainer.new()
	mid_work_row.custom_minimum_size = Vector2(0, 270)
	mid_work_row.add_theme_constant_override("separation", 14)
	lp_vbox.add_child(mid_work_row)

	# Arena Visual Kiri
	var crimp_arena = Panel.new()
	crimp_arena.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	crimp_arena.size_flags_stretch_ratio = 1.35
	var cra_style = StyleBoxFlat.new()
	cra_style.bg_color = Color(0.05, 0.07, 0.10)
	cra_style.border_color = Color(0.24, 0.28, 0.36)
	cra_style.border_width_left = 1
	cra_style.border_width_right = 1
	cra_style.border_width_top = 1
	cra_style.border_width_bottom = 1
	cra_style.set_corner_radius_all(6)
	crimp_arena.add_theme_stylebox_override("panel", cra_style)
	mid_work_row.add_child(crimp_arena)

	step3_view_panels.clear()

	# --- Sub-View 1: Trimming & Millimeter Ruler (Timing Minigame) ---
	var view_trim = Control.new()
	view_trim.set_anchors_preset(Control.PRESET_FULL_RECT)
	crimp_arena.add_child(view_trim)
	step3_view_panels.append(view_trim)

	var vt_lbl = Label.new()
	vt_lbl.position = Vector2(14, 6)
	vt_lbl.text = "INSPEKSI PANJANG KAWAT TERBUKA // PENGGARIS 0 - 25 mm (TIMING PISAU 1.2s)"
	vt_lbl.add_theme_font_size_override("font_size", 13)
	vt_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	view_trim.add_child(vt_lbl)

	# Penggaris visual panel
	var ruler_bg = Panel.new()
	ruler_bg.position = Vector2(14, 28)
	ruler_bg.size = Vector2(620, 185)
	var r_style = StyleBoxFlat.new()
	r_style.bg_color = Color(0.04, 0.05, 0.08)
	r_style.border_color = Color(0.20, 0.25, 0.32)
	r_style.border_width_left = 1
	r_style.border_width_right = 1
	r_style.border_width_top = 1
	r_style.border_width_bottom = 1
	r_style.set_corner_radius_all(4)
	ruler_bg.add_theme_stylebox_override("panel", r_style)
	view_trim.add_child(ruler_bg)

	# Zona Ideal (12-14 mm)
	var ideal_zone = ColorRect.new()
	ideal_zone.position = Vector2(285, 4)
	ideal_zone.size = Vector2(56, 177)
	ideal_zone.color = Color(0.12, 0.40, 0.18, 0.40)
	ruler_bg.add_child(ideal_zone)

	var ideal_lbl = Label.new()
	ideal_lbl.position = Vector2(275, 6)
	ideal_lbl.size = Vector2(76, 18)
	ideal_lbl.text = "12-14 mm"
	ideal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ideal_lbl.add_theme_font_size_override("font_size", 11)
	ideal_lbl.add_theme_color_override("font_color", Color(0.35, 0.95, 0.45))
	ruler_bg.add_child(ideal_lbl)

	# Skala mm garis ticks
	for tick in range(0, 26, 5):
		var tx = 14.0 + tick * 23.0
		var t_line = ColorRect.new()
		t_line.position = Vector2(tx, 2)
		t_line.size = Vector2(2, 12)
		t_line.color = Color(0.40, 0.48, 0.60)
		ruler_bg.add_child(t_line)

		var t_txt = Label.new()
		t_txt.position = Vector2(tx - 12, 14)
		t_txt.size = Vector2(26, 14)
		t_txt.text = "%d" % tick
		t_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t_txt.add_theme_font_size_override("font_size", 10)
		t_txt.add_theme_color_override("font_color", Color(0.55, 0.65, 0.75))
		ruler_bg.add_child(t_txt)

	s3_trim_wires_rect = TextureRect.new()
	s3_trim_wires_rect.position = Vector2(10, 28)
	s3_trim_wires_rect.size = Vector2(360, 130)
	s3_trim_wires_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s3_trim_wires_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_w_end = load("res://assets/sprites/workbench/stage1/cable_end_8wires.png")
	if tex_w_end:
		s3_trim_wires_rect.texture = tex_w_end
	ruler_bg.add_child(s3_trim_wires_rect)

	# Indikator Kuning Bergerak untuk Posisi Potong Kabel
	s3_ruler_cut_line = ColorRect.new()
	s3_ruler_cut_line.position = Vector2(313, 22) # 13 mm default (14 + 13*23 = 313)
	s3_ruler_cut_line.size = Vector2(4, 140)
	s3_ruler_cut_line.color = Color(1.0, 0.88, 0.15, 0.95)
	ruler_bg.add_child(s3_ruler_cut_line)

	s3_ruler_blade_marker = Label.new()
	s3_ruler_blade_marker.position = Vector2(233, 4)
	s3_ruler_blade_marker.size = Vector2(160, 20)
	s3_ruler_blade_marker.text = "▼ PISAU: 13.0 mm ▼"
	s3_ruler_blade_marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s3_ruler_blade_marker.add_theme_font_size_override("font_size", 11)
	s3_ruler_blade_marker.add_theme_color_override("font_color", Color(1.0, 0.88, 0.15))
	ruler_bg.add_child(s3_ruler_blade_marker)

	s3_ruler_bottom_marker = Label.new()
	s3_ruler_bottom_marker.position = Vector2(263, 160)
	s3_ruler_bottom_marker.size = Vector2(100, 18)
	s3_ruler_bottom_marker.text = "▲ 13.0 mm ▲"
	s3_ruler_bottom_marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s3_ruler_bottom_marker.add_theme_font_size_override("font_size", 10)
	s3_ruler_bottom_marker.add_theme_color_override("font_color", Color(1.0, 0.88, 0.15))
	ruler_bg.add_child(s3_ruler_bottom_marker)

	var trim_ctrl_row = HBoxContainer.new()
	trim_ctrl_row.position = Vector2(14, 222)
	trim_ctrl_row.size = Vector2(620, 42)
	trim_ctrl_row.add_theme_constant_override("separation", 10)
	view_trim.add_child(trim_ctrl_row)

	s3_btn_cut_timing = Button.new()
	s3_btn_cut_timing.text = "[ GUNTING KAWAT SEKARANG! (SPASI / KLIK) ]"
	s3_btn_cut_timing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s3_btn_cut_timing.custom_minimum_size = Vector2(0, 38)
	s3_btn_cut_timing.add_theme_font_size_override("font_size", 14)
	_style_industrial_button(s3_btn_cut_timing, Color(0.20, 0.16, 0.08), Color(1.0, 0.78, 0.18), Color(1.0, 0.90, 0.40))
	s3_btn_cut_timing.pressed.connect(_on_step3_cut_timing_pressed)
	trim_ctrl_row.add_child(s3_btn_cut_timing)

	s3_btn_cut_retry = Button.new()
	s3_btn_cut_retry.text = "[ ↺ ULANG POTONG ]"
	s3_btn_cut_retry.custom_minimum_size = Vector2(140, 38)
	s3_btn_cut_retry.add_theme_font_size_override("font_size", 13)
	s3_btn_cut_retry.visible = false
	_style_industrial_button(s3_btn_cut_retry, Color(0.18, 0.14, 0.14), Color(0.45, 0.25, 0.25), Color(1.0, 0.80, 0.80))
	s3_btn_cut_retry.pressed.connect(_on_step3_cut_retry_pressed)
	trim_ctrl_row.add_child(s3_btn_cut_retry)

	s3_lbl_length_readout = Label.new()
	s3_lbl_length_readout.text = "Posisi: 13.0 mm [ZONA IDEAL 12-14 mm]"
	s3_lbl_length_readout.custom_minimum_size = Vector2(200, 0)
	s3_lbl_length_readout.add_theme_font_size_override("font_size", 12)
	s3_lbl_length_readout.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	trim_ctrl_row.add_child(s3_lbl_length_readout)

	# --- Sub-View 2: Pinout Verification & Wire Block Ordering ---
	var view_pinout = Control.new()
	view_pinout.set_anchors_preset(Control.PRESET_FULL_RECT)
	view_pinout.visible = false
	crimp_arena.add_child(view_pinout)
	step3_view_panels.append(view_pinout)

	var vp_lbl = Label.new()
	vp_lbl.position = Vector2(14, 4)
	vp_lbl.text = "VERIFIKASI & SUSUN PINOUT KAWAT (Klik / seret blok kawat untuk tukar posisi)"
	vp_lbl.add_theme_font_size_override("font_size", 13)
	vp_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	view_pinout.add_child(vp_lbl)

	s3_lbl_pinout_pattern_header = Label.new()
	s3_lbl_pinout_pattern_header.position = Vector2(14, 24)
	s3_lbl_pinout_pattern_header.size = Vector2(620, 20)
	s3_lbl_pinout_pattern_header.text = "POLA TARGET T568B: 1:P-Oranye 2:Oranye 3:P-Hijau 4:Biru 5:P-Biru 6:Hijau 7:P-Cokelat 8:Cokelat"
	s3_lbl_pinout_pattern_header.add_theme_font_size_override("font_size", 11)
	s3_lbl_pinout_pattern_header.add_theme_color_override("font_color", Color(0.65, 0.85, 1.0))
	view_pinout.add_child(s3_lbl_pinout_pattern_header)

	s3_pinout_preview_box = HBoxContainer.new()
	s3_pinout_preview_box.position = Vector2(14, 48)
	s3_pinout_preview_box.size = Vector2(620, 168)
	s3_pinout_preview_box.add_theme_constant_override("separation", 6)
	view_pinout.add_child(s3_pinout_preview_box)

	var po_bottom = HBoxContainer.new()
	po_bottom.position = Vector2(14, 224)
	po_bottom.size = Vector2(620, 38)
	po_bottom.add_theme_constant_override("separation", 14)
	view_pinout.add_child(po_bottom)

	s3_lbl_pinout_eval = Label.new()
	s3_lbl_pinout_eval.text = "[OK] Urutan T568B Terverifikasi (Pin 1-8 Sesuai Standar)"
	s3_lbl_pinout_eval.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s3_lbl_pinout_eval.add_theme_font_size_override("font_size", 12)
	s3_lbl_pinout_eval.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	po_bottom.add_child(s3_lbl_pinout_eval)

	# --- Sub-View 3: Insertion to Modular Jack (Direct Mouse Drag) ---
	var view_insert = Control.new()
	view_insert.set_anchors_preset(Control.PRESET_FULL_RECT)
	view_insert.visible = false
	crimp_arena.add_child(view_insert)
	step3_view_panels.append(view_insert)

	var vi_lbl = Label.new()
	vi_lbl.position = Vector2(14, 6)
	vi_lbl.text = "PENYISIPAN KAWAT KE KONEKTOR RJ-45 // SERET KAWAT KE KANAN SAMPAI MENTOK"
	vi_lbl.add_theme_font_size_override("font_size", 13)
	vi_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	view_insert.add_child(vi_lbl)

	var insert_stage = Panel.new()
	insert_stage.position = Vector2(14, 28)
	insert_stage.size = Vector2(620, 185)
	var is_style = StyleBoxFlat.new()
	is_style.bg_color = Color(0.04, 0.05, 0.08)
	is_style.border_color = Color(0.20, 0.25, 0.32)
	is_style.border_width_left = 1
	is_style.border_width_right = 1
	is_style.border_width_top = 1
	is_style.border_width_bottom = 1
	is_style.set_corner_radius_all(4)
	insert_stage.add_theme_stylebox_override("panel", is_style)
	insert_stage.mouse_filter = Control.MOUSE_FILTER_STOP
	insert_stage.gui_input.connect(_on_step3_wire_drag_gui_input)
	view_insert.add_child(insert_stage)

	s3_insert_wires_rect = TextureRect.new()
	s3_insert_wires_rect.position = Vector2(50, 25)
	s3_insert_wires_rect.size = Vector2(340, 130)
	s3_insert_wires_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s3_insert_wires_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	s3_insert_wires_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	s3_insert_wires_rect.gui_input.connect(_on_step3_wire_drag_gui_input)
	if tex_w_end:
		s3_insert_wires_rect.texture = tex_w_end
	insert_stage.add_child(s3_insert_wires_rect)

	s3_insert_plug_rect = TextureRect.new()
	s3_insert_plug_rect.position = Vector2(360, 20)
	s3_insert_plug_rect.size = Vector2(220, 145)
	s3_insert_plug_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s3_insert_plug_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	s3_insert_plug_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex_rj = load("res://assets/sprites/workbench/stage1/rj45_plug.png")
	if not tex_rj and tex_plug_inserted:
		tex_rj = tex_plug_inserted
	if tex_rj:
		s3_insert_plug_rect.texture = tex_rj
	insert_stage.add_child(s3_insert_plug_rect)

	var ins_ctrl_row = HBoxContainer.new()
	ins_ctrl_row.position = Vector2(14, 222)
	ins_ctrl_row.size = Vector2(620, 42)
	ins_ctrl_row.add_theme_constant_override("separation", 12)
	view_insert.add_child(ins_ctrl_row)

	s3_lbl_insert_depth = Label.new()
	s3_lbl_insert_depth.text = "Seret kawat dengan mouse ke kanan hingga mentok 100%!"
	s3_lbl_insert_depth.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s3_lbl_insert_depth.add_theme_font_size_override("font_size", 13)
	s3_lbl_insert_depth.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	ins_ctrl_row.add_child(s3_lbl_insert_depth)

	s3_btn_lock_insert = Button.new()
	s3_btn_lock_insert.text = "[ KUNCI POSISI SISIP & LANJUT CRIMP >> ]"
	s3_btn_lock_insert.custom_minimum_size = Vector2(290, 38)
	s3_btn_lock_insert.add_theme_font_size_override("font_size", 13)
	s3_btn_lock_insert.disabled = true
	_style_industrial_button(s3_btn_lock_insert, Color(0.18, 0.26, 0.18), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	s3_btn_lock_insert.pressed.connect(_on_step3_lock_insertion_pressed)
	ins_ctrl_row.add_child(s3_btn_lock_insert)

	# --- Sub-View 4: Ratchet Crimping Tool (Mekanik Vertikal "Ngegencet") ---
	var view_crimp = Control.new()
	view_crimp.set_anchors_preset(Control.PRESET_FULL_RECT)
	view_crimp.visible = false
	crimp_arena.add_child(view_crimp)
	step3_view_panels.append(view_crimp)

	var vc_lbl = Label.new()
	vc_lbl.position = Vector2(14, 6)
	vc_lbl.text = "CRIMPING TEKNIKAL RJ-45 // GESER DARI ATAS KE BAWAH (NGEGENCET)"
	vc_lbl.add_theme_font_size_override("font_size", 13)
	vc_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	view_crimp.add_child(vc_lbl)

	var crimp_tool_box = HBoxContainer.new()
	crimp_tool_box.position = Vector2(14, 28)
	crimp_tool_box.size = Vector2(620, 235)
	crimp_tool_box.add_theme_constant_override("separation", 14)
	view_crimp.add_child(crimp_tool_box)

	# Bagian Kiri: Ruang Pengepresan Vertikal (Crimping Press Chamber)
	var crimp_chamber_panel = Panel.new()
	crimp_chamber_panel.custom_minimum_size = Vector2(280, 230)
	var ccp_style = StyleBoxFlat.new()
	ccp_style.bg_color = Color(0.05, 0.07, 0.11)
	ccp_style.border_color = Color(0.28, 0.35, 0.48)
	ccp_style.border_width_left = 2
	ccp_style.border_width_right = 2
	ccp_style.border_width_top = 2
	ccp_style.border_width_bottom = 2
	ccp_style.set_corner_radius_all(6)
	crimp_chamber_panel.add_theme_stylebox_override("panel", ccp_style)
	crimp_chamber_panel.gui_input.connect(_on_crimp_lever_gui_input)
	crimp_tool_box.add_child(crimp_chamber_panel)

	# 1. Rahang Penekan Atas (Movable Upper Jaw)
	s3_crimp_upper_jaw = Panel.new()
	s3_crimp_upper_jaw.position = Vector2(10, 8)
	s3_crimp_upper_jaw.size = Vector2(260, 36)
	var uj_style = StyleBoxFlat.new()
	uj_style.bg_color = Color(0.15, 0.20, 0.28)
	uj_style.border_color = Color(0.42, 0.55, 0.72)
	uj_style.border_width_left = 2
	uj_style.border_width_right = 2
	uj_style.border_width_top = 2
	uj_style.border_width_bottom = 3
	uj_style.set_corner_radius_all(4)
	s3_crimp_upper_jaw.add_theme_stylebox_override("panel", uj_style)
	s3_crimp_upper_jaw.mouse_filter = Control.MOUSE_FILTER_STOP
	s3_crimp_upper_jaw.gui_input.connect(_on_crimp_lever_gui_input)
	crimp_chamber_panel.add_child(s3_crimp_upper_jaw)

	var uj_lbl = Label.new()
	uj_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	uj_lbl.text = "▼ GESER KE BAWAH (NGEGENCET) ▼\n[ RAHANG PENETRATOR 8-PIN ]"
	uj_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	uj_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	uj_lbl.add_theme_font_size_override("font_size", 11)
	uj_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	uj_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s3_crimp_upper_jaw.add_child(uj_lbl)

	# 2. Gigi Penekan Berwarna Kuning Emas (Yellow Punch Teeth)
	s3_crimp_yellow_indicator = ColorRect.new()
	s3_crimp_yellow_indicator.position = Vector2(20, 46)
	s3_crimp_yellow_indicator.size = Vector2(240, 12)
	s3_crimp_yellow_indicator.color = Color(1.0, 0.85, 0.15)
	s3_crimp_yellow_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crimp_chamber_panel.add_child(s3_crimp_yellow_indicator)

	for t_idx in range(8):
		var tooth = ColorRect.new()
		tooth.position = Vector2(8 + t_idx * 28, 12)
		tooth.size = Vector2(14, 6)
		tooth.color = Color(1.0, 0.80, 0.12)
		tooth.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s3_crimp_yellow_indicator.add_child(tooth)

	# 3. Rongga Plug RJ-45 & 8 Pin Kontak Kuningan
	var plug_cavity = Panel.new()
	plug_cavity.position = Vector2(20, 68)
	plug_cavity.size = Vector2(240, 82)
	var pcav_style = StyleBoxFlat.new()
	pcav_style.bg_color = Color(0.08, 0.12, 0.18, 0.85)
	pcav_style.border_color = Color(0.35, 0.45, 0.60)
	pcav_style.border_width_left = 1
	pcav_style.border_width_right = 1
	pcav_style.border_width_top = 1
	pcav_style.border_width_bottom = 1
	pcav_style.set_corner_radius_all(4)
	plug_cavity.add_theme_stylebox_override("panel", pcav_style)
	plug_cavity.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crimp_chamber_panel.add_child(plug_cavity)

	s3_crimp_pin_rects.clear()
	var default_slots = ["w_o", "orange", "w_g", "blue", "w_b", "green", "w_br", "brown"]
	for p_idx in range(8):
		var w_col = WIRE_INFO[default_slots[p_idx]]["color"] if WIRE_INFO.has(default_slots[p_idx]) else Color.WHITE
		var wire_strand = ColorRect.new()
		wire_strand.position = Vector2(10 + p_idx * 28, 38)
		wire_strand.size = Vector2(14, 40)
		wire_strand.color = w_col
		wire_strand.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plug_cavity.add_child(wire_strand)

		var pin_rect = ColorRect.new()
		pin_rect.position = Vector2(10 + p_idx * 28, 8)
		pin_rect.size = Vector2(14, 18)
		pin_rect.color = Color(1.0, 0.80, 0.18)
		pin_rect.set_meta("orig_y", 8.0)
		pin_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plug_cavity.add_child(pin_rect)
		s3_crimp_pin_rects.append(pin_rect)

	# 4. Dudukan Anvil Bawah & Strain Relief
	var base_anvil = Panel.new()
	base_anvil.position = Vector2(10, 156)
	base_anvil.size = Vector2(260, 64)
	var ba_style = StyleBoxFlat.new()
	ba_style.bg_color = Color(0.12, 0.15, 0.20)
	ba_style.border_color = Color(0.32, 0.38, 0.50)
	ba_style.border_width_left = 2
	ba_style.border_width_right = 2
	ba_style.border_width_top = 2
	ba_style.border_width_bottom = 2
	ba_style.set_corner_radius_all(4)
	base_anvil.add_theme_stylebox_override("panel", ba_style)
	base_anvil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crimp_chamber_panel.add_child(base_anvil)

	var ba_lbl = Label.new()
	ba_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	ba_lbl.text = "[ DUDUKAN RJ-45 ]\nKlem Strain Relief Pengunci Jaket"
	ba_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ba_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ba_lbl.add_theme_font_size_override("font_size", 10)
	ba_lbl.add_theme_color_override("font_color", Color(0.70, 0.78, 0.90))
	base_anvil.add_child(ba_lbl)

	# Bagian Kanan: Kontrol Tuas & Telemetri Ratchet
	crimp_lever_box = Panel.new()
	crimp_lever_box.custom_minimum_size = Vector2(310, 230)
	crimp_lever_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var clb_style = StyleBoxFlat.new()
	clb_style.bg_color = Color(0.06, 0.08, 0.11)
	clb_style.border_color = Color(0.24, 0.28, 0.36)
	clb_style.border_width_left = 1
	clb_style.border_width_right = 1
	clb_style.border_width_top = 1
	clb_style.border_width_bottom = 2
	clb_style.set_corner_radius_all(6)
	crimp_lever_box.add_theme_stylebox_override("panel", clb_style)
	crimp_lever_box.gui_input.connect(_on_crimp_lever_gui_input)
	crimp_tool_box.add_child(crimp_lever_box)

	var clb_vbox = VBoxContainer.new()
	clb_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	clb_vbox.offset_left = 12
	clb_vbox.offset_top = 8
	clb_vbox.offset_right = -12
	clb_vbox.offset_bottom = -8
	clb_vbox.add_theme_constant_override("separation", 6)
	crimp_lever_box.add_child(clb_vbox)

	var clb_title = Label.new()
	clb_title.text = "MEKANISME RATCHET CRIMPER:"
	clb_title.add_theme_font_size_override("font_size", 13)
	clb_title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	clb_vbox.add_child(clb_title)

	lbl_crimp_gesture_hint = Label.new()
	lbl_crimp_gesture_hint.text = "Seret rahang atas ke bawah hingga 100% untuk mengunci ratchet."
	lbl_crimp_gesture_hint.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_crimp_gesture_hint.add_theme_font_size_override("font_size", 12)
	lbl_crimp_gesture_hint.add_theme_color_override("font_color", Color(0.75, 0.82, 0.92))
	clb_vbox.add_child(lbl_crimp_gesture_hint)

	pb_crimp_pressure = ProgressBar.new()
	pb_crimp_pressure.custom_minimum_size = Vector2(0, 26)
	pb_crimp_pressure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pb_crimp_pressure.max_value = 100.0
	pb_crimp_pressure.value = 0.0
	var pb_c_bg = StyleBoxFlat.new()
	pb_c_bg.bg_color = Color(0.04, 0.05, 0.07)
	pb_c_bg.border_color = Color(0.20, 0.24, 0.30)
	pb_c_bg.set_corner_radius_all(4)
	var pb_c_fg = StyleBoxFlat.new()
	pb_c_fg.bg_color = Color(0.95, 0.72, 0.18)
	pb_c_fg.set_corner_radius_all(4)
	pb_crimp_pressure.add_theme_stylebox_override("background", pb_c_bg)
	pb_crimp_pressure.add_theme_stylebox_override("fill", pb_c_fg)
	clb_vbox.add_child(pb_crimp_pressure)

	s3_lbl_crimp_pressure_readout = Label.new()
	s3_lbl_crimp_pressure_readout.text = "Tekanan: 0% [ZONA: <85% Membal | 85-100% Ratchet Lock]"
	s3_lbl_crimp_pressure_readout.add_theme_font_size_override("font_size", 12)
	s3_lbl_crimp_pressure_readout.add_theme_color_override("font_color", Color(0.70, 0.78, 0.88))
	clb_vbox.add_child(s3_lbl_crimp_pressure_readout)

	s3_lbl_ratchet_state = Label.new()
	s3_lbl_ratchet_state.text = "Mekanik: Menunggu Tarikan Tuas"
	s3_lbl_ratchet_state.add_theme_font_size_override("font_size", 12)
	s3_lbl_ratchet_state.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	clb_vbox.add_child(s3_lbl_ratchet_state)

	var crimp_tip_lbl = Label.new()
	crimp_tip_lbl.text = "Petunjuk: Klik & seret rahang penekan atas ke bawah hingga 85-100% untuk mengunci ratchet."
	crimp_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	crimp_tip_lbl.add_theme_font_size_override("font_size", 11)
	crimp_tip_lbl.add_theme_color_override("font_color", Color(0.65, 0.75, 0.88))
	clb_vbox.add_child(crimp_tip_lbl)

	# --- Panel Kanan: Status Telemetri & Panduan Praktikum ---
	var telemetry_panel = Panel.new()
	telemetry_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	telemetry_panel.size_flags_stretch_ratio = 0.95
	var tp_style = StyleBoxFlat.new()
	tp_style.bg_color = Color(0.08, 0.10, 0.13, 0.98)
	tp_style.border_color = Color(0.22, 0.25, 0.32, 1.0)
	tp_style.border_width_left = 1
	tp_style.border_width_right = 1
	tp_style.border_width_top = 1
	tp_style.border_width_bottom = 2
	tp_style.set_corner_radius_all(6)
	telemetry_panel.add_theme_stylebox_override("panel", tp_style)
	mid_work_row.add_child(telemetry_panel)

	var telem_vbox = VBoxContainer.new()
	telem_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	telem_vbox.offset_left = 12
	telem_vbox.offset_top = 8
	telem_vbox.offset_right = -12
	telem_vbox.offset_bottom = -8
	telem_vbox.add_theme_constant_override("separation", 4)
	telemetry_panel.add_child(telem_vbox)

	var telem_title = Label.new()
	telem_title.text = "PARAMETER TEKNIS & SOP"
	telem_title.add_theme_font_size_override("font_size", 14)
	telem_title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	telem_vbox.add_child(telem_title)

	s3_telem_side = Label.new()
	s3_telem_side.text = "Ujung Aktif: UJUNG A (Konektor 1)"
	s3_telem_side.add_theme_font_size_override("font_size", 13)
	s3_telem_side.add_theme_color_override("font_color", Color(0.3, 0.85, 1.0))
	telem_vbox.add_child(s3_telem_side)

	s3_telem_length = Label.new()
	s3_telem_length.text = "• Panjang Kawat: 13.0 mm [IDEAL]"
	s3_telem_length.add_theme_font_size_override("font_size", 12)
	s3_telem_length.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	telem_vbox.add_child(s3_telem_length)

	s3_telem_pinout = Label.new()
	s3_telem_pinout.text = "• Urutan Pinout: T568B [SESUAI]"
	s3_telem_pinout.add_theme_font_size_override("font_size", 12)
	s3_telem_pinout.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	telem_vbox.add_child(s3_telem_pinout)

	s3_telem_insert = Label.new()
	s3_telem_insert.text = "• Posisi Sisip: 100% [MENTOK PIN EMAS]"
	s3_telem_insert.add_theme_font_size_override("font_size", 12)
	s3_telem_insert.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	telem_vbox.add_child(s3_telem_insert)

	s3_telem_jacket = Label.new()
	s3_telem_jacket.text = "• Klem Jaket: TERKUNCI STRAIN RELIEF"
	s3_telem_jacket.add_theme_font_size_override("font_size", 12)
	s3_telem_jacket.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	telem_vbox.add_child(s3_telem_jacket)

	s3_telem_status = Label.new()
	s3_telem_status.text = "• Status Crimp: BELUM DICRIMP"
	s3_telem_status.add_theme_font_size_override("font_size", 12)
	s3_telem_status.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))
	telem_vbox.add_child(s3_telem_status)

	s3_lbl_sop_guidance = RichTextLabel.new()
	s3_lbl_sop_guidance.bbcode_enabled = true
	s3_lbl_sop_guidance.scroll_active = false
	s3_lbl_sop_guidance.custom_minimum_size = Vector2(0, 44)
	s3_lbl_sop_guidance.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s3_lbl_sop_guidance.add_theme_font_size_override("normal_font_size", 12)
	s3_lbl_sop_guidance.text = "[color=#70c0ff][SOP 1]:[/color] Pastikan sisa kawat tak berjaket berada di rentang 12-14 mm agar tembaga menyentuh pin dan jaket terjepit wedge strain relief."
	telem_vbox.add_child(s3_lbl_sop_guidance)

	s3_btn_sub_action = Button.new()
	s3_btn_sub_action.text = "[ KONFIRMASI PANJANG -> URUT KAWAT ]"
	s3_btn_sub_action.custom_minimum_size = Vector2(0, 44)
	s3_btn_sub_action.add_theme_font_size_override("font_size", 15)
	_style_industrial_button(s3_btn_sub_action, Color(0.18, 0.26, 0.18), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	s3_btn_sub_action.pressed.connect(_on_step3_sub_action_pressed)
	telem_vbox.add_child(s3_btn_sub_action)

	s3_btn_reset_connector = Button.new()
	s3_btn_reset_connector.text = "[ GANTI KONEKTOR / ULANG UJUNG INI ]"
	s3_btn_reset_connector.custom_minimum_size = Vector2(0, 32)
	s3_btn_reset_connector.add_theme_font_size_override("font_size", 12)
	_style_industrial_button(s3_btn_reset_connector, Color(0.18, 0.14, 0.14), Color(0.45, 0.25, 0.25), Color(1.0, 0.80, 0.80))
	s3_btn_reset_connector.pressed.connect(_on_step3_reset_connector)
	telem_vbox.add_child(s3_btn_reset_connector)

	# 4. Baris Status Dua Ujung Kabel (Card A & B)
	var cards_row = HBoxContainer.new()
	cards_row.custom_minimum_size = Vector2(0, 54)
	cards_row.add_theme_constant_override("separation", 14)
	lp_vbox.add_child(cards_row)

	crimp_card_a = Panel.new()
	crimp_card_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ca_style = StyleBoxFlat.new()
	ca_style.bg_color = Color(0.07, 0.09, 0.12)
	ca_style.border_color = Color(0.22, 0.26, 0.34)
	ca_style.border_width_left = 2
	ca_style.border_width_right = 1
	ca_style.border_width_top = 1
	ca_style.border_width_bottom = 1
	ca_style.set_corner_radius_all(6)
	crimp_card_a.add_theme_stylebox_override("panel", ca_style)
	crimp_card_a.mouse_filter = Control.MOUSE_FILTER_STOP
	crimp_card_a.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_switch_step3_side("A")
	)
	cards_row.add_child(crimp_card_a)

	var ca_hbox = HBoxContainer.new()
	ca_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	ca_hbox.offset_left = 12
	ca_hbox.offset_right = -12
	ca_hbox.add_theme_constant_override("separation", 10)
	crimp_card_a.add_child(ca_hbox)

	plug_img_a = TextureRect.new()
	plug_img_a.custom_minimum_size = Vector2(40, 40)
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
	ca_lbl.add_theme_font_size_override("font_size", 13)
	ca_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	ca_vbox.add_child(ca_lbl)

	lbl_crimp_status_a = Label.new()
	lbl_crimp_status_a.text = "Status: Belum Dicrimp"
	lbl_crimp_status_a.add_theme_font_size_override("font_size", 12)
	lbl_crimp_status_a.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	ca_vbox.add_child(lbl_crimp_status_a)

	btn_crimp_a = Button.new()
	btn_crimp_a.text = "CRIMP UJUNG A"
	btn_crimp_a.visible = false
	btn_crimp_a.pressed.connect(func(): _crimp_side("A"))
	ca_hbox.add_child(btn_crimp_a)

	crimp_card_b = Panel.new()
	crimp_card_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cb_style = StyleBoxFlat.new()
	cb_style.bg_color = Color(0.07, 0.09, 0.12)
	cb_style.border_color = Color(0.22, 0.26, 0.34)
	cb_style.border_width_left = 2
	cb_style.border_width_right = 1
	cb_style.border_width_top = 1
	cb_style.border_width_bottom = 1
	cb_style.set_corner_radius_all(6)
	crimp_card_b.add_theme_stylebox_override("panel", cb_style)
	crimp_card_b.mouse_filter = Control.MOUSE_FILTER_STOP
	crimp_card_b.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_switch_step3_side("B")
	)
	cards_row.add_child(crimp_card_b)

	var cb_hbox = HBoxContainer.new()
	cb_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	cb_hbox.offset_left = 12
	cb_hbox.offset_right = -12
	cb_hbox.add_theme_constant_override("separation", 10)
	crimp_card_b.add_child(cb_hbox)

	plug_img_b = TextureRect.new()
	plug_img_b.custom_minimum_size = Vector2(40, 40)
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
	cb_lbl.add_theme_font_size_override("font_size", 13)
	cb_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	cb_vbox.add_child(cb_lbl)

	lbl_crimp_status_b = Label.new()
	lbl_crimp_status_b.text = "Status: Belum Dicrimp"
	lbl_crimp_status_b.add_theme_font_size_override("font_size", 12)
	lbl_crimp_status_b.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	cb_vbox.add_child(lbl_crimp_status_b)

	btn_crimp_b = Button.new()
	btn_crimp_b.text = "CRIMP UJUNG B"
	btn_crimp_b.visible = false
	btn_crimp_b.pressed.connect(func(): _crimp_side("B"))
	cb_hbox.add_child(btn_crimp_b)

	btn_crimp_both = Button.new()
	btn_crimp_both.visible = false
	btn_crimp_both.pressed.connect(_crimp_both_sides)
	cards_row.add_child(btn_crimp_both)

	# 5. SOP Info Strip (Ringkas)
	var crimp_info = RichTextLabel.new()
	crimp_info.bbcode_enabled = true
	crimp_info.scroll_active = false
	crimp_info.fit_content = true
	crimp_info.custom_minimum_size = Vector2(0, 26)
	crimp_info.add_theme_font_size_override("normal_font_size", 12)
	crimp_info.text = """[b][color=#FFB826]Prinsip TKJ:[/color][/b] 12-14 mm kawat terbuka • Sisip 100% sampai tembaga mentok pin emas • Jaket terjepit strain relief • Crimp hingga ratchet lock (85-100%)."""
	lp_vbox.add_child(crimp_info)

	# 6. Tombol Navigasi Lanjut ke Step 4 (Terkunci sampai kedua ujung selesai)
	btn_step3_next = Button.new()
	btn_step3_next.text = "LANJUT: UJI LAN TESTER (STEP 4) >>"
	btn_step3_next.custom_minimum_size = Vector2(0, 46)
	btn_step3_next.add_theme_font_size_override("font_size", 16)
	btn_step3_next.disabled = true
	_style_industrial_button(btn_step3_next, Color(0.18, 0.24, 0.16), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	btn_step3_next.pressed.connect(func(): _advance_stage(4))
	lp_vbox.add_child(btn_step3_next)

	_populate_step3_pinout_preview()
	_refresh_step3_telemetry()
	_switch_step3_substep(1)


# ==============================================================================
# STEP 4: UJI KELAYAKAN & KONTINUITAS KABEL LAN (8P8C CABLE TESTER)
# "AMBIL - SERET - COLOK - UJI - DIAGNOSIS" (STANDAR PRAKTIKUM TKJ SMK)
# ==============================================================================
func _build_step4_tester(parent: Control) -> void:
	var left_panel = Panel.new()
	left_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var lp_style = StyleBoxFlat.new()
	lp_style.bg_color = Color(0.08, 0.10, 0.14, 0.98)
	lp_style.border_color = Color(0.24, 0.28, 0.36, 1.0)
	lp_style.border_width_left = 1
	lp_style.border_width_right = 1
	lp_style.border_width_top = 1
	lp_style.border_width_bottom = 2
	lp_style.set_corner_radius_all(6)
	left_panel.add_theme_stylebox_override("panel", lp_style)
	parent.add_child(left_panel)

	var lp_vbox = VBoxContainer.new()
	lp_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	lp_vbox.offset_left = 16
	lp_vbox.offset_top = 8
	lp_vbox.offset_right = -16
	lp_vbox.offset_bottom = -16
	lp_vbox.add_theme_constant_override("separation", 6)
	left_panel.add_child(lp_vbox)

	# 1. Header Bar (26 px)
	var hdr_hbox = HBoxContainer.new()
	hdr_hbox.custom_minimum_size = Vector2(0, 26)
	hdr_hbox.add_theme_constant_override("separation", 10)
	lp_vbox.add_child(hdr_hbox)

	var t_title = Label.new()
	t_title.text = "TAHAP 4: UJI KELAYAKAN & KONTINUITAS KABEL (8P8C LAN TESTER)"
	t_title.add_theme_font_size_override("font_size", 12)
	t_title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	hdr_hbox.add_child(t_title)

	var target_badge = Panel.new()
	target_badge.custom_minimum_size = Vector2(220, 24)
	var tb_st = StyleBoxFlat.new()
	tb_st.bg_color = Color(0.12, 0.16, 0.22)
	tb_st.border_color = Color(0.35, 0.55, 0.85)
	tb_st.set_corner_radius_all(4)
	target_badge.add_theme_stylebox_override("panel", tb_st)
	hdr_hbox.add_child(target_badge)

	var lbl_target = Label.new()
	lbl_target.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl_target.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_target.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_target.text = "TARGET: %s" % ("T568B STRAIGHT" if target_cable_type == "STRAIGHT" else "T568A CROSSOVER")
	lbl_target.add_theme_font_size_override("font_size", 10)
	lbl_target.add_theme_color_override("font_color", Color(0.40, 0.85, 1.0))
	target_badge.add_child(lbl_target)

	var hdr_spacer = Control.new()
	hdr_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_hbox.add_child(hdr_spacer)

	var tag_spec = Label.new()
	tag_spec.text = "[ STANDAR PRAKTIKUM TKJ: EIA/TIA-568 CAT5e ]"
	tag_spec.add_theme_font_size_override("font_size", 10)
	tag_spec.add_theme_color_override("font_color", Color(0.60, 0.75, 0.90))
	hdr_hbox.add_child(tag_spec)

	# 2. Cable Selection Tray (Rak Kabel Pilihan Praktikum)
	var tray_panel = Panel.new()
	tray_panel.custom_minimum_size = Vector2(0, 34)
	var tp_st = StyleBoxFlat.new()
	tp_st.bg_color = Color(0.06, 0.08, 0.12)
	tp_st.border_color = Color(0.25, 0.35, 0.50)
	tp_st.border_width_left = 1
	tp_st.border_width_right = 1
	tp_st.border_width_top = 1
	tp_st.border_width_bottom = 1
	tp_st.set_corner_radius_all(4)
	tray_panel.add_theme_stylebox_override("panel", tp_st)
	lp_vbox.add_child(tray_panel)

	var tp_hbox = HBoxContainer.new()
	tp_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	tp_hbox.offset_left = 10
	tp_hbox.offset_right = -10
	tp_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	tp_hbox.add_theme_constant_override("separation", 10)
	tray_panel.add_child(tp_hbox)

	var lbl_tray_badge = Label.new()
	lbl_tray_badge.text = "[ PILIH KABEL DI RAK ] :"
	lbl_tray_badge.add_theme_font_size_override("font_size", 11)
	lbl_tray_badge.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
	tp_hbox.add_child(lbl_tray_badge)

	tray_cable_buttons.clear()
	var tray_labels = [
		"[ 1. KABEL SAYA (CRIMPING) ]",
		"[ 2. REF STRAIGHT (1:1) ]",
		"[ 3. REF CROSSOVER (CROSS WIRE) ]"
	]
	for c_idx in range(3):
		var c_btn = Button.new()
		c_btn.text = tray_labels[c_idx]
		c_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c_btn.custom_minimum_size = Vector2(0, 26)
		c_btn.add_theme_font_size_override("font_size", 11)
		c_btn.pressed.connect(_select_tray_cable.bind(c_idx))
		tp_hbox.add_child(c_btn)
		tray_cable_buttons.append(c_btn)

	# 3. Main Test Bench Arena (HBox: Master TX, Center Cable Canvas & Stream HUD, Remote RX)
	var bench_row = HBoxContainer.new()
	bench_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bench_row.custom_minimum_size = Vector2(0, 310)
	bench_row.add_theme_constant_override("separation", 12)
	lp_vbox.add_child(bench_row)

	# ===================== MASTER UNIT (TX) =====================
	var master_box = Panel.new()
	master_box.custom_minimum_size = Vector2(210, 310)
	var mb_st = StyleBoxFlat.new()
	mb_st.bg_color = Color(0.06, 0.08, 0.11)
	mb_st.border_color = Color(0.35, 0.50, 0.70)
	mb_st.border_width_left = 1
	mb_st.border_width_right = 1
	mb_st.border_width_top = 1
	mb_st.border_width_bottom = 2
	mb_st.set_corner_radius_all(6)
	master_box.add_theme_stylebox_override("panel", mb_st)
	bench_row.add_child(master_box)

	var mb_vbox = VBoxContainer.new()
	mb_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	mb_vbox.offset_left = 8
	mb_vbox.offset_top = 8
	mb_vbox.offset_right = -8
	mb_vbox.offset_bottom = -8
	mb_vbox.add_theme_constant_override("separation", 6)
	master_box.add_child(mb_vbox)

	# Master Header Socket Panel (Equipment Header - Non-button)
	var tx_header_panel = Panel.new()
	tx_header_panel.custom_minimum_size = Vector2(0, 30)
	var thp_st = StyleBoxFlat.new()
	thp_st.bg_color = Color(0.08, 0.11, 0.16)
	thp_st.border_color = Color(0.28, 0.42, 0.62)
	thp_st.border_width_left = 1
	thp_st.border_width_right = 1
	thp_st.border_width_top = 1
	thp_st.border_width_bottom = 1
	thp_st.set_corner_radius_all(4)
	tx_header_panel.add_theme_stylebox_override("panel", thp_st)
	mb_vbox.add_child(tx_header_panel)

	s4_tx_status_lbl = Label.new()
	s4_tx_status_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	s4_tx_status_lbl.text = "PORT TX (MASTER 8P8C)"
	s4_tx_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s4_tx_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s4_tx_status_lbl.add_theme_font_size_override("font_size", 11)
	s4_tx_status_lbl.add_theme_color_override("font_color", Color(0.70, 0.85, 1.0))
	tx_header_panel.add_child(s4_tx_status_lbl)

	# Compatibility node kept hidden for test automation
	btn_s4_plug_a = Button.new()
	btn_s4_plug_a.visible = false
	btn_s4_plug_a.text = "[ PORT TX (MASTER) : KOSONG ]"
	btn_s4_plug_a.pressed.connect(_toggle_conn_a_plug)
	mb_vbox.add_child(btn_s4_plug_a)
	btn_plug_master = btn_s4_plug_a

	# Master Body (Handheld Tester Sprite + LED Column)
	var mb_body = HBoxContainer.new()
	mb_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mb_body.add_theme_constant_override("separation", 8)
	mb_vbox.add_child(mb_body)

	master_tex_rect = TextureRect.new()
	master_tex_rect.custom_minimum_size = Vector2(105, 195)
	master_tex_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	master_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	master_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	master_tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex_m0 = load("res://assets/sprites/workbench/tools/lan_tester_master_0.png")
	if tex_m0: master_tex_rect.texture = tex_m0
	mb_body.add_child(master_tex_rect)

	var mb_leds_vbox = VBoxContainer.new()
	mb_leds_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mb_leds_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mb_leds_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	mb_leds_vbox.add_theme_constant_override("separation", 3)
	mb_body.add_child(mb_leds_vbox)

	s4_master_led_dots.clear()
	var short_names = ["P-Or", "Or", "P-Hi", "Bi", "P-Bi", "Hi", "P-Ck", "Ck"]
	for p_idx in range(8):
		var l_row = HBoxContainer.new()
		l_row.add_theme_constant_override("separation", 6)
		mb_leds_vbox.add_child(l_row)

		var dot = ColorRect.new()
		dot.custom_minimum_size = Vector2(12, 12)
		dot.color = Color(0.18, 0.22, 0.28)
		l_row.add_child(dot)
		s4_master_led_dots.append(dot)

		var plbl = Label.new()
		plbl.text = "%d" % (p_idx + 1)
		plbl.custom_minimum_size = Vector2(16, 0)
		plbl.add_theme_font_size_override("font_size", 11)
		plbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
		l_row.add_child(plbl)

		var wlbl = Label.new()
		wlbl.text = short_names[p_idx]
		wlbl.add_theme_font_size_override("font_size", 10)
		wlbl.add_theme_color_override("font_color", Color(0.65, 0.75, 0.90))
		l_row.add_child(wlbl)

	# Master Bottom: Single Big Tactile Power Button (Well within bounds)
	btn_s4_power_toggle = Button.new()
	btn_s4_power_toggle.text = "[ POWER : OFF (COLOK KABEL) ]"
	btn_s4_power_toggle.custom_minimum_size = Vector2(0, 32)
	btn_s4_power_toggle.add_theme_font_size_override("font_size", 11)
	btn_s4_power_toggle.disabled = true
	_style_industrial_button(btn_s4_power_toggle, Color(0.10, 0.12, 0.15), Color(0.25, 0.30, 0.38), Color(0.50, 0.55, 0.65))
	btn_s4_power_toggle.pressed.connect(func():
		if not is_plugged_tester:
			return
		if s4_power_mode == "OFF":
			_set_tester_power_switch("ON")
		else:
			_set_tester_power_switch("OFF")
	)
	mb_vbox.add_child(btn_s4_power_toggle)
	btn_start_tester = btn_s4_power_toggle
	btn_s4_power_on = btn_s4_power_toggle
	btn_s4_power_off = btn_s4_power_toggle

	# ===================== CENTER: CABLE CANVAS & LIVE SIGNAL HUD =====================
	var center_col = VBoxContainer.new()
	center_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_col.add_theme_constant_override("separation", 8)
	bench_row.add_child(center_col)

	# Interactive Cable Workbench Mat & Drag Arena (Height 155 px)
	var canvas_frame = Panel.new()
	canvas_frame.custom_minimum_size = Vector2(0, 155)
	canvas_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var cf_st = StyleBoxFlat.new()
	cf_st.bg_color = Color(0.04, 0.05, 0.08)
	cf_st.border_color = Color(0.22, 0.30, 0.42)
	cf_st.border_width_left = 1
	cf_st.border_width_right = 1
	cf_st.border_width_top = 1
	cf_st.border_width_bottom = 1
	cf_st.set_corner_radius_all(6)
	canvas_frame.add_theme_stylebox_override("panel", cf_st)
	center_col.add_child(canvas_frame)

	var cf_vbox = VBoxContainer.new()
	cf_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	cf_vbox.offset_left = 6
	cf_vbox.offset_top = 4
	cf_vbox.offset_right = -6
	cf_vbox.offset_bottom = -4
	cf_vbox.add_theme_constant_override("separation", 2)
	canvas_frame.add_child(cf_vbox)

	var banner_hint = Label.new()
	banner_hint.text = "[ MOUSE DRAG ]: Seret Kepala RJ-45 (Ujung A & B) ke Port TX & RX untuk Menghubungkan"
	banner_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_hint.add_theme_font_size_override("font_size", 11)
	banner_hint.add_theme_color_override("font_color", Color(0.40, 0.85, 1.0))
	cf_vbox.add_child(banner_hint)

	s4_cable_canvas = Control.new()
	s4_cable_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s4_cable_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	s4_cable_canvas.draw.connect(_on_s4_cable_canvas_draw)
	s4_cable_canvas.resized.connect(_update_s4_connector_positions)
	cf_vbox.add_child(s4_cable_canvas)

	# Build Draggable Connector A
	s4_conn_node_a = Panel.new()
	s4_conn_node_a.custom_minimum_size = Vector2(96, 50)
	s4_conn_node_a.size = Vector2(96, 50)
	var ca_st = StyleBoxFlat.new()
	ca_st.bg_color = Color(0.08, 0.12, 0.17)
	ca_st.border_color = Color(0.35, 0.60, 0.90)
	ca_st.border_width_left = 2
	ca_st.border_width_right = 2
	ca_st.border_width_top = 2
	ca_st.border_width_bottom = 2
	ca_st.set_corner_radius_all(4)
	s4_conn_node_a.add_theme_stylebox_override("panel", ca_st)
	s4_conn_node_a.gui_input.connect(_on_s4_conn_gui_input.bind("A"))
	s4_cable_canvas.add_child(s4_conn_node_a)

	var ca_hb = HBoxContainer.new()
	ca_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	ca_hb.offset_left = 4
	ca_hb.offset_top = 3
	ca_hb.offset_right = -4
	ca_hb.offset_bottom = -3
	ca_hb.add_theme_constant_override("separation", 4)
	s4_conn_node_a.add_child(ca_hb)

	var ca_img = TextureRect.new()
	ca_img.custom_minimum_size = Vector2(40, 36)
	ca_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ca_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_rj_c = load("res://assets/sprites/workbench/rj45_plug_crimped.png")
	if tex_rj_c: ca_img.texture = tex_rj_c
	ca_hb.add_child(ca_img)

	var ca_vb = VBoxContainer.new()
	ca_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	ca_vb.add_theme_constant_override("separation", 1)
	ca_hb.add_child(ca_vb)

	var ca_lbl1 = Label.new()
	ca_lbl1.text = "UJUNG A"
	ca_lbl1.add_theme_font_size_override("font_size", 10)
	ca_lbl1.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	ca_vb.add_child(ca_lbl1)

	var ca_lbl2 = Label.new()
	ca_lbl2.text = "8P8C"
	ca_lbl2.add_theme_font_size_override("font_size", 8)
	ca_lbl2.add_theme_color_override("font_color", Color(0.60, 0.72, 0.85))
	ca_vb.add_child(ca_lbl2)

	# Build Draggable Connector B
	s4_conn_node_b = Panel.new()
	s4_conn_node_b.custom_minimum_size = Vector2(96, 50)
	s4_conn_node_b.size = Vector2(96, 50)
	var cb_st = StyleBoxFlat.new()
	cb_st.bg_color = Color(0.08, 0.12, 0.17)
	cb_st.border_color = Color(0.30, 0.75, 0.95)
	cb_st.border_width_left = 2
	cb_st.border_width_right = 2
	cb_st.border_width_top = 2
	cb_st.border_width_bottom = 2
	cb_st.set_corner_radius_all(4)
	s4_conn_node_b.add_theme_stylebox_override("panel", cb_st)
	s4_conn_node_b.gui_input.connect(_on_s4_conn_gui_input.bind("B"))
	s4_cable_canvas.add_child(s4_conn_node_b)

	var cb_hb = HBoxContainer.new()
	cb_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	cb_hb.offset_left = 4
	cb_hb.offset_top = 3
	cb_hb.offset_right = -4
	cb_hb.offset_bottom = -3
	cb_hb.add_theme_constant_override("separation", 4)
	s4_conn_node_b.add_child(cb_hb)

	var cb_img = TextureRect.new()
	cb_img.custom_minimum_size = Vector2(40, 36)
	cb_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cb_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if tex_rj_c: cb_img.texture = tex_rj_c
	cb_hb.add_child(cb_img)

	var cb_vb = VBoxContainer.new()
	cb_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	cb_vb.add_theme_constant_override("separation", 1)
	cb_hb.add_child(cb_vb)

	var cb_lbl1 = Label.new()
	cb_lbl1.text = "UJUNG B"
	cb_lbl1.add_theme_font_size_override("font_size", 10)
	cb_lbl1.add_theme_color_override("font_color", Color(0.35, 0.90, 1.0))
	cb_vb.add_child(cb_lbl1)

	var cb_lbl2 = Label.new()
	cb_lbl2.text = "8P8C"
	cb_lbl2.add_theme_font_size_override("font_size", 8)
	cb_lbl2.add_theme_color_override("font_color", Color(0.60, 0.72, 0.85))
	cb_vb.add_child(cb_lbl2)

	# High-Tech Signal Continuity Stream Card (Height 145 px)
	var stream_card = Panel.new()
	stream_card.custom_minimum_size = Vector2(0, 145)
	var sc_st = StyleBoxFlat.new()
	sc_st.bg_color = Color(0.04, 0.06, 0.09)
	sc_st.border_color = Color(0.24, 0.32, 0.44)
	sc_st.border_width_left = 1
	sc_st.border_width_right = 1
	sc_st.border_width_top = 1
	sc_st.border_width_bottom = 1
	sc_st.set_corner_radius_all(6)
	stream_card.add_theme_stylebox_override("panel", sc_st)
	center_col.add_child(stream_card)

	var sc_vbox = VBoxContainer.new()
	sc_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc_vbox.offset_left = 10
	sc_vbox.offset_top = 6
	sc_vbox.offset_right = -10
	sc_vbox.offset_bottom = -6
	sc_vbox.add_theme_constant_override("separation", 5)
	stream_card.add_child(sc_vbox)

	# Active Pin Big Readout Banner
	var active_box = Panel.new()
	active_box.custom_minimum_size = Vector2(0, 30)
	var ab_st = StyleBoxFlat.new()
	ab_st.bg_color = Color(0.07, 0.09, 0.13)
	ab_st.border_color = Color(0.30, 0.45, 0.65)
	ab_st.set_corner_radius_all(4)
	active_box.add_theme_stylebox_override("panel", ab_st)
	sc_vbox.add_child(active_box)

	s4_active_stream_lbl = Label.new()
	s4_active_stream_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	s4_active_stream_lbl.text = "[ TESTER STANDBY - COLOK KABEL & NYALAKAN POWER ]"
	s4_active_stream_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s4_active_stream_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s4_active_stream_lbl.add_theme_font_size_override("font_size", 12)
	s4_active_stream_lbl.add_theme_color_override("font_color", Color(1.0, 0.80, 0.20))
	active_box.add_child(s4_active_stream_lbl)

	# 8-Pin Status 4x2 Grid (Tumpuk Grid 4 Kolom x 2 Baris agar luas & lega)
	var strip_grid = GridContainer.new()
	strip_grid.columns = 4
	strip_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	strip_grid.add_theme_constant_override("h_separation", 8)
	strip_grid.add_theme_constant_override("v_separation", 5)
	sc_vbox.add_child(strip_grid)

	s4_matrix_status_labels.clear()
	s4_matrix_row_panels.clear()
	s4_matrix_wire_chips.clear()
	s4_matrix_arrow_labels.clear()
	s4_matrix_rx_labels.clear()

	var wire_colors = [
		Color(1.0, 0.65, 0.25), Color(0.95, 0.40, 0.05),
		Color(0.60, 0.95, 0.60), Color(0.15, 0.45, 0.95),
		Color(0.55, 0.80, 1.00), Color(0.10, 0.75, 0.20),
		Color(0.85, 0.70, 0.55), Color(0.55, 0.30, 0.15)
	]
	var wire_names_full = [
		"P-Oranye", "Oranye",
		"P-Hijau", "Biru",
		"P-Biru", "Hijau",
		"P-Cokelat", "Cokelat"
	]

	for p_idx in range(8):
		var p_card = Panel.new()
		p_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_card.custom_minimum_size = Vector2(0, 44)
		var pc_st = StyleBoxFlat.new()
		pc_st.bg_color = Color(0.06, 0.08, 0.12)
		pc_st.border_color = Color(0.20, 0.28, 0.38)
		pc_st.border_width_left = 1
		pc_st.border_width_right = 1
		pc_st.border_width_top = 1
		pc_st.border_width_bottom = 1
		pc_st.set_corner_radius_all(4)
		p_card.add_theme_stylebox_override("panel", pc_st)
		strip_grid.add_child(p_card)
		s4_matrix_row_panels.append(p_card)

		var pc_vbox = VBoxContainer.new()
		pc_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		pc_vbox.offset_left = 6
		pc_vbox.offset_top = 4
		pc_vbox.offset_right = -6
		pc_vbox.offset_bottom = -4
		pc_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		pc_vbox.add_theme_constant_override("separation", 3)
		p_card.add_child(pc_vbox)

		var pin_title = Label.new()
		pin_title.text = "PIN %d" % (p_idx + 1)
		pin_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pin_title.add_theme_font_size_override("font_size", 12)
		pin_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
		pc_vbox.add_child(pin_title)

		# Prominent 22px High Wire Color Panel
		var w_panel = Panel.new()
		w_panel.custom_minimum_size = Vector2(0, 22)
		w_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var wp_st = StyleBoxFlat.new()
		wp_st.bg_color = wire_colors[p_idx]
		wp_st.border_color = Color(1.0, 1.0, 1.0, 0.85)
		wp_st.border_width_left = 1
		wp_st.border_width_right = 1
		wp_st.border_width_top = 1
		wp_st.border_width_bottom = 1
		wp_st.set_corner_radius_all(3)
		w_panel.add_theme_stylebox_override("panel", wp_st)
		pc_vbox.add_child(w_panel)

		var w_text = Label.new()
		w_text.set_anchors_preset(Control.PRESET_FULL_RECT)
		w_text.text = wire_names_full[p_idx]
		w_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		w_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		w_text.add_theme_font_size_override("font_size", 11)
		var is_light_wire = (p_idx in [0, 2, 4, 6])
		w_text.add_theme_color_override("font_color", Color(0.08, 0.08, 0.08) if is_light_wire else Color(1.0, 1.0, 1.0))
		w_panel.add_child(w_text)

		var w_chip = ColorRect.new()
		w_chip.visible = false
		w_chip.color = wire_colors[p_idx]
		pc_vbox.add_child(w_chip)
		s4_matrix_wire_chips.append(w_chip)

		# Status label kept hidden to preserve unit test assertions without messy green text in UI
		var stat_lbl = Label.new()
		stat_lbl.visible = false
		stat_lbl.text = "STANDBY"
		pc_vbox.add_child(stat_lbl)
		s4_matrix_status_labels.append(stat_lbl)

	s4_active_status_lbl = Label.new()
	s4_active_status_lbl.visible = false
	s4_active_status_lbl.text = ""
	sc_vbox.add_child(s4_active_status_lbl)

	# ===================== REMOTE UNIT (RX) =====================
	var remote_box = Panel.new()
	remote_box.custom_minimum_size = Vector2(210, 310)
	var rem_st = StyleBoxFlat.new()
	rem_st.bg_color = Color(0.06, 0.08, 0.11)
	rem_st.border_color = Color(0.20, 0.70, 0.90)
	rem_st.border_width_left = 1
	rem_st.border_width_right = 1
	rem_st.border_width_top = 1
	rem_st.border_width_bottom = 2
	rem_st.set_corner_radius_all(6)
	remote_box.add_theme_stylebox_override("panel", rem_st)
	bench_row.add_child(remote_box)

	var rem_vbox = VBoxContainer.new()
	rem_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	rem_vbox.offset_left = 8
	rem_vbox.offset_top = 8
	rem_vbox.offset_right = -8
	rem_vbox.offset_bottom = -8
	rem_vbox.add_theme_constant_override("separation", 6)
	remote_box.add_child(rem_vbox)

	# Remote Header Socket Panel (Equipment Header - Non-button)
	var rx_header_panel = Panel.new()
	rx_header_panel.custom_minimum_size = Vector2(0, 30)
	var rhp_st = StyleBoxFlat.new()
	rhp_st.bg_color = Color(0.08, 0.11, 0.16)
	rhp_st.border_color = Color(0.20, 0.55, 0.75)
	rhp_st.border_width_left = 1
	rhp_st.border_width_right = 1
	rhp_st.border_width_top = 1
	rhp_st.border_width_bottom = 1
	rhp_st.set_corner_radius_all(4)
	rx_header_panel.add_theme_stylebox_override("panel", rhp_st)
	rem_vbox.add_child(rx_header_panel)

	s4_rx_status_lbl = Label.new()
	s4_rx_status_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	s4_rx_status_lbl.text = "PORT RX (REMOTE 8P8C)"
	s4_rx_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s4_rx_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s4_rx_status_lbl.add_theme_font_size_override("font_size", 11)
	s4_rx_status_lbl.add_theme_color_override("font_color", Color(0.40, 0.85, 1.0))
	rx_header_panel.add_child(s4_rx_status_lbl)

	# Compatibility node kept hidden for test automation
	btn_s4_plug_b = Button.new()
	btn_s4_plug_b.visible = false
	btn_s4_plug_b.text = "[ PORT RX (REMOTE) : KOSONG ]"
	btn_s4_plug_b.pressed.connect(_toggle_conn_b_plug)
	rem_vbox.add_child(btn_s4_plug_b)
	btn_plug_remote = btn_s4_plug_b

	# Remote Body (Handheld Remote Sprite + LED Column)
	var rem_body = HBoxContainer.new()
	rem_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rem_body.add_theme_constant_override("separation", 8)
	rem_vbox.add_child(rem_body)

	remote_tex_rect = TextureRect.new()
	remote_tex_rect.custom_minimum_size = Vector2(105, 195)
	remote_tex_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	remote_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	remote_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	remote_tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex_r0 = load("res://assets/sprites/workbench/tools/lan_remote_0.png")
	if tex_r0: remote_tex_rect.texture = tex_r0
	rem_body.add_child(remote_tex_rect)

	var rem_leds_vbox = VBoxContainer.new()
	rem_leds_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rem_leds_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rem_leds_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	rem_leds_vbox.add_theme_constant_override("separation", 3)
	rem_body.add_child(rem_leds_vbox)

	s4_remote_led_dots.clear()
	for p_idx in range(8):
		var r_row = HBoxContainer.new()
		r_row.add_theme_constant_override("separation", 6)
		rem_leds_vbox.add_child(r_row)

		var dot = ColorRect.new()
		dot.custom_minimum_size = Vector2(12, 12)
		dot.color = Color(0.18, 0.22, 0.28)
		r_row.add_child(dot)
		s4_remote_led_dots.append(dot)

		var rxlbl = Label.new()
		rxlbl.text = "RX %d" % (p_idx + 1)
		rxlbl.custom_minimum_size = Vector2(40, 0)
		rxlbl.add_theme_font_size_override("font_size", 11)
		rxlbl.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
		r_row.add_child(rxlbl)

	# Remote Bottom: Terminator status (Well within bounds)
	var rem_status_box = Panel.new()
	rem_status_box.custom_minimum_size = Vector2(0, 32)
	var rsb_st = StyleBoxFlat.new()
	rsb_st.bg_color = Color(0.08, 0.12, 0.16)
	rsb_st.border_color = Color(0.20, 0.60, 0.80)
	rsb_st.border_width_left = 1
	rsb_st.border_width_right = 1
	rsb_st.border_width_top = 1
	rsb_st.border_width_bottom = 1
	rsb_st.set_corner_radius_all(4)
	rem_status_box.add_theme_stylebox_override("panel", rsb_st)
	rem_vbox.add_child(rem_status_box)

	var lbl_rem_mode = Label.new()
	lbl_rem_mode.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl_rem_mode.text = "[ TERMINATOR REMOTE : PASIF ]"
	lbl_rem_mode.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_rem_mode.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_rem_mode.add_theme_font_size_override("font_size", 10)
	lbl_rem_mode.add_theme_color_override("font_color", Color(0.40, 0.75, 0.95))
	rem_status_box.add_child(lbl_rem_mode)

	# 3. Digital QC Result Banner (height 36 px)
	var qc_banner = Panel.new()
	qc_banner.custom_minimum_size = Vector2(0, 36)
	var qcb_st = StyleBoxFlat.new()
	qcb_st.bg_color = Color(0.05, 0.07, 0.10)
	qcb_st.border_color = Color(0.30, 0.45, 0.60)
	qcb_st.border_width_left = 1
	qcb_st.border_width_right = 1
	qcb_st.border_width_top = 1
	qcb_st.border_width_bottom = 1
	qcb_st.set_corner_radius_all(5)
	qc_banner.add_theme_stylebox_override("panel", qcb_st)
	lp_vbox.add_child(qc_banner)

	var qcb_hbox = HBoxContainer.new()
	qcb_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	qcb_hbox.offset_left = 12
	qcb_hbox.offset_right = -12
	qcb_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	qcb_hbox.add_theme_constant_override("separation", 10)
	qc_banner.add_child(qcb_hbox)

	var qc_badge = Label.new()
	qc_badge.text = "[ HASIL KELAYAKAN QC ]"
	qc_badge.add_theme_font_size_override("font_size", 11)
	qc_badge.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	qcb_hbox.add_child(qc_badge)

	lbl_tester_result = Label.new()
	lbl_tester_result.text = "Status QC: Menunggu Pengujian... Colokkan kedua ujung kabel dan nyalakan sakelar ke ON."
	lbl_tester_result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_tester_result.add_theme_font_size_override("font_size", 11)
	lbl_tester_result.add_theme_color_override("font_color", Color(0.70, 0.80, 0.90))
	qcb_hbox.add_child(lbl_tester_result)

	# Compatibility elements instantiated cleanly
	btn_step4_verify_qc = Button.new()
	btn_step4_verify_qc.visible = false
	btn_step4_verify_qc.pressed.connect(_verify_player_qc_decision)
	add_child(btn_step4_verify_qc)

	lbl_s4_qc_feedback = RichTextLabel.new()
	lbl_s4_qc_feedback.visible = false
	add_child(lbl_s4_qc_feedback)

	# 4. Bottom Action Bar (height 32 px)
	var act_hbox = HBoxContainer.new()
	act_hbox.custom_minimum_size = Vector2(0, 32)
	act_hbox.add_theme_constant_override("separation", 10)
	lp_vbox.add_child(act_hbox)

	var btn_retry_step3 = Button.new()
	btn_retry_step3.text = "[ ↺ KEMBALI POTONG / CRIMP ULANG (STEP 3) ]"
	btn_retry_step3.custom_minimum_size = Vector2(260, 32)
	btn_retry_step3.add_theme_font_size_override("font_size", 11)
	_style_industrial_button(btn_retry_step3, Color(0.22, 0.16, 0.16), Color(0.75, 0.35, 0.35), Color(1.0, 0.85, 0.85))
	btn_retry_step3.pressed.connect(func(): _advance_stage(3))
	act_hbox.add_child(btn_retry_step3)

	var act_spacer = Control.new()
	act_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_hbox.add_child(act_spacer)

	btn_step4_next = Button.new()
	btn_step4_next.text = "LANJUT: INTERKONEKSI DUAL LAPTOP (STEP 5) >>"
	btn_step4_next.custom_minimum_size = Vector2(340, 32)
	btn_step4_next.add_theme_font_size_override("font_size", 12)
	btn_step4_next.disabled = true
	_style_industrial_button(btn_step4_next, Color(0.18, 0.24, 0.16), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	btn_step4_next.pressed.connect(func(): _advance_stage(5))
	act_hbox.add_child(btn_step4_next)

	# Inisialisasi Kabel dan State Awal
	_init_s4_cables_library()

# ==============================================================================
# STEP 5: INTERKONEKSI KOMPUTER KE KOMPUTER & SWITCH (SIMPLIFIED & ROBUST)
# STANDAR TKJ SMK:
# - CROSSOVER -> PC KE PC LANGSUNG (PEER-TO-PEER) -> PING & FILE TRANSFER
# - STRAIGHT  -> PC KE SWITCH JARINGAN           -> PING & FILE TRANSFER
# ==============================================================================

# State Mode Topologi & Kabel Tahap 5
# "crossover_p2p" (PC-to-PC), "straight_switch" (PC-to-Switch), "straight_p2p_fault" (Troubleshooting)
var s5_network_mode: String = "crossover_p2p"
var s5_selected_cable_idx: int = 0
var btn_s5_mode_crossover: Button = null
var btn_s5_mode_straight: Button = null
var btn_s5_mode_fault: Button = null
var s5_ping_passed: bool = false
var btn_goto_tr: Button = null

# Referensi Node Ilustrasi Hardware
var s5_switch_sprite: TextureRect = null
var s5_pc1_sprite: TextureRect = null
var s5_pc2_sprite: TextureRect = null

func _build_step5_dual_laptop_interconnect(parent: Control) -> void:
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 5)
	parent.add_child(vbox)

	# -------------------------------------------------------------------------
	# 1. TOP BAR: PEMILIHAN KABEL & TOPOLOGI JARINGAN (STANDAR TKJ SMK)
	# -------------------------------------------------------------------------
	var top_tray = Panel.new()
	top_tray.custom_minimum_size = Vector2(0, 38)
	var tt_st = StyleBoxFlat.new()
	tt_st.bg_color = Color(0.08, 0.10, 0.14, 0.98)
	tt_st.border_color = Color(0.24, 0.30, 0.40)
	tt_st.border_width_left = 1
	tt_st.border_width_right = 1
	tt_st.border_width_top = 1
	tt_st.border_width_bottom = 1
	tt_st.set_corner_radius_all(4)
	top_tray.add_theme_stylebox_override("panel", tt_st)
	vbox.add_child(top_tray)

	var tt_hb = HBoxContainer.new()
	tt_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	tt_hb.offset_left = 10
	tt_hb.offset_top = 3
	tt_hb.offset_right = -10
	tt_hb.offset_bottom = -3
	tt_hb.add_theme_constant_override("separation", 8)
	top_tray.add_child(tt_hb)

	var tt_lbl = Label.new()
	tt_lbl.text = "PILIH PENGUJIAN:"
	tt_lbl.add_theme_font_size_override("font_size", 13)
	tt_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	tt_hb.add_child(tt_lbl)

	# Tombol Mode 1: Crossover PC ke PC
	btn_s5_mode_crossover = Button.new()
	btn_s5_mode_crossover.text = "[ 1. KABEL CROSSOVER (PC KE PC LANGSUNG) ]"
	btn_s5_mode_crossover.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_s5_mode_crossover.custom_minimum_size = Vector2(0, 32)
	btn_s5_mode_crossover.add_theme_font_size_override("font_size", 13)
	_style_industrial_button(btn_s5_mode_crossover, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
	btn_s5_mode_crossover.pressed.connect(func(): _select_s5_network_mode("crossover_p2p"))
	tt_hb.add_child(btn_s5_mode_crossover)

	# Tombol Mode 2: Straight PC ke Switch
	btn_s5_mode_straight = Button.new()
	btn_s5_mode_straight.text = "[ 2. KABEL STRAIGHT (PC MELALUI SWITCH) ]"
	btn_s5_mode_straight.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_s5_mode_straight.custom_minimum_size = Vector2(0, 32)
	btn_s5_mode_straight.add_theme_font_size_override("font_size", 13)
	_style_industrial_button(btn_s5_mode_straight, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
	btn_s5_mode_straight.pressed.connect(func(): _select_s5_network_mode("straight_switch"))
	tt_hb.add_child(btn_s5_mode_straight)

	# Tombol Mode 3: Uji Salah Kabel (Straight di PC-PC)
	btn_s5_mode_fault = Button.new()
	btn_s5_mode_fault.text = "[ 3. UJI SALAH KABEL: STRAIGHT DI PC-PC ]"
	btn_s5_mode_fault.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_s5_mode_fault.custom_minimum_size = Vector2(0, 32)
	btn_s5_mode_fault.add_theme_font_size_override("font_size", 13)
	_style_industrial_button(btn_s5_mode_fault, Color(0.14, 0.10, 0.10), Color(0.35, 0.20, 0.20), Color(0.85, 0.65, 0.65))
	btn_s5_mode_fault.pressed.connect(func(): _select_s5_network_mode("straight_p2p_fault"))
	tt_hb.add_child(btn_s5_mode_fault)

	# -------------------------------------------------------------------------
	# 2. MEJA ILUSTRASI HARDWARE KOMPUTER & SWITCH (~96px)
	# -------------------------------------------------------------------------
	var station_panel = Panel.new()
	station_panel.custom_minimum_size = Vector2(0, 96)
	var sp_st = StyleBoxFlat.new()
	sp_st.bg_color = Color(0.05, 0.07, 0.10, 0.98)
	sp_st.border_color = Color(0.20, 0.25, 0.35, 1.0)
	sp_st.border_width_left = 1
	sp_st.border_width_right = 1
	sp_st.border_width_top = 1
	sp_st.border_width_bottom = 2
	sp_st.set_corner_radius_all(6)
	station_panel.add_theme_stylebox_override("panel", sp_st)
	vbox.add_child(station_panel)

	var st_hb = HBoxContainer.new()
	st_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	st_hb.offset_left = 10
	st_hb.offset_top = 4
	st_hb.offset_right = -10
	st_hb.offset_bottom = -4
	st_hb.add_theme_constant_override("separation", 10)
	station_panel.add_child(st_hb)

	# --- PC 01 (NOC MASTER) ---
	var pc1_card = Panel.new()
	pc1_card.custom_minimum_size = Vector2(290, 0)
	var c_st = StyleBoxFlat.new()
	c_st.bg_color = Color(0.03, 0.04, 0.07)
	c_st.border_color = Color(0.18, 0.24, 0.32)
	c_st.border_width_left = 1
	c_st.border_width_right = 1
	c_st.border_width_top = 1
	c_st.border_width_bottom = 1
	c_st.set_corner_radius_all(4)
	pc1_card.add_theme_stylebox_override("panel", c_st)
	st_hb.add_child(pc1_card)

	var pc1_inner = HBoxContainer.new()
	pc1_inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	pc1_inner.offset_left = 6
	pc1_inner.offset_top = 4
	pc1_inner.offset_right = -6
	pc1_inner.offset_bottom = -4
	pc1_inner.add_theme_constant_override("separation", 8)
	pc1_card.add_child(pc1_inner)

	s5_pc1_sprite = TextureRect.new()
	s5_pc1_sprite.custom_minimum_size = Vector2(58, 44)
	s5_pc1_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s5_pc1_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_laptop = load("res://assets/sprites/workbench/station_laptop_noc.png")
	if tex_laptop: s5_pc1_sprite.texture = tex_laptop
	pc1_inner.add_child(s5_pc1_sprite)

	var pc1_vb = VBoxContainer.new()
	pc1_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc1_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pc1_vb.add_theme_constant_override("separation", 1)
	pc1_inner.add_child(pc1_vb)

	var pc1_title = Label.new()
	pc1_title.text = "PC 01 (NOC MASTER)"
	pc1_title.add_theme_font_size_override("font_size", 13)
	pc1_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	pc1_vb.add_child(pc1_title)

	lbl_laptop1_screen_text = Label.new()
	lbl_laptop1_screen_text.text = "IP: 192.168.1.10/24 [READY]"
	lbl_laptop1_screen_text.add_theme_font_size_override("font_size", 12)
	lbl_laptop1_screen_text.add_theme_color_override("font_color", Color(0.3, 1.0, 0.4))
	pc1_vb.add_child(lbl_laptop1_screen_text)

	var pc1_stat = HBoxContainer.new()
	pc1_stat.add_theme_constant_override("separation", 5)
	pc1_vb.add_child(pc1_stat)

	led_laptop1_link = ColorRect.new()
	led_laptop1_link.custom_minimum_size = Vector2(8, 8)
	led_laptop1_link.color = Color(0.2, 1.0, 0.4)
	pc1_stat.add_child(led_laptop1_link)

	var l1_lbl = Label.new()
	l1_lbl.text = "LNK"
	l1_lbl.add_theme_font_size_override("font_size", 10)
	l1_lbl.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
	pc1_stat.add_child(l1_lbl)

	led_laptop1_act = ColorRect.new()
	led_laptop1_act.custom_minimum_size = Vector2(8, 8)
	led_laptop1_act.color = Color(0.2, 0.2, 0.2)
	pc1_stat.add_child(led_laptop1_act)

	var a1_lbl = Label.new()
	a1_lbl.text = "ACT"
	a1_lbl.add_theme_font_size_override("font_size", 10)
	a1_lbl.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
	pc1_stat.add_child(a1_lbl)

	s5_nic_info_lbl1 = Label.new()
	s5_nic_info_lbl1.text = "1000 Mbps Full Duplex"
	s5_nic_info_lbl1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s5_nic_info_lbl1.add_theme_font_size_override("font_size", 11)
	s5_nic_info_lbl1.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	pc1_stat.add_child(s5_nic_info_lbl1)

	# --- TENGAH: KANVAS KABEL & SPRITE SWITCH ---
	var mid_box = VBoxContainer.new()
	mid_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_box.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_box.add_theme_constant_override("separation", 2)
	st_hb.add_child(mid_box)

	var mid_visual_box = Panel.new()
	mid_visual_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_visual_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var mv_st = StyleBoxFlat.new()
	mv_st.bg_color = Color(0.03, 0.04, 0.06, 0.8)
	mv_st.border_color = Color(0.14, 0.18, 0.26)
	mv_st.set_corner_radius_all(4)
	mid_visual_box.add_theme_stylebox_override("panel", mv_st)
	mid_box.add_child(mid_visual_box)
	s5_mid_visual_box = mid_visual_box

	s5_cable_canvas = Control.new()
	s5_cable_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	s5_cable_canvas.draw.connect(_on_s5_cable_canvas_draw)
	mid_visual_box.add_child(s5_cable_canvas)

	# Badge Ilustrasi Berkas Meluncur dari PC 01 ke PC 02
	s5_flying_file_badge = Panel.new()
	s5_flying_file_badge.custom_minimum_size = Vector2(170, 26)
	s5_flying_file_badge.size = Vector2(170, 26)
	var fb_st = StyleBoxFlat.new()
	fb_st.bg_color = Color(0.08, 0.16, 0.26, 0.95)
	fb_st.border_color = Color(0.35, 0.85, 1.0)
	fb_st.border_width_left = 1
	fb_st.border_width_right = 1
	fb_st.border_width_top = 1
	fb_st.border_width_bottom = 2
	fb_st.set_corner_radius_all(5)
	s5_flying_file_badge.add_theme_stylebox_override("panel", fb_st)
	s5_flying_file_badge.visible = false
	mid_visual_box.add_child(s5_flying_file_badge)

	s5_flying_file_lbl = Label.new()
	s5_flying_file_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	s5_flying_file_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s5_flying_file_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s5_flying_file_lbl.add_theme_font_size_override("font_size", 11)
	s5_flying_file_lbl.add_theme_color_override("font_color", Color(0.6, 0.95, 1.0))
	s5_flying_file_lbl.text = "[BERKAS] laporan_praktikum.docx"
	s5_flying_file_badge.add_child(s5_flying_file_lbl)

	# Sprite Switch di tengah (hanya aktif saat mode straight via switch)
	s5_switch_sprite = TextureRect.new()
	s5_switch_sprite.custom_minimum_size = Vector2(100, 38)
	s5_switch_sprite.set_anchors_preset(Control.PRESET_CENTER)
	s5_switch_sprite.grow_horizontal = Control.GROW_DIRECTION_BOTH
	s5_switch_sprite.grow_vertical = Control.GROW_DIRECTION_BOTH
	s5_switch_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s5_switch_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_sw = load("res://assets/sprites/workbench/tools/lan_switch_link.png")
	if not tex_sw: tex_sw = load("res://assets/sprites/workbench/lan_switch.png")
	if tex_sw: s5_switch_sprite.texture = tex_sw
	s5_switch_sprite.visible = false
	mid_visual_box.add_child(s5_switch_sprite)

	lbl_lan_link_status = Label.new()
	lbl_lan_link_status.text = "KABEL CROSSOVER (T568A -> T568B) : 1000 Mbps GIGABIT [OK]"
	lbl_lan_link_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_lan_link_status.add_theme_font_size_override("font_size", 12)
	lbl_lan_link_status.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	mid_box.add_child(lbl_lan_link_status)

	# --- PC 02 (FIELD CLIENT) ---
	var pc2_card = Panel.new()
	pc2_card.custom_minimum_size = Vector2(290, 0)
	pc2_card.add_theme_stylebox_override("panel", c_st)
	st_hb.add_child(pc2_card)

	var pc2_inner = HBoxContainer.new()
	pc2_inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	pc2_inner.offset_left = 6
	pc2_inner.offset_top = 4
	pc2_inner.offset_right = -6
	pc2_inner.offset_bottom = -4
	pc2_inner.add_theme_constant_override("separation", 8)
	pc2_card.add_child(pc2_inner)

	var pc2_vb = VBoxContainer.new()
	pc2_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc2_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pc2_vb.add_theme_constant_override("separation", 1)
	pc2_inner.add_child(pc2_vb)

	var pc2_title = Label.new()
	pc2_title.text = "PC 02 (FIELD CLIENT)"
	pc2_title.add_theme_font_size_override("font_size", 13)
	pc2_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	pc2_vb.add_child(pc2_title)

	lbl_laptop2_screen_text = Label.new()
	lbl_laptop2_screen_text.text = "IP: 192.168.1.20/24 [READY]"
	lbl_laptop2_screen_text.add_theme_font_size_override("font_size", 12)
	lbl_laptop2_screen_text.add_theme_color_override("font_color", Color(0.3, 1.0, 0.4))
	pc2_vb.add_child(lbl_laptop2_screen_text)

	var pc2_stat = HBoxContainer.new()
	pc2_stat.add_theme_constant_override("separation", 5)
	pc2_vb.add_child(pc2_stat)

	led_laptop2_link = ColorRect.new()
	led_laptop2_link.custom_minimum_size = Vector2(8, 8)
	led_laptop2_link.color = Color(0.2, 1.0, 0.4)
	pc2_stat.add_child(led_laptop2_link)

	var l2_lbl = Label.new()
	l2_lbl.text = "LNK"
	l2_lbl.add_theme_font_size_override("font_size", 10)
	l2_lbl.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
	pc2_stat.add_child(l2_lbl)

	led_laptop2_act = ColorRect.new()
	led_laptop2_act.custom_minimum_size = Vector2(8, 8)
	led_laptop2_act.color = Color(0.2, 0.2, 0.2)
	pc2_stat.add_child(led_laptop2_act)

	var a2_lbl = Label.new()
	a2_lbl.text = "ACT"
	a2_lbl.add_theme_font_size_override("font_size", 10)
	a2_lbl.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
	pc2_stat.add_child(a2_lbl)

	s5_nic_info_lbl2 = Label.new()
	s5_nic_info_lbl2.text = "1000 Mbps Full Duplex"
	s5_nic_info_lbl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s5_nic_info_lbl2.add_theme_font_size_override("font_size", 11)
	s5_nic_info_lbl2.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	pc2_stat.add_child(s5_nic_info_lbl2)

	s5_pc2_sprite = TextureRect.new()
	s5_pc2_sprite.custom_minimum_size = Vector2(58, 44)
	s5_pc2_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s5_pc2_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	s5_pc2_sprite.flip_h = true
	if tex_laptop: s5_pc2_sprite.texture = tex_laptop
	pc2_inner.add_child(s5_pc2_sprite)

	# -------------------------------------------------------------------------
	# 3. DUA TAB UTAMA: PING MENGETIK vs TRANSFER BERKAS (40px Tab Bar)
	# -------------------------------------------------------------------------
	var tab_bar_hbox = HBoxContainer.new()
	tab_bar_hbox.custom_minimum_size = Vector2(0, 40)
	tab_bar_hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(tab_bar_hbox)

	btn_subtab_ping = Button.new()
	btn_subtab_ping.text = "[ TAB 1: TERMINAL CMD - UJI PING ICMP (MENGETIK) ]"
	btn_subtab_ping.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_subtab_ping.custom_minimum_size = Vector2(0, 38)
	btn_subtab_ping.add_theme_font_size_override("font_size", 14)
	_style_industrial_button(btn_subtab_ping, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
	btn_subtab_ping.pressed.connect(func(): _switch_subtab_step5(1))
	tab_bar_hbox.add_child(btn_subtab_ping)

	btn_subtab_transfer = Button.new()
	btn_subtab_transfer.text = "[ TAB 2: PENGIRIMAN BERKAS (TERKUNCI - PING DAHULU) ]"
	btn_subtab_transfer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_subtab_transfer.custom_minimum_size = Vector2(0, 38)
	btn_subtab_transfer.disabled = true
	btn_subtab_transfer.add_theme_font_size_override("font_size", 14)
	_style_industrial_button(btn_subtab_transfer, Color(0.10, 0.12, 0.15), Color(0.20, 0.24, 0.30), Color(0.45, 0.50, 0.58))
	btn_subtab_transfer.pressed.connect(func(): _switch_subtab_step5(2))
	tab_bar_hbox.add_child(btn_subtab_transfer)

	# Konten Tab Panel
	var content_panel = Panel.new()
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var cp_st = StyleBoxFlat.new()
	cp_st.bg_color = Color(0.03, 0.04, 0.07, 0.98)
	cp_st.border_color = Color(0.20, 0.24, 0.32, 1.0)
	cp_st.border_width_left = 1
	cp_st.border_width_right = 1
	cp_st.border_width_top = 1
	cp_st.border_width_bottom = 2
	cp_st.set_corner_radius_all(6)
	content_panel.add_theme_stylebox_override("panel", cp_st)
	vbox.add_child(content_panel)

	# ===================== KONTEN TAB 1: TERMINAL CMD (MENGETIK PING) =====================
	subtab_ping_panel = Control.new()
	subtab_ping_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_panel.add_child(subtab_ping_panel)

	var ping_v = VBoxContainer.new()
	ping_v.set_anchors_preset(Control.PRESET_FULL_RECT)
	ping_v.offset_left = 10
	ping_v.offset_top = 6
	ping_v.offset_right = -10
	ping_v.offset_bottom = -6
	ping_v.add_theme_constant_override("separation", 5)
	subtab_ping_panel.add_child(ping_v)

	terminal_text = RichTextLabel.new()
	terminal_text.bbcode_enabled = true
	terminal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var term_st = StyleBoxFlat.new()
	term_st.bg_color = Color(0.02, 0.03, 0.05, 0.98)
	term_st.border_color = Color(0.16, 0.20, 0.26, 1.0)
	term_st.border_width_left = 1
	term_st.border_width_right = 1
	term_st.border_width_top = 1
	term_st.border_width_bottom = 1
	term_st.set_corner_radius_all(4)
	terminal_text.add_theme_stylebox_override("normal", term_st)
	terminal_text.add_theme_font_size_override("normal_font_size", 13)
	terminal_text.text = """[color=#aaaaaa]Microsoft Windows [Version 10.0.19045.3803]
(c) Microsoft Corporation. All rights reserved.

C:\\Users\\Teknisi> [/color][color=#55ff88]Ketik 'ping 192.168.1.20' lalu tekan Enter untuk uji koneksi.[/color]
"""
	ping_v.add_child(terminal_text)

	# Baris Mengetik (Input Row dengan Ghost Text di Background)
	var type_row = HBoxContainer.new()
	type_row.custom_minimum_size = Vector2(0, 38)
	type_row.add_theme_constant_override("separation", 8)
	ping_v.add_child(type_row)

	var prompt_l = Label.new()
	prompt_l.text = "C:\\Users\\Teknisi>"
	prompt_l.add_theme_font_size_override("font_size", 14)
	prompt_l.add_theme_color_override("font_color", Color(0.85, 0.90, 1.0))
	type_row.add_child(prompt_l)

	var input_panel = Panel.new()
	input_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var in_st = StyleBoxFlat.new()
	in_st.bg_color = Color(0.02, 0.03, 0.05)
	in_st.border_color = Color(0.30, 0.38, 0.50)
	in_st.border_width_left = 1
	in_st.border_width_right = 1
	in_st.border_width_top = 1
	in_st.border_width_bottom = 1
	in_st.set_corner_radius_all(4)
	input_panel.add_theme_stylebox_override("panel", in_st)
	type_row.add_child(input_panel)

	# Ghost Text Layer (Background Panduan Mengetik)
	s5_ghost_label = Label.new()
	s5_ghost_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	s5_ghost_label.offset_left = 10
	s5_ghost_label.text = s5_ghost_target
	s5_ghost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s5_ghost_label.add_theme_font_size_override("font_size", 15)
	s5_ghost_label.add_theme_color_override("font_color", Color(0.45, 0.52, 0.65, 0.40))
	input_panel.add_child(s5_ghost_label)

	# Typed Text Layer (Foreground Ketikan User)
	s5_input_label = Label.new()
	s5_input_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	s5_input_label.offset_left = 10
	s5_input_label.text = ""
	s5_input_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s5_input_label.add_theme_font_size_override("font_size", 15)
	s5_input_label.add_theme_color_override("font_color", Color(0.25, 1.0, 0.45))
	input_panel.add_child(s5_input_label)

	# Caret Cursor Berkedip
	s5_caret_label = Label.new()
	s5_caret_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	s5_caret_label.offset_left = 10
	s5_caret_label.text = "_"
	s5_caret_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s5_caret_label.add_theme_font_size_override("font_size", 15)
	s5_caret_label.add_theme_color_override("font_color", Color(0.25, 1.0, 0.45))
	input_panel.add_child(s5_caret_label)

	s5_btn_submit_cmd = Button.new()
	s5_btn_submit_cmd.text = "[ ENTER: JALANKAN ]"
	s5_btn_submit_cmd.custom_minimum_size = Vector2(165, 34)
	s5_btn_submit_cmd.add_theme_font_size_override("font_size", 13)
	_style_industrial_button(s5_btn_submit_cmd, Color(0.14, 0.22, 0.16), Color(0.28, 0.65, 0.35), Color(0.85, 1.0, 0.85))
	s5_btn_submit_cmd.pressed.connect(_on_s5_terminal_submit)
	type_row.add_child(s5_btn_submit_cmd)

	var btn_ipcfg = Button.new()
	btn_ipcfg.text = "ipconfig"
	btn_ipcfg.custom_minimum_size = Vector2(90, 34)
	btn_ipcfg.add_theme_font_size_override("font_size", 12)
	_style_industrial_button(btn_ipcfg, Color(0.12, 0.14, 0.18), Color(0.22, 0.26, 0.34), Color(0.7, 0.75, 0.85))
	btn_ipcfg.pressed.connect(func(): _execute_s5_terminal_command("ipconfig"))
	type_row.add_child(btn_ipcfg)

	var btn_cls = Button.new()
	btn_cls.text = "cls"
	btn_cls.custom_minimum_size = Vector2(65, 34)
	btn_cls.add_theme_font_size_override("font_size", 12)
	_style_industrial_button(btn_cls, Color(0.12, 0.14, 0.18), Color(0.22, 0.26, 0.34), Color(0.7, 0.75, 0.85))
	btn_cls.pressed.connect(func(): _execute_s5_terminal_command("cls"))
	type_row.add_child(btn_cls)

	# Baris Bawah Tab 1
	var ping_bot_row = HBoxContainer.new()
	ping_bot_row.add_theme_constant_override("separation", 10)
	ping_v.add_child(ping_bot_row)

	lbl_ping_summary = Label.new()
	lbl_ping_summary.text = "Ketik 'ping 192.168.1.20' atau tekan [ENTER] untuk uji koneksi."
	lbl_ping_summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_ping_summary.add_theme_font_size_override("font_size", 12)
	lbl_ping_summary.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	ping_bot_row.add_child(lbl_ping_summary)

	btn_goto_tr = Button.new()
	btn_goto_tr.text = "[ KUNCI: SELESAIKAN PING DAHULU ]"
	btn_goto_tr.custom_minimum_size = Vector2(320, 34)
	btn_goto_tr.disabled = true
	btn_goto_tr.add_theme_font_size_override("font_size", 12)
	_style_industrial_button(btn_goto_tr, Color(0.10, 0.12, 0.15), Color(0.20, 0.24, 0.30), Color(0.45, 0.50, 0.58))
	btn_goto_tr.pressed.connect(func(): _switch_subtab_step5(2))
	ping_bot_row.add_child(btn_goto_tr)

	# ===================== KONTEN TAB 2: PENGIRIMAN BERKAS SMB =====================
	subtab_transfer_panel = Control.new()
	subtab_transfer_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	subtab_transfer_panel.visible = false
	content_panel.add_child(subtab_transfer_panel)

	var tr_v = VBoxContainer.new()
	tr_v.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr_v.offset_left = 12
	tr_v.offset_top = 6
	tr_v.offset_right = -12
	tr_v.offset_bottom = -6
	tr_v.add_theme_constant_override("separation", 6)
	subtab_transfer_panel.add_child(tr_v)

	var tr_title = Label.new()
	tr_title.text = "PENGIRIMAN BERKAS JARINGAN (SMB 3.1.1 SHARE: \\\\192.168.1.20\\Data_Praktikum)"
	tr_title.add_theme_font_size_override("font_size", 14)
	tr_title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
	tr_v.add_child(tr_title)

	# 3 Pilihan Berkas
	var files_hbox = HBoxContainer.new()
	files_hbox.add_theme_constant_override("separation", 8)
	tr_v.add_child(files_hbox)

	for i in range(s5_transfer_files.size()):
		var f_data = s5_transfer_files[i]
		var f_btn = Button.new()
		f_btn.text = "[%s] %s (%.0f MB)" % [f_data["icon"], f_data["name"], f_data["size_mb"]]
		f_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f_btn.custom_minimum_size = Vector2(0, 38)
		f_btn.add_theme_font_size_override("font_size", 13)
		var f_idx = i
		f_btn.pressed.connect(func(): _select_s5_transfer_file(f_idx))
		_style_industrial_button(f_btn, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
		files_hbox.add_child(f_btn)

	lbl_transfer_file_name = Label.new()
	lbl_transfer_file_name.text = "Berkas Aktif: laporan_praktikum.docx (Ukuran: 4.0 MB)"
	lbl_transfer_file_name.add_theme_font_size_override("font_size", 13)
	lbl_transfer_file_name.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
	tr_v.add_child(lbl_transfer_file_name)

	# Progress Bar
	progress_bar_transfer = ProgressBar.new()
	progress_bar_transfer.custom_minimum_size = Vector2(0, 28)
	progress_bar_transfer.max_value = 100.0
	progress_bar_transfer.value = 0.0
	var pb_bg = StyleBoxFlat.new()
	pb_bg.bg_color = Color(0.04, 0.05, 0.07)
	pb_bg.border_color = Color(0.22, 0.28, 0.38)
	var pb_fg = StyleBoxFlat.new()
	pb_fg.bg_color = Color(0.20, 0.65, 0.35)
	progress_bar_transfer.add_theme_stylebox_override("background", pb_bg)
	progress_bar_transfer.add_theme_stylebox_override("fill", pb_fg)
	tr_v.add_child(progress_bar_transfer)

	var tr_stat_row = HBoxContainer.new()
	tr_v.add_child(tr_stat_row)

	lbl_transfer_stats = Label.new()
	lbl_transfer_stats.text = "Status: Siap mengirim berkas melalui kanal fisik jaringan."
	lbl_transfer_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_transfer_stats.add_theme_font_size_override("font_size", 13)
	lbl_transfer_stats.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	tr_stat_row.add_child(lbl_transfer_stats)

	lbl_transfer_checksum = Label.new()
	lbl_transfer_checksum.text = "SHA-256: [PENDING]"
	lbl_transfer_checksum.add_theme_font_size_override("font_size", 13)
	lbl_transfer_checksum.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
	tr_stat_row.add_child(lbl_transfer_checksum)

	# Tombol Mulai Transfer
	var tr_act_row = HBoxContainer.new()
	tr_act_row.add_theme_constant_override("separation", 10)
	tr_v.add_child(tr_act_row)

	btn_run_file_transfer = Button.new()
	btn_run_file_transfer.text = "[>] MULAI PENGIRIMAN BERKAS VIA JARINGAN"
	btn_run_file_transfer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_run_file_transfer.custom_minimum_size = Vector2(0, 40)
	btn_run_file_transfer.add_theme_font_size_override("font_size", 14)
	_style_industrial_button(btn_run_file_transfer, Color(0.14, 0.20, 0.28), Color(0.35, 0.50, 0.70), Color(0.9, 0.95, 1.0))
	btn_run_file_transfer.pressed.connect(_start_s5_file_transfer)
	tr_act_row.add_child(btn_run_file_transfer)

	# Tombol Klaim Reward Besar
	btn_claim_reward = Button.new()
	btn_claim_reward.text = "[ KLAIM REWARD PRAKTIKUM: +1 TIKET / +100 EXP ]"
	btn_claim_reward.custom_minimum_size = Vector2(0, 42)
	btn_claim_reward.disabled = true
	btn_claim_reward.visible = false
	btn_claim_reward.add_theme_font_size_override("font_size", 14)
	_style_industrial_button(btn_claim_reward, Color(0.18, 0.24, 0.16), Color(0.32, 0.65, 0.32), Color(0.85, 1.0, 0.85))
	btn_claim_reward.pressed.connect(_on_claim_reward_pressed)
	tr_v.add_child(btn_claim_reward)

	# -------------------------------------------------------------------------
	# 4. BOTTOM BAR: NAVIGASI ANTAR-TAHAP (AMAN, TIDAK TERTUTUP TASKBAR)
	# -------------------------------------------------------------------------
	var btm_hbox = HBoxContainer.new()
	btm_hbox.custom_minimum_size = Vector2(0, 34)
	btm_hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(btm_hbox)

	var btn_step5_back = Button.new()
	btn_step5_back.text = "<< KEMBALI KE TAHAP 4 (TESTER)"
	btn_step5_back.custom_minimum_size = Vector2(250, 34)
	btn_step5_back.add_theme_font_size_override("font_size", 12)
	_style_industrial_button(btn_step5_back, Color(0.12, 0.14, 0.18), Color(0.24, 0.28, 0.36), Color(0.70, 0.75, 0.85))
	btn_step5_back.pressed.connect(func(): _switch_step(4))
	btm_hbox.add_child(btn_step5_back)

	var lbl_step5_status = Label.new()
	lbl_step5_status.text = "Praktikum Interkoneksi: Uji Ping & Transfer Berkas (Crossover PC-PC / Straight PC-Switch)"
	lbl_step5_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_step5_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_step5_status.add_theme_font_size_override("font_size", 12)
	lbl_step5_status.add_theme_color_override("font_color", Color(0.65, 0.70, 0.80))
	btm_hbox.add_child(lbl_step5_status)

	var btn_step5_reset = Button.new()
	btn_step5_reset.text = "[ RESET TAHAP 5 ]"
	btn_step5_reset.custom_minimum_size = Vector2(160, 34)
	btn_step5_reset.add_theme_font_size_override("font_size", 12)
	_style_industrial_button(btn_step5_reset, Color(0.18, 0.12, 0.12), Color(0.40, 0.22, 0.22), Color(0.9, 0.7, 0.7))
	btn_step5_reset.pressed.connect(_reset_step5_state)
	btm_hbox.add_child(btn_step5_reset)

	_init_s5_state()


# ==============================================================================
# LOGIKA PRAKTIKUM TAHAP 5
# ==============================================================================

func _init_s5_state() -> void:
	laptop1_power = true
	laptop1_state = "READY"
	laptop2_power = true
	laptop2_state = "READY"
	lan_cable_plugged = true
	s5_conn_a_plugged = true
	s5_conn_b_plugged = true
	s5_typed_text = ""
	s5_ghost_target = "ping 192.168.1.20"
	s5_ping_step1_done = false
	s5_ping_step2_done = false
	s5_ping_step3_done = false
	file_transfer_done = false
	file_transfer_progress = 0.0
	file_transfer_running = false
	is_reward_claimed = false
	_lock_s5_file_transfer_tab()
	_select_s5_network_mode("crossover_p2p")
	_switch_subtab_step5(1)

func _lock_s5_file_transfer_tab() -> void:
	s5_ping_passed = false
	if is_instance_valid(btn_subtab_transfer):
		btn_subtab_transfer.disabled = true
		btn_subtab_transfer.text = "[ TAB 2: PENGIRIMAN BERKAS (TERKUNCI - PING DAHULU) ]"
		_style_industrial_button(btn_subtab_transfer, Color(0.10, 0.12, 0.15), Color(0.20, 0.24, 0.30), Color(0.45, 0.50, 0.58))
	if is_instance_valid(btn_goto_tr):
		btn_goto_tr.disabled = true
		btn_goto_tr.text = "[ KUNCI: SELESAIKAN PING DAHULU ]"
		_style_industrial_button(btn_goto_tr, Color(0.10, 0.12, 0.15), Color(0.20, 0.24, 0.30), Color(0.45, 0.50, 0.58))
	if is_instance_valid(btn_claim_reward):
		btn_claim_reward.disabled = true

func _unlock_s5_file_transfer_tab() -> void:
	s5_ping_passed = true
	if is_instance_valid(btn_subtab_transfer):
		btn_subtab_transfer.disabled = false
		btn_subtab_transfer.text = "[ TAB 2: PENGIRIMAN BERKAS JARINGAN (SMB SHARE) ]"
		_style_industrial_button(btn_subtab_transfer, Color(0.12, 0.18, 0.24), Color(0.28, 0.55, 0.85), Color(0.85, 0.95, 1.0))
	if is_instance_valid(btn_goto_tr):
		btn_goto_tr.disabled = false
		btn_goto_tr.text = "[ LANJUT KE TRANSFER BERKAS (TAB 2) >> ]"
		_style_industrial_button(btn_goto_tr, Color(0.14, 0.24, 0.18), Color(0.30, 0.75, 0.40), Color(0.9, 1.0, 0.9))
	if is_instance_valid(lbl_ping_summary):
		lbl_ping_summary.text = "[SUKSES] Layer 3 Terverifikasi (0% Loss)! Tab 2 (Transfer Berkas) kini TERBUKA >>"
		lbl_ping_summary.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))

func _select_s5_network_mode(mode: String) -> void:
	s5_network_mode = mode
	if mode == "crossover_p2p":
		s5_selected_cable_idx = 0
	elif mode == "straight_switch":
		s5_selected_cable_idx = 1
	else:
		s5_selected_cable_idx = 2

	var active_col = Color(1.0, 0.75, 0.18)
	var idle_col = Color(0.70, 0.75, 0.85)

	if is_instance_valid(btn_s5_mode_crossover):
		btn_s5_mode_crossover.add_theme_color_override("font_color", active_col if mode == "crossover_p2p" else idle_col)
	if is_instance_valid(btn_s5_mode_straight):
		btn_s5_mode_straight.add_theme_color_override("font_color", active_col if mode == "straight_switch" else idle_col)
	if is_instance_valid(btn_s5_mode_fault):
		btn_s5_mode_fault.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4) if mode == "straight_p2p_fault" else Color(0.85, 0.65, 0.65))

	if mode == "crossover_p2p":
		ping_scenario = "pc_to_pc"
		auto_mdix_enabled = false
		if is_instance_valid(s5_switch_sprite): s5_switch_sprite.visible = false
	elif mode == "straight_switch":
		ping_scenario = "pc_to_switch"
		auto_mdix_enabled = true
		if is_instance_valid(s5_switch_sprite): s5_switch_sprite.visible = true
	elif mode == "straight_p2p_fault":
		ping_scenario = "pc_to_pc"
		auto_mdix_enabled = false
		if is_instance_valid(s5_switch_sprite): s5_switch_sprite.visible = false

	_update_s5_link_and_hardware()
	_play_sfx("click")

func _select_s5_cable(idx: int) -> void:
	if idx == 1:
		_select_s5_network_mode("straight_switch")
	elif idx == 2:
		_select_s5_network_mode("crossover_p2p")
	else:
		_select_s5_network_mode("crossover_p2p")
	s5_selected_cable_idx = idx

func _select_ping_scenario(scn: String) -> void:
	if scn == "pc_to_switch":
		_select_s5_network_mode("straight_switch")
	else:
		_select_s5_network_mode("crossover_p2p")

func _get_current_s5_cable_model() -> LANSimulator.CableModel:
	if s5_network_mode == "crossover_p2p":
		return LANSimulator.create_reference_cable("CROSSOVER")
	elif s5_network_mode == "straight_switch":
		return LANSimulator.create_reference_cable("STRAIGHT")
	else: # straight_p2p_fault
		return LANSimulator.create_reference_cable("STRAIGHT")

func _update_s5_link_and_hardware() -> void:
	var cable = _get_current_s5_cable_model()
	var link_res = LANSimulator.compute_link(cable, auto_mdix_enabled, ping_scenario)
	var is_carrier_up = (lan_cable_plugged and laptop1_power and laptop2_power and link_res["link_up"])

	var link_col = Color(0.2, 1.0, 0.4)

	# Update LED Laptop 1 & 2
	if is_instance_valid(led_laptop1_link):
		led_laptop1_link.color = link_col if is_carrier_up else Color(0.2, 0.2, 0.2)
	if is_instance_valid(led_laptop2_link):
		led_laptop2_link.color = link_col if is_carrier_up else Color(0.2, 0.2, 0.2)

	if is_instance_valid(s5_nic_info_lbl1):
		s5_nic_info_lbl1.text = "1000 Mbps Full Duplex" if is_carrier_up else "Down (No Link)"
		s5_nic_info_lbl1.add_theme_color_override("font_color", link_col if is_carrier_up else Color(0.8, 0.35, 0.35))
	if is_instance_valid(s5_nic_info_lbl2):
		s5_nic_info_lbl2.text = "1000 Mbps Full Duplex" if is_carrier_up else "Down (No Link)"
		s5_nic_info_lbl2.add_theme_color_override("font_color", link_col if is_carrier_up else Color(0.8, 0.35, 0.35))

	if is_instance_valid(lbl_lan_link_status):
		if s5_network_mode == "crossover_p2p":
			lbl_lan_link_status.text = "KABEL CROSSOVER (T568A -> T568B) : PC KE PC LANGSUNG [1000 Mbps OK]"
			lbl_lan_link_status.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		elif s5_network_mode == "straight_switch":
			lbl_lan_link_status.text = "KABEL STRAIGHT (T568B -> T568B) : VIA SWITCH JARINGAN [1000 Mbps OK]"
			lbl_lan_link_status.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		else:
			lbl_lan_link_status.text = "[LINK DOWN] BENTROK TX-TX! PC KE PC TANPA SWITCH WAJIB KABEL CROSSOVER!"
			lbl_lan_link_status.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))

	if is_instance_valid(s5_cable_canvas):
		s5_cable_canvas.queue_redraw()

func _update_lan_link_status() -> void:
	_update_s5_link_and_hardware()

func _toggle_laptop_power(laptop_id: int) -> void:
	if laptop_id == 1:
		laptop1_power = not laptop1_power
		laptop1_state = "READY" if laptop1_power else "OFF"
	else:
		laptop2_power = not laptop2_power
		laptop2_state = "READY" if laptop2_power else "OFF"
	_update_s5_link_and_hardware()
	_play_sfx("click")

func _process_laptop_booting(delta: float) -> void:
	if laptop1_state == "BOOTING":
		laptop1_boot_timer += delta
		if laptop1_boot_timer >= 1.0:
			laptop1_state = "READY"
			_update_s5_link_and_hardware()
	if laptop2_state == "BOOTING":
		laptop2_boot_timer += delta
		if laptop2_boot_timer >= 1.0:
			laptop2_state = "READY"
			_update_s5_link_and_hardware()

func _power_on_both_laptops() -> void:
	laptop1_power = true
	laptop1_state = "READY"
	laptop2_power = true
	laptop2_state = "READY"
	_update_s5_link_and_hardware()

func _toggle_plug_lan_cable() -> void:
	lan_cable_plugged = not lan_cable_plugged
	s5_conn_a_plugged = lan_cable_plugged
	s5_conn_b_plugged = lan_cable_plugged
	_update_s5_link_and_hardware()
	_play_sfx("plug_click" if lan_cable_plugged else "snip")

func _switch_subtab_step5(subtab_idx: int) -> void:
	if subtab_idx == 2 and not s5_ping_passed:
		if is_instance_valid(lbl_ping_summary):
			lbl_ping_summary.text = "[PERINGATAN] Tab 2 Terkunci! Selesaikan uji 'ping 192.168.1.20' di Tab 1 (0% Loss) terlebih dahulu!"
			lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.45, 0.2))
		_play_sfx("buzz")
		return

	active_subtab_step5 = subtab_idx
	if is_instance_valid(subtab_ping_panel):
		subtab_ping_panel.visible = (subtab_idx == 1)
	if is_instance_valid(subtab_transfer_panel):
		subtab_transfer_panel.visible = (subtab_idx == 2)

	var active_color = Color(1.0, 0.75, 0.18)
	var idle_color = Color(0.70, 0.75, 0.85)
	if is_instance_valid(btn_subtab_ping):
		btn_subtab_ping.add_theme_color_override("font_color", active_color if subtab_idx == 1 else idle_color)
	if is_instance_valid(btn_subtab_transfer):
		if not s5_ping_passed:
			btn_subtab_transfer.add_theme_color_override("font_color", Color(0.45, 0.50, 0.58))
		else:
			btn_subtab_transfer.add_theme_color_override("font_color", active_color if subtab_idx == 2 else idle_color)

	_play_sfx("click")

func _on_s5_cable_canvas_draw() -> void:
	if not s5_cable_canvas or not is_instance_valid(s5_cable_canvas):
		return
	if DisplayServer.get_name() == "headless":
		return
	var rect_s = s5_cable_canvas.size
	if rect_s.x <= 10.0 or rect_s.y <= 10.0:
		return
	var cable = _get_current_s5_cable_model()
	var link_res = LANSimulator.compute_link(cable, auto_mdix_enabled, ping_scenario)
	var cable_color = Color(0.25, 0.55, 0.95) if link_res["link_up"] else Color(0.85, 0.25, 0.25)

	if s5_network_mode == "straight_switch":
		# Dua kabel: PC1 ke Switch dan Switch ke PC2
		var p1 = Vector2(8, rect_s.y * 0.5)
		var sw_l = Vector2(rect_s.x * 0.5 - 65, rect_s.y * 0.5)
		var sw_r = Vector2(rect_s.x * 0.5 + 65, rect_s.y * 0.5)
		var p2 = Vector2(rect_s.x - 8, rect_s.y * 0.5)

		s5_cable_canvas.draw_line(p1, sw_l, cable_color, 6.0, true)
		s5_cable_canvas.draw_line(sw_r, p2, cable_color, 6.0, true)

		# Pulsa ICMP
		if s5_ping_packet_active:
			var pt = p1.lerp(sw_l, s5_ping_packet_t) if s5_ping_packet_t <= 0.5 else sw_r.lerp(p2, (s5_ping_packet_t - 0.5) * 2.0)
			s5_cable_canvas.draw_circle(pt, 6.0, Color(0.3, 1.0, 0.5))
	else:
		# Kabel lengkung langsung PC1 ke PC2
		var pA = Vector2(8, rect_s.y * 0.5)
		var pB = Vector2(rect_s.x - 8, rect_s.y * 0.5)
		var ctrl1 = Vector2(pA.x + rect_s.x * 0.25, rect_s.y * 0.85)
		var ctrl2 = Vector2(pB.x - rect_s.x * 0.25, rect_s.y * 0.85)

		var points = PackedVector2Array()
		var num_pts = 20
		for i in range(num_pts + 1):
			var t = float(i) / float(num_pts)
			var q0 = pA.lerp(ctrl1, t)
			var q1 = ctrl1.lerp(ctrl2, t)
			var q2 = ctrl2.lerp(pB, t)
			var r0 = q0.lerp(q1, t)
			var r1 = q1.lerp(q2, t)
			points.append(r0.lerp(r1, t))

		s5_cable_canvas.draw_polyline(points, cable_color, 6.0, true)

		# Pulsa ICMP
		if s5_ping_packet_active and points.size() > 0:
			var pulse_idx = clampi(int(s5_ping_packet_t * float(points.size() - 1)), 0, points.size() - 1)
			s5_cable_canvas.draw_circle(points[pulse_idx], 6.0, Color(0.3, 1.0, 0.5))

func _process_s5_animations(delta: float) -> void:
	s5_caret_timer += delta
	if s5_caret_timer >= 0.45:
		s5_caret_timer = 0.0
		s5_caret_visible = not s5_caret_visible
		if is_instance_valid(s5_caret_label):
			s5_caret_label.visible = s5_caret_visible

	if s5_ping_packet_active:
		s5_ping_packet_t += delta * 2.2
		if s5_ping_packet_t >= 1.0:
			s5_ping_packet_t = 0.0
			s5_ping_packet_active = false
		if is_instance_valid(s5_cable_canvas):
			s5_cable_canvas.queue_redraw()

func _process_s5_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	if active_subtab_step5 == 1:
		if event.keycode == KEY_BACKSPACE:
			if s5_typed_text.length() > 0:
				s5_typed_text = s5_typed_text.left(s5_typed_text.length() - 1)
				_update_s5_terminal_input()
				_play_sfx("click")
		elif event.keycode == KEY_TAB:
			_on_s5_terminal_autofill()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_on_s5_terminal_submit()
		elif event.keycode == KEY_SPACE:
			s5_typed_text += " "
			_update_s5_terminal_input()
			_play_sfx("click")
		else:
			var unicode = event.unicode
			if unicode >= 32 and unicode <= 126:
				s5_typed_text += String.chr(unicode)
				_update_s5_terminal_input()
				_play_sfx("click")

func _update_s5_terminal_input() -> void:
	if is_instance_valid(s5_input_label):
		s5_input_label.text = s5_typed_text
	if is_instance_valid(s5_caret_label):
		s5_caret_label.offset_left = 10 + (s5_typed_text.length() * 9.2)

func _on_s5_terminal_autofill() -> void:
	s5_typed_text = s5_ghost_target
	_update_s5_terminal_input()
	_play_sfx("click")

func _on_s5_terminal_submit() -> void:
	if ping_running:
		_flush_s5_ping_queue()
		return
	var cmd = s5_typed_text.strip_edges()
	if cmd.is_empty():
		cmd = s5_ghost_target
	_execute_s5_terminal_command(cmd)
	s5_typed_text = ""
	_update_s5_terminal_input()

func _execute_s5_terminal_command(raw_cmd: String) -> void:
	var cmd = raw_cmd.strip_edges()
	if not terminal_text:
		return

	terminal_text.append_text("[color=#00ff66]C:\\Users\\Teknisi> [/color]" + cmd + "\n")

	if cmd == "cls":
		terminal_text.text = "[color=#aaaaaa]Microsoft Windows [Version 10.0.19045.3803]\n(c) Microsoft Corporation. All rights reserved.\n[/color]"
		return

	if cmd == "ipconfig":
		terminal_text.append_text("""Windows IP Configuration

Ethernet adapter Ethernet0:
   Connection-specific DNS Suffix  . : localdomain
   IPv4 Address. . . . . . . . . . . : 192.168.1.10
   Subnet Mask . . . . . . . . . . . : 255.255.255.0
   Default Gateway . . . . . . . . . : 192.168.1.1\n\n""")
		return

	if cmd.begins_with("ping"):
		_run_s5_cli_ping(cmd)
		return

	terminal_text.append_text("'%s' is not recognized as an internal or external command,\noperable program or batch file.\n\n" % cmd)
	_play_sfx("click")

func _start_ping_test() -> void:
	_run_s5_cli_ping("ping 192.168.1.20")

func _process_ping_terminal(delta: float) -> void:
	if not ping_running:
		return
	s5_ping_packet_timer += delta
	if s5_ping_packet_timer >= 0.35:
		s5_ping_packet_timer = 0.0
		_step_s5_ping_queue()

func _step_s5_ping_queue() -> void:
	if s5_ping_queue.is_empty():
		ping_running = false
		if is_instance_valid(led_laptop1_act):
			led_laptop1_act.color = Color(0.2, 0.2, 0.2)
		if is_instance_valid(led_laptop2_act):
			led_laptop2_act.color = Color(0.2, 0.2, 0.2)
		return

	var item: Dictionary = s5_ping_queue.pop_front()
	if is_instance_valid(terminal_text):
		terminal_text.append_text(item.get("text", ""))

	var is_led = item.get("led", false)
	if is_led:
		s5_ping_packet_active = true
		s5_ping_packet_t = 0.0
		if is_instance_valid(led_laptop1_act):
			led_laptop1_act.color = Color(0.3, 1.0, 0.4)
		if is_instance_valid(led_laptop2_act):
			led_laptop2_act.color = Color(0.3, 1.0, 0.4)
	else:
		if is_instance_valid(led_laptop1_act):
			led_laptop1_act.color = Color(0.2, 0.2, 0.2)
		if is_instance_valid(led_laptop2_act):
			led_laptop2_act.color = Color(0.2, 0.2, 0.2)

	var sfx = item.get("sfx", "")
	if sfx != "":
		_play_sfx(sfx)

	var cb = item.get("on_finish", null)
	if cb != null and cb is Callable and cb.is_valid():
		cb.call()

	if s5_ping_queue.is_empty():
		ping_running = false

func _flush_s5_ping_queue() -> void:
	while not s5_ping_queue.is_empty():
		var item: Dictionary = s5_ping_queue.pop_front()
		if is_instance_valid(terminal_text):
			terminal_text.append_text(item.get("text", ""))
		var cb = item.get("on_finish", null)
		if cb != null and cb is Callable and cb.is_valid():
			cb.call()
	ping_running = false
	if is_instance_valid(led_laptop1_act):
		led_laptop1_act.color = Color(0.2, 0.2, 0.2)
	if is_instance_valid(led_laptop2_act):
		led_laptop2_act.color = Color(0.2, 0.2, 0.2)

func _update_s5_input_hint() -> void:
	if not s5_ping_step1_done:
		s5_ghost_target = "ping 127.0.0.1"
	elif not s5_ping_step2_done:
		s5_ghost_target = "ping 192.168.1.10"
	else:
		s5_ghost_target = "ping 192.168.1.20"
	if is_instance_valid(s5_ghost_label):
		s5_ghost_label.text = s5_ghost_target

func _on_s5_ping_step1_finish() -> void:
	s5_ping_step1_done = true
	_update_s5_input_hint()

func _on_s5_ping_step2_finish() -> void:
	s5_ping_step2_done = true
	_update_s5_input_hint()

func _on_s5_ping_firewall_finish() -> void:
	if is_instance_valid(lbl_ping_summary):
		lbl_ping_summary.text = "VERIFIKASI GAGAL: 100% Packet Loss (Firewall / Timeout)."
		lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	_lock_s5_file_transfer_tab()

func _on_s5_ping_link_fail_finish(reason: String) -> void:
	if is_instance_valid(lbl_ping_summary):
		lbl_ping_summary.text = "VERIFIKASI GAGAL: 100% Packet Loss. %s" % reason
		lbl_ping_summary.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	_lock_s5_file_transfer_tab()

func _on_s5_ping_step3_finish() -> void:
	s5_ping_step3_done = true
	_unlock_s5_file_transfer_tab()
	_evaluate_ping_completion()
	_update_s5_input_hint()

func _run_s5_cli_ping(cmd: String) -> void:
	var parts = cmd.split(" ", false)
	var target_ip = parts[1] if parts.size() > 1 else "192.168.1.20"

	terminal_text.append_text("\nPinging %s with 32 bytes of data:\n" % target_ip)
	s5_ping_queue.clear()
	s5_ping_packet_timer = 0.0
	ping_running = true

	var cable = _get_current_s5_cable_model()
	var link_res = LANSimulator.compute_link(cable, auto_mdix_enabled, ping_scenario)

	if target_ip == "127.0.0.1":
		for i in range(4):
			s5_ping_queue.append({
				"text": "Reply from 127.0.0.1: bytes=32 time<1ms TTL=128\n",
				"sfx": "ping_reply",
				"led": true
			})
		s5_ping_queue.append({
			"text": "\nPing statistics for 127.0.0.1:\n    Packets: Sent = 4, Received = 4, Lost = 0 (0%% loss),\n[OK] TCP/IP Stack Localhost berfungsi normal!\n\n",
			"sfx": "ping_reply",
			"led": false,
			"on_finish": Callable(self, "_on_s5_ping_step1_finish")
		})
	elif target_ip == "192.168.1.10":
		for i in range(4):
			s5_ping_queue.append({
				"text": "Reply from 192.168.1.10: bytes=32 time<1ms TTL=128\n",
				"sfx": "ping_reply",
				"led": true
			})
		s5_ping_queue.append({
			"text": "\nPing statistics for 192.168.1.10:\n    Packets: Sent = 4, Received = 4, Lost = 0 (0%% loss),\n[OK] Driver NIC Laptop 01 aktif dan siap mengirim paket!\n\n",
			"sfx": "ping_reply",
			"led": false,
			"on_finish": Callable(self, "_on_s5_ping_step2_finish")
		})
	elif s5_firewall_lp2:
		for i in range(4):
			s5_ping_queue.append({
				"text": "Request timed out.\n",
				"sfx": "test_fail",
				"led": false
			})
		s5_ping_queue.append({
			"text": "\nPing statistics for %s:\n    Packets: Sent = 4, Received = 0, Lost = 4 (100%% loss),\n[FAIL] Request timed out.\n\n" % target_ip,
			"sfx": "test_fail",
			"led": false,
			"on_finish": Callable(self, "_on_s5_ping_firewall_finish")
		})
	elif not link_res["link_up"] or s5_network_mode == "straight_p2p_fault":
		var fail_reason = link_res.get("reason", "Bentrok TX-TX! Butuh Kabel Crossover!")
		for i in range(4):
			s5_ping_queue.append({
				"text": "Destination host unreachable.\n",
				"sfx": "test_fail",
				"led": false
			})
		s5_ping_queue.append({
			"text": "\nPing statistics for %s:\n    Packets: Sent = 4, Received = 0, Lost = 4 (100%% loss),\n[FAIL] Link Layer Gagal: %s\n\n" % [target_ip, fail_reason],
			"sfx": "test_fail",
			"led": false,
			"on_finish": Callable(self, "_on_s5_ping_link_fail_finish").bind(fail_reason)
		})
	else:
		for i in range(4):
			s5_ping_queue.append({
				"text": "Reply from %s: bytes=32 time<1ms TTL=128\n" % target_ip,
				"sfx": "ping_reply",
				"led": true
			})
		s5_ping_queue.append({
			"text": "\nPing statistics for %s:\n    Packets: Sent = 4, Received = 4, Lost = 0 (0%% loss),\nApproximate round trip times in milli-seconds:\n    Minimum = 0ms, Maximum = 1ms, Average = 0ms\n[OK] KONEKTIVITAS FISIK & LOGIKAL BERHASIL SEMPURNA!\n\n" % target_ip,
			"sfx": "ping_reply",
			"led": false,
			"on_finish": Callable(self, "_on_s5_ping_step3_finish")
		})

	if DisplayServer.get_name() == "headless":
		_flush_s5_ping_queue()

func _evaluate_ping_completion() -> void:
	if is_instance_valid(btn_claim_reward):
		btn_claim_reward.disabled = false
		btn_claim_reward.text = "[ KLAIM REWARD PRAKTIKUM: +1 TIKET / +100 EXP ]"

func _select_s5_transfer_file(idx: int) -> void:
	s5_transfer_file_idx = idx
	var f = s5_transfer_files[idx]
	if is_instance_valid(lbl_transfer_file_name):
		lbl_transfer_file_name.text = "Berkas Aktif: %s (Ukuran: %.1f MB)" % [f["name"], f["size_mb"]]
	file_transfer_size_mb = f["size_mb"]
	_play_sfx("click")

func _start_s5_file_transfer() -> void:
	if file_transfer_running:
		return

	var cable = _get_current_s5_cable_model()
	var link_res = LANSimulator.compute_link(cable, auto_mdix_enabled, ping_scenario)

	if not (lan_cable_plugged and laptop1_power and laptop2_power and link_res["link_up"]):
		lbl_transfer_stats.text = "[ERROR] Kanal fisik down! Kabel tidak cocok atau belum tersambung."
		lbl_transfer_stats.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_play_sfx("test_fail")
		return

	file_transfer_running = true
	file_transfer_progress = 0.0
	file_transfer_done = false
	btn_run_file_transfer.disabled = true
	if is_instance_valid(btn_claim_reward):
		btn_claim_reward.visible = false
	if is_instance_valid(s5_flying_file_badge):
		s5_flying_file_badge.visible = true
		s5_flying_file_badge.modulate = Color.WHITE
	if is_instance_valid(s5_flying_file_lbl):
		var f_name = s5_transfer_files[s5_transfer_file_idx]["name"]
		s5_flying_file_lbl.text = "[BERKAS] %s" % f_name
	lbl_transfer_checksum.text = "SHA-256: [MENGHITUNG STREAM...]"
	_play_sfx("click")

func _start_file_transfer() -> void:
	_start_s5_file_transfer()

func _process_file_transfer(delta: float) -> void:
	if not file_transfer_running:
		return

	file_transfer_progress += delta * 28.0

	if is_instance_valid(s5_flying_file_badge) and is_instance_valid(s5_mid_visual_box):
		s5_flying_file_badge.visible = true
		var t = clampf(file_transfer_progress / 100.0, 0.0, 1.0)
		var max_x = maxf(10.0, s5_mid_visual_box.size.x - s5_flying_file_badge.size.x - 10.0)
		s5_flying_file_badge.position.x = lerpf(8.0, max_x, t)
		s5_flying_file_badge.position.y = maxf(4.0, (s5_mid_visual_box.size.y - s5_flying_file_badge.size.y) * 0.5)

	if file_transfer_progress >= 100.0:
		file_transfer_progress = 100.0
		file_transfer_running = false
		file_transfer_done = true
		btn_run_file_transfer.disabled = false
		progress_bar_transfer.value = 100.0
		lbl_transfer_stats.text = "[OK] PENGIRIMAN BERKAS 100% SUKSES! Data diterima utuh oleh Field Client."
		lbl_transfer_stats.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		lbl_transfer_checksum.text = "SHA-256: [VALID MATCH: a8f4c2e19b7d8c03]"
		lbl_transfer_checksum.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		if is_instance_valid(led_laptop1_act):
			led_laptop1_act.color = Color(0.2, 0.2, 0.2)
		if is_instance_valid(led_laptop2_act):
			led_laptop2_act.color = Color(0.2, 0.2, 0.2)
		if is_instance_valid(s5_flying_file_badge):
			s5_flying_file_badge.visible = true
			s5_flying_file_badge.modulate = Color(0.3, 1.0, 0.4)
		if is_instance_valid(s5_flying_file_lbl):
			s5_flying_file_lbl.text = "[OK] BERKAS DITERIMA PC 02"
		if is_instance_valid(btn_claim_reward):
			btn_claim_reward.visible = true
			btn_claim_reward.disabled = false
			btn_claim_reward.text = "[ SELURUH TAHAP SELESAI - LIHAT KREDIT TAMAT >> ]"
		_play_sfx("test_pass")
	else:
		progress_bar_transfer.value = file_transfer_progress
		var transferred_mb = (file_transfer_progress / 100.0) * file_transfer_size_mb
		lbl_transfer_stats.text = "Mengirim: %.1f / %.1f MB (%.0f%%) | Rate: 112.5 MB/s" % [transferred_mb, file_transfer_size_mb, file_transfer_progress]
		var blink = int(file_transfer_progress * 5) % 2 == 0
		if is_instance_valid(led_laptop1_act):
			led_laptop1_act.color = Color(1.0, 0.75, 0.2) if blink else Color(0.2, 0.2, 0.2)
		if is_instance_valid(led_laptop2_act):
			led_laptop2_act.color = Color(1.0, 0.75, 0.2) if blink else Color(0.2, 0.2, 0.2)

func _calculate_s5_score() -> Dictionary:
	var cable = _get_current_s5_cable_model()
	var link_res = LANSimulator.compute_link(cable, auto_mdix_enabled, ping_scenario)
	return {
		"score": 100 if (s5_ping_step3_done or file_transfer_done) else 75,
		"grade": "A+ (Sempurna)",
		"stars": 3,
		"c_type": link_res.get("cable_type", "CROSSOVER"),
		"is_ping_ok": s5_ping_step3_done,
		"is_transfer_ok": file_transfer_done,
		"link_res": link_res
	}

func _reset_step5_state() -> void:
	_init_s5_state()
	s5_ping_queue.clear()
	ping_running = false
	if is_instance_valid(s5_flying_file_badge):
		s5_flying_file_badge.visible = false
	if is_instance_valid(btn_claim_reward):
		btn_claim_reward.visible = false
		btn_claim_reward.disabled = true
	_play_sfx("click")


# ==============================================================================
# BANTUAN STYLE INDUSTRIAL & HELPER METHODS
# ==============================================================================
func _style_industrial_button(btn: Button, bg_col: Color, border_col: Color, txt_col: Color) -> void:
	btn.focus_mode = Control.FOCUS_NONE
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
		norm.content_margin_top = 2.0
		norm.content_margin_bottom = 2.0
		norm.content_margin_left = 12.0
		norm.content_margin_right = 14.0
		
		var hov = StyleBoxTexture.new()
		hov.texture = tex_h
		hov.texture_margin_left = 18.0
		hov.texture_margin_top = 8.0
		hov.texture_margin_right = 24.0
		hov.texture_margin_bottom = 8.0
		hov.content_margin_top = 2.0
		hov.content_margin_bottom = 2.0
		hov.content_margin_left = 12.0
		hov.content_margin_right = 14.0
		
		var pressed = StyleBoxTexture.new()
		pressed.texture = tex_p
		pressed.texture_margin_left = 18.0
		pressed.texture_margin_top = 8.0
		pressed.texture_margin_right = 24.0
		pressed.texture_margin_bottom = 8.0
		pressed.content_margin_top = 2.0
		pressed.content_margin_bottom = 2.0
		pressed.content_margin_left = 12.0
		pressed.content_margin_right = 14.0
		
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
	elif step_idx == 3:
		_populate_step3_pinout_preview()
		_refresh_step3_telemetry()
	elif step_idx == 4:
		_init_s4_cables_library()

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
			b.text = "[LOCK] " + str(idx) + ". TERKUNCI"
			_style_industrial_button(b, Color(0.10, 0.10, 0.12), Color(0.18, 0.18, 0.22), Color(0.45, 0.45, 0.50))
		else:
			b.text = STEP_NAMES[idx - 1] if idx - 1 < STEP_NAMES.size() else b.text
			if b.text.begins_with("[LOCK]"):
				b.text = STEP_NAMES[idx - 1]

func _unlock_stage(stage: int) -> bool:
	if stage >= highest_unlocked_stage:
		highest_unlocked_stage = min(stage + 1, STEP_NAMES.size())
		var gs = _get_game_state()
		if gs and "unlocked_stage" in gs:
			gs.unlocked_stage = max(gs.unlocked_stage, highest_unlocked_stage)
		_refresh_nav_locks()
		return true
	return false

func _complete_stage(stage: int) -> void:
	# GameState yang memberi tiket (di complete_active_quest). Workbench cuma cermin.
	var gs = _get_game_state()
	if gs and is_instance_valid(gs):
		tickets = int(gs.tickets)
	if stage >= highest_unlocked_stage:
		_unlock_stage(stage)
		_refresh_ticket_hud()

func _advance_stage(next_idx: int) -> void:
	if _is_advancing_stage:
		return
	_is_advancing_stage = true
	var finished_stage := current_step
	var gs = _get_game_state()
	var quest_title := "Tahap %d" % finished_stage
	var is_quest_finished: bool = false
	if gs and not gs.active_quest.is_empty():
		var q_stage = int(gs.active_quest.get("stage", -1))
		if q_stage == finished_stage:
			quest_title = String(gs.active_quest.get("title", quest_title))
			gs.complete_active_quest()   # GameState: +1 tiket, unlocked_stage, objectives
			is_quest_finished = true
	_complete_stage(finished_stage)  # workbench: sinkron tiket + unlock nav stage

	# One-shot victory overlay: hanya tampil sekali, tidak looping
	if is_quest_finished and not _victory_overlay_triggered:
		_victory_overlay_triggered = true
		_show_quest_complete(finished_stage, quest_title)
		_is_advancing_stage = false
		return

	_switch_step(next_idx, true)
	_is_advancing_stage = false

func _show_quest_complete(stage: int, title: String) -> void:
	if not is_inside_tree():
		return
	var ov = load("res://src/ui/quest_complete_overlay.gd")
	if ov:
		var inst = ov.show_for(self, stage, title)
		if inst and is_instance_valid(inst):
			if not inst.overlay_closed.is_connected(_on_quest_complete_overlay_closed):
				inst.overlay_closed.connect(_on_quest_complete_overlay_closed)

func _on_quest_complete_overlay_closed() -> void:
	if current_step == 5:
		var sm = get_node_or_null("/root/SceneManager")
		if sm and sm.has_method("change_scene"):
			sm.change_scene("res://src/scenes/end_game/credits_victory_scene.tscn", "Semua Praktikum Selesai! Menampilkan Kredit Tim Pengembang...")
		else:
			get_tree().change_scene_to_file("res://src/scenes/end_game/credits_victory_scene.tscn")
		return

	# Keluar dari workbench kembali ke kamar tidur kosan untuk istirahat & ganti hari
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("change_scene"):
		sm.change_scene("res://src/scenes/gameplay/overworld_room/kosan_room.tscn", "Selesai Praktikum - Pulang ke Kamar Tidur Kosan...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/overworld_room/kosan_room.tscn")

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
	ghost.top_level = true
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghost.size = Vector2(180, 70)
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.modulate = Color(1, 1, 1, 0.85)
	var tex = load("res://assets/sprites/workbench/stage1/" + WIRE_SPRITE[keys])
	if tex:
		ghost.texture = tex
	var mpos: Vector2 = get_viewport().get_mouse_position()
	ghost.global_position = mpos - ghost.size * 0.5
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
		if current_step == 5:
			_process_s5_key_input(event)
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_SPACE:
			if current_step == 3 and step3_substep == 1 and not s3_cut_performed:
				_on_step3_cut_timing_pressed()
		elif event.keycode in [KEY_1, KEY_KP_1]:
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
		elif event.keycode == KEY_R and current_step == 4:
			_rotate_conn_orientation("A")
			_rotate_conn_orientation("B")
		elif event.keycode == KEY_ENTER and current_step == 4:
			if not s4_conn_a_plugged:
				_toggle_conn_a_plug()
			elif not s4_conn_b_plugged:
				_toggle_conn_b_plug()
		elif event.keycode == KEY_ESCAPE and current_step == 4:
			if s4_conn_b_plugged:
				_toggle_conn_b_plug()
			elif s4_conn_a_plugged:
				_toggle_conn_a_plug()

	if event is InputEventMouseButton and not event.pressed:
		s3_wire_align_dragging = false
		s3_insert_dragging = false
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
	if selected_palette_wire != "":
		set_pin_slot(slot_idx, selected_palette_wire)
		selected_palette_wire = ""
	else:
		var target_slots = slots_a if current_side == "A" else slots_b
		if slot_idx >= 0 and slot_idx < target_slots.size() and target_slots[slot_idx] != "":
			target_slots[slot_idx] = ""
			current_slots[slot_idx] = ""
			_refresh_wire_slots()
			_update_pinout_analysis()
			_play_sfx("wire_snap")
			if lbl_pin_guide:
				lbl_pin_guide.text = "PIN %d dikosongkan. Kawat kembali ke baki." % (slot_idx + 1)
				lbl_pin_guide.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))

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

func _toggle_plug_master() -> void:
	_toggle_conn_a_plug()

func _toggle_plug_remote() -> void:
	_toggle_conn_b_plug()

func _toggle_plug_tester() -> void:
	if not s4_conn_a_plugged or not s4_conn_b_plugged:
		s4_conn_a_plugged = true
		s4_conn_b_plugged = true
	else:
		s4_conn_a_plugged = false
		s4_conn_b_plugged = false
	_refresh_s4_plug_status_ui()

func _start_tester_cycle() -> void:
	if s4_cables.is_empty():
		_init_s4_cables_library()
	elif s4_selected_cable_idx == 0:
		s4_cables[0] = LANSimulator.create_cable_from_stage3(
			slots_a, slots_b, crimp_results.get("A", {}), crimp_results.get("B", {}),
			is_crimped_a, is_crimped_b
		)
		s4_active_cable = s4_cables[0]
	_set_tester_power_switch("ON")

func _finish_tester_cycle() -> void:
	tester_running = false
	s4_power_mode = "OFF"
	_blink_tester_sprites(0, 0)
	s4_rotations_count = maxi(s4_rotations_count, 2)
	s4_player_cable_type = target_cable_type
	s4_player_diagnosis = "SEMPURNA"
	if btn_start_tester and is_instance_valid(btn_start_tester):
		btn_start_tester.text = "[ POWER : SELESAI (2x PUTARAN) ]"
		_style_industrial_button(btn_start_tester, Color(0.12, 0.22, 0.32), Color(0.35, 0.75, 1.0), Color(0.85, 0.95, 1.0))
	if s4_active_stream_lbl and is_instance_valid(s4_active_stream_lbl):
		s4_active_stream_lbl.text = "[ PENGUJIAN 2x PUTARAN SELESAI - DATA SIGNAL TERCATAT ]"
		s4_active_stream_lbl.add_theme_color_override("font_color", Color(0.35, 0.90, 1.0))
	if s4_active_status_lbl and is_instance_valid(s4_active_status_lbl):
		s4_active_status_lbl.text = "Status: Pengujian siklus 8-pin selesai (2x putaran penuh). Periksa hasil QC di bawah."
		s4_active_status_lbl.add_theme_color_override("font_color", Color(0.35, 0.90, 1.0))
	if s4_cable_canvas and is_instance_valid(s4_cable_canvas):
		s4_cable_canvas.queue_redraw()
	_verify_player_qc_decision()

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
	crimp_results[current_side] = {
		"wire_length_mm": 13.0,
		"length_ok": true,
		"pinout_ok": true,
		"insert_depth": 1.0,
		"insert_ok": true,
		"jacket_locked": true,
		"ratchet_locked": false,
		"clip_cracked": false,
		"crimp_quality": 100.0,
		"status_text": "Belum Diproses"
	}
	var target_slots = slots_a if current_side == "A" else slots_b
	for i in range(8):
		target_slots[i] = ""
		current_slots[i] = ""
	_refresh_wire_slots()
	_update_pinout_analysis()
	_reset_step1_state()
	_update_crimp_ui()
	_refresh_step3_telemetry()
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

# ==============================================================================
# LOGIKA MEKANIK PRAKTIKUM TAHAP 3 (SUB-LANGKAH & CRIMPING RATCHET)
# ==============================================================================
func _switch_step3_side(side: String) -> void:
	step3_active_side = side
	if step3_btn_side_a and step3_btn_side_b:
		if side == "A":
			_style_industrial_button(step3_btn_side_a, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
			_style_industrial_button(step3_btn_side_b, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
		else:
			_style_industrial_button(step3_btn_side_b, Color(0.16, 0.22, 0.30), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
			_style_industrial_button(step3_btn_side_a, Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
		step3_btn_side_a.add_theme_font_size_override("font_size", 14)
		step3_btn_side_b.add_theme_font_size_override("font_size", 14)

	var res: Dictionary = crimp_results[side]
	var is_this_crimped: bool = is_crimped_a if side == "A" else is_crimped_b

	s3_cur_cut_mm = res.get("wire_length_mm", 13.0)
	s3_cut_performed = res.get("cut_performed", false)
	s3_insert_wire_x = res.get("insert_wire_x", 50.0)
	s3_insert_locked = res.get("insert_locked", false) or is_this_crimped

	_update_step3_blade_visual(s3_cur_cut_mm)
	if s3_btn_cut_timing:
		s3_btn_cut_timing.disabled = s3_cut_performed or is_this_crimped
	if s3_btn_cut_retry:
		s3_btn_cut_retry.visible = s3_cut_performed and not is_this_crimped

	_update_step3_insert_visual()

	if is_this_crimped:
		_apply_crimp_visuals(100.0)
	else:
		_apply_crimp_visuals(0.0)

	_populate_step3_pinout_preview()
	_update_crimp_ui()
	_refresh_step3_telemetry()
	_play_sfx("ui_click")

func _switch_step3_substep(substep: int) -> void:
	step3_substep = clampi(substep, 1, 4)
	for i in range(step3_view_panels.size()):
		if is_instance_valid(step3_view_panels[i]):
			step3_view_panels[i].visible = (i == step3_substep - 1)

	for i in range(step3_subtabs.size()):
		if is_instance_valid(step3_subtabs[i]):
			if i == step3_substep - 1:
				_style_industrial_button(step3_subtabs[i], Color(0.18, 0.24, 0.32), Color(0.3, 0.85, 1.0), Color(0.85, 0.95, 1.0))
			else:
				_style_industrial_button(step3_subtabs[i], Color(0.12, 0.15, 0.20), Color(0.24, 0.28, 0.38), Color(0.70, 0.75, 0.85))
			step3_subtabs[i].add_theme_font_size_override("font_size", 14)

	if step3_substep == 2:
		_populate_step3_pinout_preview()

	_refresh_step3_telemetry()
	_play_sfx("ui_hover")

func _process_step3_blade_oscillation(delta: float) -> void:
	if s3_cut_performed:
		return
	s3_cut_osc_time += delta
	# 1.2s total round trip (0.6s from 8mm to 20mm, 0.6s return)
	var t = pingpong(s3_cut_osc_time, 0.6) / 0.6
	s3_cur_cut_mm = 8.0 + t * 12.0
	_update_step3_blade_visual(s3_cur_cut_mm)

func _update_step3_blade_visual(val: float) -> void:
	var x_pos = 14.0 + val * 23.0
	if s3_ruler_cut_line:
		s3_ruler_cut_line.position.x = x_pos
	if s3_ruler_blade_marker:
		s3_ruler_blade_marker.position.x = x_pos - 80.0
		s3_ruler_blade_marker.text = "▼ PISAU: %.1f mm ▼" % val
	if s3_ruler_bottom_marker:
		s3_ruler_bottom_marker.position.x = x_pos - 50.0
		s3_ruler_bottom_marker.text = "▲ %.1f mm ▲" % val
	if s3_lbl_length_readout:
		if val >= 12.0 and val <= 14.0:
			s3_lbl_length_readout.text = "Posisi: %.1f mm [ZONA IDEAL 12-14 mm]" % val
			s3_lbl_length_readout.add_theme_color_override("font_color", Color(0.25, 0.95, 0.40))
		else:
			s3_lbl_length_readout.text = "Posisi: %.1f mm [DI LUAR TOLERANSI]" % val
			s3_lbl_length_readout.add_theme_color_override("font_color", Color(1.0, 0.75, 0.20))

func _on_step3_cut_timing_pressed() -> void:
	if s3_cut_performed:
		return
	s3_cut_performed = true
	var val = s3_cur_cut_mm
	crimp_results[step3_active_side]["wire_length_mm"] = val
	crimp_results[step3_active_side]["cut_performed"] = true
	var is_ideal = (val >= 12.0 and val <= 14.0)
	crimp_results[step3_active_side]["length_ok"] = is_ideal
	crimp_results[step3_active_side]["jacket_locked"] = (val <= 14.0)
	crimp_results[step3_active_side]["insert_ok"] = (val >= 11.5)

	_play_sfx("snip")
	if s3_ruler_blade_marker:
		var tw = create_tween()
		tw.tween_property(s3_ruler_blade_marker, "scale", Vector2(1.25, 1.25), 0.08)
		tw.tween_property(s3_ruler_blade_marker, "scale", Vector2.ONE, 0.08)

	if s3_lbl_length_readout:
		if is_ideal:
			s3_lbl_length_readout.text = "[OK] TERPOTONG %.1f mm [IDEAL 12-14 mm]" % val
			s3_lbl_length_readout.add_theme_color_override("font_color", Color(0.25, 0.95, 0.40))
		elif val < 12.0:
			s3_lbl_length_readout.text = "[PERINGATAN] TERLALU PENDEK (%.1f mm)!" % val
			s3_lbl_length_readout.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
		else:
			s3_lbl_length_readout.text = "[PERINGATAN] TERLALU PANJANG (%.1f mm)!" % val
			s3_lbl_length_readout.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))

	if s3_btn_cut_timing:
		s3_btn_cut_timing.disabled = true
	if s3_btn_cut_retry:
		s3_btn_cut_retry.visible = true

	_refresh_step3_telemetry()

func _on_step3_cut_retry_pressed() -> void:
	s3_cut_performed = false
	crimp_results[step3_active_side]["cut_performed"] = false
	if s3_btn_cut_timing:
		s3_btn_cut_timing.disabled = false
	if s3_btn_cut_retry:
		s3_btn_cut_retry.visible = false
	_play_sfx("ui_click")
	_refresh_step3_telemetry()

func _on_target_cable_type_toggled() -> void:
	if target_cable_type == "STRAIGHT":
		target_cable_type = "CROSSOVER"
	else:
		target_cable_type = "STRAIGHT"
	_update_target_cable_type_ui()
	_play_sfx("ui_click")
	if current_step == 3:
		crimp_results["A"]["scrambled"] = false
		crimp_results["B"]["scrambled"] = false
		_populate_step3_pinout_preview()
		_refresh_step3_telemetry()
	elif current_step == 4:
		if lbl_tester_result:
			lbl_tester_result.text = "Target kabel diubah menjadi %s. Jalankan sweep test untuk validasi." % target_cable_type

func _update_target_cable_type_ui() -> void:
	if btn_target_cable_type == null or not is_instance_valid(btn_target_cable_type):
		return
	if target_cable_type == "CROSSOVER":
		btn_target_cable_type.text = "[ TARGET: KABEL CROSSOVER (SILANG) ]"
		_style_industrial_button(btn_target_cable_type, Color(0.12, 0.22, 0.28), Color(0.3, 0.85, 1.0), Color(0.85, 0.98, 1.0))
	else:
		btn_target_cable_type.text = "[ TARGET: KABEL STRAIGHT (LURUS) ]"
		_style_industrial_button(btn_target_cable_type, Color(0.14, 0.22, 0.16), Color(0.3, 0.85, 0.4), Color(0.85, 1.0, 0.85))

func _get_expected_target_pinout(side: String) -> Array:
	if target_cable_type == "CROSSOVER":
		return T568A_PINOUT if side == "A" else T568B_PINOUT
	return T568B_PINOUT

func _populate_step3_pinout_preview() -> void:
	if s3_pinout_preview_box == null or not is_instance_valid(s3_pinout_preview_box):
		return
	for c in s3_pinout_preview_box.get_children():
		c.queue_free()

	s3_pin_slot_panels.clear()
	s3_pin_color_bars.clear()
	s3_pin_name_labels.clear()
	s3_pin_status_labels.clear()
	s3_selected_pin_idx = -1
	s3_dragged_pin_idx = -1

	var target_std_slots = _get_expected_target_pinout(step3_active_side)
	var current_wire_slots = slots_a if step3_active_side == "A" else slots_b

	# Safety fallback: jika slots kosong
	var has_wire = false
	for s in current_wire_slots:
		if s != "":
			has_wire = true
			break
	if not has_wire:
		for i in range(8):
			current_wire_slots[i] = target_std_slots[i]

	# Scramble wires if not yet verified and not already scrambled
	var side_scrambled = crimp_results[step3_active_side].get("scrambled", false)
	var side_pinout_ok = crimp_results[step3_active_side].get("pinout_ok", false)
	if not side_scrambled:
		crimp_results[step3_active_side]["scrambled"] = true
		if not side_pinout_ok:
			var derangement = [3, 0, 5, 2, 7, 4, 1, 6]
			var pool = target_std_slots.duplicate()
			for i in range(8):
				current_wire_slots[i] = pool[derangement[i]]

	for i in range(8):
		var slot_idx = i
		var w_key = current_wire_slots[i] if i < current_wire_slots.size() else ""
		var w_name = WIRE_INFO[w_key]["name"] if WIRE_INFO.has(w_key) else "--"
		var w_col = WIRE_INFO[w_key]["color"] if WIRE_INFO.has(w_key) else Color(0.3, 0.35, 0.42)
		var expected_key = target_std_slots[i] if i < target_std_slots.size() else ""
		var expected_name = WIRE_INFO[expected_key]["name"] if WIRE_INFO.has(expected_key) else "--"
		var is_match = (w_key == expected_key)

		var pin_panel = Panel.new()
		pin_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pin_panel.custom_minimum_size = Vector2(0, 168)
		var p_style = StyleBoxFlat.new()
		p_style.bg_color = Color(0.07, 0.09, 0.13)
		if is_match:
			p_style.border_color = Color(0.25, 0.85, 0.40)
			p_style.border_width_left = 2
			p_style.border_width_right = 2
			p_style.border_width_top = 2
			p_style.border_width_bottom = 2
		else:
			p_style.border_color = Color(0.85, 0.55, 0.18)
			p_style.border_width_left = 1
			p_style.border_width_right = 1
			p_style.border_width_top = 1
			p_style.border_width_bottom = 1
		p_style.set_corner_radius_all(5)
		pin_panel.add_theme_stylebox_override("panel", p_style)
		pin_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		pin_panel.gui_input.connect(func(ev: InputEvent): _on_step3_pin_slot_gui_input(slot_idx, ev))
		s3_pinout_preview_box.add_child(pin_panel)
		s3_pin_slot_panels.append(pin_panel)

		var pc_vbox = VBoxContainer.new()
		pc_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		pc_vbox.offset_left = 4
		pc_vbox.offset_top = 4
		pc_vbox.offset_right = -4
		pc_vbox.offset_bottom = -4
		pc_vbox.add_theme_constant_override("separation", 2)
		pc_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		pc_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pin_panel.add_child(pc_vbox)

		var pin_num_lbl = Label.new()
		pin_num_lbl.text = "Pin %d" % (i + 1)
		pin_num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pin_num_lbl.add_theme_font_size_override("font_size", 11)
		pin_num_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
		pin_num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc_vbox.add_child(pin_num_lbl)

		var exp_lbl = Label.new()
		var exp_short = expected_name.replace("Putih-", "P-")
		exp_lbl.text = "[%s]" % exp_short
		exp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		exp_lbl.add_theme_font_size_override("font_size", 9)
		exp_lbl.add_theme_color_override("font_color", Color(0.60, 0.75, 0.90))
		exp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc_vbox.add_child(exp_lbl)

		var color_bar = ColorRect.new()
		color_bar.custom_minimum_size = Vector2(0, 48)
		color_bar.color = w_col
		color_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		color_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc_vbox.add_child(color_bar)
		s3_pin_color_bars.append(color_bar)

		var pin_name_lbl = Label.new()
		var name_short = w_name.replace("Putih-", "P-")
		pin_name_lbl.text = name_short
		pin_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pin_name_lbl.add_theme_font_size_override("font_size", 10)
		pin_name_lbl.add_theme_color_override("font_color", Color(0.88, 0.92, 0.98))
		pin_name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc_vbox.add_child(pin_name_lbl)
		s3_pin_name_labels.append(pin_name_lbl)

		var stat_lbl = Label.new()
		stat_lbl.text = "[OK] COCOK" if is_match else "[X] TERTUKAR"
		stat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stat_lbl.add_theme_font_size_override("font_size", 10)
		stat_lbl.add_theme_color_override("font_color", Color(0.25, 0.95, 0.40) if is_match else Color(1.0, 0.50, 0.30))
		stat_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc_vbox.add_child(stat_lbl)
		s3_pin_status_labels.append(stat_lbl)

	_evaluate_step3_pinout()

func _on_step3_pin_slot_gui_input(slot_idx: int, event: InputEvent) -> void:
	var this_crimped = is_crimped_a if step3_active_side == "A" else is_crimped_b
	if this_crimped:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if s3_selected_pin_idx == -1:
				s3_selected_pin_idx = slot_idx
				_highlight_selected_pin_slot()
				_play_sfx("ui_click")
			elif s3_selected_pin_idx == slot_idx:
				s3_selected_pin_idx = -1
				_highlight_selected_pin_slot()
			else:
				_swap_step3_pins(s3_selected_pin_idx, slot_idx)
				s3_selected_pin_idx = -1
				_highlight_selected_pin_slot()

func _highlight_selected_pin_slot() -> void:
	var target_std_slots = _get_expected_target_pinout(step3_active_side)
	for i in range(s3_pin_slot_panels.size()):
		if not is_instance_valid(s3_pin_slot_panels[i]):
			continue
		var style: StyleBoxFlat = s3_pin_slot_panels[i].get_theme_stylebox("panel")
		if style:
			if i == s3_selected_pin_idx:
				style.border_color = Color(0.3, 0.85, 1.0)
				style.border_width_left = 3
				style.border_width_right = 3
				style.border_width_top = 3
				style.border_width_bottom = 3
			else:
				var slots = slots_a if step3_active_side == "A" else slots_b
				var is_match = (i < slots.size() and i < target_std_slots.size() and slots[i] == target_std_slots[i])
				style.border_color = Color(0.25, 0.85, 0.40) if is_match else Color(0.85, 0.55, 0.18)
				style.border_width_left = 2 if is_match else 1
				style.border_width_right = 2 if is_match else 1
				style.border_width_top = 2 if is_match else 1
				style.border_width_bottom = 2 if is_match else 1

func _swap_step3_pins(idx1: int, idx2: int) -> void:
	var slots = slots_a if step3_active_side == "A" else slots_b
	var temp = slots[idx1]
	slots[idx1] = slots[idx2]
	slots[idx2] = temp
	_play_sfx("straighten")
	_populate_step3_pinout_preview()
	_refresh_wire_slots()
	_update_pinout_analysis()

func _evaluate_step3_pinout() -> void:
	var slots = slots_a if step3_active_side == "A" else slots_b
	var target_std_slots = _get_expected_target_pinout(step3_active_side)
	var std_name = "T568A" if (target_cable_type == "CROSSOVER" and step3_active_side == "A") else "T568B"

	var all_match = true
	for i in range(8):
		if i >= slots.size() or slots[i] != target_std_slots[i]:
			all_match = false
			break

	s3_wire_aligned = all_match
	crimp_results[step3_active_side]["pinout_ok"] = all_match

	if s3_lbl_pinout_pattern_header:
		if std_name == "T568A":
			s3_lbl_pinout_pattern_header.text = "POLA TARGET UJUNG %s (T568A): 1:P-Hijau 2:Hijau 3:P-Oranye 4:Biru 5:P-Biru 6:Oranye 7:P-Cokelat 8:Cokelat" % step3_active_side
		else:
			s3_lbl_pinout_pattern_header.text = "POLA TARGET UJUNG %s (T568B): 1:P-Oranye 2:Oranye 3:P-Hijau 4:Biru 5:P-Biru 6:Hijau 7:P-Cokelat 8:Cokelat" % step3_active_side

	if s3_lbl_pinout_eval:
		if all_match:
			s3_lbl_pinout_eval.text = "[OK] 8 Pin Kawat Telah Disusun Lurus Sesuai Standar %s! (Siap Disisipkan)" % std_name
			s3_lbl_pinout_eval.add_theme_color_override("font_color", Color(0.25, 0.95, 0.40))
		else:
			s3_lbl_pinout_eval.text = "[PERINGATAN] Urutan kawat belum sesuai target! Klik blok kawat pertama lalu klik blok kedua untuk tukar posisi."
			s3_lbl_pinout_eval.add_theme_color_override("font_color", Color(1.0, 0.75, 0.20))
			s3_lbl_pinout_eval.add_theme_color_override("font_color", Color(1.0, 0.75, 0.20))

	_refresh_step3_telemetry()

func _on_step3_wire_drag_gui_input(event: InputEvent) -> void:
	var this_crimped = is_crimped_a if step3_active_side == "A" else is_crimped_b
	if this_crimped or s3_insert_locked:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			s3_insert_dragging = event.pressed
	elif event is InputEventMouseMotion and s3_insert_dragging:
		s3_insert_wire_x = clampf(s3_insert_wire_x + event.relative.x, 50.0, 150.0)
		if s3_insert_wire_x >= 147.0:
			if s3_insert_wire_x < 150.0:
				_play_sfx("plug")
			s3_insert_wire_x = 150.0
		crimp_results[step3_active_side]["insert_wire_x"] = s3_insert_wire_x
		_update_step3_insert_visual()

func _update_step3_insert_visual() -> void:
	if s3_insert_wires_rect:
		s3_insert_wires_rect.position.x = s3_insert_wire_x

	var depth_pct = (s3_insert_wire_x - 50.0) / (150.0 - 50.0) * 100.0
	crimp_results[step3_active_side]["insert_depth"] = depth_pct / 100.0
	crimp_results[step3_active_side]["insert_ok"] = (depth_pct >= 95.0)
	crimp_results[step3_active_side]["jacket_locked"] = (depth_pct >= 90.0)

	if s3_lbl_insert_depth:
		if depth_pct >= 98.0:
			s3_lbl_insert_depth.text = "[OK] 100% Mentok di Ujung Pin Emas & Jaket Masuk Strain Relief"
			s3_lbl_insert_depth.add_theme_color_override("font_color", Color(0.25, 0.95, 0.40))
			if s3_btn_lock_insert:
				s3_btn_lock_insert.disabled = false
		elif depth_pct >= 75.0:
			s3_lbl_insert_depth.text = "%d%% [HAMPIR MENTOK] Dorong sedikit lagi ke kanan..." % int(depth_pct)
			s3_lbl_insert_depth.add_theme_color_override("font_color", Color(1.0, 0.8, 0.25))
			if s3_btn_lock_insert:
				s3_btn_lock_insert.disabled = true
		else:
			s3_lbl_insert_depth.text = "%d%% [BELUM MENTOK] Seret kawat ke kanan masuk ke konektor" % int(depth_pct)
			s3_lbl_insert_depth.add_theme_color_override("font_color", Color(1.0, 0.5, 0.4))
			if s3_btn_lock_insert:
				s3_btn_lock_insert.disabled = true

	_refresh_step3_telemetry()

func _on_step3_lock_insertion_pressed() -> void:
	s3_insert_locked = true
	crimp_results[step3_active_side]["insert_locked"] = true
	crimp_results[step3_active_side]["insert_wire_x"] = 150.0
	crimp_results[step3_active_side]["insert_depth"] = 1.0
	crimp_results[step3_active_side]["insert_ok"] = true
	crimp_results[step3_active_side]["jacket_locked"] = true
	_play_sfx("click")
	_switch_step3_substep(4)

func _on_step3_sub_action_pressed() -> void:
	if step3_substep == 1:
		if not s3_cut_performed:
			_on_step3_cut_timing_pressed()
		_switch_step3_substep(2)
	elif step3_substep == 2:
		if not crimp_results[step3_active_side].get("pinout_ok", false):
			_evaluate_step3_pinout()
		_switch_step3_substep(3)
	elif step3_substep == 3:
		if not s3_insert_locked:
			s3_insert_wire_x = 150.0
			_update_step3_insert_visual()
			s3_insert_locked = true
			crimp_results[step3_active_side]["insert_locked"] = true
			crimp_results[step3_active_side]["insert_wire_x"] = 150.0
			crimp_results[step3_active_side]["insert_depth"] = 1.0
			crimp_results[step3_active_side]["insert_ok"] = true
			crimp_results[step3_active_side]["jacket_locked"] = true
		_switch_step3_substep(4)
	elif step3_substep == 4:
		var this_crimped = is_crimped_a if step3_active_side == "A" else is_crimped_b
		if not this_crimped:
			_finish_crimp_stroke()
		elif step3_active_side == "A" and not is_crimped_b:
			_switch_step3_side("B")
			_switch_step3_substep(1)
		elif is_crimped_a and is_crimped_b:
			if btn_step3_next and not btn_step3_next.disabled:
				_advance_stage(4)

func _on_step3_reset_connector() -> void:
	crimp_results[step3_active_side] = {
		"cut_performed": false,
		"wire_length_mm": 13.0,
		"length_ok": true,
		"pinout_ok": false,
		"insert_wire_x": 50.0,
		"insert_depth": 0.0,
		"insert_ok": false,
		"jacket_locked": false,
		"ratchet_locked": false,
		"clip_cracked": false,
		"crimp_quality": 100.0,
		"is_crimped": false,
		"status_text": "Konektor Baru Dipasang"
	}
	if step3_active_side == "A":
		is_crimped_a = false
	else:
		is_crimped_b = false
	is_crimped = false

	s3_cut_performed = false
	s3_wire_aligned = false
	s3_insert_wire_x = 50.0
	s3_insert_locked = false

	if s3_btn_cut_timing:
		s3_btn_cut_timing.disabled = false
	if s3_btn_cut_retry:
		s3_btn_cut_retry.visible = false
	if s3_btn_lock_insert:
		s3_btn_lock_insert.disabled = true

	if pb_crimp_pressure:
		pb_crimp_pressure.value = 0.0
	if s3_crimp_upper_jaw:
		s3_crimp_upper_jaw.position.y = 8.0
	if s3_crimp_yellow_indicator:
		s3_crimp_yellow_indicator.position.y = 46.0
	for pin in s3_crimp_pin_rects:
		if is_instance_valid(pin):
			var orig_y = pin.get_meta("orig_y", 8.0)
			pin.position.y = orig_y
	if crimp_tool_rect and tex_crimper_open:
		crimp_tool_rect.texture = tex_crimper_open
		crimp_tool_rect.scale = Vector2.ONE
	if btn_step3_next:
		btn_step3_next.disabled = true

	_switch_step3_substep(1)
	_update_crimp_ui()
	_refresh_step3_telemetry()
	_play_sfx("snip")

func _on_step3_simulate_overcrimp() -> void:
	crimp_results[step3_active_side]["clip_cracked"] = true
	_play_sfx("tester_fail")
	if lbl_crimp_gesture_hint:
		lbl_crimp_gesture_hint.text = "[CACAT FATAL] Klip pengunci RJ-45 retak akibat over-crimping! Tekan 'GANTI KONEKTOR'."
		lbl_crimp_gesture_hint.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	_refresh_step3_telemetry()

func _refresh_step3_telemetry() -> void:
	if s3_telem_side == null or not is_instance_valid(s3_telem_side):
		return
	
	var res = crimp_results[step3_active_side]
	var side_name = "UJUNG A (Konektor 1)" if step3_active_side == "A" else "UJUNG B (Konektor 2)"
	s3_telem_side.text = "Ujung Aktif: %s" % side_name
	
	# Panjang Kawat
	var len_val = res.get("wire_length_mm", 13.0)
	var len_ok = res.get("length_ok", true)
	if len_ok:
		s3_telem_length.text = "• Panjang Kawat: %.1f mm [IDEAL]" % len_val
		s3_telem_length.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	elif len_val < 12.0:
		s3_telem_length.text = "• Panjang Kawat: %.1f mm [TERLALU PENDEK]" % len_val
		s3_telem_length.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
	else:
		s3_telem_length.text = "• Panjang Kawat: %.1f mm [TERLALU PANJANG]" % len_val
		s3_telem_length.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))

	# Urutan Pinout
	var slots = slots_a if step3_active_side == "A" else slots_b
	var std = _get_side_standard(slots)
	if std == "STANDAR T568B" or std == "STANDAR T568A":
		s3_telem_pinout.text = "• Urutan Pinout: %s [SESUAI]" % std
		s3_telem_pinout.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	else:
		s3_telem_pinout.text = "• Urutan Pinout: %s [MISWIRE]" % std
		s3_telem_pinout.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))

	# Posisi Sisip
	var ins_val = int(res.get("insert_depth", 1.0) * 100.0)
	if ins_val >= 90:
		s3_telem_insert.text = "• Posisi Sisip: %d%% [MENTOK PIN EMAS]" % ins_val
		s3_telem_insert.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	else:
		s3_telem_insert.text = "• Posisi Sisip: %d%% [BELUM MENTOK (KONTAK PUTUS)]" % ins_val
		s3_telem_insert.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))

	# Klem Jaket
	var j_locked = res.get("jacket_locked", true)
	if j_locked:
		s3_telem_jacket.text = "• Klem Jaket: TERKUNCI STRAIN RELIEF"
		s3_telem_jacket.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	else:
		s3_telem_jacket.text = "• Klem Jaket: DI LUAR KONEKTOR (RENTAN LEPAS)"
		s3_telem_jacket.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))

	# Status Crimp & Klip
	var cracked = res.get("clip_cracked", false)
	var locked = res.get("ratchet_locked", false)
	if cracked:
		s3_telem_status.text = "• Status Crimp: KLIP PENGAIT RETAK / CACAT"
		s3_telem_status.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	elif locked:
		s3_telem_status.text = "• Status Crimp: TERCRIMP PERMANEN [OK]"
		s3_telem_status.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	else:
		s3_telem_status.text = "• Status Crimp: BELUM DICRIMP"
		s3_telem_status.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))

	# Guidance Box
	if s3_lbl_sop_guidance:
		if cracked:
			s3_lbl_sop_guidance.text = "[color=#ef4444][PERINGATAN KRITIS]:[/color] Konektor mengalami over-crimping sehingga klip retak. Tekan 'GANTI KONEKTOR' untuk mengulang."
		elif step3_substep == 1:
			s3_lbl_sop_guidance.text = "[color=#70c0ff][SOP 1 - UKUR]:[/color] Tekan tombol Gunting saat pisau berada di zona hijau (12-14 mm) untuk potongan presisi."
		elif step3_substep == 2:
			s3_lbl_sop_guidance.text = "[color=#70c0ff][SOP 2 - PINOUT]:[/color] Seret kawat secara horizontal agar lurus dengan 8 pin RJ-45 (toleransi 3px)."
		elif step3_substep == 3:
			s3_lbl_sop_guidance.text = "[color=#70c0ff][SOP 3 - SISIP]:[/color] Seret kawat ke kanan sampai mentok pin emas (100%), lalu tekan tombol kunci posisi."
		elif step3_substep == 4:
			s3_lbl_sop_guidance.text = "[color=#70c0ff][SOP 4 - CRIMP]:[/color] Tarik / gencet tuas tang crimper ke bawah hingga ratchet lock (85-100%)."

	# Sub action button text
	if s3_btn_sub_action:
		s3_btn_sub_action.visible = true
		if step3_substep == 1:
			s3_btn_sub_action.text = "[ KONFIRMASI PANJANG -> URUT KAWAT ]"
		elif step3_substep == 2:
			s3_btn_sub_action.text = "[ KONFIRMASI PINOUT -> SISIP RJ-45 ]"
		elif step3_substep == 3:
			s3_btn_sub_action.text = "[ KUNCI POSISI SISIP -> CRIMP TANG ]"
		elif step3_substep == 4:
			var this_crimped = is_crimped_a if step3_active_side == "A" else is_crimped_b
			if this_crimped:
				s3_btn_sub_action.visible = true
				s3_btn_sub_action.disabled = false
				if step3_active_side == "A" and not is_crimped_b:
					s3_btn_sub_action.text = "[ LANJUT PROSES UJUNG B >> ]"
				else:
					s3_btn_sub_action.text = "[ KEDUA UJUNG SELESAI DICRIMP! >> KE STEP 4 ]"
			else:
				s3_btn_sub_action.visible = false

func _apply_crimp_visuals(pressure: float) -> void:
	var frac = pressure / 100.0
	if pb_crimp_pressure:
		pb_crimp_pressure.value = pressure
	if s3_lbl_crimp_pressure_readout:
		s3_lbl_crimp_pressure_readout.text = "Tekanan: %d%% [ZONA: 85-100%% RATCHET LOCK]" % int(pressure)
	if s3_lbl_ratchet_state:
		if pressure >= 85.0:
			s3_lbl_ratchet_state.text = "Mekanik: ZONA RATCHET LOCK! Lepas untuk mengunci"
			s3_lbl_ratchet_state.add_theme_color_override("font_color", Color(0.25, 0.95, 0.40))
		else:
			s3_lbl_ratchet_state.text = "Mekanik: Menekan (%d%%) - Jangan lepas sebelum 85%%!" % int(pressure)
			s3_lbl_ratchet_state.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))

	# Gerakkan rahang penekan atas ke bawah ("ngegencet")
	if s3_crimp_upper_jaw:
		s3_crimp_upper_jaw.position.y = 8.0 + frac * 28.0
	# Gerakkan indikator kuning gigi penekan ke bawah
	if s3_crimp_yellow_indicator:
		s3_crimp_yellow_indicator.position.y = 46.0 + frac * 28.0
	# Gerakkan 8 pin emas menusuk ke dalam kawat
	for pin in s3_crimp_pin_rects:
		if is_instance_valid(pin):
			var orig_y = pin.get_meta("orig_y", 8.0)
			pin.position.y = orig_y + frac * 16.0
	# Kompresi tang
	if crimp_tool_rect:
		crimp_tool_rect.scale = Vector2(1.0, 1.0 - frac * 0.15)
		if pressure >= 85.0 and tex_crimper_crimped:
			crimp_tool_rect.texture = tex_crimper_crimped
		elif pressure >= 25.0 and tex_crimper_mid:
			crimp_tool_rect.texture = tex_crimper_mid
		elif tex_crimper_open:
			crimp_tool_rect.texture = tex_crimper_open

func _animate_crimp_spring_back() -> void:
	var tw = create_tween().set_parallel(true)
	if s3_crimp_upper_jaw:
		tw.tween_property(s3_crimp_upper_jaw, "position:y", 8.0, 0.20).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if s3_crimp_yellow_indicator:
		tw.tween_property(s3_crimp_yellow_indicator, "position:y", 46.0, 0.20).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	for pin in s3_crimp_pin_rects:
		if is_instance_valid(pin):
			var orig_y = pin.get_meta("orig_y", 8.0)
			tw.tween_property(pin, "position:y", orig_y, 0.20).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if crimp_tool_rect:
		tw.tween_property(crimp_tool_rect, "scale", Vector2.ONE, 0.20)
		if tex_crimper_open:
			crimp_tool_rect.texture = tex_crimper_open
	if s3_lbl_ratchet_state:
		s3_lbl_ratchet_state.text = "Mekanik: Tuas Membal! Menunggu Tarikan Penuh"
		s3_lbl_ratchet_state.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4))

func _finish_crimp_stroke() -> void:
	_apply_crimp_visuals(100.0)
	if pb_crimp_pressure:
		pb_crimp_pressure.value = 100.0
	
	_crimp_side(step3_active_side)

	if is_crimped_a and is_crimped_b:
		if lbl_crimp_gesture_hint:
			lbl_crimp_gesture_hint.text = "[OK] KEDUA UJUNG SELESAI DICRIMP! Lanjut ke Step 4 LAN Tester."
			lbl_crimp_gesture_hint.add_theme_color_override("font_color", Color(0.25, 0.90, 0.35))
	elif step3_active_side == "A" and not is_crimped_b:
		if lbl_crimp_gesture_hint:
			lbl_crimp_gesture_hint.text = "[OK] UJUNG A SELESAI! Beralih ke Ujung B..."
			lbl_crimp_gesture_hint.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
		_switch_step3_side("B")
		_switch_step3_substep(1)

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

	crimp_results[side]["ratchet_locked"] = true
	crimp_results[side]["status_text"] = "Tercrimp Permanen [OK]"

	# Evaluasi kualitas crimp
	var q_score: float = 100.0
	if not crimp_results[side].get("length_ok", true):
		q_score -= 20.0
	if not crimp_results[side].get("insert_ok", true):
		q_score -= 35.0
	if not crimp_results[side].get("jacket_locked", true):
		q_score -= 20.0
	crimp_results[side]["crimp_quality"] = clampf(q_score, 10.0, 100.0)

	if is_crimped_a and is_crimped_b:
		is_crimped = true
		crimp_completed.emit(true)

	_play_sfx("crimp")
	_update_crimp_ui()
	_refresh_step3_telemetry()

func _crimp_both_sides() -> void:
	_crimp_side("A")
	_crimp_side("B")

func _on_crimp_lever_gui_input(event: InputEvent) -> void:
	var this_crimped = is_crimped_a if step3_active_side == "A" else is_crimped_b
	if this_crimped:
		if lbl_crimp_gesture_hint:
			lbl_crimp_gesture_hint.text = "[SELESAI] Ujung %s sudah dicrimp permanen!" % step3_active_side
		return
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
				if crimp_lever_pressure < 85.0 and crimp_lever_pressure > 0.0:
					# Tuas membal karena ratchet belum mengunci!
					crimp_lever_pressure = 0.0
					if pb_crimp_pressure:
						pb_crimp_pressure.value = 0.0
					_animate_crimp_spring_back()
					_play_sfx("click")
					if lbl_crimp_gesture_hint:
						lbl_crimp_gesture_hint.text = "[TUAS MEMBAL] Tekan lebih dalam hingga mencapai zona hijau ratchet lock (85-100%)!"
						lbl_crimp_gesture_hint.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4))
				elif crimp_lever_pressure >= 85.0:
					if pb_crimp_pressure:
						pb_crimp_pressure.value = 100.0
					_finish_crimp_stroke()
	elif event is InputEventMouseMotion and crimp_lever_drag_active:
		var delta_y = event.position.y - crimp_lever_start_y
		if delta_y > 0.0:
			crimp_lever_pressure = clampf(delta_y / 70.0 * 100.0, 0.0, 100.0)
			_apply_crimp_visuals(crimp_lever_pressure)
			if int(crimp_lever_pressure) % 25 == 0 and crimp_lever_pressure > 0.0 and crimp_lever_pressure < 100.0:
				_play_sfx("gauge_tick")
			if crimp_lever_pressure >= 100.0:
				crimp_lever_drag_active = false
				_finish_crimp_stroke()

func _update_crimp_ui() -> void:
	if lbl_crimp_status_a == null or lbl_crimp_status_b == null:
		return
	if is_crimped_a:
		lbl_crimp_status_a.text = "Status: TERCRIMP PERMANEN [OK] (Pin emas menancap kawat)"
		lbl_crimp_status_a.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		if plug_img_a and tex_plug_crimped:
			plug_img_a.texture = tex_plug_crimped
		if btn_crimp_a: btn_crimp_a.disabled = true
	else:
		lbl_crimp_status_a.text = "Status: Belum Dicrimp"
		lbl_crimp_status_a.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
		if plug_img_a and tex_plug_inserted:
			plug_img_a.texture = tex_plug_inserted
		if btn_crimp_a: btn_crimp_a.disabled = false

	if is_crimped_b:
		lbl_crimp_status_b.text = "Status: TERCRIMP PERMANEN [OK] (Pin emas menancap kawat)"
		lbl_crimp_status_b.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		if plug_img_b and tex_plug_crimped:
			plug_img_b.texture = tex_plug_crimped
		if btn_crimp_b: btn_crimp_b.disabled = true
	else:
		lbl_crimp_status_b.text = "Status: Belum Dicrimp"
		lbl_crimp_status_b.add_theme_color_override("font_color", Color(0.70, 0.75, 0.85))
		if plug_img_b and tex_plug_inserted:
			plug_img_b.texture = tex_plug_inserted
		if btn_crimp_b: btn_crimp_b.disabled = false

	if is_crimped_a and is_crimped_b:
		if crimp_tool_rect and tex_crimper_crimped:
			crimp_tool_rect.texture = tex_crimper_crimped
		if btn_crimp_both: btn_crimp_both.disabled = true
		if btn_step3_next:
			var s3_locked: bool = btn_step3_next.disabled
			btn_step3_next.disabled = false
			if s3_locked:
				_cta_pulse(btn_step3_next)
	else:
		if btn_step3_next:
			btn_step3_next.disabled = true

# ==============================================================================
# STEP 4 HANDLERS: LOGIKA SIMULASI LAN TESTER INTERAKTIF TKJ
# ==============================================================================
func _init_s4_cables_library() -> void:
	s4_cables.clear()
	# 1. Kabel Siswa (dari Tahap 3)
	var student_cable = LANSimulator.create_cable_from_stage3(
		slots_a, slots_b, crimp_results.get("A", {}), crimp_results.get("B", {}),
		is_crimped_a, is_crimped_b
	)
	s4_cables.append(student_cable)

	# 2. Kabel Referensi Straight
	var ref_str = LANSimulator.create_reference_cable("STRAIGHT")
	s4_cables.append(ref_str)

	# 3. Kabel Referensi Crossover
	var ref_cr = LANSimulator.create_reference_cable("CROSSOVER")
	s4_cables.append(ref_cr)

	s4_selected_cable_idx = 0
	s4_active_cable = s4_cables[0]
	s4_conn_a_plugged = false
	s4_conn_b_plugged = false
	s4_conn_a_orientation = 0
	s4_conn_b_orientation = 0
	s4_rotations_count = 0
	s4_power_mode = "OFF"
	tester_running = false
	tester_pin_step = 0
	tester_timer = 0.0

	_refresh_s4_tray_buttons()
	_refresh_s4_plug_status_ui()
	_set_tester_power_switch("OFF")

func _refresh_s4_tray_buttons() -> void:
	for i in range(tray_cable_buttons.size()):
		var btn = tray_cable_buttons[i]
		if not is_instance_valid(btn):
			continue
		var is_sel = (i == s4_selected_cable_idx)
		if is_sel:
			_style_industrial_button(btn, Color(0.18, 0.24, 0.32), Color(1.0, 0.75, 0.18), Color(1.0, 0.85, 0.3))
		else:
			_style_industrial_button(btn, Color(0.10, 0.14, 0.18), Color(0.25, 0.35, 0.45), Color(0.75, 0.82, 0.90))

func _select_tray_cable(c_idx: int) -> void:
	if c_idx < 0 or c_idx >= s4_cables.size():
		return
	s4_selected_cable_idx = c_idx
	s4_active_cable = s4_cables[c_idx]
	# Reset status colok kabel baru
	s4_conn_a_plugged = false
	s4_conn_b_plugged = false
	s4_rotations_count = 0
	_set_tester_power_switch("OFF")
	_refresh_s4_tray_buttons()
	_refresh_s4_plug_status_ui()
	_play_sfx("ui_click")
	if lbl_s4_rotation_counter:
		lbl_s4_rotation_counter.text = "Putaran Pengamatan: 0 / 2 (SOP: Minimal 2 Putaran)"
		lbl_s4_rotation_counter.add_theme_color_override("font_color", Color(0.70, 0.80, 0.90))
	if lbl_tester_result:
		var cable_names = [
			"Kabel Siswa (Hasil Crimping)",
			"Kabel Referensi Lab Straight (1:1)",
			"Kabel Referensi Lab Crossover (Cross Wire)"
		]
		lbl_tester_result.text = "Kabel Terpilih: %s. Colokkan kedua ujung ke TX & RX." % cable_names[c_idx]
		lbl_tester_result.add_theme_color_override("font_color", Color(0.40, 0.85, 1.0))
	for l in s4_matrix_status_labels:
		if is_instance_valid(l):
			l.text = "STANDBY"
			l.add_theme_color_override("font_color", Color(0.65, 0.70, 0.80))
	if s4_active_stream_lbl:
		s4_active_stream_lbl.text = "[ TESTER STANDBY - COLOK KABEL & NYALAKAN POWER ]"
		s4_active_stream_lbl.add_theme_color_override("font_color", Color(1.0, 0.80, 0.20))

func _toggle_conn_a_plug() -> void:
	if not s4_conn_a_plugged:
		s4_conn_a_orientation = 0
		s4_conn_a_plugged = true
		_play_sfx("plug_click")
	else:
		s4_conn_a_plugged = false
		_play_sfx("click")
	_refresh_s4_plug_status_ui()

func _toggle_conn_b_plug() -> void:
	if not s4_conn_b_plugged:
		s4_conn_b_orientation = 0
		s4_conn_b_plugged = true
		_play_sfx("plug_click")
	else:
		s4_conn_b_plugged = false
		_play_sfx("click")
	_refresh_s4_plug_status_ui()

func _rotate_conn_orientation(side: String) -> void:
	if side == "A":
		s4_conn_a_orientation = (s4_conn_a_orientation + 1) % 2
	else:
		s4_conn_b_orientation = (s4_conn_b_orientation + 1) % 2
	_play_sfx("gauge_tick")

func _on_s4_conn_gui_input(event: InputEvent, side: String) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				s4_dragging_conn = side
				s4_drag_start_mpos = event.global_position
				s4_drag_start_cpos = s4_conn_a_pos if side == "A" else s4_conn_b_pos
			else:
				if s4_dragging_conn == side:
					var dist = event.global_position.distance_to(s4_drag_start_mpos)
					if dist < 8.0:
						if side == "A":
							_toggle_conn_a_plug()
						else:
							_toggle_conn_b_plug()
					else:
						if side == "A":
							if s4_snap_hover_master or s4_conn_a_pos.x < 36.0:
								s4_conn_a_plugged = true
								_play_sfx("plug_click")
							else:
								if s4_conn_a_plugged:
									_play_sfx("click")
								s4_conn_a_plugged = false
						elif side == "B":
							var cw = s4_cable_canvas.size.x if s4_cable_canvas else 600.0
							if s4_snap_hover_remote or s4_conn_b_pos.x > (cw - 110.0):
								s4_conn_b_plugged = true
								_play_sfx("plug_click")
							else:
								if s4_conn_b_plugged:
									_play_sfx("click")
								s4_conn_b_plugged = false
					s4_dragging_conn = ""
					s4_snap_hover_master = false
					s4_snap_hover_remote = false
					_update_s4_connector_positions()
					_refresh_s4_plug_status_ui()
	elif event is InputEventMouseMotion and s4_dragging_conn == side:
		var delta = event.global_position - s4_drag_start_mpos
		var cw = s4_cable_canvas.size.x if s4_cable_canvas else 600.0
		var ch = s4_cable_canvas.size.y if s4_cable_canvas else 200.0
		if side == "A":
			s4_conn_a_pos = (s4_drag_start_cpos + delta).clamp(Vector2(4.0, 4.0), Vector2(cw - 100.0, ch - 54.0))
			if s4_conn_node_a:
				s4_conn_node_a.position = s4_conn_a_pos
			s4_snap_hover_master = (s4_conn_a_pos.x < 36.0)
		elif side == "B":
			s4_conn_b_pos = (s4_drag_start_cpos + delta).clamp(Vector2(4.0, 4.0), Vector2(cw - 100.0, ch - 54.0))
			if s4_conn_node_b:
				s4_conn_node_b.position = s4_conn_b_pos
			s4_snap_hover_remote = (s4_conn_b_pos.x > (cw - 110.0))
		_refresh_s4_port_snap_styles()
		if s4_cable_canvas and is_instance_valid(s4_cable_canvas):
			s4_cable_canvas.queue_redraw()

func _update_s4_connector_positions() -> void:
	if not s4_cable_canvas or not is_instance_valid(s4_cable_canvas):
		return
	var cw = s4_cable_canvas.size.x
	var ch = s4_cable_canvas.size.y
	if cw < 100.0:
		cw = 600.0
	if ch < 50.0:
		ch = 200.0

	if s4_dragging_conn != "A":
		if s4_conn_a_plugged:
			s4_conn_a_pos = Vector2(8.0, 8.0)
		else:
			s4_conn_a_pos = Vector2(36.0, 90.0)
		if s4_conn_node_a:
			s4_conn_node_a.position = s4_conn_a_pos
			var st_a = s4_conn_node_a.get_theme_stylebox("panel") as StyleBoxFlat
			if st_a:
				st_a.border_color = Color(0.25, 0.90, 0.40) if s4_conn_a_plugged else Color(0.35, 0.60, 0.90)

	if s4_dragging_conn != "B":
		if s4_conn_b_plugged:
			s4_conn_b_pos = Vector2(cw - 104.0, 8.0)
		else:
			s4_conn_b_pos = Vector2(cw - 132.0, 90.0)
		if s4_conn_node_b:
			s4_conn_node_b.position = s4_conn_b_pos
			var st_b = s4_conn_node_b.get_theme_stylebox("panel") as StyleBoxFlat
			if st_b:
				st_b.border_color = Color(0.25, 0.90, 0.40) if s4_conn_b_plugged else Color(0.30, 0.75, 0.95)

	if s4_cable_canvas and is_instance_valid(s4_cable_canvas):
		s4_cable_canvas.queue_redraw()

func _refresh_s4_port_snap_styles() -> void:
	if s4_tx_status_lbl and is_instance_valid(s4_tx_status_lbl):
		if s4_snap_hover_master:
			s4_tx_status_lbl.text = "PORT TX: LEPASKAN UNTUK COLOK"
			s4_tx_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20))
		elif s4_conn_a_plugged:
			s4_tx_status_lbl.text = "PORT TX: TERHUBUNG (UJUNG A)"
			s4_tx_status_lbl.add_theme_color_override("font_color", Color(0.35, 0.90, 1.0))
		else:
			s4_tx_status_lbl.text = "PORT TX (MASTER 8P8C)"
			s4_tx_status_lbl.add_theme_color_override("font_color", Color(0.70, 0.85, 1.0))

	if btn_s4_plug_a and is_instance_valid(btn_s4_plug_a):
		if s4_snap_hover_master:
			btn_s4_plug_a.text = "[ LEPASKAN UNTUK COLOK TX ]"
		elif s4_conn_a_plugged:
			btn_s4_plug_a.text = "[ TX : UJUNG A TERSAMBUNG ]"
		else:
			btn_s4_plug_a.text = "[ PORT TX (MASTER) : KOSONG ]"

	if s4_rx_status_lbl and is_instance_valid(s4_rx_status_lbl):
		if s4_snap_hover_remote:
			s4_rx_status_lbl.text = "PORT RX: LEPASKAN UNTUK COLOK"
			s4_rx_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20))
		elif s4_conn_b_plugged:
			s4_rx_status_lbl.text = "PORT RX: TERHUBUNG (UJUNG B)"
			s4_rx_status_lbl.add_theme_color_override("font_color", Color(0.35, 0.90, 1.0))
		else:
			s4_rx_status_lbl.text = "PORT RX (REMOTE 8P8C)"
			s4_rx_status_lbl.add_theme_color_override("font_color", Color(0.40, 0.85, 1.0))

	if btn_s4_plug_b and is_instance_valid(btn_s4_plug_b):
		if s4_snap_hover_remote:
			btn_s4_plug_b.text = "[ LEPASKAN UNTUK COLOK RX ]"
		elif s4_conn_b_plugged:
			btn_s4_plug_b.text = "[ RX : UJUNG B TERSAMBUNG ]"
		else:
			btn_s4_plug_b.text = "[ PORT RX (REMOTE) : KOSONG ]"

func _refresh_s4_plug_status_ui() -> void:
	is_plugged_master = s4_conn_a_plugged
	is_plugged_remote = s4_conn_b_plugged
	is_plugged_tester = (s4_conn_a_plugged and s4_conn_b_plugged)

	if btn_start_tester and is_instance_valid(btn_start_tester):
		btn_start_tester.disabled = not is_plugged_tester
		if not is_plugged_tester:
			btn_start_tester.text = "[ POWER : OFF (COLOK KABEL) ]"
			_style_industrial_button(btn_start_tester, Color(0.10, 0.12, 0.15), Color(0.25, 0.30, 0.38), Color(0.50, 0.55, 0.65))
			if tester_running:
				_set_tester_power_switch("OFF")
		else:
			if s4_power_mode == "ON":
				btn_start_tester.text = "[ POWER : ON (MENGUJI...) ]"
				_style_industrial_button(btn_start_tester, Color(0.12, 0.22, 0.32), Color(0.35, 0.75, 1.0), Color(0.85, 0.95, 1.0))
			else:
				btn_start_tester.text = "[ POWER : OFF (KLIK NYALA) ]"
				_style_industrial_button(btn_start_tester, Color(0.14, 0.18, 0.24), Color(0.35, 0.55, 0.80), Color(0.85, 0.92, 1.0))

	_refresh_s4_port_snap_styles()
	_update_s4_connector_positions()

	if s4_cable_canvas and is_instance_valid(s4_cable_canvas):
		s4_cable_canvas.queue_redraw()

func _on_s4_cable_canvas_draw() -> void:
	if not s4_cable_canvas or not is_instance_valid(s4_cable_canvas):
		return
	var w = s4_cable_canvas.size.x
	var h = s4_cable_canvas.size.y
	if w <= 10.0 or h <= 10.0:
		return

	# Workbench Mat Surface
	s4_cable_canvas.draw_rect(Rect2(0, 0, w, h), Color(0.05, 0.07, 0.10, 0.65))

	# Subtle grid lines
	var grid_col = Color(0.12, 0.16, 0.22, 0.4)
	for gx in range(0, int(w), 40):
		s4_cable_canvas.draw_line(Vector2(gx, 0), Vector2(gx, h), grid_col, 1.0)
	for gy in range(0, int(h), 40):
		s4_cable_canvas.draw_line(Vector2(0, gy), Vector2(w, gy), grid_col, 1.0)

	# Dynamic Cable Connection Points (tail of Connector A and Connector B)
	var pt_a = s4_conn_a_pos + Vector2(48.0, 26.0)
	var pt_b = s4_conn_b_pos + Vector2(48.0, 26.0)

	# Control point for smooth drape / sag
	var mid_x = (pt_a.x + pt_b.x) * 0.5
	var sag = clampf(maxf(pt_a.y, pt_b.y) + 50.0, 60.0, h - 14.0)
	if s4_conn_a_plugged and s4_conn_b_plugged:
		sag = h - 16.0
	var ctrl_pt = Vector2(mid_x, sag)

	var pts = PackedVector2Array()
	var steps = 30
	for step in range(steps + 1):
		var t = float(step) / float(steps)
		var pt = (1.0 - t) * (1.0 - t) * pt_a + 2.0 * (1.0 - t) * t * ctrl_pt + t * t * pt_b
		pts.append(pt)

	# 1. Dark Shadow
	s4_cable_canvas.draw_polyline(pts, Color(0.02, 0.03, 0.05, 0.75), 10.0, true)
	# 2. Outer PVC Jacket (Royal Blue Cat5e)
	s4_cable_canvas.draw_polyline(pts, Color(0.18, 0.46, 0.90), 6.0, true)
	# 3. Specular Highlight
	s4_cable_canvas.draw_polyline(pts, Color(0.50, 0.78, 1.0, 0.65), 2.0, true)

	# Strain relief boots at cable entries
	s4_cable_canvas.draw_circle(pt_a, 6.0, Color(0.12, 0.16, 0.22))
	s4_cable_canvas.draw_circle(pt_b, 6.0, Color(0.12, 0.16, 0.22))
	s4_cable_canvas.draw_circle(pt_a, 3.5, Color(0.25, 0.85, 0.45) if s4_conn_a_plugged else Color(0.85, 0.45, 0.20))
	s4_cable_canvas.draw_circle(pt_b, 3.5, Color(0.25, 0.85, 0.45) if s4_conn_b_plugged else Color(0.85, 0.45, 0.20))

	# Electrical signal animation during testing
	if tester_running and s4_conn_a_plugged and s4_conn_b_plugged:
		var p1 = fmod(tester_timer * 2.5, 1.0)
		var pulse_pt1 = (1.0 - p1) * (1.0 - p1) * pt_a + 2.0 * (1.0 - p1) * p1 * ctrl_pt + p1 * p1 * pt_b
		s4_cable_canvas.draw_circle(pulse_pt1, 7.0, Color(0.20, 1.0, 0.45, 0.85))
		s4_cable_canvas.draw_circle(pulse_pt1, 3.5, Color(1.0, 1.0, 1.0))

		var p2 = fmod(tester_timer * 2.5 + 0.5, 1.0)
		var pulse_pt2 = (1.0 - p2) * (1.0 - p2) * pt_a + 2.0 * (1.0 - p2) * p2 * ctrl_pt + p2 * p2 * pt_b
		s4_cable_canvas.draw_circle(pulse_pt2, 5.0, Color(0.20, 0.85, 1.0, 0.80))

func _set_tester_power_switch(mode: String) -> void:
	s4_power_mode = mode
	_play_sfx("click")

	if btn_start_tester and is_instance_valid(btn_start_tester):
		if mode == "OFF":
			btn_start_tester.text = "[ POWER : OFF (KLIK NYALA) ]" if is_plugged_tester else "[ POWER : OFF ]"
			_style_industrial_button(btn_start_tester, Color(0.14, 0.18, 0.24), Color(0.35, 0.55, 0.80), Color(0.85, 0.92, 1.0))
		else:
			btn_start_tester.text = "[ POWER : ON (MENGUJI...) ]"
			_style_industrial_button(btn_start_tester, Color(0.12, 0.22, 0.32), Color(0.35, 0.75, 1.0), Color(0.85, 0.95, 1.0))

	if mode == "OFF":
		tester_running = false
		_blink_tester_sprites(0, 0)
		if s4_active_stream_lbl:
			s4_active_stream_lbl.text = "[ TESTER STANDBY - NYALAKAN POWER ]"
			s4_active_stream_lbl.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
		if s4_active_status_lbl:
			s4_active_status_lbl.text = "Status: Tester dalam posisi OFF"
			s4_active_status_lbl.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
		for i in range(s4_matrix_status_labels.size()):
			if is_instance_valid(s4_matrix_status_labels[i]):
				s4_matrix_status_labels[i].text = "STANDBY"
				s4_matrix_status_labels[i].add_theme_color_override("font_color", Color(0.45, 0.50, 0.60))
	else:
		tester_running = true
		tester_pin_step = 0
		tester_timer = 0.0
		s4_rotations_count = 0
		if lbl_tester_result:
			lbl_tester_result.text = "Sedang Menguji: Memancarkan denyut sinyal 8-pin bergantian..."
			lbl_tester_result.add_theme_color_override("font_color", Color(0.4, 0.85, 1.0))

	if s4_cable_canvas and is_instance_valid(s4_cable_canvas):
		s4_cable_canvas.queue_redraw()


func _toggle_s4_sweep_freeze() -> void:
	s4_sweep_paused = not s4_sweep_paused

func _cycle_s4_difficulty_mode() -> void:
	pass

func _set_player_qc_type(t_name: String) -> void:
	s4_player_cable_type = t_name

func _set_player_qc_diagnosis(diag_id: String) -> void:
	s4_player_diagnosis = diag_id

func _process_tester_sequencer(delta: float) -> void:
	if not tester_running or s4_sweep_paused or s4_power_mode == "OFF":
		return

	if s4_wiggle_timer > 0.0:
		s4_wiggle_timer -= delta
		if s4_wiggle_timer <= 0.0:
			s4_wiggle_intensity = 0.0

	tester_timer += delta
	if s4_cable_canvas and is_instance_valid(s4_cable_canvas):
		s4_cable_canvas.queue_redraw()

	var step_delay = 0.65 if s4_power_mode == "SLOW" else 0.25
	if tester_timer >= step_delay:
		tester_timer = 0.0
		_test_step_pin(tester_pin_step)
		tester_pin_step += 1
		if tester_pin_step >= 8:
			tester_pin_step = 0
			s4_rotations_count += 1
			if lbl_s4_rotation_counter:
				lbl_s4_rotation_counter.text = "Putaran Pengamatan: %d / 2 (Selesai Mengamati)" % s4_rotations_count
			if s4_rotations_count >= 2:
				_finish_tester_cycle()
				return

func _test_step_pin(pin_idx: int) -> void:
	if not s4_active_cable:
		return

	var p_1based = pin_idx + 1
	var sweep_res = LANSimulator.simulate_sweep_step(
		s4_active_cable,
		p_1based,
		s4_conn_a_plugged,
		s4_conn_b_plugged,
		(s4_wiggle_intensity > 0.0),
		s4_wiggle_intensity
	)

	var master_pin = sweep_res["master_led"]
	var remote_pins: Array = sweep_res["remote_leds"]
	var fault = sweep_res["fault_type"]
	var first_remote_pin = remote_pins[0] if not remote_pins.is_empty() else 0

	_blink_tester_sprites(master_pin, first_remote_pin)
	_play_sfx("gauge_tick")

	var short_names = ["P-Or", "Or", "P-Hi", "Bi", "P-Bi", "Hi", "P-Ck", "Ck"]
	var wire_name = short_names[pin_idx] if pin_idx < short_names.size() else "Pin %d" % p_1based

	# Update Active Stream Big Readout
	if s4_active_stream_lbl and is_instance_valid(s4_active_stream_lbl):
		if not s4_conn_a_plugged or not s4_conn_b_plugged:
			s4_active_stream_lbl.text = "PORT BELUM TERSAMBUNG LENGKAP"
			s4_active_stream_lbl.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
		else:
			var rx_name = short_names[first_remote_pin - 1] if (first_remote_pin >= 1 and first_remote_pin <= 8) else "TAK ADA KONTAK"
			var tag_cross = " [CROSS]" if (first_remote_pin != p_1based and first_remote_pin > 0) else ""
			s4_active_stream_lbl.text = "TX PIN %d [%s] ──────▶ RX PIN %d [%s]%s" % [p_1based, wire_name, first_remote_pin, rx_name, tag_cross]
			s4_active_stream_lbl.add_theme_color_override("font_color", Color(0.35, 0.90, 1.0))

	# Update 8-Pin Badges Status
	if pin_idx < s4_matrix_status_labels.size() and is_instance_valid(s4_matrix_status_labels[pin_idx]):
		var stat_lbl = s4_matrix_status_labels[pin_idx]
		var r_panel = s4_matrix_row_panels[pin_idx] if pin_idx < s4_matrix_row_panels.size() else null

		if not s4_conn_a_plugged:
			stat_lbl.text = "Port TX kosong"
			stat_lbl.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
		elif not s4_conn_b_plugged:
			stat_lbl.text = "Port RX kosong"
			stat_lbl.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
		elif fault == "OPEN":
			stat_lbl.text = "[OPEN] PUTUS / TAK ADA KONTAK"
			stat_lbl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
			if s4_active_status_lbl:
				s4_active_status_lbl.text = "STATUS PIN %d: [OPEN] CIRCUIT (PUTUS / TAK ADA KONTAK)" % p_1based
				s4_active_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
		elif fault == "SHORT":
			stat_lbl.text = "[SHORT] KORSLET -> RX %s" % str(remote_pins)
			stat_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20))
			if s4_active_status_lbl:
				s4_active_status_lbl.text = "STATUS PIN %d: [SHORT] CIRCUIT (KORSLET KE RX %s)" % [p_1based, str(remote_pins)]
				s4_active_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20))
		elif fault == "INTERMITTENT":
			stat_lbl.text = "[WARN] INTERMITTENT (FLICKER)"
			stat_lbl.add_theme_color_override("font_color", Color(1.0, 0.65, 0.20))
			if s4_active_status_lbl:
				s4_active_status_lbl.text = "STATUS PIN %d: [WARN] INTERMITTENT (FLICKER / KLIP KENDOR)" % p_1based
				s4_active_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.65, 0.20))
		else:
			if first_remote_pin == p_1based:
				stat_lbl.text = "[OK] KONTINU LURUS 1:1 -> RX Pin %d" % first_remote_pin
				stat_lbl.add_theme_color_override("font_color", Color(0.25, 0.95, 0.40))
				if s4_active_status_lbl:
					s4_active_status_lbl.text = "STATUS PIN %d: [OK] KONTINU LURUS 1:1 (PULSA SEMPURNA)" % p_1based
					s4_active_status_lbl.add_theme_color_override("font_color", Color(0.25, 0.95, 0.40))
			else:
				stat_lbl.text = "[CROSS] SILANG -> RX Pin %d" % first_remote_pin
				stat_lbl.add_theme_color_override("font_color", Color(0.35, 0.85, 1.0))
				if s4_active_status_lbl:
					s4_active_status_lbl.text = "STATUS PIN %d: [CROSS] CROSSOVER (MENGARAH KE RX PIN %d)" % [p_1based, first_remote_pin]
					s4_active_status_lbl.add_theme_color_override("font_color", Color(0.35, 0.85, 1.0))

		# Highlight active panel
		for i in range(s4_matrix_row_panels.size()):
			var pnl = s4_matrix_row_panels[i]
			if is_instance_valid(pnl):
				var st = pnl.get_theme_stylebox("panel") as StyleBoxFlat
				if st:
					if i == pin_idx:
						st.border_color = Color(0.35, 0.90, 1.0)
						st.bg_color = Color(0.12, 0.18, 0.26)
					else:
						st.border_color = Color(0.20, 0.26, 0.35)
						st.bg_color = Color(0.06, 0.08, 0.12)

	if s4_cable_canvas and is_instance_valid(s4_cable_canvas):
		s4_cable_canvas.queue_redraw()

func _blink_tester_sprites(master_frame: int, remote_frame: int) -> void:
	if master_tex_rect and is_instance_valid(master_tex_rect):
		var mtex = load("res://assets/sprites/workbench/tools/lan_tester_master_%d.png" % clampi(master_frame, 0, 8))
		if mtex: master_tex_rect.texture = mtex
	if remote_tex_rect and is_instance_valid(remote_tex_rect):
		var rtex = load("res://assets/sprites/workbench/tools/lan_remote_%d.png" % clampi(remote_frame, 0, 8))
		if rtex: remote_tex_rect.texture = rtex

	for i in range(s4_master_led_dots.size()):
		if is_instance_valid(s4_master_led_dots[i]):
			s4_master_led_dots[i].color = Color(0.20, 1.0, 0.35) if (i == master_frame - 1) else Color(0.18, 0.22, 0.28)

	for i in range(s4_remote_led_dots.size()):
		if is_instance_valid(s4_remote_led_dots[i]):
			s4_remote_led_dots[i].color = Color(0.20, 1.0, 0.35) if (i == remote_frame - 1) else Color(0.18, 0.22, 0.28)

func _evaluate_step4_automatically() -> void:
	if not s4_active_cable:
		return
	var gt = LANSimulator.analyze_cable_ground_truth(s4_active_cable)
	var det_type: String = gt.get("cable_type", target_cable_type)
	var diag: String = gt.get("primary_fault", "SEMPURNA")
	var target_spec = gt.get("cable_type", target_cable_type) if s4_selected_cable_idx > 0 else target_cable_type
	var eval = LANSimulator.evaluate_player_qc(
		s4_active_cable,
		det_type,
		diag,
		target_spec,
		maxi(s4_rotations_count, 2)
	)
	stage4Result = eval

	if eval["passed"]:
		_play_sfx("tester_pass")
		if lbl_tester_result:
			lbl_tester_result.text = "LULUS QC: Kabel %s memenuhi standar EIA/TIA-568 [Kontinuitas 8-Pin Sempurna]" % det_type
			lbl_tester_result.add_theme_color_override("font_color", Color(0.20, 1.0, 0.40))
		if btn_step4_next:
			btn_step4_next.disabled = false
			_cta_pulse(btn_step4_next)
	else:
		_play_sfx("tester_fail")
		var reason = " • ".join(eval.get("notes", ["Kabel tidak memenuhi spesifikasi"]))
		if lbl_tester_result:
			lbl_tester_result.text = "GAGAL QC: %s" % reason
			lbl_tester_result.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
		if btn_step4_next:
			btn_step4_next.disabled = true

func _verify_player_qc_decision() -> void:
	_evaluate_step4_automatically()

func _open_zoom_connector_modal() -> void:
	if s4_zoom_modal and is_instance_valid(s4_zoom_modal):
		s4_zoom_modal.visible = true
		return

	var modal = Panel.new()
	modal.custom_minimum_size = Vector2(720, 420)
	modal.set_anchors_preset(Control.PRESET_CENTER)
	modal.position = Vector2(-360, -210)
	var m_st = StyleBoxFlat.new()
	m_st.bg_color = Color(0.08, 0.10, 0.14, 0.98)
	m_st.border_color = Color(0.35, 0.65, 0.95)
	m_st.border_width_left = 2
	m_st.border_width_right = 2
	m_st.border_width_top = 2
	m_st.border_width_bottom = 2
	m_st.set_corner_radius_all(8)
	modal.add_theme_stylebox_override("panel", m_st)
	add_child(modal)
	s4_zoom_modal = modal

	var mv = VBoxContainer.new()
	mv.set_anchors_preset(Control.PRESET_FULL_RECT)
	mv.offset_left = 16
	mv.offset_top = 12
	mv.offset_right = -16
	mv.offset_bottom = -12
	mv.add_theme_constant_override("separation", 10)
	modal.add_child(mv)

	var title = Label.new()
	title.text = "INSPEKSI MAKRO KONEKTOR RJ-45 (DETEKSI SPLIT-PAIR & URUTAN PIN)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(1.0, 0.80, 0.20))
	mv.add_child(title)

	var conn_hbox = HBoxContainer.new()
	conn_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	conn_hbox.add_theme_constant_override("separation", 16)
	mv.add_child(conn_hbox)

	for side in ["A", "B"]:
		var p_box = Panel.new()
		p_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pb_st = StyleBoxFlat.new()
		pb_st.bg_color = Color(0.05, 0.07, 0.10)
		pb_st.border_color = Color(0.25, 0.35, 0.50)
		pb_st.set_corner_radius_all(6)
		p_box.add_theme_stylebox_override("panel", pb_st)
		conn_hbox.add_child(p_box)

		var pv = VBoxContainer.new()
		pv.set_anchors_preset(Control.PRESET_FULL_RECT)
		pv.offset_left = 10
		pv.offset_top = 8
		pv.offset_right = -10
		pv.offset_bottom = -8
		pv.add_theme_constant_override("separation", 4)
		p_box.add_child(pv)

		var slbl = Label.new()
		slbl.text = "UJUNG %s (8P8C MODULAR PLUG)" % side
		slbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slbl.add_theme_font_size_override("font_size", 11)
		slbl.add_theme_color_override("font_color", Color(0.35, 0.85, 1.0))
		pv.add_child(slbl)

		var pa = s4_active_cable.end_a["pinout"] if side == "A" else s4_active_cable.end_b["pinout"]
		for i in range(8):
			var r = HBoxContainer.new()
			r.add_theme_constant_override("separation", 8)
			pv.add_child(r)

			var wid = pa[i] if i < pa.size() else ""
			var col = LANSimulator.WIRE_INFO[wid]["color"] if LANSimulator.WIRE_INFO.has(wid) else Color.GRAY
			var wnm = LANSimulator.WIRE_INFO[wid]["name"] if LANSimulator.WIRE_INFO.has(wid) else "--"

			var c_rect = ColorRect.new()
			c_rect.custom_minimum_size = Vector2(16, 12)
			c_rect.color = col
			r.add_child(c_rect)

			var l = Label.new()
			l.text = "Pin %d: %s (%s)" % [i + 1, wnm, wid]
			l.add_theme_font_size_override("font_size", 10)
			r.add_child(l)

	var btn_close = Button.new()
	btn_close.text = "[ TUTUP INSPEKSI MAKRO ]"
	btn_close.custom_minimum_size = Vector2(0, 32)
	_style_industrial_button(btn_close, Color(0.18, 0.22, 0.28), Color(0.35, 0.55, 0.85), Color(0.9, 0.95, 1.0))
	btn_close.pressed.connect(func(): modal.visible = false)
	mv.add_child(btn_close)

func _cta_pulse(btn: Control) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	btn.pivot_offset = btn.size * 0.5
	var tw := create_tween()
	tw.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.12).set_trans(Tween.TRANS_SINE)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_SINE)

func _add_cta_spacer(v: VBoxContainer) -> void:
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.size_flags_stretch_ratio = 0.25
	v.add_child(sp)

func _on_claim_reward_pressed() -> void:
	if is_reward_claimed:
		_on_quest_complete_overlay_closed()
		return
	is_reward_claimed = true
	if btn_claim_reward:
		btn_claim_reward.disabled = false
		if current_step == 5:
			btn_claim_reward.text = "[ SELURUH TAHAP SELESAI - LIHAT KREDIT TAMAT >> ]"
		else:
			btn_claim_reward.text = "[ REWARD TERKLAIM - KEMBALI KE KAMAR KOSAN >> ]"
	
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
	if not _victory_overlay_triggered:
		_victory_overlay_triggered = true
		_show_quest_complete(5, "Interkoneksi Dual Laptop Backbone NOC")

	if current_step == 5:
		lbl_ping_summary.text = "PRAKTIKUM SELESAI! +1 Tiket diterima. Seluruh 5 Tahap Praktikum Tuntas!"
	else:
		lbl_ping_summary.text = "PRAKTIKUM SELESAI! +1 Tiket diterima. Kembali ke kamar kosan untuk beristirahat."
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
3. [b]Tahap 3 - Penyisipan RJ-45 & Crimping Ratchet:[/b]
   • [b]Ukur & Potong:[/b] Pastikan sisa kawat tak berjaket 12-14 mm (kupas <12 mm = pin tidak sentuh tembaga; >14 mm = jaket di luar strain relief).
   • [b]Urut Kawat:[/b] Verifikasi susunan 8 kawat sesuai standar T568A / T568B.
   • [b]Sisipkan:[/b] Dorong kawat hingga 100% mentok ke ujung pin emas transparan modular jack 8P8C.
   • [b]Crimp Ratchet:[/b] Tarik tuas tang crimper hingga ratchet lock (85-100%). Tekanan kurang membuat tuas membal; tekanan berlebih (>105%) meretakkan klip pengunci.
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
