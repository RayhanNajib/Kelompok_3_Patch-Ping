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

# State Workbench
var current_slots: Array = ["", "", "", "", "", "", "", ""]
var is_crimped: bool = false
var strip_length_mm: float = 13.0 # Panjang kupasan jaket ideal: 12-14 mm
var crimp_pressure_pct: float = 100.0 # Tekanan crimping: 100%

signal pinout_tested(result: Dictionary)
signal crimp_completed(success: bool)

func _ready() -> void:
	print("[WiringWorkbench] Inisialisasi meja kerja wiring RJ-45.")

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
