extends SceneTree

# Smoke test Workbench: semua alat terkunci di awal, lock toast satu instance,
# tutup tahap -> +1 tiket & stage berikut terbuka.
# godot --headless --path . --script tests/test_workbench_stage_flow.gd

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
	gs.reset_progress()
	await process_frame

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	root.add_child(wb)
	await process_frame
	await process_frame

	# _seed_from_gs harus menyinkronkan state: semua alat terkunci, 1 tiket.
	var locked_ok := true
	for k in wb.owned_tools.keys():
		if bool(wb.owned_tools[k]):
			locked_ok = false
	_check(locked_ok, "workbench: semua alat terkunci setelah seed")
	_check(wb.tickets == gs.tickets, "workbench tiket sinkron GameState (%d vs %d)" % [wb.tickets, gs.tickets])
	_check(wb.highest_unlocked_stage == 1, "workbench: highest_unlocked_stage = 1")

	# Lompat ke tahap terkunci diblok.
	wb._switch_step(3)
	_check(wb.current_step == 1, "lompat ke tahap 3 diblok")

	# Toast tunggal: panggil 2x, node lama harus dibuang.
	wb._show_lock_toast("tes satu")
	var first = wb._toast_node
	wb._show_lock_toast("tes dua")
	await process_frame
	var second = wb._toast_node
	_check(first != second, "toast tidak menumpuk (instance baru, lama di-free)")
	_check(not is_instance_valid(first), "toast lama benar-benar dihapus")

	# Beli alat tahap 1 lewat GameState, lalu selesaikan quest -> +1 tiket.
	gs.buy_tool("stripper")
	await process_frame
	_check(gs.is_tool_owned("stripper"), "stripper owned setelah beli")
	_check(wb.tickets == 0, "workbench tiket ikut jadi 0 (got %d)" % wb.tickets)

	var board: Array = gs.get_quest_board_list()
	gs.accept_quest(board[0])
	await process_frame
	var before: int = wb.tickets
	gs.complete_active_quest()
	wb._complete_stage(1)
	await process_frame
	_check(wb.tickets == before + 1, "tiket naik tepat 1 (bukan 2x): %d -> %d" % [before, wb.tickets])
	_check(wb.highest_unlocked_stage == 2, "tahap 2 terbuka di workbench")

	print("DONE fail=%d" % _fail)
	quit(1 if _fail > 0 else 0)
