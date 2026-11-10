extends Node

func _ready() -> void:
	print("==================================================")
	print("[KOSAN SCENE TEST] Menjalankan Pengujian Scene Kosan dengan Autoloads Penuh")
	print("==================================================")
	
	var kosan = $KosanRoom
	assert(kosan != null, "KosanRoom node missing")
	
	var door = kosan.get_node_or_null("Props/Door")
	assert(door != null, "Door node missing")
	print("[TEST 1/4] Posisi Door terverifikasi: ", door.position)
	assert(door.position == Vector2(490, 335), "Door position mismatch")
	
	var door_sprite = door.get_node_or_null("Sprite2D")
	assert(door_sprite != null and "door_south_threshold" in door_sprite.texture.resource_path, "Door sprite texture mismatch")
	print("[TEST 2/4] Tekstur ambang pintu selatan terverifikasi: ", door_sprite.texture.resource_path)
	
	var cm = kosan.get_node_or_null("CanvasModulate")
	var l_desk = kosan.get_node_or_null("Props/StudyDesk/PointLight2D")
	var l_clock = kosan.get_node_or_null("Props/NightstandClock/PointLight2D")
	assert(cm != null and l_desk != null and l_clock != null, "Lighting nodes missing")
	print("[TEST 3/4] Node CanvasModulate & PointLight2D terpasang lengkap.")
	
	# Test day/night transition
	kosan.set_time_of_day("night", false)
	assert(cm.color.r < 0.2 and cm.color.b > 0.2 and l_desk.energy > 1.0, "Night lighting mismatch")
	print("[TEST 4/4] Transisi Malam Berhasil: CanvasModulate=", cm.color, ", Desk Light Energy=", l_desk.energy)
	
	kosan.set_time_of_day("day", false)
	assert(cm.color.r > 0.9 and l_desk.energy == 0.0, "Day lighting mismatch")
	print("[TEST 4/4] Transisi Siang Berhasil: CanvasModulate=", cm.color, ", Desk Light Energy=", l_desk.energy)
	
	print("==================================================")
	print("[SUKSES] SEMUA 4/4 PENGUJIAN KOSAN OPSI A LULUS!")
	print("==================================================")
	get_tree().quit(0)
