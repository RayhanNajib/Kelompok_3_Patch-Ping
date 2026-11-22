extends SceneTree

func _initialize() -> void:
	print("--- DIAGNOSTIC START ---")
	var gs = load("res://src/autoload/game_state.gd").new()
	gs._ready()
	
	print("\n[TEST 1] Initial state:")
	print("  Day: ", gs.day)
	print("  Tickets: ", gs.tickets)
	print("  Unlocked Stage: ", gs.unlocked_stage)
	print("  Active Quest: ", gs.active_quest)
	print("  Completed Stages: ", gs.completed_stages)
	print("  Completed Quests Today: ", gs.completed_quests_today)
	print("  Owned Tools: ", gs.owned_tools)
	
	print("\n[TEST 2] Quest Board availability before buying stripper:")
	var qb = gs.get_quest_board_list()
	for q in qb:
		print("  Quest ", q["stage"], ": available=", q["is_available"], " reason='", q["gate_reason"], "'")
	
	print("\n[TEST 3] Buy tool_stripper:")
	var buy_res = gs.buy_catalog_item("tool_stripper")
	print("  buy_catalog_item('tool_stripper') result: ", buy_res)
	print("  Tickets now: ", gs.tickets)
	print("  Stripper owned: ", gs.is_tool_owned("stripper"))
	
	print("\n[TEST 4] Quest Board availability AFTER buying stripper:")
	qb = gs.get_quest_board_list()
	for q in qb:
		print("  Quest ", q["stage"], ": available=", q["is_available"], " reason='", q["gate_reason"], "'")
		
	print("\n[TEST 5] Accept Quest 1:")
	var q1 = qb[0]
	var acc_res = gs.accept_quest(q1)
	print("  accept_quest result: ", acc_res)
	print("  Active Quest: ", gs.active_quest.get("title", ""))
	
	print("\n[TEST 6] Complete Quest 1 (simulating workbench completion):")
	gs.complete_active_quest()
	print("  Tickets now: ", gs.tickets)
	print("  Unlocked Stage: ", gs.unlocked_stage)
	print("  Completed Stages: ", gs.completed_stages)
	print("  Completed Quests Today: ", gs.completed_quests_today)
	print("  Active Quest: ", gs.active_quest)
	
	print("\n[TEST 7] What happens if player goes to shop BEFORE sleeping on Day 1?")
	# Can player buy tool_cutter?
	var cutter_tool_stage = int(gs.TOOL_STAGE.get("cutter", 0))
	var cutter_locked = cutter_tool_stage > 0 and cutter_tool_stage > gs.unlocked_stage and not gs.is_tool_owned("cutter")
	print("  Cutter tool stage: ", cutter_tool_stage, " unlocked_stage: ", gs.unlocked_stage, " locked: ", cutter_locked)
	print("  Can buy cutter? ", gs.buy_catalog_item("tool_cutter"))
	print("  Tickets after cutter buy: ", gs.tickets)
	print("  Cutter owned: ", gs.is_tool_owned("cutter"))
	
	print("\n[TEST 8] Can player accept Quest 2 BEFORE sleeping?")
	qb = gs.get_quest_board_list()
	print("  Quest 2 available before sleep? ", qb[1]["is_available"], " reason: '", qb[1]["gate_reason"], "'")
	
	print("\n[TEST 9] Start new day (sleep):")
	gs.start_new_day()
	print("  Day: ", gs.day)
	print("  Completed Quests Today: ", gs.completed_quests_today)
	qb = gs.get_quest_board_list()
	print("  Quest 2 available AFTER sleep? ", qb[1]["is_available"], " reason: '", qb[1]["gate_reason"], "'")
	
	print("\n[TEST 10] What if player on Day 1 buys rj45_pack instead of stripper?")
	gs.reset_progress()
	print("  Reset done. Tickets: ", gs.tickets, " owned_tools: ", gs.owned_tools)
	print("  Buy rj45_pack: ", gs.buy_catalog_item("rj45_pack"))
	print("  Tickets now: ", gs.tickets)
	print("  Can player buy stripper now? ", gs.buy_catalog_item("tool_stripper"))
	qb = gs.get_quest_board_list()
	print("  Can player accept quest 1? ", qb[0]["is_available"], " reason: '", qb[0]["gate_reason"], "'")
	
	print("\n--- DIAGNOSTIC END ---")
	quit()
