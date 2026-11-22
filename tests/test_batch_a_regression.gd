extends SceneTree

# ==============================================================================
# TEST REGRESI BATCH A: 3 BUG STABILISASI
# 1. Shop bisa klik kartu & beli (input barang & tombol beli tidak overlap/di luar bounds)
# 2. Transisi tidur langsung ke pagi tanpa animasi domba
# 3. Vignette hijau victory tampil satu kali (one-shot) lalu pemain bisa keluar
# ==============================================================================

var _fail := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	if condition:
		print("[PASS] ", message)
	else:
		_fail += 1
		print("[FAIL] ", message)

func _run() -> void:
	print("\n==================================================")
	print("[REGRESI BATCH A] MEMULAI VERIFIKASI 3 BUG")
	print("==================================================")

	var gs = root.get_node_or_null("GameState")
	if not gs:
		print("FATAL: GameState tidak ditemukan")
		quit(1)
		return

	# --------------------------------------------------------------------------
	# BUG 1: SHOP BISA KLIK INPUT BARANG & BELI
	# --------------------------------------------------------------------------
	print("\n--- PENGUJIAN 1: SHOP MODAL ---")
	gs.reset_progress()
	gs.tutorial_seen = true
	gs.tickets = 5
	for k in gs.owned_tools.keys():
		gs.owned_tools[k] = false

	var office = load("res://src/scenes/gameplay/overworld_room/tech_office.tscn").instantiate()
	root.add_child(office)
	await process_frame
	await process_frame

	var shop = office.get_node_or_null("UI/ShopModal")
	_check(shop != null, "ShopModal terpasang di scene tech_office")
	if shop:
		shop.open()
		await process_frame
		await process_frame

		_check(shop.visible, "Shop terbuka dan visible")
		_check(shop.selected_item_idx == 0, "Item pertama (stripper) otomatis terpilih saat buka shop")

		var ic = shop.get_node_or_null("Panel/Scroll/ItemContainer")
		_check(ic != null and ic.get_child_count() == gs.shop_catalog.size(), "Daftar kartu item ter-render sesuai katalog")

		# Uji klik kartu 1 (comb / flush cutter)
		if ic and ic.get_child_count() > 1:
			var card1 = ic.get_child(1)
			_check(card1 is Button, "Kartu item bertipe Button (murni klik-able)")
			card1.pressed.emit()
			await process_frame
			_check(shop.selected_item_idx == 1, "Klik kartu 1 berhasil memilih item indeks 1")

		# Uji posisi & bounds tombol beli di inspector
		var insp = shop.inspector_panel
		var buy_btn = shop.inspector_buy_btn
		var close_btn = shop.close_btn
		_check(insp != null and buy_btn != null, "Inspector panel dan tombol beli aktif")

		# Tombol beli harus berada di DALAM inspector_panel (Y + Height <= insp.size.y)
		var btn_inside = (buy_btn.position.y + buy_btn.size.y) <= insp.size.y
		_check(btn_inside, "Tombol beli berada 100% di dalam area inspector panel (Y=" + str(buy_btn.position.y + buy_btn.size.y) + ", Max=" + str(insp.size.y) + ")")

		# Tombol beli dan CloseBtn tidak boleh saling menumpuk (kolom berbeda)
		var close_rect = close_btn.get_global_rect()
		var buy_rect = buy_btn.get_global_rect()
		var overlap = close_rect.intersects(buy_rect)
		_check(not overlap, "Tombol Tutup Toko dan Tombol Beli tidak overlap/tumpang tindih")

		# Uji pembelian item via tombol beli
		shop.selected_item_idx = 0 # Pilih stripper
		shop._update_inspector_display()
		await process_frame
		_check(not buy_btn.disabled, "Tombol beli aktif karena tiket mencukupi (5 tiket)")

		var prev_tickets = gs.tickets
		shop._on_buy_selected_item()
		await process_frame

		_check(gs.is_tool_owned("stripper"), "Alat stripper berhasil dibeli dan owned di GameState")
		_check(gs.tickets == prev_tickets - 1, "Tiket berkurang tepat 1 setelah pembelian (sisa %d)" % gs.tickets)
		_check(buy_btn.disabled, "Tombol beli ter-disable otomatis setelah item dimiliki")

	# --------------------------------------------------------------------------
	# BUG 2: TRANSISI TIDUR LANGSUNG KE PAGI TANPA ANIMASI DOMBA
	# --------------------------------------------------------------------------
	print("\n--- PENGUJIAN 2: TRANSISI TIDUR KE PAGI ---")
	var prev_day = gs.day
	gs.completed_quests_today = 1
	_check(not ResourceLoader.exists("res://src/ui/sleep_cutscene.gd"), "Animasi domba sleep_cutscene.gd tidak ada di codebase")

	# Simulasikan start_new_day
	gs.start_new_day()
	_check(gs.day == prev_day + 1, "Hari bertambah setelah tidur (Hari %d -> %d)" % [prev_day, gs.day])
	_check(gs.completed_quests_today == 0, "Kuota tugas harian di-reset ke 0 untuk hari baru")

	# --------------------------------------------------------------------------
	# BUG 3: VICTORY VIGNETTE HIJAU ONE-SHOT DAN BISA KELUAR
	# --------------------------------------------------------------------------
	print("\n--- PENGUJIAN 3: VICTORY VIGNETTE HIJAU ONE-SHOT ---")
	var ov_script = load("res://src/ui/quest_complete_overlay.gd")
	_check(ov_script != null, "Script quest_complete_overlay.gd dapat dimuat")

	var ov1 = ov_script.show_for(office, 1, "Tes Selesai Tahap 1")
	await process_frame
	_check(ov1 != null, "Overlay victory hijau berhasil dimunculkan")

	# Panggilan kedua harus one-shot (mengembalikan instance yang sama atau tidak duplicate)
	var ov2 = ov_script.show_for(office, 1, "Tes Selesai Tahap 1 Panggilan 2")
	_check(ov1 == ov2, "One-shot guard: overlay tidak diduplikasi/looping")

	# Pemain bisa keluar via ESC / tombol dismiss
	if ov1 and is_instance_valid(ov1):
		ov1._finish()
		await process_frame
		_check(not is_instance_valid(ov1) or ov1.is_queued_for_deletion(), "Overlay dapat ditutup langsung tanpa tertahan")

	# Uji Workbench one-shot & stage transition
	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	office.add_child(wb)
	await process_frame
	_check(wb.current_step == 1, "Workbench mulai di tahap 1")
	wb._advance_stage(2)
	_check(wb.current_step == 2, "Advance stage sukses beralih ke tahap 2")

	print("\n==================================================")
	print("HASIL REGRESI BATCH A: %s (Gagal: %d)" % ["LULUS SEMUA" if _fail == 0 else "ADA GAGAL", _fail])
	print("==================================================")
	office.queue_free()
	quit(1 if _fail > 0 else 0)
