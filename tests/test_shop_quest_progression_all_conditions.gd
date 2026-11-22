extends SceneTree

func _initialize() -> void:
	print("\n==================================================")
	print("[TEST] VERIFIKASI SEMUA KONDISI BELI ITEM & TRIGGER QUEST")
	print("==================================================")
	
	var gs = load("res://src/autoload/game_state.gd").new()
	gs.name = "GameState"
	root.add_child(gs)
	gs.reset_progress()
	
	# -----------------------------------------------------------------
	# KONDISI 1: Komponen Gratis (Kabel & RJ-45 tidak memakan tiket)
	# -----------------------------------------------------------------
	print("\n--- KONDISI 1: PEMBELIAN REFILL KOMPONEN & KONSUMSI ---")
	var initial_tickets = gs.tickets
	assert(initial_tickets == 1, "Tiket awal harus 1")
	
	var buy_rj45 = gs.buy_catalog_item("rj45_pack")
	assert(buy_rj45 == true, "Harus bisa ambil pack RJ-45 gratis")
	assert(gs.tickets == 1, "Ambil RJ-45 tidak boleh mengurangi tiket!")
	print("PASS: Pack RJ-45 gratis berhasil diambil tanpa mengurangi tiket (Saldo: %d)" % gs.tickets)
	
	var buy_cable = gs.buy_catalog_item("cable_pack")
	assert(buy_cable == true, "Harus bisa ambil kabel UTP gratis")
	assert(gs.tickets == 1, "Ambil kabel tidak boleh mengurangi tiket!")
	print("PASS: Kabel UTP ecer gratis berhasil diambil tanpa mengurangi tiket (Saldo: %d)" % gs.tickets)
	
	var buy_coffee = gs.buy_catalog_item("coffee_cup")
	assert(buy_coffee == true, "Harus bisa ambil kopi gratis")
	assert(gs.tickets == 1, "Ambil kopi tidak boleh mengurangi tiket!")
	print("PASS: Kopi stamina gratis berhasil diambil tanpa mengurangi tiket (Saldo: %d)" % gs.tickets)
	
	# -----------------------------------------------------------------
	# KONDISI 2: Pembelian Alat Membuka Papan Quest & Trigger Otomatis
	# -----------------------------------------------------------------
	print("\n--- KONDISI 2: BELI ALAT STAGE 1 (STRIPPER) & TRIGGER QUEST ---")
	assert(gs.has_stage_tools(1) == false, "Tahap 1 belum punya alat")
	assert(gs.can_accept_quest_for(gs.quest_templates[0]) == false, "Quest 1 belum bisa diambil sebelum beli alat")
	print("PASS: Quest 1 terkunci sebelum stripper dibeli: %s" % gs.gate_reason_for(gs.quest_templates[0]))
	
	var buy_stripper = gs.buy_catalog_item("tool_stripper")
	assert(buy_stripper == true, "Beli stripper harus sukses dengan 1 tiket")
	assert(gs.tickets == 0, "Tiket berkurang jadi 0")
	assert(gs.is_tool_owned("stripper") == true, "Stripper kini dimiliki")
	print("PASS: Tang stripper berhasil dibeli dengan 1 tiket (Sisa tiket: %d)" % gs.tickets)
	
	assert(gs.has_stage_tools(1) == true, "Alat tahap 1 kini lengkap")
	assert(gs.can_accept_quest_for(gs.quest_templates[0]) == true, "Quest 1 sekarang BISA diambil!")
	print("PASS: Quest 1 langsung TERBUKA dan BISA DIAMBIL!")
	
	# Terima Quest 1
	var accepted = gs.accept_quest(gs.quest_templates[0])
	assert(accepted == true, "Quest 1 harus berhasil diterima")
	assert(gs.active_quest.get("stage", 0) == 1, "Active quest tahap 1")
	print("PASS: Quest 1 aktif: '%s'" % gs.active_quest.get("title", ""))
	
	# Selesaikan Quest 1
	gs.complete_active_quest()
	assert(gs.tickets == 1, "Mendapatkan reward 1 tiket")
	assert(gs.unlocked_stage == 2, "Tahap 2 terbuka")
	assert(gs.completed_quests_today == 1, "Kuota hari 1 penuh")
	print("PASS: Quest 1 selesai -> Tiket reward: 1, Unlocked Stage: 2, Kuota: 1/1")
	
	# -----------------------------------------------------------------
	# KONDISI 3: Gating Kuota Hari Ini & Reset Lewat Tidur
	# -----------------------------------------------------------------
	print("\n--- KONDISI 3: GATING KUOTA & ALUR TIDUR KOSAN ---")
	var reason_before_sleep = gs.gate_reason_for(gs.quest_templates[1])
	assert(reason_before_sleep == "Kuota hari ini penuh. Tidur dulu di kasur kosan.", "Harus dicegah ambil quest baru sebelum tidur")
	print("PASS: Quest 2 dicegah sebelum tidur: '%s'" % reason_before_sleep)
	
	# Objektif saat malam
	var objs_night = gs.get_objectives()
	assert(objs_night[0]["kind"] == "sleep", "Objektif utama malam hari adalah tidur di kosan")
	print("PASS: Objective tracker malam memprioritaskan: '%s'" % objs_night[0]["text"])
	
	# Tidur
	gs.start_new_day()
	assert(gs.day == 2, "Hari berganti ke Hari 2")
	assert(gs.completed_quests_today == 0, "Kuota harian segar kembali")
	assert(gs.tickets == 1, "Tiket tetap aman untuk beli alat baru")
	print("PASS: Bangun pagi Hari 2 -> Kuota: 0/1, Tiket: %d" % gs.tickets)
	
	# -----------------------------------------------------------------
	# KONDISI 4: Beli Alat Stage 2 (Flush Cutter) & Trigger Quest 2
	# -----------------------------------------------------------------
	print("\n--- KONDISI 4: BELI ALAT STAGE 2 (CUTTER) & TRIGGER QUEST 2 ---")
	var reason_no_cutter = gs.gate_reason_for(gs.quest_templates[1])
	assert("Alat wajib belum dibeli" in reason_no_cutter, "Harus butuh cutter")
	print("PASS: Quest 2 butuh cutter: '%s'" % reason_no_cutter)
	
	var buy_cutter = gs.buy_catalog_item("tool_cutter")
	assert(buy_cutter == true, "Beli cutter harus sukses dengan 1 tiket")
	assert(gs.tickets == 0, "Tiket sisa 0")
	assert(gs.is_tool_owned("cutter") == true, "Cutter dimiliki")
	print("PASS: Tang cutter berhasil dibeli dengan 1 tiket (Sisa tiket: %d)" % gs.tickets)
	
	assert(gs.can_accept_quest_for(gs.quest_templates[1]) == true, "Quest 2 sekarang langsung TERBUKA!")
	var accepted2 = gs.accept_quest(gs.quest_templates[1])
	assert(accepted2 == true, "Quest 2 berhasil diterima")
	print("PASS: Quest 2 aktif: '%s'" % gs.active_quest.get("title", ""))
	
	# Selesaikan Quest 2
	gs.complete_active_quest()
	assert(gs.tickets == 1, "Mendapatkan reward 1 tiket")
	assert(gs.unlocked_stage == 3, "Tahap 3 terbuka")
	print("PASS: Quest 2 selesai -> Tiket reward: 1, Unlocked Stage: 3")
	
	# -----------------------------------------------------------------
	# KONDISI 5: Reset Progress Membersihkan State Total
	# -----------------------------------------------------------------
	print("\n--- KONDISI 5: RESET PROGRESS MEMBERSIHKAN STATE TOTAL ---")
	gs.reset_progress()
	assert(gs.day == 1, "Day reset ke 1")
	assert(gs.unlocked_stage == 1, "Unlocked stage reset ke 1")
	assert(gs.tickets == 1, "Tiket reset ke 1")
	assert(gs.completed_stages.is_empty(), "completed_stages harus kosong!")
	assert(gs.active_quest.is_empty(), "active_quest harus kosong!")
	assert(gs.owned_tools["stripper"] == false, "Stripper terkunci kembali")
	assert(gs.owned_tools["cutter"] == false, "Cutter terkunci kembali")
	print("PASS: Reset progress bersih total (completed_stages: %s, tickets: %d)" % [gs.completed_stages, gs.tickets])
	
	print("\n==================================================")
	print("[SUKSES] SEMUA KONDISI BELI ITEM & TRIGGER QUEST LULUS 100%!")
	print("==================================================")
	quit()
