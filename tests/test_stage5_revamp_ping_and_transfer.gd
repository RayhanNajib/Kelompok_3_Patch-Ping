extends SceneTree

# ==============================================================================
# TEST SUITE: TAHAP 5 SIMPLIFIED & FOCUSED - CLI PING & SMB FILE TRANSFER
# ==============================================================================

func _init() -> void:
	print("\n========================================================")
	print(">>> MENJALANKAN TEST TAHAP 5 FOKUS: PING & FILE TRANSFER <<<")
	print("========================================================\n")

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb._ready()

	# Pindah ke Tahap 5 dengan kabel valid hasil Tahap 1, 2 & 3
	wb.is_stripped = true
	wb.is_untwisted = true
	wb.is_cut_flush = true
	for i in range(8):
		wb.slots_a[i] = wb.T568B_PINOUT[i]
		wb.slots_b[i] = wb.T568B_PINOUT[i]
	wb.is_crimped_a = true
	wb.is_crimped_b = true

	wb._advance_stage(5)
	assert(wb.current_step == 5, "Harus berada di Tahap 5")
	assert(wb.btn_claim_reward != null, "Tombol klaim reward harus terpasang")
	print("[PASS 1/6] Inisialisasi Tahap 5 & Rak Kabel berhasil.")

	# --------------------------------------------------------------------------
	# TEST 2: Rak Kabel & Carrier Link Hardware
	# --------------------------------------------------------------------------
	wb._select_s5_cable(0) # Kabel Siswa
	assert(wb.s5_selected_cable_idx == 0, "Kabel siswa harus terpilih")
	var cable = wb._get_current_s5_cable_model()
	assert(cable != null, "Model kabel siswa harus valid")

	# Test ganti ke kabel referensi straight
	wb._select_s5_cable(1)
	assert(wb.s5_selected_cable_idx == 1, "Kabel ref straight harus terpilih")
	var c_straight = wb._get_current_s5_cable_model()
	assert(c_straight.end_a["pinout"] == wb.T568B_PINOUT, "Pinout Straight harus T568B")

	# Test ganti ke kabel referensi crossover
	wb._select_s5_cable(2)
	assert(wb.s5_selected_cable_idx == 2, "Kabel ref crossover harus terpilih")
	var c_cross = wb._get_current_s5_cable_model()
	assert(c_cross.end_a["pinout"] == wb.T568A_PINOUT, "Pinout Ujung A Crossover harus T568A")

	# Kembalikan ke kabel siswa
	wb._select_s5_cable(0)
	print("[PASS 2/6] Verifikasi Rak Kabel (Siswa, Ref Straight, Ref Crossover) sukses.")

	# --------------------------------------------------------------------------
	# TEST 3: Ghost Typing & Uji Ping CMD Terminal
	# --------------------------------------------------------------------------
	wb._switch_subtab_step5(1)
	assert(wb.active_subtab_step5 == 1, "Harus aktif di Tab 1 (Ping)")

	# Test Loopback
	wb._execute_s5_terminal_command("ping 127.0.0.1")
	assert(wb.s5_ping_step1_done, "Ping Loopback 127.0.0.1 harus berhasil")
	assert("Reply from 127.0.0.1" in wb.terminal_text.get_parsed_text(), "Terminal harus mencatat balasan localhost")

	# Test Local NIC
	wb._execute_s5_terminal_command("ping 192.168.1.10")
	assert(wb.s5_ping_step2_done, "Ping Local NIC 192.168.1.10 harus berhasil")

	# Test Autofill Ghost Target
	wb._on_s5_terminal_autofill()
	assert(wb.s5_typed_text == "ping 192.168.1.20", "Autofill harus mengisi ping target")

	# Test Submit Ping Target
	wb._on_s5_terminal_submit()
	assert(wb.s5_ping_step3_done, "Ping Target 192.168.1.20 harus tuntas")
	assert("0% loss" in wb.terminal_text.get_parsed_text(), "Hasil ping harus 0% packet loss")
	print("[PASS 3/6] Ghost typing, TAB autofill, dan uji ping CLI sukses.")

	# --------------------------------------------------------------------------
	# TEST 4: Firewall Troubleshooting
	# --------------------------------------------------------------------------
	wb.s5_firewall_lp2 = true
	wb._execute_s5_terminal_command("ping 192.168.1.20")
	assert("Request timed out" in wb.terminal_text.get_parsed_text(), "Firewall aktif harus menghasilkan timeout")
	assert(wb.s5_ping_passed == false, "Ping gagal harus mengunci status kelulusan ping")
	assert(wb.btn_subtab_transfer.disabled == true, "Tab 2 harus terkunci saat ping gagal")
	
	# Matikan firewall dan lakukan ping ulang sukses untuk membuka kunci Tab 2
	wb.s5_firewall_lp2 = false
	wb._execute_s5_terminal_command("ping 192.168.1.20")
	assert(wb.s5_ping_passed == true, "Ping sukses setelah firewall dimatikan")
	assert(wb.btn_subtab_transfer.disabled == false, "Tab 2 harus terbuka setelah ping sukses")
	print("[PASS 4/6] Firewall troubleshooting interaktif & verifikasi kunci Tab 2 sukses.")

	# --------------------------------------------------------------------------
	# TEST 5: Tab 2 - Pengiriman Berkas SMB
	# --------------------------------------------------------------------------
	wb._switch_subtab_step5(2)
	assert(wb.active_subtab_step5 == 2, "Harus aktif di Tab 2 (Transfer Berkas)")
	assert(wb.subtab_transfer_panel.visible == true, "Panel transfer harus terlihat")

	# Pilih berkas 2 (dokumentasi_kabel.jpg)
	wb._select_s5_transfer_file(1)
	assert(wb.file_transfer_size_mb == 12.0, "Ukuran file harus 12 MB")

	# Mulai transfer
	wb._start_s5_file_transfer()
	assert(wb.file_transfer_running == true, "Transfer berkas harus berjalan")

	# Simulasikan progres transfer
	wb._process_file_transfer(15.0)
	assert(wb.file_transfer_done == true, "Transfer berkas harus selesai")
	assert("VALID MATCH" in wb.lbl_transfer_checksum.text, "Checksum SHA-256 harus cocok")
	print("[PASS 5/6] Transfer berkas SMB 3.1.1 dan verifikasi SHA-256 sukses.")

	# --------------------------------------------------------------------------
	# TEST 6: Evaluasi Praktikum & Klaim Reward
	# --------------------------------------------------------------------------
	var eval = wb._calculate_s5_score()
	assert(eval["score"] >= 80, "Skor praktikum harus tinggi untuk kabel bagus")
	assert(eval["is_ping_ok"] == true, "Status ping harus OK")
	assert(eval["is_transfer_ok"] == true, "Status transfer harus OK")

	# Klaim reward
	assert(wb.btn_claim_reward.disabled == false, "Tombol klaim reward harus aktif")
	wb._on_claim_reward_pressed()
	assert(wb.is_reward_claimed == true, "Status reward harus terklaim")
	print("[PASS 6/6] Lembar kerja evaluasi TKJ dan klaim reward sukses.")

	print("\n========================================================")
	print(">>> SEMUA 6 UNIT TEST TAHAP 5 SIMPLIFIED LULUS 100%! <<<")
	print("========================================================\n")
	wb.free()
	quit(0)
