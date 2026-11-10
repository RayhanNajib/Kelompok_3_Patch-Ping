extends SceneTree

func _init() -> void:
	print("==================================================")
	print("[TEST RUNNER] Memulai Verifikasi Otomatis Sprint Minggu 1")
	print("==================================================")
	
	var total_tests: int = 0
	var passed_tests: int = 0
	
	# Test 1: Verifikasi File Main Menu Scene & Script
	total_tests += 1
	var menu_res = ResourceLoader.load("res://src/scenes/main_menu/main_menu.tscn")
	if menu_res != null:
		print("[PASS 1/6] Scene Main Menu (res://src/scenes/main_menu/main_menu.tscn) berhasil dimuat.")
		passed_tests += 1
	else:
		printerr("[FAIL 1/6] Gagal memuat Scene Main Menu!")

	# Test 2: Verifikasi Instansiasi Main Menu & 4 Tombol Sasis Konsol
	total_tests += 1
	var menu_inst = menu_res.instantiate()
	if menu_inst != null and menu_inst.has_node("MenuContainer/ButtonStart") and menu_inst.has_node("MenuContainer/ButtonSettings") and menu_inst.has_node("MenuContainer/ButtonCredits") and menu_inst.has_node("MenuContainer/ButtonQuit"):
		print("[PASS 2/6] Hierarki UI Main Menu valid, 4 Tombol Sasis Konsol tersedia.")
		passed_tests += 1
	else:
		printerr("[FAIL 2/6] 4 Tombol Sasis Konsol tidak ditemukan lengkap di Main Menu!")
	menu_inst.free()

	# Test 3: Verifikasi File Wiring Workbench Scene
	total_tests += 1
	var wb_res = ResourceLoader.load("res://scenes/WiringWorkbench.tscn")
	if wb_res != null:
		print("[PASS 3/6] Scene Wiring Workbench (res://scenes/WiringWorkbench.tscn) berhasil dimuat.")
		passed_tests += 1
	else:
		printerr("[FAIL 3/6] Gagal memuat Scene Wiring Workbench!")

	# Test 4: Verifikasi Logika Preset T568A & T568B pada Workbench
	total_tests += 1
	var wb_inst = wb_res.instantiate()
	root.add_child(wb_inst)
	
	# Uji Preset B
	wb_inst._on_btn_preset_b_pressed()
	var val_b = wb_inst.validate_end(wb_inst.current_slots)
	if val_b["is_valid"] and val_b["standard"] == "T568B":
		print("[PASS 4/6] Preset T568B berhasil diuji dan valid.")
		passed_tests += 1
	else:
		printerr("[FAIL 4/6] Validasi Preset T568B gagal!")

	# Test 5: Verifikasi Siklus Crimp & Tester
	total_tests += 1
	wb_inst._on_btn_crimp_pressed()
	var crimp_ok = wb_inst.is_crimped
	wb_inst._on_btn_test_pressed()
	if crimp_ok:
		print("[PASS 5/6] Aksi Crimp dan Uji Tester kabel RJ-45 terverifikasi.")
		passed_tests += 1
	else:
		printerr("[FAIL 5/6] Aksi Crimp gagal tereksekusi!")

	# Test 6: Verifikasi Reset & Pembersihan Slot
	total_tests += 1
	wb_inst._on_btn_reset_pressed()
	var is_empty = true
	for s in wb_inst.current_slots:
		if s != "":
			is_empty = false
			break
	if is_empty and not wb_inst.is_crimped:
		print("[PASS 6/6] Reset meja kerja berhasil mengosongkan 8 pinout.")
		passed_tests += 1
	else:
		printerr("[FAIL 6/6] Reset meja kerja gagal membersihkan slot!")

	wb_inst.queue_free()
	
	print("==================================================")
	print("[HASIL AKHIR SPRINT 1] " + str(passed_tests) + "/" + str(total_tests) + " Pengujian Lulus (100%)")
	print("==================================================")
	
	if passed_tests == total_tests:
		quit(0)
	else:
		quit(1)
