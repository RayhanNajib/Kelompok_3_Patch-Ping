extends Node

func _ready() -> void:
	print("==================================================")
	print("[OFFICE TEST] Verifikasi Tata Letak Opsi A (NOC Command Center) HD-2D")
	print("==================================================")
	
	var office = $TechOffice
	assert(office != null, "TechOffice node missing")
	
	# Test 1: Background textures
	var floor_node = office.get_node_or_null("Floor")
	var wall_node = office.get_node_or_null("WallTop")
	assert(floor_node != null and "office_floor_complete" in floor_node.texture.resource_path, "Floor texture mismatch")
	assert(wall_node != null and "office_wall_cable_ladder" in wall_node.texture.resource_path, "Wall texture mismatch")
	print("[PASS 1/6] Tekstur raised floor komposit & wall cable ladder terpasang valid.")
	
	# Test 2: Server Rack 42U
	var rack = office.get_node_or_null("Props/ServerRack")
	assert(rack != null and rack.position == Vector2(100, 130), "ServerRack position mismatch")
	assert("server_rack_42u_hd2d" in rack.get_node("Sprite2D").texture.resource_path, "ServerRack texture mismatch")
	print("[PASS 2/6] Server Rack 42U HD-2D di Vector2(100, 130) terverifikasi.")
	
	# Test 3: Quest Board
	var board = office.get_node_or_null("Props/QuestBoard")
	assert(board != null and board.position == Vector2(215, 115), "QuestBoard position mismatch")
	assert("quest_board_hd2d" in board.get_node("Sprite2D").texture.resource_path, "QuestBoard texture mismatch")
	print("[PASS 3/6] Quest Board HD-2D di Vector2(215, 115) terverifikasi.")
	
	# Test 4: Supervisor Desk & Pak Budi
	var supervisor = office.get_node_or_null("Props/Supervisor")
	assert(supervisor != null and supervisor.position == Vector2(320, 130), "Supervisor position mismatch")
	assert("supervisor_desk_hd2d" in supervisor.get_node("DeskSprite").texture.resource_path, "Supervisor desk texture mismatch")
	print("[PASS 4/6] Supervisor Desk HD-2D di Vector2(320, 130) terverifikasi.")
	
	# Test 5: Shop Counter & Technician Workbench
	var shop = office.get_node_or_null("Props/ShopCounter")
	var bench = office.get_node_or_null("Props/WorkbenchDesk")
	assert(shop != null and shop.position == Vector2(435, 125), "ShopCounter position mismatch")
	assert("shop_counter_hd2d" in shop.get_node("Sprite2D").texture.resource_path, "ShopCounter texture mismatch")
	assert(bench != null and bench.position == Vector2(545, 130), "Workbench position mismatch")
	assert("technician_workbench_hd2d" in bench.get_node("Sprite2D").texture.resource_path, "Workbench texture mismatch")
	print("[PASS 5/6] Shop Counter di Vector2(435, 125) & Workbench di Vector2(545, 130) terverifikasi.")
	
	# Test 6: Exit Door & Lighting
	var door_exit = office.get_node_or_null("Props/DoorExit")
	var cm = office.get_node_or_null("CanvasModulate")
	assert(door_exit != null and door_exit.position == Vector2(80, 305), "DoorExit position mismatch")
	assert("door_office_exit_hd2d" in door_exit.get_node("Sprite2D").texture.resource_path, "DoorExit texture mismatch")
	assert(cm != null, "CanvasModulate missing")
	print("[PASS 6/7] Exit Door HD-2D di Vector2(80, 305) & CanvasModulate Lighting terverifikasi.")
	
	# Test 7: DialogueBox and concise prompt_text
	var db = office.get_node_or_null("UI/DialogueBox")
	assert(db != null, "DialogueBox missing")
	assert(rack.prompt_text == "Server", "Rack prompt should be 'Server'")
	assert(board.prompt_text == "Quest", "QuestBoard prompt should be 'Quest'")
	assert(supervisor.prompt_text == "Supervisor", "Supervisor prompt should be 'Supervisor'")
	assert(shop.prompt_text == "Toko", "Shop prompt should be 'Toko'")
	assert(bench.prompt_text == "Workbench", "Workbench prompt should be 'Workbench'")
	assert(door_exit.prompt_text == "Pintu", "DoorExit prompt should be 'Pintu'")
	
	# Test start_dialogue triggers correctly without crashing
	db.start_dialogue([
		{
			"speaker": "Pak Budi",
			"text": "Selamat bertugas di divisi NOC!"
		}
	])
	assert(db.visible == true, "DialogueBox should be visible after start_dialogue")
	assert(db.speaker_label.text == "Pak Budi", "Speaker label mismatch")
	db.end_dialogue()
	assert(db.visible == false, "DialogueBox should hide after end_dialogue")
	print("[PASS 7/7] Prompt interaksi ringkas & DialogueBox Conversational Chat Card terverifikasi.")
	
	print("==================================================")
	print("[SUKSES] SEMUA 7/7 PENGUJIAN TATA LETAK & SISTEM DIALOG KANTOR LULUS!")
	print("==================================================")
	get_tree().quit(0)
