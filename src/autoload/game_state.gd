extends Node

# Singleton GameState - Siklus Harian, Tiket, Inventori, Alat & Quest.
# Aturan inti:
#   5 QUEST = 5 TAHAP WORKBENCH (stage 1..5).
#   1 HARI = 1 QUEST = 1 TIKET. Tanggal cuma maju kalau tidur di kasur kosan.
#   SEMUA ALAT TERKUNCI. Ticket pertama WAJIB dibelanjakan di SHOP.
#   Quest tahap N tidak bisa diambil sebelum alat wajib tahap N dimiliki.

signal day_changed(new_day: int)
signal tickets_changed(new_tickets: int)
signal outfit_changed(new_outfit: String)
signal status_changed()
signal quest_updated()
signal objectives_changed()
signal quest_completed_event(stage: int, title: String)

var day: int = 1
var unlocked_stage: int = 1
var tickets: int = 1 # Opsi awal: 1 tiket untuk beli alat pertama di shop
var energy: int = 100
var outfit: String = "pajamas" # "pajamas" atau "technician"
var is_showered: bool = false
var has_eaten: bool = false
var tutorial_seen: bool = false

# ---------------------------------------------------------------------------
# ALAT WORKBENCH - semuanya terkunci di awal, harus dibeli di shop.
# ---------------------------------------------------------------------------
const TOOL_PRICES: Dictionary = {
	"stripper": 1,
	"cutter": 1,
	"crimper": 1,
	"tester": 1,
	"switch": 1,
}

# Alat mana dipakai di tahap berapa (sekaligus syarat buka quest tahap itu).
const TOOL_STAGE: Dictionary = {
	"stripper": 1,
	"cutter": 2,
	"crimper": 3,
	"tester": 4,
	"switch": 5,
}

const TOOL_LABELS: Dictionary = {
	"stripper": "Tang Pengupas Kabel UTP",
	"cutter": "Tang Pemotong Flush Cut",
	"crimper": "Tang Crimping RJ-45 8P8C",
	"tester": "LAN Cable Tester 8-Pin",
	"switch": "Switch Hub Gigabit 8-Port",
}

# Ikon alat - dipakai kartu shop & papan quest.
const TOOL_ICONS: Dictionary = {
	"stripper": "res://assets/sprites/workbench/tools/tool_stripper_idle.png",
	"cutter": "res://assets/sprites/workbench/tools/tool_flush_cutter_idle.png",
	"crimper": "res://assets/sprites/workbench/tools/tool_crimper_idle.png",
	"tester": "res://assets/sprites/workbench/tools/lan_tester_master_ok.png",
	"switch": "res://assets/sprites/workbench/tools/lan_switch_idle.png",
}

var owned_tools: Dictionary = {
	"stripper": false,
	"cutter": false,
	"crimper": false,
	"tester": false,
	"switch": false,
}

var inventory: Dictionary = {
	"utp_cable": 15, # meter
	"rj45": 10,      # pcs
	"coffee": 1,     # item pemulih stamina
}

