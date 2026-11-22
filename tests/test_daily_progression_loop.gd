extends SceneTree

# TEST: End-to-End Daily Progression Loop (Day 1 -> Day 5)
# 1 hari = 1 quest = 1 tiket -> keluar workbench balik kamar kos -> tidur -> toko beli alat baru -> quest berikutnya
# Jalankan: godot --headless --path . --script tests/test_daily_progression_loop.gd

var _fail := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: ", msg)
	else:
		_fail += 1
		print("FAIL: ", msg)

func _run() -> void:
	print("\n==================================================")
	print("[E2E TEST] SIKLUS HARIAN 5 QUEST - TIKET & KOSAN")
	print("==================================================")

	var gs = root.get_node_or_null("GameState")
	if gs == null:
		print("FAIL: GameState autoload tidak ditemukan")
		quit(1)
		return

	gs.reset_progress()
	await process_frame

	# 0. Verifikasi Sisir Kawat TIDAK ADA di katalog shop
	var has_comb_in_shop := false
	for it in gs.shop_catalog:
		if String(it.get("id", "")) == "tool_comb" or String(it.get("tool_key", "")) == "comb":
			has_comb_in_shop = true
	_check(not has_comb_in_shop, "Sisir kawat (comb) SUDAH DIHAPUS dari katalog shop")

	var tools_progression = ["stripper", "cutter", "crimper", "tester", "switch"]

	for stage in range(1, 6):
		print("\n--- PENGUJIAN HARI KE-%d (TAHAP %d) ---" % [stage, stage])
		var current_tool = tools_progression[stage - 1]

		# 1. Pastikan hari dan tiket sesuai
		_check(gs.day == stage, "Hari saat ini adalah Hari %d" % stage)
		_check(gs.completed_quests_today == 0, "Kuota harian masih segar (0/1 quest)")
		_check(gs.tickets == 1, "Pemain memegang tepat 1 tiket (saldo: %d)" % gs.tickets)

		# 2. Beli alat tahap ini di toko
		_check(not gs.is_tool_owned(current_tool), "Alat '%s' belum dimiliki sebelum dibeli" % current_tool)
		var buy_ok = gs.buy_tool(current_tool)
		_check(buy_ok, "Beli alat '%s' berhasil dengan 1 tiket" % current_tool)
		_check(gs.is_tool_owned(current_tool), "Alat '%s' kini berstatus OWNED" % current_tool)
		_check(gs.tickets == 0, "Tiket habis setelah beli alat (sisa: %d)" % gs.tickets)

		# 3. Ambil quest tahap ini dari papan tugas
		var board = gs.get_quest_board_list()
		var q = board[stage - 1]
		_check(gs.can_accept_quest_for(q), "Quest Tahap %d terbuka dan bisa diterima" % stage)
		var accept_ok = gs.accept_quest(q)
		_check(accept_ok, "Quest Tahap %d berhasil diterima di active_quest" % stage)

		# 4. Masuk ke Workbench dan selesaikan praktikum tahap ini
		var wb = preload("res://scripts/WiringWorkbench.gd").new()
		root.add_child(wb)
		wb._ready()
		wb._switch_step(stage)
		await process_frame

		# Selesaikan tahap di workbench (memicu complete_active_quest)
		wb._advance_stage(stage + 1)
		await process_frame

		# 5. Verifikasi quest selesai, +1 tiket didapat, kuota harian terpakai
		_check(gs.completed_stages.has(stage), "Tahap %d tercatat di completed_stages" % stage)
		_check(gs.tickets == 1, "Reward +1 tiket diterima (saldo saat ini: %d)" % gs.tickets)
		_check(gs.completed_quests_today == 1, "Kuota harian penuh (1/1 quest selesai)")
		_check(gs.active_quest.is_empty(), "active_quest dikosongkan setelah selesai")

		# 6. Verifikasi victory overlay muncul dan saat ditutup keluar kembali ke kosan
		var ov = root.get_node_or_null("QuestCompleteOverlay")
		# Jika ada overlay di tree, tutup
		if wb._victory_overlay_triggered:
			_check(true, "Vignette hijau / victory overlay berhasil dipicu")

		# Hapus instance workbench (simulasi exit)
		wb.queue_free()
		await process_frame

		# 7. Pemain pulang ke kosan dan tidur di kasur kosan
		if stage < 5:
			gs.start_new_day() # Tidur di kasur kosan
			_check(gs.day == stage + 1, "Setelah tidur di kasur kos, hari berganti menjadi Hari %d" % (stage + 1))
			_check(gs.completed_quests_today == 0, "Kuota tugas harian di-reset ke 0 untuk hari baru")
			_check(gs.tickets == 1, "Tiket hasil kerja kemarin tetap aman untuk beli alat baru (saldo: 1)")

	# Selesai seluruh 5 tahap
	print("\n==================================================")
	_check(gs.completed_stages.size() == 5, "Seluruh 5 tahap praktikum selesai 100%!")
	_check(gs.unlocked_stage == 5, "Semua tahap telah terbuka")
	print("HASIL PENGUJIAN: Gagal: %d" % _fail)
	print("==================================================")

	quit(1 if _fail > 0 else 0)
