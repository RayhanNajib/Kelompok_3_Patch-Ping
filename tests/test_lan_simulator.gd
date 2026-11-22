# ==============================================================================
# test_lan_simulator.gd
# Unit Test untuk Modul Simulasi Pengujian Kontinuitas LAN (LANSimulator)
# Menjamin 6 Skenario Praktikum TKJ Berfungsi Akurat 100%
# ==============================================================================
extends SceneTree

const LANSimulator = preload("res://scripts/LANSimulator.gd")

func _init() -> void:
	print("\n========================================================")
	print(">>> MENJALANKAN UNIT TEST LAN SIMULATOR (6 SKENARIO) <<<")
	print("========================================================")

	var all_passed = true
	all_passed = test_scenario_straight() and all_passed
	all_passed = test_scenario_crossover() and all_passed
	all_passed = test_scenario_open_circuit() and all_passed
	all_passed = test_scenario_miswire() and all_passed
	all_passed = test_scenario_short_circuit() and all_passed
	all_passed = test_scenario_intermittent_broken_clip() and all_passed
	all_passed = test_scenario_qc_evaluation() and all_passed

	print("========================================================")
	if all_passed:
		print(">>> HASIL UNIT TEST: SEMUA 6+ SKENARIO LULUS 100% <<<")
		print("========================================================\n")
		quit(0)
	else:
		printerr(">>> HASIL UNIT TEST: GAGAL / TERDAPAT ASSERTION ERROR <<<")
		print("========================================================\n")
		quit(1)

func test_scenario_straight() -> bool:
	print("\n[TEST 1] Skenario Straight-Through (T568B - T568B)...")
	var cable = LANSimulator.create_reference_cable("STRAIGHT")
	
	# Uji 8 langkah sweep
	var expected_remote = [1, 2, 3, 4, 5, 6, 7, 8]
	for p in range(1, 9):
		var res = LANSimulator.simulate_sweep_step(cable, p, true, true, false, 0.0)
		assert(res["master_led"] == p, "Master LED harus pin %d" % p)
		assert(res["remote_leds"] == [expected_remote[p - 1]], "Remote LED harus sinkron 1:1 di pin %d" % p)
		assert(res["fault_type"] == "NONE", "Tidak boleh ada fault pada kabel straight sempurna")

	var gt = LANSimulator.analyze_cable_ground_truth(cable)
	assert(gt["cable_type"] == "STRAIGHT", "Tipe harus terdeteksi STRAIGHT")
	assert(gt["primary_fault"] == "NONE", "Primary fault harus NONE")
	print("  [OK] Straight-Through 1:1 Sinkron Terverifikasi!")
	return true

func test_scenario_crossover() -> bool:
	print("\n[TEST 2] Skenario Crossover (T568A - T568B)...")
	var cable = LANSimulator.create_reference_cable("CROSSOVER")

	# Master (T568A) -> Remote (T568B)
	# T568A pin 1 (W-Gr) -> di T568B berada di pin 3
	# T568A pin 2 (Gr)   -> di T568B berada di pin 6
	# T568A pin 3 (W-Or) -> di T568B berada di pin 1
	# T568A pin 4 (Bl)   -> di T568B berada di pin 4
	# T568A pin 5 (W-Bl) -> di T568B berada di pin 5
	# T568A pin 6 (Or)   -> di T568B berada di pin 2
	# T568A pin 7 (W-Br) -> di T568B berada di pin 7
	# T568A pin 8 (Br)   -> di T568B berada di pin 8
	var expected_cross = [3, 6, 1, 4, 5, 2, 7, 8]
	for p in range(1, 9):
		var res = LANSimulator.simulate_sweep_step(cable, p, true, true, false, 0.0)
		assert(res["master_led"] == p, "Master LED harus pin %d" % p)
		assert(res["remote_leds"] == [expected_cross[p - 1]], "Remote LED harus %d untuk pin %d" % [expected_cross[p - 1], p])
		assert(res["fault_type"] == "NONE", "Crossover standar bukan fault")

	var gt = LANSimulator.analyze_cable_ground_truth(cable)
	assert(gt["cable_type"] == "CROSSOVER", "Tipe harus terdeteksi CROSSOVER")
	print("  [OK] Crossover (3-6-1-4-5-2-7-8) Terverifikasi!")
	return true

func test_scenario_open_circuit() -> bool:
	print("\n[TEST 3] Skenario Open Circuit (Kawat Pin 3 Putus / Tak Mentok)...")
	var cable = LANSimulator.create_reference_cable("STRAIGHT")
	cable.end_a["contact_ok"][2] = false # Pin 3 tidak kontak

	for p in range(1, 9):
		var res = LANSimulator.simulate_sweep_step(cable, p, true, true, false, 0.0)
		if p == 3:
			assert(res["remote_leds"].is_empty(), "Pin 3 harus gelap di remote (Open Circuit)")
			assert(res["fault_type"] == "OPEN", "Fault type harus OPEN")
		else:
			assert(res["remote_leds"] == [p], "Pin lainnya harus tetap terhubung normal")

	var gt = LANSimulator.analyze_cable_ground_truth(cable)
	assert(gt["has_open"] == true, "Ground truth harus mendeteksi has_open")
	assert(gt["primary_fault"] == "OPEN", "Primary fault harus OPEN")
	print("  [OK] Open Circuit Terdeteksi Tepat!")
	return true