# ---------------------------------------------------------------------------
# KATALOG SHOP - kartu alat berikon + komponen + konsumsi.
# ---------------------------------------------------------------------------
var shop_catalog: Array[Dictionary] = [
	{
		"id": "tool_stripper",
		"name": "Tang Pengupas Kabel UTP",
		"category": "[ALAT WAJIB]",
		"desc": "Cable stripper presisi untuk mengupas jaket PVC luar kabel UTP tanpa melukai 8 konduktor tembaga di dalamnya.",
		"specs": [
			"Dipakai di: Tahap 1 (Kupas & Urai)",
			"Mata Pisau: SK5 Baja Karbon Presisi",
			"Pengaturan: 3 Level Kedalaman Kupas",
			"+ WAJIB dibeli untuk membuka Quest Tahap 1"
		],
		"price": 1,
		"tool_key": "stripper",
		"icon": "res://assets/sprites/workbench/tools/tool_stripper_idle.png",
		"preview_image": "res://assets/sprites/workbench/tools/tool_stripper_idle.png"
	},
	{
		"id": "tool_cutter",
		"name": "Tang Pemotong Flush Cut",
		"category": "[ALAT]",
		"desc": "Flush cutter untuk memotong ujung konduktor rata sempurna 12mm sebelum disisipkan ke modul RJ-45.",
		"specs": [
			"Dipakai di: Tahap 2 (Susun & Potong)",
			"Mata Potong: Flush Presisi 0.5mm",
			"+ Wajib untuk membuka Quest Tahap 2"
		],
		"price": 1,
		"tool_key": "cutter",
		"icon": "res://assets/sprites/workbench/tools/tool_flush_cutter_idle.png",
		"preview_image": "res://assets/sprites/workbench/tools/tool_flush_cutter_idle.png"
	},
	{
		"id": "tool_crimper",
		"name": "Tang Crimping RJ-45 8P8C",
		"category": "[ALAT]",
		"desc": "Tang crimping dengan rahang 8P8C untuk mengunci pin kuningan modul RJ-45 ke konduktor kabel secara permanen.",
		"specs": [
			"Dipakai di: Tahap 3 (Sisip & Crimp)",
			"Rahang: 8P8C / 6P6C Ratchet",
			"+ Wajib untuk membuka Quest Tahap 3"
		],
		"price": 1,
		"tool_key": "crimper",
		"icon": "res://assets/sprites/workbench/tools/tool_crimper_idle.png",
		"preview_image": "res://assets/sprites/workbench/tools/tool_crimper_idle.png"
	},
	{
		"id": "tool_tester",
		"name": "LAN Cable Tester 8-Pin",
		"category": "[ALAT]",
		"desc": "Alat uji kontinuitas 8 pin dengan indikator LED Master & Remote untuk memastikan urutan pin tidak silang.",
		"specs": [
			"Dipakai di: Tahap 4 (LAN Tester)",
			"Indikator: 8 LED Master + 8 LED Remote",
			"+ Wajib untuk membuka Quest Tahap 4"
		],
		"price": 1,
		"tool_key": "tester",
		"icon": "res://assets/sprites/workbench/lan_tester.png",
		"preview_image": "res://assets/sprites/workbench/lan_tester.png"
	},
	{
		"id": "tool_switch",
		"name": "Switch Hub Gigabit 8-Port",
		"category": "[PERANGKAT AKTIF]",
		"desc": "Switch hub jaringan 8 port Gigabit 1000BASE-T Auto MDI/MDI-X untuk interkoneksi perangkat workstation NOC.",
		"specs": [
			"Dipakai di: Tahap 5 (Interkoneksi PC & Ping)",
			"Port: 8x RJ-45 Gigabit Auto-MDIX",
			"Throughput: 1000 Mbps Non-Blocking",
			"+ Wajib untuk membuka Quest Tahap 5"
		],
		"price": 1,
		"tool_key": "switch",
		"icon": "res://assets/sprites/workbench/tools/lan_switch_idle.png",
		"preview_image": "res://assets/sprites/workbench/tools/lan_switch_link.png"
	},
	{
		"id": "rj45_pack",
		"name": "Pack RJ-45 Cat5e/6 (10 pcs)",
		"category": "[LOGISTIK GRATIS]",
		"desc": "Konektor modular 8P8C polikarbonat transparan dengan 8 pin kontak kuningan lapis emas 50u.",
		"specs": [
			"Standar: TIA/EIA-568-B & 568-A",
			"Pin: 8 Bilah Kuningan Lapis Emas 50u",
			"Housing: Polikarbonat Bening Transparan",
			"+ Refill stok gratis dari kantor NOC"
		],
		"price": 0,
		"item_key": "rj45",
		"amount": 10,
		"icon": "res://assets/sprites/items/icon_rj45.png",
		"preview_image": "res://assets/sprites/items/preview_rj45_cable.png"
	},
	{
		"id": "cable_pack",
		"name": "Kabel UTP Cat5e Ecer (10m)",
		"category": "[LOGISTIK GRATIS]",
		"desc": "Kabel unshielded twisted pair 4-pair tembaga murni 24 AWG dengan jaket isolator PVC biru.",
		"specs": [
			"Tipe: Unshielded Twisted Pair (UTP)",
			"Kategori: Cat5e High Performance",
			"Konduktor: 4 Pasang Urat Tembaga 24 AWG",
			"+ Refill stok gratis dari kantor NOC"
		],
		"price": 0,
		"item_key": "utp_cable",
		"amount": 10,
		"icon": "res://assets/sprites/items/icon_cat6_cable.png",
		"preview_image": "res://assets/sprites/items/preview_rj45_cable.png"
	},
	{
		"id": "coffee_cup",
		"name": "Kopi Kapal Api Panas",
		"category": "[KONSUMSI GRATIS]",
		"desc": "Secangkir kopi robusta hitam pekat panas dengan sachet Kapal Api khas teknisi lembur.",
		"specs": [
			"Komposisi: Biji Kopi Robusta + Gula Tebu",
			"Suhu Seduh: 92 Derajat Celcius Panas",
			"+ Disediakan gratis di pantry kantor NOC"
		],
		"price": 0,
		"item_key": "coffee",
		"amount": 1,
		"icon": "res://assets/sprites/items/icon_coffee.png",
		"preview_image": "res://assets/sprites/items/preview_coffee.png"
	},
]

