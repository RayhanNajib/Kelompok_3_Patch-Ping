# ==============================================================================
# LANSimulator.gd
# Modul Simulasi Pengujian Kontinuitas Kabel LAN 8P8C (RJ-45)
# Standar Praktikum TKJ (Teknik Komputer & Jaringan) SMK
# ==============================================================================
class_name LANSimulator
extends RefCounted

# Definisi standar susunan pinout kawat (kompatibel penuh dengan WiringWorkbench.gd)
const T568B_PINOUT: Array[String] = [
	"white_orange", "orange", "white_green", "blue", "white_blue", "green", "white_brown", "brown"
]
const T568A_PINOUT: Array[String] = [
	"white_green", "green", "white_orange", "blue", "white_blue", "orange", "white_brown", "brown"
]

const WIRE_INFO: Dictionary = {
	"white_orange": {"name": "Putih-Oranye", "color": Color(1.0, 0.60, 0.20)},
	"orange":       {"name": "Oranye",       "color": Color(1.0, 0.40, 0.00)},
	"white_green":  {"name": "Putih-Hijau",  "color": Color(0.55, 0.90, 0.55)},
	"blue":         {"name": "Biru",         "color": Color(0.15, 0.45, 0.95)},
	"white_blue":   {"name": "Putih-Biru",   "color": Color(0.50, 0.75, 1.00)},
	"green":        {"name": "Hijau",        "color": Color(0.10, 0.75, 0.20)},
	"white_brown":  {"name": "Putih-Cokelat","color": Color(0.80, 0.65, 0.50)},
	"brown":        {"name": "Cokelat",      "color": Color(0.55, 0.30, 0.15)},
	# Alias short names
	"wh_or": {"name": "Putih-Oranye", "color": Color(1.0, 0.60, 0.20)},
	"or":    {"name": "Oranye",       "color": Color(1.0, 0.40, 0.00)},
	"wh_gr": {"name": "Putih-Hijau",  "color": Color(0.55, 0.90, 0.55)},
	"bl":    {"name": "Biru",         "color": Color(0.15, 0.45, 0.95)},
	"wh_bl": {"name": "Putih-Biru",   "color": Color(0.50, 0.75, 1.00)},
	"gr":    {"name": "Hijau",        "color": Color(0.10, 0.75, 0.20)},
	"wh_br": {"name": "Putih-Cokelat","color": Color(0.80, 0.65, 0.50)},
	"br":    {"name": "Cokelat",      "color": Color(0.55, 0.30, 0.15)}
}

static func normalize_wire_id(wid: String) -> String:
	match wid:
		"wh_or", "white_orange": return "white_orange"
		"or", "orange": return "orange"
		"wh_gr", "white_green": return "white_green"
		"bl", "blue": return "blue"
		"wh_bl", "white_blue": return "white_blue"
		"gr", "green": return "green"
		"wh_br", "white_brown": return "white_brown"
		"br", "brown": return "brown"
		_: return wid

# ------------------------------------------------------------------------------
# Struktur Data Representasi Kabel Fisik
# ------------------------------------------------------------------------------
class CableModel:
	var id: String = "player_cable"
	var label: String = "Kabel Praktikan (Tahap 3)"
	var declared_type: String = "T568B"
	
	var end_a: Dictionary = {}
	var end_b: Dictionary = {}
	
	var wires_continuity: Array[bool] = [true, true, true, true, true, true, true, true]
	var short_groups: Array = []
	var hidden_faults: Array[String] = []

	func _init() -> void:
		end_a = {
			"pinout": T568B_PINOUT.duplicate(),
			"clip_cracked": false,
			"crimp_pct": 95.0,
			"jacket_in_strain_relief": true,
			"contact_ok": [true, true, true, true, true, true, true, true],
			"orientation_ok": true
		}
		end_b = {
			"pinout": T568B_PINOUT.duplicate(),
			"clip_cracked": false,
			"crimp_pct": 95.0,
			"jacket_in_strain_relief": true,
			"contact_ok": [true, true, true, true, true, true, true, true],
			"orientation_ok": true
		}

