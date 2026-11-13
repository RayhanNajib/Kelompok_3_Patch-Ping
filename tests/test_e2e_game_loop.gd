extends Node

func _ready() -> void:
	print("==================================================")
	print("[E2E INTEGRATION TEST] PENGUJIAN MENYELURUH SIKLUS GAMEPLAY SPRINT 1")
	print("==================================================")
	
	# 1. Pastikan Autoloads GameState tersedia
	var gs = get_node_or_null("/root/GameState")
	assert(gs != null, "Autoload GameState tidak ditemukan!")
	print("[STEP 1/6] Autoload GameState terverifikasi.")
	
	# Reset state awal Hari 1
	gs.day = 1
	gs.tickets = 250000
	gs.energy = 100
	gs.outfit = "pajamas"
	gs.is_showered = false
	gs.has_eaten = false
	gs.completed_quests_today = 0
	gs.active_quest = {}
	gs.generate_daily_quests()
	
	# 2. Pengujian Logika Gerbang Kosan (Stage 1)
	var kosan_scene = load("res://src/scenes/gameplay/overworld_room/kosan_room.tscn")
	assert(kosan_scene != null, "Gagal memuat kosan_room.tscn")
	var kosan = kosan_scene.instantiate()
	add_child(kosan)
	
	# Uji proteksi pintu: Belum Mandi
	assert(not gs.is_showered, "Status mandi harus false di awal hari")
	assert(gs.outfit == "pajamas", "Pakaian harus piyama di awal hari")
	
	# Simulasi mandi & ganti baju
	gs.take_shower()
	assert(gs.is_showered == true, "take_shower() gagal mengubah state")
	gs.change_outfit("technician")
	assert(gs.outfit == "technician", "change_outfit() gagal mengubah pakaian")
	print("[STEP 2/6] Siklus pagi kosan (mandi & seragam) tervalidasi.")
	
	# Bersihkan scene kosan untuk transisi ke kantor
	kosan.queue_free()
	
	# 3. Pengujian Interaksi Kantor Teknisi NOC Opsi A (Stage 2)
	var office_scene = load("res://src/scenes/gameplay/overworld_room/tech_office.tscn")
	assert(office_scene != null, "Gagal memuat tech_office.tscn")
	var office = office_scene.instantiate()
	add_child(office)
	
	# Ambil quest dari papan tugas
	assert(gs.daily_quests.size() > 0, "Daftar daily quests kosong")
	var target_quest = gs.daily_quests[0]
	gs.accept_quest(target_quest)
	assert(not gs.active_quest.is_empty(), "accept_quest() gagal menetapkan quest aktif")
	print("[STEP 3/6] Interaksi kantor: Quest Helpdesk '%s' berhasil diambil." % target_quest.get("title", ""))
	
	# Uji transaksi toko logistik (Beli RJ-45 Pack seharga 1 tiket)
	var tickets_before = gs.tickets
	var rj45_before = gs.inventory.get("rj45", 0)
	var buy_ok = gs.buy_item("rj45_pack")
	assert(buy_ok, "Transaksi pembelian rj45_pack gagal")
	assert(gs.tickets == tickets_before - 1, "Pengurangan tiket tidak sesuai")
	assert(gs.inventory.get("rj45", 0) == rj45_before + 10, "Penambahan stok RJ45 gagal")
	print("[STEP 4/6] Transaksi toko logistik (Beli RJ-45) berhasil. Tiket: %d." % gs.tickets)
	
	# Bersihkan scene kantor untuk masuk ke workbench
	office.queue_free()
	
	# 4. Pengujian Perakitan Kabel di Meja Kerja Workbench
	var wb_scene = load("res://src/scenes/gameplay/workbench_crimp/workbench_crimp.tscn")
	assert(wb_scene != null, "Gagal memuat workbench_crimp.tscn")
	var wb = wb_scene.instantiate()
	add_child(wb)
	
	# Rakit pinout T568B
	wb._on_btn_preset_b_pressed()
	var val_end = wb.validate_end(wb.current_slots)
	assert(val_end["is_valid"], "Pinout T568B tidak valid")
	
	# Eksekusi crimping
	wb._on_btn_crimp_pressed()
	assert(wb.is_crimped, "Crimping gagal")
	
	# Uji tester & klaim reward
	wb._on_btn_test_pressed()
	wb._on_claim_reward_pressed()
	
	assert(gs.completed_quests_today == 1, "completed_quests_today tidak bertambah")
	assert(gs.active_quest.is_empty(), "active_quest harus dikosongkan setelah reward diklaim")
	print("[STEP 5/6] Perakitan kabel RJ-45 & klaim reward quest berhasil. Tiket akhir: %d." % gs.tickets)
	
	wb.queue_free()
	
	# 5. Pengujian Kembali ke Kosan pada Malam Hari & Siklus Tidur
	var kosan_night = kosan_scene.instantiate()
	add_child(kosan_night)
	
	# Pastikan transisi malam dan pencahayaan dinamis aktif
	kosan_night.set_time_of_day("night", false)
	var cm = kosan_night.get_node("CanvasModulate")
	var l_desk = kosan_night.get_node("Props/StudyDesk/PointLight2D")
	assert(cm.color.r < 0.2 and l_desk.energy > 1.0, "Pencahayaan malam kamar kosan tidak aktif")
	
	# Eksekusi tidur berganti hari
	gs.start_new_day()
	assert(gs.day == 2, "Hari tidak bertambah ke Hari 2")
	assert(gs.outfit == "pajamas", "Pakaian harus kembali ke piyama setelah tidur")
	assert(gs.is_showered == false, "Status mandi harus reset setelah tidur")
	assert(gs.completed_quests_today == 0, "Counter quest harian harus direset")
	assert(gs.daily_quests.size() > 0, "Daftar quest hari baru harus digenerate")
	print("[STEP 6/6] Pergantian hari menuju Hari 2 berhasil (pajamas reset, mandi reset, quest refreshed).")
	
	kosan_night.queue_free()
	
	print("==================================================")
	print("[SUKSES PENUH] SELURUH 6/6 SIKLUS GAMEPLAY SPRINT 1 BERJALAN SEMPURNA!")
	print("==================================================")
	get_tree().quit(0)