# ---------------------------------------------------------------------------
# DATABASE 5 QUEST = 5 TAHAP. requires_tool = syarat alat sebelum bisa diambil.
# ---------------------------------------------------------------------------
var quest_templates: Array[Dictionary] = [
	{
		"title": "Perbaikan Patch Cord Server Database",
		"client": "PT. Data Nusantara (Lantai 3)",
		"desc": "Kabel patch Switch-to-Server putus. Kupas jaket PVC dan urai lilitan twisted pair sebagai langkah awal rakitan kabel Straight EIA/TIA-568B.",
		"standard_needed": "EIA/TIA-568B",
		"cable_type": "Straight-Through",
		"ticket_reward": 1,
		"stage": 1,
		"req_cable": 2,
		"req_rj45": 2,
		"requires_tool": "stripper"
	},
	{
		"title": "Koneksi Uplink Lab Komputer",
		"client": "SMK Telkom Informatika",
		"desc": "Susun 8 konduktor sesuai urutan pin T568A lalu potong rata 12mm dengan flush cutter agar kabel siap masuk modul laboratorium TKJ.",
		"standard_needed": "EIA/TIA-568A",
		"cable_type": "Straight-Through",
		"ticket_reward": 1,
		"stage": 2,
		"req_cable": 3,
		"req_rj45": 2,
		"requires_tool": "cutter"
	},
	{
		"title": "Troubleshooting Gateway Router Utama",
		"client": "Gedung Kantor Pusat",
		"desc": "Router gateway packet loss tinggi karena modul RJ-45 longgar. Sisipkan konduktor ke modul 8P8C dan kunci permanen dengan tang crimping.",
		"standard_needed": "EIA/TIA-568B",
		"cable_type": "Straight-Through",
		"ticket_reward": 1,
		"stage": 3,
		"req_cable": 2,
		"req_rj45": 2,
		"requires_tool": "crimper"
	},
	{
		"title": "Uji Kontinuitas 8-Pin Studio Kreatif",
		"client": "Studio Kreatif FilesXins",
		"desc": "Verifikasi kontinuitas 8 pin dengan LAN tester Master & Remote. Pastikan tidak ada pin silang sebelum kabel dipakai produksi.",
		"standard_needed": "EIA/TIA-568B",
		"cable_type": "Straight-Through",
		"ticket_reward": 1,
		"stage": 4,
		"req_cable": 2,
		"req_rj45": 2,
		"requires_tool": "tester"
	},
	{
		"title": "Interkoneksi Dual Laptop Backbone NOC",
		"client": "NOC Gedung Cyber Net",
		"desc": "Hubungkan dua laptop lewat kabel rakitan, verifikasi CMD ping 0% packet loss, lalu kirim berkas lewat SMB untuk menutup tiket backbone.",
		"standard_needed": "Crossover / Straight",
		"cable_type": "Crossover",
		"ticket_reward": 1,
		"stage": 5,
		"req_cable": 5,
		"req_rj45": 2,
		"requires_tool": "switch"
	}
]

var active_quest: Dictionary = {}
var completed_stages: Array[int] = []
var completed_quests_today: int = 0

func _ready() -> void:
	pass

# ---------------------------------------------------------------------------
# PAPAN QUEST - 5 kartu tetap; status terkunci/terbuka/selesai dihitung di sini.
# ---------------------------------------------------------------------------
func get_quest_board_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(quest_templates.size()):
		var q: Dictionary = quest_templates[i].duplicate(true)
		var st: int = int(q.get("stage", i + 1))
		q["id"] = "quest_stage_%d" % st
		q["is_completed"] = completed_stages.has(st)
		q["is_active"] = (not active_quest.is_empty()) and int(active_quest.get("stage", 0)) == st
		var rt := String(q.get("requires_tool", ""))
		q["tool_key"] = rt
		q["tool_name"] = tool_label(rt)
		q["tool_icon"] = TOOL_ICONS.get(rt, "")
		q["tool_owned"] = is_tool_owned(rt) if rt != "" else true
		q["gate_reason"] = gate_reason_for(q)
		q["is_available"] = q["gate_reason"] == ""
		out.append(q)
	return out

