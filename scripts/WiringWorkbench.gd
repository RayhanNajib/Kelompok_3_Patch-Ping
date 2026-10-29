extends Control
class_name WiringWorkbench

# Standar Urutan Kawat TIA/EIA
const T568A: Array[String] = [
	"white_green", "green", "white_orange", "blue",
	"white_blue", "orange", "white_brown", "brown"
]

const T568B: Array[String] = [
	"white_orange", "orange", "white_green", "blue",
	"white_blue", "green", "white_brown", "brown"
]

const COLOR_MAP: Dictionary = {
	"white_green": Color(0.85, 0.95, 0.85),
	"green": Color(0.18, 0.5, 0.2),
	"white_orange": Color(1.0, 0.9, 0.8),
	"orange": Color(0.95, 0.45, 0.0),
	"white_blue": Color(0.85, 0.92, 1.0),
	"blue": Color(0.1, 0.4, 0.75),
	"white_brown": Color(0.95, 0.9, 0.85),
	"brown": Color(0.45, 0.3, 0.25),
	"": Color(0.2, 0.25, 0.3)
}

# State Workbench
var current_slots: Array = ["", "", "", "", "", "", "", ""]
var is_crimped: bool = false
var strip_length_mm: float = 13.0 # Panjang kupasan jaket ideal: 12-14 mm
var crimp_pressure_pct: float = 100.0 # Tekanan crimping: 100%

signal pinout_tested(result: Dictionary)
signal crimp_completed(success: bool)

func _ready() -> void:
	print("[WiringWorkbench] Inisialisasi meja kerja wiring RJ-45.")
	_setup_ui_connections()
	_update_slot_display()

func _setup_ui_connections() -> void:
	if has_node("BtnBack"):
		get_node("BtnBack").pressed.connect(_on_btn_back_pressed)
	if has_node("BtnPresetA"):
		get_node("BtnPresetA").pressed.connect(_on_btn_preset_a_pressed)
	if has_node("BtnPresetB"):
		get_node("BtnPresetB").pressed.connect(_on_btn_preset_b_pressed)
	if has_node("BtnCrimp"):
		get_node("BtnCrimp").pressed.connect(_on_btn_crimp_pressed)
	if has_node("BtnTest"):
		get_node("BtnTest").pressed.connect(_on_btn_test_pressed)
	if has_node("BtnReset"):
		get_node("BtnReset").pressed.connect(_on_btn_reset_pressed)

func _on_btn_back_pressed() -> void:
	_play_sfx("SFXClick")
	print("[WiringWorkbench] Kembali ke Menu Utama...")
	get_tree().change_scene_to_file("res://src/scenes/main_menu/main_menu.tscn")

func _on_btn_preset_a_pressed() -> void:
	_play_sfx("SFXClick")
	for i in range(8):
		current_slots[i] = T568A[i]
	is_crimped = false
	_set_status("Preset Standar EIA/TIA-568A dimuat ke dalam 8 pin. Siap untuk dicrimp.")
	_update_slot_display()

func _on_btn_preset_b_pressed() -> void:
	_play_sfx("SFXClick")
	for i in range(8):
		current_slots[i] = T568B[i]
	is_crimped = false
	_set_status("Preset Standar EIA/TIA-568B dimuat ke dalam 8 pin (Standar Lab). Siap untuk dicrimp.")
	_update_slot_display()

func _on_btn_crimp_pressed() -> void:
	var validation = validate_end(current_slots)
	if not validation["is_complete"]:
		_play_sfx("SFXTestFail")
		_set_status("Gagal Crimp: Masih ada pin yang kosong! Lengkapi 8 kawat tembaga terlebih dahulu.")
		return
	is_crimped = true
	_play_sfx("SFXCrimp")
	_set_status("Konektor RJ-45 Berhasil Dicrimp! Pin tembaga terkunci permanen pada jaket kabel.")
	crimp_completed.emit(true)

func _on_btn_test_pressed() -> void:
	if not is_crimped:
		_play_sfx("SFXTestFail")
		_set_status("Peringatan Pengujian: Kabel belum dicrimp! Lakukan crimp konektor sebelum uji tester.")
		return
		
	var validation = validate_end(current_slots)
	pinout_tested.emit(validation)
	
	if validation["is_valid"]:
		_play_sfx("SFXTestPass")
		var report = "HASIL UJI TESTER [LULUS / PASS]:\n"
		report += "- Standar Terdeteksi: " + validation["standard"] + "\n"
		report += "- Integritas Sinyal: " + str(validation["signal_integrity"]) + "% (Optimal 1000BASE-T Gigabit)\n"
		report += "- Crosstalk NEXT/FEXT: " + str(validation["crosstalk_noise"]) + " dB (Memenuhi Syarat Cat6)\n"
		report += "- Status Koneksi: Siap disambungkan ke Switch Hub atau PC Workstation!"
		_set_status(report)
	else:
		_play_sfx("SFXTestFail")
		var err_str = ", ".join(validation["errors"])
		_set_status("HASIL UJI TESTER [GAGAL / FAIL]:\n" + err_str)

func _on_btn_reset_pressed() -> void:
	_play_sfx("SFXCut")
	clear_slots()
	_set_status("Kabel dipotong dan direset. Meja kerja siap untuk wiring baru.")
	_update_slot_display()

