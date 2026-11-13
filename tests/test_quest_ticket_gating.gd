extends SceneTree

# ==============================================================================
# TEST QUEST GATING + TICKET ECONOMY (OPSI B)
# Tahap 2-5 terkunci sampai tahap sebelumnya selesai; stripper terkunci,
# mulai dengan 1 ticket; 1 quest selesai = +1 ticket.
# ==============================================================================

func _init() -> void:
	print("\n==================================================")
	print("[UNIT TEST] QUEST GATING & EKONOMI TICKET (OPSI B)")
	print("==================================================")

	var wb = preload("res://scripts/WiringWorkbench.gd").new()
	wb._ready()

	# 1. State awal: 1 ticket, stripper terkunci, sisir & crimper dimiliki
	assert(wb.tickets == 1, "Awalan: harus pegang 1 ticket untuk beli stripper")
	assert(wb.owned_tools["stripper"] == false, "Awalan: stripper harus TERKUNCI")
	assert(wb.owned_tools["comb"] == true, "Awalan: sisir kawat harus dimiliki (bawaan)")
	assert(wb.owned_tools["crimper"] == true, "Awalan: tang crimping harus dimiliki (bawaan)")
	assert(wb.owned_tools["cutter"] == false, "Awalan: cutter harus terkunci")
	assert(wb.owned_tools["rj45"] == false, "Awalan: RJ45 plug harus terkunci")
	assert(wb.owned_tools["tester"] == false, "Awalan: tester harus terkunci")
	assert(wb.highest_unlocked_stage == 1, "Awalan: hanya Tahap 1 yang terbuka")
	print("[PASS 1/7] State awal Opsi B valid (1 ticket, stripper terkunci, sisir+crimper dimiliki).")

	# 2. Gating: tidak bisa lompat forward tanpa unlock
	wb._switch_step(3)
	assert(wb.current_step == 1, "Gating: _switch_step(3) harus diblok (tetap Tahap 1)")
	wb._switch_step(2)
	assert(wb.current_step == 1, "Gating: _switch_step(2) harus diblok (tetap Tahap 1)")
	print("[PASS 2/7] Gating tahap: lompat forward ke tahap terkunci diblokir.")

	# 3. Gating bypass: force switch (untuk test/debug) tetap bisa
	wb._switch_step(2, true)
	assert(wb.current_step == 2, "Force switch: _switch_step(2, true) harus pindah ke Tahap 2")
	wb._switch_step(1, true)
	assert(wb.current_step == 1, "Force switch: kembali ke Tahap 1")
	print("[PASS 3/7] Force switch (bypass) tetap berfungsi untuk keperluan internal.")

	# 4. Beli stripper dengan 1 ticket
	wb._buy_tool(0)
	assert(wb.owned_tools["stripper"] == true, "Beli: stripper harus jadi dimiliki")
	assert(wb.tickets == 0, "Beli: ticket harus berkurang 1 -> 0")
	print("[PASS 4/7] Pembelian stripper: -1 ticket, stripper terbuka.")

	# 5. Beli lagi tanpa ticket -> ditolak, tetap 0
	wb._buy_tool(2) # cutter
	assert(wb.owned_tools["cutter"] == false, "Beli gagal: cutter tetap terkunci tanpa ticket")
	assert(wb.tickets == 0, "Beli gagal: ticket tidak boleh negatif")
	print("[PASS 5/7] Pembelian tanpa ticket ditolak (tidak negatif).")

	# 6. Selesaikan Quest Tahap 1 via _advance_stage -> +1 ticket, Tahap 2 terbuka
	wb._advance_stage(2)
	assert(wb.current_step == 2, "Advance: _advance_stage(2) harus pindah ke Tahap 2")
	assert(wb.highest_unlocked_stage == 2, "Quest: Tahap 2 harus terbuka setelah Tahap 1 selesai")
	assert(wb.tickets == 1, "Quest: +1 ticket setelah selesai Tahap 1")
	print("[PASS 6/7] _advance_stage: Tahap 1 selesai -> +1 ticket, Tahap 2 terbuka.")

	# 7. Lanjut Tahap 2 -> Tahap 3: +1 ticket, Tahap 3 terbuka
	wb._advance_stage(3)
	assert(wb.current_step == 3, "Advance: _advance_stage(3) harus pindah ke Tahap 3")
	assert(wb.highest_unlocked_stage == 3, "Advance: Tahap 3 harus ikut terbuka")
	assert(wb.tickets == 2, "Advance: +1 ticket lagi (total 2)")
	print("[PASS 7/7] _advance_stage berantai: quest selesai + pindah tahap + ticket bertambah.")

	print("==================================================")
	print("[SUKSES] QUEST GATING & EKONOMI TICKET 7/7 LULUS!")
	print("==================================================")
	quit(0)