func gate_reason_for(quest_dict: Dictionary) -> String:
	var st: int = int(quest_dict.get("stage", 1))
	if completed_stages.has(st):
		return "Quest tahap ini sudah selesai."
	if not active_quest.is_empty():
		return "Masih ada quest aktif yang belum diselesaikan."
	if completed_quests_today >= 1:
		return "Kuota hari ini penuh. Tidur dulu di kasur kosan."
	if st > unlocked_stage:
		return "Tahap %d masih terkunci. Selesaikan Tahap %d dulu." % [st, unlocked_stage]
	if not has_tool_for_stage(st):
		return "Alat wajib belum dibeli. Beli '%s' di SHOP dulu." % tool_label(required_tool_for_stage(st))
	if st == 1 and not owns_any_stage1_tool():
		return "Belum punya alat apa pun. Beli alat di SHOP dulu."
	return ""

func can_accept_quest_for(quest_dict: Dictionary) -> bool:
	return gate_reason_for(quest_dict) == ""

# Kompatibilitas UI lama.
func can_accept_quest() -> bool:
	if not active_quest.is_empty():
		return false
	if completed_quests_today >= 1:
		return false
	return has_tool_for_stage(unlocked_stage)

func accept_quest(quest_dict: Dictionary) -> bool:
	if not gate_reason_for(quest_dict).is_empty():
		return false
	active_quest = quest_dict.duplicate(true)
	quest_updated.emit()
	objectives_changed.emit()
	return true

func complete_active_quest() -> void:
	if active_quest.is_empty():
		return
	var ticket_reward: int = int(active_quest.get("ticket_reward", 1))
	var st: int = int(active_quest.get("stage", 1))
	var title: String = String(active_quest.get("title", ""))
	if not completed_stages.has(st):
		completed_stages.append(st)
	completed_stages.sort()
	unlocked_stage = max(unlocked_stage, min(st + 1, quest_templates.size()))
	add_tickets(ticket_reward)
	completed_quests_today += 1
	set_meta("night_mode", true)
	active_quest = {}
	quest_updated.emit()
	objectives_changed.emit()
	quest_completed_event.emit(st, title)

# ---------------------------------------------------------------------------
# EKONOMI TIKET
# ---------------------------------------------------------------------------
func add_tickets(amount: int) -> void:
	tickets += amount
	tickets_changed.emit(tickets)

func spend_tickets(amount: int) -> bool:
	if tickets >= amount:
		tickets -= amount
		tickets_changed.emit(tickets)
		return true
	return false

# ---------------------------------------------------------------------------
# ALAT
# ---------------------------------------------------------------------------
func tool_label(tool_id: String) -> String:
	return String(TOOL_LABELS.get(tool_id, tool_id.capitalize()))

func is_tool_owned(tool_id: String) -> bool:
	if tool_id == "comb":
		return true
	return bool(owned_tools.get(tool_id, false))

func buy_tool(tool_id: String) -> bool:
	if not TOOL_PRICES.has(tool_id):
		return false
	if is_tool_owned(tool_id):
		return true
	if not spend_tickets(int(TOOL_PRICES[tool_id])):
		return false
	owned_tools[tool_id] = true
	status_changed.emit()
	objectives_changed.emit()
	return true

func required_tool_for_stage(stage_idx: int) -> String:
	for q in quest_templates:
		if int(q.get("stage", 0)) == stage_idx:
			return String(q.get("requires_tool", ""))
	return ""

func has_tool_for_stage(stage_idx: int) -> bool:
	var req := required_tool_for_stage(stage_idx)
	if req == "":
		return true
	return is_tool_owned(req)

# Tahap 1 wajib memiliki tang stripper.
func owns_any_stage1_tool() -> bool:
	return is_tool_owned("stripper")

# Nama alat wajib tahap ini, buat ditampilkan di dialog.
func stage_tool_name(stage_idx: int) -> String:
	return tool_label(required_tool_for_stage(stage_idx))