# ------------------------------------------------------------------------------
# Factory Helper
# ------------------------------------------------------------------------------
static func create_cable_from_stage3(
	slots_a: Array,
	slots_b: Array,
	crimp_res_a: Dictionary,
	crimp_res_b: Dictionary,
	is_crimped_a: bool,
	is_crimped_b: bool
) -> CableModel:
	var cable = CableModel.new()
	cable.id = "player_stage3_cable"
	cable.label = "Kabel UTP Siswa (Tahap 3)"

	# Setup Ujung A
	var pa: Array[String] = []
	for s in slots_a:
		pa.append(normalize_wire_id(str(s)))
	cable.end_a["pinout"] = pa
	cable.end_a["clip_cracked"] = crimp_res_a.get("clip_cracked", false)
	cable.end_a["crimp_pct"] = crimp_res_a.get("crimp_pressure", 95.0)
	cable.end_a["jacket_in_strain_relief"] = crimp_res_a.get("jacket_locked", true)
	cable.end_a["orientation_ok"] = true

	var contact_a: Array[bool] = []
	var insert_ok_a: bool = crimp_res_a.get("insert_ok", true) and is_crimped_a
	for i in range(8):
		contact_a.append(insert_ok_a and (i < pa.size() and pa[i] != ""))
	cable.end_a["contact_ok"] = contact_a

	# Setup Ujung B
	var pb: Array[String] = []
	for s in slots_b:
		pb.append(normalize_wire_id(str(s)))
	cable.end_b["pinout"] = pb
	cable.end_b["clip_cracked"] = crimp_res_b.get("clip_cracked", false)
	cable.end_b["crimp_pct"] = crimp_res_b.get("crimp_pressure", 95.0)
	cable.end_b["jacket_in_strain_relief"] = crimp_res_b.get("jacket_locked", true)
	cable.end_b["orientation_ok"] = true

	var contact_b: Array[bool] = []
	var insert_ok_b: bool = crimp_res_b.get("insert_ok", true) and is_crimped_b
	for i in range(8):
		contact_b.append(insert_ok_b and (i < pb.size() and pb[i] != ""))
	cable.end_b["contact_ok"] = contact_b

	# Hidden faults
	if cable.end_a["clip_cracked"] or cable.end_b["clip_cracked"]:
		cable.hidden_faults.append("intermittent")
	if not insert_ok_a or not insert_ok_b:
		cable.hidden_faults.append("open_circuit")
	if not cable.end_a["jacket_in_strain_relief"] or not cable.end_b["jacket_in_strain_relief"]:
		cable.hidden_faults.append("loose_jacket")

	return cable

static func create_reference_cable(cable_type: String) -> CableModel:
	var cable = CableModel.new()
	if cable_type == "STRAIGHT":
		cable.id = "ref_straight"
		cable.label = "Kabel Referensi Lab (T568B Straight)"
		cable.end_a["pinout"] = T568B_PINOUT.duplicate()
		cable.end_b["pinout"] = T568B_PINOUT.duplicate()
	elif cable_type == "CROSSOVER":
		cable.id = "ref_crossover"
		cable.label = "Kabel Referensi Lab (T568A-T568B Crossover)"
		cable.end_a["pinout"] = T568A_PINOUT.duplicate()
		cable.end_b["pinout"] = T568B_PINOUT.duplicate()
	elif cable_type == "SPLIT_PAIR":
		cable.id = "ref_split_pair"
		cable.label = "Kabel Distraktor Lab (Split-Pair Trap)"
		var split_pinout = ["white_orange", "orange", "white_blue", "blue", "white_green", "green", "white_brown", "brown"]
		cable.end_a["pinout"] = split_pinout.duplicate()
		cable.end_b["pinout"] = split_pinout.duplicate()
		cable.hidden_faults.append("split_pair")
	return cable

