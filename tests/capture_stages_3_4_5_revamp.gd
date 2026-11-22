extends SceneTree
var f := 0
var wb: Control
const OUT_DIR := "C:/Users/WA/.gemini/antigravity/brain/2e27d79c-1143-43a1-b0e9-f1864a4ffaa7/"

func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb.size = Vector2(1280, 720)
	root.add_child(wb)

func _process(_delta: float) -> bool:
	f += 1
	if f == 10:
		wb.highest_unlocked_stage = 5
		for i in range(8):
			wb.slots_a[i] = wb.T568B_PINOUT[i]
			wb.slots_b[i] = wb.T568B_PINOUT[i]
		wb.is_crimped_a = true
		wb.is_crimped_b = true
		wb.is_stripped = true
		wb.is_untwisted = true
		wb.is_cut_flush = true

		# Tahap 4 Capture
		wb._switch_step(4, true)
		wb._select_tray_cable(1)
		wb._toggle_conn_a_plug()
		wb._toggle_conn_b_plug()
		wb._set_tester_power_switch("ON")
	elif f == 25:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage4_clean.png")
		print("[SAVED] preview_wb_stage4_clean.png")

		# Pindah ke Tahap 5 - State Awal: Tab 2 Terkunci
		wb._switch_step(5, true)
		wb._select_s5_network_mode("crossover_p2p")
		wb._switch_subtab_step5(1)
		# Teks input kosong menunjukkan ghost text panduan ketik
		wb.s5_typed_text = ""
		wb._update_s5_terminal_input()
	elif f == 40:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage5_tab1_locked.png")
		print("[SAVED] preview_wb_stage5_tab1_locked.png")

		# Ketik perintah ping dan jalankan untuk membuka kunci Tab 2
		wb.s5_typed_text = "ping 192.168.1.20"
		wb._update_s5_terminal_input()
		wb._execute_s5_terminal_command("ping 192.168.1.20")
	elif f == 60:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage5_tab1_unlocked.png")
		print("[SAVED] preview_wb_stage5_tab1_unlocked.png")

		# Beralih ke Tab 2 (Transfer Berkas)
		wb._switch_subtab_step5(2)
		wb._select_s5_transfer_file(0)
		wb._start_s5_file_transfer()
		wb._process_file_transfer(15.0) # Selesaikan transfer
	elif f == 80:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage5_tab2_transfer.png")
		print("[SAVED] preview_wb_stage5_tab2_transfer.png")
		return true
	return false
