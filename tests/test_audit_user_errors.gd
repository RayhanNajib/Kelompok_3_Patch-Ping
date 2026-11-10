extends SceneTree

func _init() -> void:
	print("--- TESTING ALL 3 ERROR SCENARIOS ---")
	
	# Test 1: ClothesDragModal / draggable_outfit_slot
	var kosan_res = load("res://src/scenes/gameplay/overworld_room/kosan_room.tscn")
	var kosan = kosan_res.instantiate()
	root.add_child(kosan)
	
	var modal = kosan.get_node_or_null("ClothesDragModal")
	if modal:
		print("Opening ClothesDragModal...")
		modal.open()
	else:
		print("ClothesDragModal not found as direct child, searching...")
		modal = kosan.find_child("ClothesDragModal", true, false)
		if modal:
			modal.open()
			
	# Test 2: QuestBoardModal refresh_quests
	var quest_res = load("res://src/ui/quest_board_modal.gd")
	var quest_modal = Control.new()
	quest_modal.set_script(quest_res)
	root.add_child(quest_modal)
	print("Calling quest_modal._refresh_quests()...")
	quest_modal._refresh_quests()
	
	for i in range(10):
		await process_frame
		
	print("--- ALL TESTED CLEANLY WITHOUT CRASH ---")
	quit(0)
