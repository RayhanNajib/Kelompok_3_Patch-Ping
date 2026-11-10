extends SceneTree

func _init() -> void:
	print("==================================================")
	print("[KOSAN TEST] Verifikasi Pintu Selatan Opsi A & Sistem Pencahayaan")
	print("==================================================")
	
	var total_tests: int = 0
	var passed_tests: int = 0
	
	# Test 1: Load scene kosan_room.tscn
	total_tests += 1
	var scn = ResourceLoader.load("res://src/scenes/gameplay/overworld_room/kosan_room.tscn")
	if scn != null:
		print("[PASS 1/5] kosan_room.tscn berhasil dimuat sebagai PackedScene.")
		passed_tests += 1
	else:
		printerr("[FAIL 1/5] Gagal memuat kosan_room.tscn")
		quit(1)
		return
		
	var inst = scn.instantiate()
	if inst == null:
		printerr("[FAIL] Gagal instansiasi kosan_room")
		quit(1)
		return
		
	# Test 2: Cek posisi Door di dinding selatan Vector2(490, 335)
	total_tests += 1
	var door = inst.get_node_or_null("Props/Door")
	if door != null and door.position == Vector2(490, 335):
		print("[PASS 2/5] Node Door berada tepat pada dinding selatan Vector2(490, 335).")
		passed_tests += 1
	else:
		var pos = door.position if door else Vector2.ZERO
		printerr("[FAIL 2/5] Posisi Door salah: ", pos)
		
	# Test 3: Cek tekstur Door adalah door_south_threshold.png
	total_tests += 1
	var door_sprite = inst.get_node_or_null("Props/Door/Sprite2D")
	if door_sprite != null and door_sprite.texture != null and "door_south_threshold" in door_sprite.texture.resource_path:
		print("[PASS 3/5] Tekstur ambang pintu kayu jati & keset coir terpasang valid (door_south_threshold.png).")
		passed_tests += 1
	else:
		var tex_path = door_sprite.texture.resource_path if (door_sprite and door_sprite.texture) else "none"
		printerr("[FAIL 3/5] Tekstur Door bukan door_south_threshold.png: ", tex_path)
		
	# Test 4: Cek node CanvasModulate dan PointLight2D terpasang
	total_tests += 1
	var cm = inst.get_node_or_null("CanvasModulate")
	var l_desk = inst.get_node_or_null("Props/StudyDesk/PointLight2D")
	var l_clock = inst.get_node_or_null("Props/NightstandClock/PointLight2D")
	if cm != null and l_desk != null and l_clock != null:
		print("[PASS 4/5] Node CanvasModulate dan PointLight2D (StudyDesk & NightstandClock) terpasang lengkap.")
		passed_tests += 1
	else:
		printerr("[FAIL 4/5] Node pencahayaan tidak lengkap: cm=", cm != null, " l_desk=", l_desk != null, " l_clock=", l_clock != null)
		
	# Test 5: Cek fungsi set_time_of_day logic
	total_tests += 1
	if inst.has_method("set_time_of_day"):
		inst.set_time_of_day("night", false)
		var night_ok = (cm.color.r < 0.2 and l_desk.energy > 1.0)
		inst.set_time_of_day("day", false)
		var day_ok = (cm.color.r > 0.9 and l_desk.energy == 0.0)
		if night_ok and day_ok:
			print("[PASS 5/5] Logika set_time_of_day berhasil mengubah suasana siang dan malam.")
			passed_tests += 1
		else:
			printerr("[FAIL 5/5] Nilai warna/energi waktu tidak sesuai: night_ok=", night_ok, " day_ok=", day_ok)
	else:
		printerr("[FAIL 5/5] Metode set_time_of_day tidak ditemukan pada skrip kosan_room.gd")
		
	inst.free()
	print("==================================================")
	print("[HASIL AKHIR KOSAN] %d/%d Pengujian Lulus" % [passed_tests, total_tests])
	print("==================================================")
	if passed_tests == total_tests:
		quit(0)
	else:
		quit(1)
