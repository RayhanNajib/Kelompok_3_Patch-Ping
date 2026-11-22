extends SceneTree

# ==============================================================================
# TEST WORKBENCH FULL PIPELINE (STAGE 1 -> STAGE 5 + QUEST CLAIM)
# ==============================================================================

func _init() -> void:
	print("\n==================================================")
	print("[UNIT TEST] PENGUJIAN LENGKAP WORKBENCH TAHAP 1 s/d 5")
	print("==================================================")

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb._ready()

	# --------------------------------------------------------------------------
	# TAHAP 1: KUPAS, URAI, LURUSKAN
	# --------------------------------------------------------------------------
	assert(wb.btn_step1_next.disabled == true, "Tahap 1: Tombol next harus terkunci di awal")
	
	# Kupas kabel
	wb.is_stripped = true
	wb.wires_container.visible = true
	
	# Urai 4 pasangan kawat
	for pk in ["orange", "green", "blue", "brown"]:
		wb.pair_untwist_counts[pk] = 3
	wb.is_untwisted = true
	
	# Luruskan kawat
	wb._on_straighten_wires_pressed()
	assert(wb.is_straightened == true, "Tahap 1: Kawat harus lurus")
	assert(wb.btn_step1_next.disabled == false, "Tahap 1: Tombol next harus terbuka setelah kawat lurus")
	print("[PASS 1/5] Tahap 1: Kupas, urai manual, dan pelurusan kawat tuntas.")

	# --------------------------------------------------------------------------
	# TAHAP 2: SUSUN PINOUT & FLUSH CUT MANUAL
	# --------------------------------------------------------------------------
	wb._advance_stage(2)
	assert(wb.current_step == 2, "Tahap 2: harus pindah ke Tahap 2")
	assert(wb.btn_step2_next.disabled == true, "Tahap 2: Tombol next harus terkunci sebelum urutan & flush cut")
	
	# Atur pinout T568B untuk Sisi A dan Sisi B
	wb._apply_preset_to_current_side("B")
	wb.current_side = "B"
	wb._apply_preset_to_current_side("B")
	wb.current_side = "A"
	
	# Masih terkunci karena belum flush cut
	assert(wb.btn_step2_next.disabled == true, "Tahap 2: Tombol next masih harus terkunci sebelum flush cut")
	
	# Lakukan simulasi gestur swipe flush cut
	var cut_ev = InputEventMouseMotion.new()
	cut_ev.position = Vector2(100, 10)
	wb.cutter_drag_active = true
	wb.cutter_drag_start_x = 10.0
	wb._on_cutter_track_gui_input(cut_ev)
	
	assert(wb.is_cut_flush == true, "Tahap 2: Kawat harus terpotong rata 12mm")
	assert(wb.btn_step2_next.disabled == false, "Tahap 2: Tombol next harus terbuka setelah pinout lengkap & dipotong rata")
	print("[PASS 2/5] Tahap 2: Penataan pinout 1-8 dan gestur flush cut 12mm tuntas.")

	# --------------------------------------------------------------------------
	# TAHAP 3: SISIP RJ-45 & PENEKANAN TUAS RATCHET CRIMPER
	# --------------------------------------------------------------------------
	wb._advance_stage(3)
	assert(wb.current_step == 3, "Tahap 3: harus pindah ke Tahap 3")
	assert(wb.btn_step3_next.disabled == true, "Tahap 3: Tombol next harus terkunci sebelum kedua ujung dicrimp")
	
	# Verifikasi & susun pinout ke T568B
	for i in range(8):
		wb.slots_a[i] = wb.T568B_PINOUT[i]
		wb.slots_b[i] = wb.T568B_PINOUT[i]
	wb.crimp_results["A"]["pinout_ok"] = true
	wb.crimp_results["B"]["pinout_ok"] = true
	wb.crimp_results["A"]["scrambled"] = true
	wb.crimp_results["B"]["scrambled"] = true

	# Crimp Ujung A via gestur tuas ratchet
	wb.crimp_lever_drag_active = true
	wb.crimp_lever_start_y = 10.0
	var drag_ev1 = InputEventMouseMotion.new()
	drag_ev1.position = Vector2(10, 85) # delta Y = 75px
	wb._on_crimp_lever_gui_input(drag_ev1)
	assert(wb.is_crimped_a == true, "Tahap 3: Ujung A harus tercrimp")
	assert(wb.btn_step3_next.disabled == true, "Tahap 3: Tombol next harus tetap terkunci saat baru Ujung A yang dicrimp")
	
	# Crimp Ujung B via gestur tuas ratchet
	wb.crimp_lever_drag_active = true
	wb.crimp_lever_start_y = 10.0
	var drag_ev2 = InputEventMouseMotion.new()
	drag_ev2.position = Vector2(10, 85)
	wb._on_crimp_lever_gui_input(drag_ev2)
	assert(wb.is_crimped_b == true, "Tahap 3: Ujung B harus tercrimp")
	assert(wb.btn_step3_next.disabled == false, "Tahap 3: Tombol next harus terbuka setelah kedua ujung dicrimp")
	print("[PASS 3/5] Tahap 3: Penekanan tuas ratchet tang crimper pada kedua ujung tuntas.")

	# --------------------------------------------------------------------------
	# TAHAP 4: UJI LAN TESTER (CONTINUITY SWEEP)
	# --------------------------------------------------------------------------
	wb._advance_stage(4)
	assert(wb.current_step == 4, "Tahap 4: harus pindah ke Tahap 4")
	assert(wb.btn_step4_next.disabled == true, "Tahap 4: Tombol next harus terkunci sebelum sweep tester selesai")
	
	# Colok kabel ke tester & jalankan siklus pengujian
	wb._toggle_plug_tester()
	assert(wb.is_plugged_tester == true, "Tahap 4: Kabel harus dicolokkan ke tester")
	wb._start_tester_cycle()
	
	# Jalankan 8 langkah pin pada sequencer tester
	for p in range(8):
		wb._test_step_pin(p)
	wb._finish_tester_cycle()
	
	assert(wb.btn_step4_next.disabled == false, "Tahap 4: Tombol next harus terbuka setelah sweep tester lulus QC")
	print("[PASS 4/5] Tahap 4: Colok kabel dan evaluasi continuity tester 8-LED tuntas.")

	# --------------------------------------------------------------------------
	# TAHAP 5: INTERKONEKSI DUAL LAPTOP, PING & KLAIM REWARD
	# --------------------------------------------------------------------------
	wb._advance_stage(5)
	assert(wb.current_step == 5, "Tahap 5: harus pindah ke Tahap 5")
	assert(wb.btn_claim_reward.disabled == true, "Tahap 5: Tombol klaim reward harus terkunci sebelum ping sukses")
	
	# Hidupkan kedua laptop & colok kabel
	wb.laptop1_power = true
	wb.laptop1_state = "READY"
	wb.laptop2_power = true
	wb.laptop2_state = "READY"
	wb.lan_cable_plugged = true
	
	# Pilih skenario PC-ke-Switch (cocok untuk kabel straight T568B)
	wb._select_ping_scenario("pc_to_switch")
	wb._start_ping_test()
	wb._evaluate_ping_completion()
	
	assert(wb.btn_claim_reward.disabled == false, "Tahap 5: Tombol klaim reward harus aktif setelah ping 0% packet loss")
	
	# Klaim reward
	wb._on_claim_reward_pressed()
	assert(wb.is_reward_claimed == true, "Tahap 5: Status reward harus terklaim")
	print("[PASS 5/5] Tahap 5: Dual laptop ping test dan klaim reward berhasil.")

	print("==================================================")
	print("[SUKSES] SELURUH PIPELINE WORKBENCH TAHAP 1-5 LULUS 100%!")
	print("==================================================")
	quit(0)
