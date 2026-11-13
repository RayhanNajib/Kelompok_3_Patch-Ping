extends Node

# Singleton GameState - Data Siklus Harian, Karakter, Uang, Inventori & Quest
signal day_changed(new_day: int)
signal cash_changed(new_cash: int)
signal tickets_changed(new_tickets: int)
signal outfit_changed(new_outfit: String)
signal status_changed()
signal quest_updated()

var day: int = 1
var cash: int = 250000 # Saldo awal Rp 250.000
var tickets: int = 1 # Opsi B: mulai pegang 1 ticket untuk beli Tang Pengupas
var energy: int = 100
var outfit: String = "pajamas" # "pajamas" atau "technician"
var is_showered: bool = false
var has_eaten: bool = false

# Kepemilikan 6 alat workbench (ticket shop). Bawaan gratis: sisir kawat + tang crimping.
const TOOL_PRICES: Dictionary = {
	"stripper": 1,
	"comb": 1,
	"cutter": 1,
	"crimper": 1,
	"rj45": 1,
	"tester": 1,
}
var owned_tools: Dictionary = {
	"stripper": false,
	"comb": true,
	"cutter": false,
	"crimper": true,
	"rj45": false,
	"tester": false,
}

# Inventori perkakas teknisi
var inventory: Dictionary = {
	"utp_cable": 15,    # meter
	"rj45": 10,         # pcs
	"crimper": true,    # kepemilikan tang crimping
	"tester": true,     # kepemilikan LAN tester
	"coffee": 1         # item pemulih stamina
}

# Daftar harga di toko kantor
var shop_catalog: Array[Dictionary] = [
	{
		"id": "rj45_pack",
		"name": "Pack RJ-45 Cat5e/6 (10 pcs)",
		"category": "[KOMPONEN]",
		"desc": "Konektor modular 8P8C polikarbonat transparan dengan 8 pin kontak kuningan lapis emas 50u.",
		"specs": [
			"Standar: TIA/EIA-568-B & 568-A",
			"Pin: 8 Bilah Kuningan Lapis Emas 50u",
			"Housing: Polikarbonat Bening Transparan",
			"Klip Pengunci: Lentur Anti-Patah",
			"+ Komponen wajib perakitan kabel LAN"
		],
		"price": 25000,
		"item_key": "rj45",
		"amount": 10,
		"icon": "res://assets/sprites/items/icon_rj45.png",
		"preview_image": "res://assets/sprites/items/preview_rj45_cable.png"
	},
	{
		"id": "cable_pack",
		"name": "Kabel UTP Cat5e Ecer (10m)",
		"category": "[KOMPONEN]",
		"desc": "Kabel unshielded twisted pair 4-pair tembaga murni 24 AWG dengan jaket isolator PVC biru.",
		"specs": [
			"Tipe: Unshielded Twisted Pair (UTP)",
			"Kategori: Cat5e High Performance",
			"Konduktor: 4 Pasang Urat Tembaga 24 AWG",
			"Jaket: PVC Biru Tahan Gesekan",
			"+ Bahan dasar crimping kabel patch cord"
		],
		"price": 25000,
		"item_key": "utp_cable",
		"amount": 10,
		"icon": "res://assets/sprites/items/icon_cat6_cable.png",
		"preview_image": "res://assets/sprites/items/preview_rj45_cable.png"
	},
	{
		"id": "coffee_cup",
		"name": "Kopi Kapal Api Panas",
		"category": "[KONSUMSI]",
		"desc": "Secangkir kopi robusta hitam pekat panas dengan sachet Kapal Api khas teknisi lembur.",
		"specs": [
			"Komposisi: Biji Kopi Robusta + Gula Tebu",
			"Suhu Seduh: 92 Derajat Celcius Panas",
			"Kemasan: Sachet Klasik Merah-Hitam",
			"+ Memulihkan +30 Poin Stamina Teknisi",
			"+ Menghilangkan kantuk lembur malam"
		],
		"price": 5000,
		"item_key": "coffee",
		"amount": 1,
		"icon": "res://assets/sprites/items/icon_coffee.png",
		"preview_image": "res://assets/sprites/items/preview_coffee.png"
	},
	{
		"id": "crimper_tool",
		"name": "Tang Crimping Ratchet 8P8C",
		"category": "[ALAT KERJA]",
		"desc": "Tang presisi baja karbon dengan mekanisme ratchet penguncian dan pemotong kawat rata.",
		"specs": [
			"Material: Baja Karbon Berkekuatan Tinggi",
			"Slot: 8P8C (RJ-45) & 6P4C (RJ-11)",
			"Fitur: Ratchet Pressure Release & Stripper",
			"+ Memastikan crimping presisi tanpa longgar"
		],
		"price": 120000,
		"item_key": "crimper",
		"amount": 1,
		"icon": "res://assets/sprites/items/icon_crimper.png",
		"preview_image": "res://assets/sprites/items/preview_crimper.png"
	},
	{
		"id": "lan_tester",
		"name": "LAN Cable Tester Master-Remote",
		"category": "[ALAT KERJA]",
		"desc": "Alat uji kontinuitas sinyal 8-pin kabel twisted pair dengan indikator sweep LED otomatis.",
		"specs": [
			"Modul: Unit Master & Remote Detachable",
			"Indikator: 8 Baris LED Hijau + Ground LED",
			"Mode Uji: Auto-Sweep Cepat & Lambat",
			"+ Mendeteksi kabel putus, cross, atau short"
		],
		"price": 85000,
		"item_key": "tester",
		"amount": 1,
		"icon": "res://assets/sprites/items/icon_tester.png",
		"preview_image": "res://assets/sprites/items/preview_lan_tester.png"
	}
]