func test_scenario_miswire() -> bool:
	print("\n[TEST 4] Skenario Miswire (Susunan Kawat Acak / Tertukar)...")
	var cable = LANSimulator.create_reference_cable("STRAIGHT")
	# Tukar kawat pin 1 dan pin 2 di Ujung A
	cable.end_a["pinout"][0] = "or"
	cable.end_a["pinout"][1] = "wh_or"

	var gt = LANSimulator.analyze_cable_ground_truth(cable)
	assert(gt["cable_type"] == "MISWIRE", "Tipe harus MISWIRE")
	assert(gt["primary_fault"] == "MISWIRE", "Primary fault harus MISWIRE")

	# Saat pin 1 dites, di remote menyala pin 2 karena kawatnya adalah 'or'
	var res1 = LANSimulator.simulate_sweep_step(cable, 1, true, true, false, 0.0)
	assert(res1["remote_leds"] == [2], "Pin 1 master harus mengalir ke pin 2 remote")

	var res2 = LANSimulator.simulate_sweep_step(cable, 2, true, true, false, 0.0)
	assert(res2["remote_leds"] == [1], "Pin 2 master harus mengalir ke pin 1 remote")
	print("  [OK] Miswire Susunan Kawat Terverifikasi!")
	return true

func test_scenario_short_circuit() -> bool:
	print("\n[TEST 5] Skenario Short Circuit (Pin 1 & Pin 2 Korslet)...")
	var cable = LANSimulator.create_reference_cable("STRAIGHT")
	cable.short_groups.append(["wh_or", "or"])

	var res1 = LANSimulator.simulate_sweep_step(cable, 1, true, true, false, 0.0)
	assert(res1["remote_leds"].size() == 2, "Harus menyalakan 2 LED remote sekaligus")
	assert(1 in res1["remote_leds"] and 2 in res1["remote_leds"], "LED 1 dan 2 harus menyala kembar")
	assert(res1["fault_type"] == "SHORT", "Fault type harus SHORT")

	var gt = LANSimulator.analyze_cable_ground_truth(cable)
	assert(gt["has_short"] == true, "Ground truth harus mendeteksi short")
	assert(gt["primary_fault"] == "SHORT", "Primary fault harus SHORT")
	print("  [OK] Short Circuit Lampu Dobel Terverifikasi!")
	return true

func test_scenario_intermittent_broken_clip() -> bool:
	print("\n[TEST 6] Skenario Broken Clip & Intermittent Wiggle...")
	var cable = LANSimulator.create_reference_cable("STRAIGHT")
	cable.end_a["clip_cracked"] = true # Over-crimp > 105%

	var gt = LANSimulator.analyze_cable_ground_truth(cable)
	assert(gt["has_loose_clip"] == true, "Ground truth harus menandai klip retak/patah")
	assert(gt["primary_fault"] == "INTERMITTENT", "Primary fault harus INTERMITTENT")

	# Saat digoyang (wiggle), sesekali pulsa terputus
	var dropped_count = 0
	for i in range(40):
		var res = LANSimulator.simulate_sweep_step(cable, 1, true, true, true, 0.9)
		if res["is_flickering"] or res["fault_type"] == "INTERMITTENT":
			dropped_count += 1
	assert(dropped_count > 0, "Harus terjadi flicker / intermittent drop saat digoyang")
	print("  [OK] Wiggle Test Intermittent Fault Terverifikasi (%d drop/40 uji)!" % dropped_count)
	return true

func test_scenario_qc_evaluation() -> bool:
	print("\n[TEST 7] Skenario Evaluasi Lembar Kerja QC Siswa...")
	var cable_ok = LANSimulator.create_reference_cable("STRAIGHT")
	var eval_pass = LANSimulator.evaluate_player_qc(cable_ok, "STRAIGHT", "SEMPURNA", "STRAIGHT", 3)
	assert(eval_pass["passed"] == true, "Kabel sehat terdiagnosa tepat harus PASS")
	assert(eval_pass["score"] == 100, "Skor sempurna harus 100")

	# Salah meluluskan kabel rusak (Fatal)
	var cable_bad = LANSimulator.create_reference_cable("STRAIGHT")
	cable_bad.end_a["contact_ok"][0] = false # Pin 1 open
	var eval_fatal = LANSimulator.evaluate_player_qc(cable_bad, "STRAIGHT", "SEMPURNA", "STRAIGHT", 3)
	assert(eval_fatal["passed"] == false, "Kabel rusak TIDAK boleh lulus")
	assert(eval_fatal["score"] <= 40, "Meluluskan kabel rusak harus kena penalti fatal")
	assert(eval_fatal["penaltyNarrative"] != "", "Harus memuat narasi bahaya port aktif")
	print("  [OK] Evaluasi QC & Safety Penalty Terverifikasi!")
	return true
