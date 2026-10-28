extends SceneTree

func _init() -> void:
	print("==================================================")
	print("[UNIT TEST] MEMULAI PENGUJIAN LOGIKA WIRING RJ-45")
	print("==================================================")
	
	var workbench = preload("res://scripts/WiringWorkbench.gd").new()
	var test_passed: int = 0
	var total_tests: int = 0
	
	# Test 1: Validasi T568B Lengkap
	total_tests += 1
	var t568b = [
		"white_orange", "orange", "white_green", "blue",
		"white_blue", "green", "white_brown", "brown"
	]
	var res1 = workbench.validate_end(t568b)
	if res1["is_valid"] and res1["standard"] == "T568B" and res1["signal_integrity"] == 100.0:
		print("TEST 1 [PASS]: Pinout T568B valid 100% Signal Integrity.")
		test_passed += 1
	else:
		printerr("TEST 1 [FAIL]:", res1)
		
	# Test 2: Validasi T568A Lengkap
	total_tests += 1
	var t568a = [
		"white_green", "green", "white_orange", "blue",
		"white_blue", "orange", "white_brown", "brown"
	]
	var res2 = workbench.validate_end(t568a)
	if res2["is_valid"] and res2["standard"] == "T568A" and res2["signal_integrity"] == 100.0:
		print("TEST 2 [PASS]: Pinout T568A valid 100% Signal Integrity.")
		test_passed += 1
	else:
		printerr("TEST 2 [FAIL]:", res2)
		
	# Test 3: Pin Kosong (Open Circuit)
	total_tests += 1
	var incomplete = [
		"white_orange", "orange", "", "blue",
		"white_blue", "green", "white_brown", "brown"
	]
	var res3 = workbench.validate_end(incomplete)
	if not res3["is_valid"] and not res3["is_complete"]:
		print("TEST 3 [PASS]: Deteksi Open Circuit pada pin kosong berhasil.")
		test_passed += 1
	else:
		printerr("TEST 3 [FAIL]:", res3)
		
	# Test 4: Evaluasi Kabel Straight-Through untuk PC ke Switch
	total_tests += 1
	var eval_straight = workbench.evaluate_cable(t568b, t568b, "pc_to_switch")
	if eval_straight["is_functional"] and eval_straight["cable_type"] == "STRAIGHT_THROUGH":
		print("TEST 4 [PASS]: Evaluasi kabel Straight-Through untuk PC-ke-Switch berhasil.")
		test_passed += 1
	else:
		printerr("TEST 4 [FAIL]:", eval_straight)
		
	# Test 5: Evaluasi Kabel Crossover untuk Switch ke Switch Uplink
	total_tests += 1
	var eval_cross = workbench.evaluate_cable(t568a, t568b, "switch_to_switch")
	if eval_cross["is_functional"] and eval_cross["cable_type"] == "CROSSOVER":
		print("TEST 5 [PASS]: Evaluasi kabel Crossover untuk Uplink Switch-ke-Switch berhasil.")
		test_passed += 1
	else:
		printerr("TEST 5 [FAIL]:", eval_cross)
		
	# Test 6: Mismatch Kabel Crossover pada PC ke Switch
	total_tests += 1
	var eval_mismatch = workbench.evaluate_cable(t568a, t568b, "pc_to_switch")
	if not eval_mismatch["is_functional"] and eval_mismatch["cable_type"] == "CROSSOVER":
		print("TEST 6 [PASS]: Proteksi Cable Type Mismatch (Crossover di PC port) terdeteksi.")
		test_passed += 1
	else:
		printerr("TEST 6 [FAIL]:", eval_mismatch)
		
	print("==================================================")
	print("HASIL PENGUJIAN: %d/%d TEST BERHASIL LULUS" % [test_passed, total_tests])
	print("==================================================")
	
	if test_passed == total_tests:
		print("UNIT_TEST_RESULT: SUCCESS")
		quit(0)
	else:
		printerr("UNIT_TEST_RESULT: FAILED")
		quit(1)