# Database Quest Template
var quest_templates: Array[Dictionary] = [
	{
		"title": "Perbaikan Patch Cord Server Database",
		"client": "PT. Data Nusantara (Lantai 3)",
		"desc": "Kabel patch penghubung Switch ke Server database putus. Rakit kabel Straight standar EIA/TIA-568B dengan integritas sinyal 100%.",
		"standard_needed": "EIA/TIA-568B",
		"cable_type": "Straight-Through",
		"reward": 180000,
		"req_cable": 2,
		"req_rj45": 2
	},
	{
		"title": "Koneksi Uplink Lab Komputer",
		"client": "SMK Telkom Informatika",
		"desc": "Butuh pemasangan kabel patch EIA/TIA-568A untuk standarisasi laboratorium multimedia jurusan TKJ.",
		"standard_needed": "EIA/TIA-568A",
		"cable_type": "Straight-Through",
		"reward": 200000,
		"req_cable": 3,
		"req_rj45": 2
	},
	{
		"title": "Troubleshooting Gateway Router Utama",
		"client": "Gedung Kantor Pusat",
		"desc": "Router gateway mengalami packet loss tinggi karena kabel UTP tertekuk. Rakit ulang kabel T568B baru berkualitas prima.",
		"standard_needed": "EIA/TIA-568B",
		"cable_type": "Straight-Through",
		"reward": 250000,
		"req_cable": 2,
		"req_rj45": 2
	},
	{
		"title": "Koneksi Langsung Switch-to-Switch",
		"client": "Studio Kreatif FilesXins",
		"desc": "Butuh konfigurasi kabel Crossover (Satu sisi T568A, satu sisi T568B) untuk menghubungkan 2 switch tanpa fitur Auto-MDIX.",
		"standard_needed": "Crossover",
		"cable_type": "Crossover",
		"reward": 220000,
		"req_cable": 5,
		"req_rj45": 2
	}
]

var active_quest: Dictionary = {}
var daily_quests: Array[Dictionary] = []
var completed_quests_today: int = 0

func _ready() -> void:
	generate_daily_quests()

func generate_daily_quests() -> void:
	daily_quests.clear()
	var shuffled = quest_templates.duplicate()
	shuffled.shuffle()
	# Ambil 3 quest acak untuk hari ini
	for i in range(min(3, shuffled.size())):
		var q = shuffled[i].duplicate()
		q["id"] = "quest_day%d_%d" % [day, i]
		q["is_completed"] = false
		daily_quests.append(q)
	quest_updated.emit()

func accept_quest(quest_dict: Dictionary) -> void:
	active_quest = quest_dict
	quest_updated.emit()

func complete_active_quest() -> void:
	if active_quest.is_empty():
		return
	# ponytail: economy masih doi (cash + ticket). Migrasi penuh cash->ticket menunggu integrasi shop.
	var reward: int = active_quest.get("reward", 150000)
	add_cash(reward)
	var ticket_reward: int = active_quest.get("ticket_reward", 1)
	add_tickets(ticket_reward)
	completed_quests_today += 1
	for q in daily_quests:
		if q.get("id") == active_quest.get("id"):
			q["is_completed"] = true
			break
	active_quest = {}
	quest_updated.emit()

func add_cash(amount: int) -> void:
	cash += amount
	cash_changed.emit(cash)

func spend_cash(amount: int) -> bool:
	if cash >= amount:
		cash -= amount
		cash_changed.emit(cash)
		return true
	return false

func add_tickets(amount: int) -> void:
	tickets += amount
	tickets_changed.emit(tickets)

func spend_tickets(amount: int) -> bool:
	if tickets >= amount:
		tickets -= amount
		tickets_changed.emit(tickets)
		return true
	return false

func buy_tool(tool_id: String) -> bool:
	if not TOOL_PRICES.has(tool_id):
		return false
	if owned_tools.get(tool_id, false):
		return true
	var price: int = TOOL_PRICES[tool_id]
	if spend_tickets(price):
		owned_tools[tool_id] = true
		status_changed.emit()
		return true
	return false

func buy_item(item_id: String) -> bool:
	for item in shop_catalog:
		if item.get("id") == item_id:
			var price: int = item.get("price", 0)
			if spend_cash(price):
				var k = item.get("item_key", "")
				var amt = item.get("amount", 1)
				if typeof(inventory.get(k)) == TYPE_BOOL:
					inventory[k] = true
				else:
					inventory[k] = inventory.get(k, 0) + amt
				status_changed.emit()
				return true
			return false
	return false

func change_outfit(new_outfit: String) -> void:
	outfit = new_outfit
	outfit_changed.emit(outfit)
	status_changed.emit()

func take_shower() -> void:
	is_showered = true
	energy = 100
	status_changed.emit()

func start_new_day() -> void:
	day += 1
	is_showered = false
	has_eaten = false
	outfit = "pajamas"
	energy = 100
	completed_quests_today = 0
	active_quest = {}
	generate_daily_quests()
	day_changed.emit(day)
	outfit_changed.emit(outfit)
	status_changed.emit()