# Alias jelas buat dialog: apakah alat wajib tahap ini sudah dimiliki.
func has_stage_tools(stage_idx: int) -> bool:
	return has_tool_for_stage(stage_idx)

func buy_catalog_item(item_id: String) -> bool:
	for item in shop_catalog:
		if String(item.get("id", "")) != item_id:
			continue
		if item.has("tool_key"):
			return buy_tool(String(item["tool_key"]))
		if not spend_tickets(int(item.get("price", 0))):
			return false
		var k: String = String(item.get("item_key", ""))
		var amt: int = int(item.get("amount", 1))
		if typeof(inventory.get(k)) == TYPE_BOOL:
			inventory[k] = true
		else:
			inventory[k] = int(inventory.get(k, 0)) + amt
		status_changed.emit()
		objectives_changed.emit()
		return true
	return false

# Kompatibilitas nama lama.
func buy_item(item_id: String) -> bool:
	return buy_catalog_item(item_id)

# ---------------------------------------------------------------------------
# OBJECTIVE TRACKER (panel kiri atas; coret + redup kalau selesai)
# ---------------------------------------------------------------------------
func get_objectives() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var st: int = unlocked_stage
	var stage_done: bool = completed_stages.has(st)
	var quest_active_today: bool = (not active_quest.is_empty()) and int(active_quest.get("stage", 0)) == st
	var req_tool := required_tool_for_stage(st)

	if completed_quests_today > 0:
		out.append({
			"text": "Tidur di kasur kosan untuk buka hari kerja baru",
			"done": false,
			"kind": "sleep"
		})
		out.append({
			"text": "Praktikum Tahap %d selesai (+1 Tiket didapatkan)" % (st - 1 if st > 1 else 1),
			"done": true,
			"kind": "done"
		})
		return out

	out.append({
		"text": "Beli %s di SHOP" % tool_label(req_tool) if req_tool != "" else "Alat tahap ini sudah lengkap",
		"done": req_tool == "" or is_tool_owned(req_tool),
		"kind": "tool"
	})
	out.append({
		"text": "Ambil tiket Quest Tahap %d di Papan Tugas" % st,
		"done": stage_done or quest_active_today,
		"kind": "accept"
	})
	out.append({
		"text": "Selesaikan praktikum Tahap %d di Meja Kerja" % st,
		"done": stage_done,
		"kind": "work"
	})
	return out

# ---------------------------------------------------------------------------
# INVENTORI & KARAKTER
# ---------------------------------------------------------------------------
func consume_item(item_key: String, amount: int = 1) -> bool:
	var cur = inventory.get(item_key, 0)
	if typeof(cur) == TYPE_BOOL:
		return false
	if int(cur) < amount:
		return false
	inventory[item_key] = int(cur) - amount
	status_changed.emit()
	return true

func change_outfit(new_outfit: String) -> void:
	outfit = new_outfit
	outfit_changed.emit(outfit)
	status_changed.emit()

func take_shower() -> void:
	is_showered = true
	energy = 100
	status_changed.emit()

# ---------------------------------------------------------------------------
# TIDUR = RESET KUOTA. Tanggal cuma maju di sini.
# ---------------------------------------------------------------------------
func start_new_day() -> void:
	day += 1
	is_showered = false
	has_eaten = false
	outfit = "pajamas"
	energy = 100
	completed_quests_today = 0
	active_quest = {}
	set_meta("night_mode", false)
	day_changed.emit(day)
	outfit_changed.emit(outfit)
	status_changed.emit()
	quest_updated.emit()

# Balik ke kondisi awal permainan. Dipakai test + tombol New Game.
func reset_progress() -> void:
	day = 1
	unlocked_stage = 1
	tickets = 1
	energy = 100
	outfit = "pajamas"
	is_showered = false
	has_eaten = false
	tutorial_seen = false
	completed_quests_today = 0
	active_quest = {}
	completed_stages.clear()
	for k in owned_tools.keys():
		owned_tools[k] = false
	inventory["utp_cable"] = 15
	inventory["rj45"] = 10
	inventory["coffee"] = 1
	set_meta("night_mode", false)
	day_changed.emit(day)
	tickets_changed.emit(tickets)
	outfit_changed.emit(outfit)
	status_changed.emit()
	quest_updated.emit()
	objectives_changed.emit()