# ------------------------------------------------------------------------------
# Algoritma Langkah Sweep Denyut Pulsa (1-based pin: 1..8)
# ------------------------------------------------------------------------------
static func simulate_sweep_step(
	cable: CableModel,
	master_pin_1based: int,
	is_master_plugged: bool,
	is_remote_plugged: bool,
	is_wiggling: bool = false,
	wiggle_intensity: float = 0.0
) -> Dictionary:
	var res = {
		"master_led": master_pin_1based,
		"remote_leds": [],
		"wire_id": "",
		"wire_name": "",
		"fault_type": "NONE",
		"is_flickering": false,
		"wire_color": Color.WHITE
	}

	if not is_master_plugged:
		res["master_led"] = 0
		return res

	var p_idx = master_pin_1based - 1
	if p_idx < 0 or p_idx >= 8:
		return res

	var raw_wire_id: String = ""
	if p_idx < cable.end_a["pinout"].size():
		raw_wire_id = cable.end_a["pinout"][p_idx]
	var wire_id = normalize_wire_id(raw_wire_id)
	res["wire_id"] = wire_id

	if WIRE_INFO.has(wire_id):
		res["wire_name"] = WIRE_INFO[wire_id]["name"]
		res["wire_color"] = WIRE_INFO[wire_id]["color"]

	if not is_remote_plugged:
		res["fault_type"] = "REMOTE_UNPLUGGED"
		return res

	var contact_a_ok: bool = cable.end_a["contact_ok"][p_idx] if p_idx < cable.end_a["contact_ok"].size() else false
	var continuity_ok: bool = cable.wires_continuity[p_idx] if p_idx < cable.wires_continuity.size() else true

	if not contact_a_ok or not continuity_ok or wire_id == "":
		res["fault_type"] = "OPEN"
		return res

	var active_wire_ids: Array[String] = [wire_id]
	for group in cable.short_groups:
		var normalized_group: Array[String] = []
		for g in group: normalized_group.append(normalize_wire_id(g))
		if wire_id in normalized_group:
			for w in normalized_group:
				if not w in active_wire_ids:
					active_wire_ids.append(w)
			res["fault_type"] = "SHORT"

	var target_remote_pins: Array[int] = []
	for w_search in active_wire_ids:
		for b_idx in range(cable.end_b["pinout"].size()):
			var b_wire = normalize_wire_id(cable.end_b["pinout"][b_idx])
			if b_wire == w_search:
				var contact_b_ok: bool = cable.end_b["contact_ok"][b_idx] if b_idx < cable.end_b["contact_ok"].size() else false
				if contact_b_ok:
					target_remote_pins.append(b_idx + 1)

	if target_remote_pins.is_empty():
		res["fault_type"] = "OPEN"
		return res

	var is_loose: bool = cable.end_a.get("clip_cracked", false) or cable.end_b.get("clip_cracked", false)
	if is_loose and is_wiggling:
		var drop_prob = clampf(wiggle_intensity * 0.75, 0.25, 0.85)
		if randf() < drop_prob:
			res["is_flickering"] = true
			res["fault_type"] = "INTERMITTENT"
			return res

	res["remote_leds"] = target_remote_pins
	return res

# ------------------------------------------------------------------------------
# Deteksi Ground Truth Tipe Kabel
# ------------------------------------------------------------------------------
static func analyze_cable_ground_truth(cable: CableModel) -> Dictionary:
	var pa: Array[String] = []
	for s in cable.end_a["pinout"]: pa.append(normalize_wire_id(s))
	var pb: Array[String] = []
	for s in cable.end_b["pinout"]: pb.append(normalize_wire_id(s))

	var is_pa_b = (pa == T568B_PINOUT)
	var is_pa_a = (pa == T568A_PINOUT)
	var is_pb_b = (pb == T568B_PINOUT)
	var is_pb_a = (pb == T568A_PINOUT)

	var detected_type = "UNKNOWN"
	if (is_pa_b and is_pb_b) or (is_pa_a and is_pb_a):
		detected_type = "STRAIGHT"
	elif (is_pa_a and is_pb_b) or (is_pa_b and is_pb_a):
		detected_type = "CROSSOVER"
	else:
		detected_type = "MISWIRE"

	var has_open: bool = false
	for i in range(8):
		if not cable.end_a["contact_ok"][i] or not cable.end_b["contact_ok"][i]:
			has_open = true
			break

	var has_short: bool = not cable.short_groups.is_empty()
	var has_loose_clip: bool = cable.end_a.get("clip_cracked", false) or cable.end_b.get("clip_cracked", false)
	var has_loose_jacket: bool = (not cable.end_a.get("jacket_in_strain_relief", true)) or (not cable.end_b.get("jacket_in_strain_relief", true))
	var has_split_pair: bool = "split_pair" in cable.hidden_faults

	var primary_fault = "NONE"
	if has_open:
		primary_fault = "OPEN"
	elif has_short:
		primary_fault = "SHORT"
	elif has_split_pair:
		primary_fault = "SPLIT_PAIR"
	elif detected_type == "MISWIRE":
		primary_fault = "MISWIRE"
	elif has_loose_clip:
		primary_fault = "INTERMITTENT"
	elif has_loose_jacket:
		primary_fault = "LOOSE_JACKET"

	return {
		"cable_type": detected_type,
		"primary_fault": primary_fault,
		"has_open": has_open,
		"has_short": has_short,
		"has_loose_clip": has_loose_clip,
		"has_loose_jacket": has_loose_jacket,
		"has_split_pair": has_split_pair
	}

