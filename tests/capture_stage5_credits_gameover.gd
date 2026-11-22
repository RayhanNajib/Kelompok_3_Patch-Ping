extends SceneTree
var f := 0
var active_test_node: Node
const OUT_DIR := "C:/Users/WA/.gemini/antigravity/brain/2e27d79c-1143-43a1-b0e9-f1864a4ffaa7/"

func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	var victory_res = load("res://src/scenes/end_game/credits_victory_scene.tscn")
	active_test_node = victory_res.instantiate()
	root.add_child(active_test_node)

func _process(_delta: float) -> bool:
	f += 1
	if f == 15:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_credits_victory_start.png")
		print("[SAVED] preview_credits_victory_start.png")
		# Speed up scrolling to show rolling cards
		active_test_node.auto_scroll_speed = 120.0
	elif f == 85:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_credits_victory_rolling.png")
		print("[SAVED] preview_credits_victory_rolling.png")

		# Switch to Game Over Scene
		active_test_node.queue_free()
		var go_res = load("res://src/scenes/end_game/game_over_scene.tscn")
		active_test_node = go_res.instantiate()
		root.add_child(active_test_node)
	elif f == 100:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_game_over_resign.png")
		print("[SAVED] preview_game_over_resign.png")

		# Switch to Workbench Stage 5 to test sliding file & claim button
		active_test_node.queue_free()
		var wb = preload("res://scripts/WiringWorkbench.gd").new()
		wb.size = Vector2(1280, 720)
		active_test_node = wb
		root.add_child(wb)

		wb.highest_unlocked_stage = 5
		for i in range(8):
			wb.slots_a[i] = wb.T568B_PINOUT[i]
			wb.slots_b[i] = wb.T568B_PINOUT[i]
		wb.is_crimped_a = true
		wb.is_crimped_b = true
		wb.is_stripped = true
		wb.is_untwisted = true
		wb.is_cut_flush = true

		wb._switch_step(5, true)
		wb._select_s5_network_mode("crossover_p2p")
		wb._execute_s5_terminal_command("ping 192.168.1.20")
		wb._flush_s5_ping_queue()
		wb._switch_subtab_step5(2)
		wb._start_s5_file_transfer()
		wb.file_transfer_progress = 50.0
		wb._process_file_transfer(0.0)
	elif f == 115:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_stage5_transfer_sliding.png")
		print("[SAVED] preview_stage5_transfer_sliding.png")

		# Complete file transfer to 100% to show ticket claim button
		var wb = active_test_node
		wb.file_transfer_progress = 100.0
		wb._process_file_transfer(1.0)
	elif f == 130:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_stage5_transfer_claimed.png")
		print("[SAVED] preview_stage5_transfer_claimed.png")
		quit(0)

	return false