func _set_status(text: String) -> void:
	if has_node("StatusPanel/StatusLabel"):
		var lbl = get_node("StatusPanel/StatusLabel") as Label
		lbl.text = text

func _update_slot_display() -> void:
	if not has_node("PinSlotsContainer"):
		return
	var container = get_node("PinSlotsContainer")
	for i in range(8):
		var slot_node = container.get_node_or_null("Slot" + str(i + 1))
		if slot_node:
			var w_name = current_slots[i]
			var col = COLOR_MAP.get(w_name, Color(0.2, 0.25, 0.3))
			slot_node.self_modulate = col
			var lbl = slot_node.get_node_or_null("Label")
			if lbl:
				lbl.text = str(i + 1) + "\n" + (w_name.replace("white_", "W-").substr(0, 4).to_upper() if w_name != "" else "-")

func _play_sfx(node_name: String) -> void:
	if not is_inside_tree():
		return
	if has_node(node_name):
		var p = get_node(node_name) as AudioStreamPlayer
		if p and p.stream:
			p.play()

func set_pin_slot(slot_idx: int, wire_name: String) -> bool:
	if slot_idx < 0 or slot_idx >= 8:
		push_error("Slot pinout index out of bounds: " + str(slot_idx))
		return false
	current_slots[slot_idx] = wire_name
	return true

func clear_slots() -> void:
	current_slots = ["", "", "", "", "", "", "", ""]
	is_crimped = false

func validate_end(slots: Array) -> Dictionary:
	var result: Dictionary = {
		"is_complete": true,
		"standard": "NONE",
		"is_valid": false,
		"errors": [],
		"signal_integrity": 100.0,
		"crosstalk_noise": 0.0
	}
	
	if slots.size() != 8:
		result["is_complete"] = false
		result["errors"].append("Jumlah pin tidak berjumlah 8.")
		result["signal_integrity"] = 0.0
		return result
		
	for i in range(8):
		if slots[i] == "":
			result["is_complete"] = false
			result["errors"].append("Pin " + str(i + 1) + " masih kosong (Open Circuit).")
			
	if not result["is_complete"]:
		result["signal_integrity"] = 0.0
		return result
		
	# Periksa kecocokan T568B
	var match_b: bool = true
	for i in range(8):
		if slots[i] != T568B[i]:
			match_b = false
			break
			
	# Periksa kecocokan T568A
	var match_a: bool = true
	for i in range(8):
		if slots[i] != T568A[i]:
			match_a = false
			break
			
	if match_b:
		result["standard"] = "T568B"
		result["is_valid"] = true
	elif match_a:
		result["standard"] = "T568A"
		result["is_valid"] = true
	else:
		result["standard"] = "INVALID"
		result["is_valid"] = false
		result["errors"].append("Urutan pinout salah (Bukan T568A maupun T568B).")
		result["signal_integrity"] = 25.0
		return result
		
	# Hitung faktor kualitas fisik
	# Toleransi kupas: 12.0 mm - 14.0 mm
	if strip_length_mm > 14.0:
		var excess: float = strip_length_mm - 14.0
		result["crosstalk_noise"] += excess * 5.0
		result["signal_integrity"] -= excess * 5.0
		result["errors"].append("Kupasan PVC terlalu panjang, memicu crosstalk (NEXT/FEXT).")
	elif strip_length_mm < 12.0:
		result["signal_integrity"] -= 20.0
		result["errors"].append("Kupasan PVC terlalu pendek, kontak tembaga tidak maksimal.")
		
	if crimp_pressure_pct < 85.0:
		result["signal_integrity"] -= 30.0
		result["errors"].append("Tekanan crimping kurang, pin RJ-45 belum menusuk tembaga.")
	elif crimp_pressure_pct > 105.0:
		result["signal_integrity"] -= 15.0
		result["errors"].append("Tekanan crimping berlebih, pengunci konektor retak.")
		
	result["signal_integrity"] = clampf(result["signal_integrity"], 0.0, 100.0)
	return result

func evaluate_cable(side_a: Array, side_b: Array, intended_connection: String) -> Dictionary:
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
		eval_res["verdict"] = "Kabel cacat fisik/sirkuit putus."
		return eval_res
		
	if res_a["standard"] == res_b["standard"]:
		eval_res["cable_type"] = "STRAIGHT_THROUGH"
	else:
		eval_res["cable_type"] = "CROSSOVER"
		
	# Validasi kesesuaian port
	if intended_connection == "pc_to_switch":
		if eval_res["cable_type"] == "STRAIGHT_THROUGH":
			eval_res["is_functional"] = true
			eval_res["verdict"] = "Koneksi PC ke Switch optimal (Straight-Through terverifikasi)."
		else:
			eval_res["is_functional"] = false
			eval_res["verdict"] = "Mismatch: PC ke Switch membutuhkan kabel Straight-Through."
	elif intended_connection == "switch_to_switch":
		if eval_res["cable_type"] == "CROSSOVER":
			eval_res["is_functional"] = true
			eval_res["verdict"] = "Koneksi Switch ke Switch optimal (Crossover terverifikasi)."
		else:
			eval_res["is_functional"] = false
			eval_res["verdict"] = "Mismatch: Uplink Switch ke Switch membutuhkan kabel Crossover."
			
	var avg_integrity: float = (res_a["signal_integrity"] + res_b["signal_integrity"]) / 2.0
	eval_res["latency_overhead_ms"] = (100.0 - avg_integrity) * 0.1
	return eval_res