# ------------------------------------------------------------------------------
# Evaluasi Diagnosis Pemain vs Ground Truth (Fase D QC)
# ------------------------------------------------------------------------------
static func evaluate_player_qc(
	cable: CableModel,
	player_chosen_type: String,
	player_chosen_diagnosis: String,
	target_job_sheet: String,
	rotations_observed: int
) -> Dictionary:
	var gt = analyze_cable_ground_truth(cable)
	var notes: Array[String] = []
	var score: int = 100
	var passed: bool = false
	var penalty_narrative: String = ""

	var matches_target: bool = (gt["cable_type"] == target_job_sheet)
	var type_correct: bool = (player_chosen_type == gt["cable_type"])

	var diag_map = {
		"SEMPURNA": "NONE",
		"OPEN": "OPEN",
		"MISWIRE": "MISWIRE",
		"SHORT": "SHORT",
		"INTERMITTENT": "INTERMITTENT",
		"SPLIT_PAIR": "SPLIT_PAIR",
		"LOOSE_JACKET": "LOOSE_JACKET"
	}
	var mapped_player_diag = diag_map.get(player_chosen_diagnosis, player_chosen_diagnosis)
	var diag_correct: bool = (mapped_player_diag == gt["primary_fault"])

	if rotations_observed < 2:
		notes.append("Peringatan SOP: Pengamatan belum mencapai 2 putaran sekuens penuh.")
		score -= 10

	if gt["has_open"] or gt["has_short"] or gt["cable_type"] == "MISWIRE" or gt["has_loose_clip"] or gt["has_split_pair"]:
		if player_chosen_diagnosis == "SEMPURNA":
			passed = false
			score = maxi(0, score - 60)
			penalty_narrative = "BAHAYA PORT AKTIF: Anda meluluskan kabel yang mengalami gangguan fisik! Kabel korslet/terputus dapat merusak transceiver switch atau port NIC."
			notes.append("Kesalahan Fatal: Meluluskan kabel cacat (%s)." % gt["primary_fault"])
		else:
			if diag_correct:
				score = maxi(50, score)
				notes.append("Diagnosa Tepat: Siswa berhasil mengidentifikasi cacat %s pada kabel." % gt["primary_fault"])
				passed = false
			else:
				score = maxi(20, score - 30)
				notes.append("Salah Diagnosa: Cacat sebenarnya adalah %s, bukan %s." % [gt["primary_fault"], player_chosen_diagnosis])
				passed = false
	else:
		if gt["has_loose_jacket"]:
			if player_chosen_diagnosis in ["LOOSE_JACKET", "SEMPURNA"]:
				passed = matches_target
				notes.append("LULUS DENGAN CATATAN: Kawat terhubung 100%, tetapi jaket kabel lepas dari strain relief.")
				score -= 10
			else:
				passed = false
				score -= 25
				notes.append("Siswa mendiagnosa cacat palsu pada kabel yang sebenarnya fungsional.")
		else:
			if diag_correct and type_correct:
				passed = matches_target
				if not matches_target:
					penalty_narrative = "REJECT JOB SHEET: Kabel sehat, tetapi target praktikum meminta %s, bukan %s." % [target_job_sheet, gt["cable_type"]]
					notes.append("Tipe kabel tidak sesuai pesanan job sheet.")
				else:
					notes.append("SERTIFIKASI 100%: Kabel memenuhi standar EIA/TIA-568.")
			else:
				score -= 30
				notes.append("Siswa salah mengidentifikasi kabel sehat sebagai cacat.")
				passed = false

	var result = {
		"passed": passed,
		"cableType": gt["cable_type"].to_lower(),
		"matchesTarget": matches_target,
		"diagnosisCorrect": diag_correct,
		"notes": notes,
		"score": score,
		"attempts": 1,
		"rotationsObserved": rotations_observed,
		"penaltyNarrative": penalty_narrative
	}
	return result

