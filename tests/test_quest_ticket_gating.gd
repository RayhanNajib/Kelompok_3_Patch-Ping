extends SceneTree

# TEST: SEMUA alat terkunci di awal, 1 tiket awal wajib dibelanjakan di shop,
# quest tahap N terkunci sampai alat wajib tahap N dimiliki, kuota 1 quest/hari.
# godot --headless --path . --script tests/test_quest_ticket_gating.gd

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
	var gs = root.get_node_or_null("GameState")
	if gs == null:
		print("FAIL: GameState tidak ada")
		quit(1)
		return

	gs.reset_progress()
	await process_frame

	# 1. State awal: semua alat TERKUNCI, 1 tiket, hari 1.
	_check(gs.tickets == 1, "awal: 1 tiket")
	_check(gs.day == 1, "awal: hari 1")
	_check(gs.unlocked_stage == 1, "awal: hanya tahap 1 terbuka")
	var all_locked := true
	for k in gs.owned_tools.keys():
		if bool(gs.owned_tools[k]):
			all_locked = false
	_check(all_locked, "awal: SEMUA alat terkunci")

	# 2. Papan quest: 5 tahap, semua terkunci karena alat belum dibeli.
	var board: Array = gs.get_quest_board_list()
	_check(board.size() == 5, "papan quest = 5 tahap (got %d)" % board.size())
	var any_available := false
	for q in board:
		if bool(q.get("is_available", false)):
			any_available = true
	_check(not any_available, "semua quest terkunci sebelum alat dibeli")

	# 3. Ambil quest tanpa alat -> gagal.
	_check(not gs.accept_quest(board[0]), "accept_quest gagal tanpa alat wajib")
	_check(gs.active_quest.is_empty(), "active_quest tetap kosong")

	# 4. Beli alat tahap 1 -> quest tahap 1 terbuka.
	_check(gs.buy_tool("stripper"), "beli stripper dengan 1 tiket")
	_check(gs.tickets == 0, "tiket jadi 0")
	_check(gs.is_tool_owned("stripper"), "stripper owned")
	_check(gs.can_accept_quest_for(board[0]), "quest tahap 1 terbuka")
	_check(not gs.can_accept_quest_for(board[1]), "quest tahap 2 tetap terkunci")
	_check(gs.gate_reason_for(board[1]) != "", "tahap 2 punya alasan terkunci yang jelas")

	# 5. Ambil + selesaikan quest tahap 1 -> +1 tiket, kuota harian habis.
	_check(gs.accept_quest(board[0]), "accept quest tahap 1")
	_check(not gs.active_quest.is_empty(), "active_quest terisi")
	_check(not gs.can_accept_quest_for(board[1]), "kuota harian habis setelah ambil 1 quest")
	gs.complete_active_quest()
	_check(gs.tickets == 1, "selesai quest: +1 tiket (got %d)" % gs.tickets)
	_check(gs.unlocked_stage == 2, "unlocked_stage naik ke 2")
	_check(gs.can_accept_quest() == false, "belum boleh ambil quest baru di hari yang sama")

	# 6. Tidur -> hari baru, kuota reset.
	gs.start_new_day()
	_check(gs.day == 2, "tidur: hari jadi 2")
	_check(gs.completed_quests_today == 0, "tidur: kuota harian reset")
	_check(gs.tickets == 1, "tiket tetap 1 (tidak hilang saat tidur)")

	# 7. Tahap 2 butuh alat tahap 2 -> beli cutter, baru bisa.
	var board2: Array = gs.get_quest_board_list()
	_check(not gs.can_accept_quest_for(board2[1]), "tahap 2 belum bisa: alat belum dibeli")
	_check(gs.buy_tool("cutter"), "beli cutter dengan 1 tiket")
	_check(gs.can_accept_quest_for(board2[1]), "tahap 2 terbuka setelah cutter dibeli")

	print("DONE fail=%d" % _fail)
	quit(1 if _fail > 0 else 0)