# ------------------------------------------------------------------------------
# Pure Function: compute_link(cable, mdix_enabled, topology)
# Standar Evaluasi Fisik & Data-Link Layer (Tahap 5)
# ------------------------------------------------------------------------------
static func compute_link(cable: CableModel, mdix_enabled: bool, topology: String = "pc_to_pc") -> Dictionary:
	var res = {
		"link_up": false,
		"speed_mbps": 0,
		"loss_pct": 100.0,
		"jitter_ms": 0.0,
		"duplex": "Half",
		"reason": "Kabel belum terhubung",
		"cable_type": "UNKNOWN"
	}
	if cable == null:
		res["reason"] = "Objek kabel tidak terdeteksi."
		return res

	# 1. Evaluasi Tipe Kabel
	var gt = analyze_cable_ground_truth(cable)
	var c_type = gt.get("cable_type", "MISWIRE")
	res["cable_type"] = c_type

	# 2. Cek Kawat Primer Data 10/100 Mbps (Pin 1, 2, 3, 6)
	var end_a = cable.end_a
	var end_b = cable.end_b
	var wires_ok = cable.wires_continuity

	var data_pins = [0, 1, 2, 5] # 0-indexed untuk pin 1, 2, 3, 6
	var data_ok = true
	var contact_a = end_a.get("contact_ok", [true, true, true, true, true, true, true, true])
	var contact_b = end_b.get("contact_ok", [true, true, true, true, true, true, true, true])

	for p in data_pins:
		if p < wires_ok.size() and not wires_ok[p]:
			data_ok = false
			break
		if p < contact_a.size() and not contact_a[p]:
			data_ok = false
			break
		if p < contact_b.size() and not contact_b[p]:
			data_ok = false
			break

	if not data_ok:
		res["link_up"] = false
		res["speed_mbps"] = 0
		res["loss_pct"] = 100.0
		res["reason"] = "Kawat data primer (pin 1, 2, 3, atau 6) putus / kontak tembaga tidak menembus kawat (Open Circuit)."
		return res

	# 3. Evaluasi Topologi & Auto-MDIX
	if c_type == "MISWIRE":
		res["link_up"] = false
		res["speed_mbps"] = 0
		res["loss_pct"] = 100.0
		res["reason"] = "Susunan kawat acak (Miswire) tidak memenuhi standar TIA/EIA-568. Sinyal TX/RX terfragmentasi."
		return res

	if topology == "pc_to_pc":
		if c_type == "STRAIGHT" and not mdix_enabled:
			res["link_up"] = false
			res["speed_mbps"] = 0
			res["loss_pct"] = 100.0
			res["reason"] = "Bentrok TX/RX: Hubungan Peer-to-Peer antar dua PC tanpa Auto-MDIX membutuhkan kabel CROSSOVER!"
			return res
	elif topology == "pc_to_switch":
		if c_type == "CROSSOVER" and not mdix_enabled:
			res["link_up"] = false
			res["speed_mbps"] = 0
			res["loss_pct"] = 100.0
			res["reason"] = "Hubungan PC ke Switch tanpa Auto-MDIX membutuhkan kabel STRAIGHT-THROUGH!"
			return res

	# 4. Link Berhasil Naik (Link Up) - Evaluasi Kecepatan (Gigabit vs Fast Ethernet)
	var gigabit_pins = [3, 4, 6, 7] # 0-indexed untuk pin 4, 5, 7, 8
	var gigabit_ok = true
	for p in gigabit_pins:
		if p < wires_ok.size() and not wires_ok[p]:
			gigabit_ok = false
			break
		if p < contact_a.size() and not contact_a[p]:
			gigabit_ok = false
			break
		if p < contact_b.size() and not contact_b[p]:
			gigabit_ok = false
			break

	res["link_up"] = true
	res["duplex"] = "Full"

	if gigabit_ok:
		res["speed_mbps"] = 1000
		res["reason"] = "Negosiasi Gigabit Ethernet 1000 Mbps Full Duplex berhasil (8 kawat prima)."
	else:
		res["speed_mbps"] = 100
		res["reason"] = "Kawat pin 4/5/7/8 bermasalah. Kecepatan diturunkan (fallback) ke Fast Ethernet 100 Mbps."

	# 5. Evaluasi Cacat Fisik: Klip Patah, Over-crimp
	var is_cracked = end_a.get("clip_cracked", false) or end_b.get("clip_cracked", false)
	var is_overcrimp = end_a.get("crimp_pct", 95.0) > 105.0 or end_b.get("crimp_pct", 95.0) > 105.0

	if is_cracked:
		res["loss_pct"] = 35.0
		res["jitter_ms"] = 28.0
		res["reason"] += " [PERINGATAN]: Klip pengunci RJ-45 patah! Kontak port bergoyang (intermittent packet loss ~35%)."
	elif is_overcrimp:
		res["loss_pct"] = 15.0
		res["jitter_ms"] = 14.0
		res["reason"] += " [PERINGATAN]: Tekanan crimp berlebih (>105% over-crimp); resistansi pin tembaga memicu jitter sinyal."
	else:
		res["loss_pct"] = 0.0
		res["jitter_ms"] = 0.4

	return res

