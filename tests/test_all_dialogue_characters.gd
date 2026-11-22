extends SceneTree

var _fail := 0

func _check(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		_fail += 1
		print("[FAIL] ", msg)

func _init():
	_run.call_deferred()

func _run():
	var scene_res = load("res://src/scenes/gameplay/overworld_room/tech_office.tscn")
	var scene = scene_res.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	
	var dialogue = scene.get_node("UI/DialogueBox")
	var panel = dialogue.get_node("Panel")
	var badge = dialogue.find_child("SpeakerBadge", true, false)
	var speaker_lbl = dialogue.find_child("SpeakerLabel", true, false)
	var text_lbl = dialogue.find_child("TextLabel", true, false)
	var continue_lbl = dialogue.find_child("ContinueLabel", true, false)
	
	var test_entries = [
		{
			"speaker": "Pak Budi (Lead Network Engineer)",
			"text": "Cek papan tugas di sebelah kiriku untuk melihat tiket komplain gangguan jaringan hari ini. Kalau stok kabel atau konektor RJ-45 habis, kamu bisa beli di Mba Maya (Counter Toko)!",
			"portrait": "res://assets/sprites/portraits/portrait_supervisor.png"
		},
		{
			"speaker": "Poster Diagram Standar Kabel",
			"text": "[STANDAR SUSUNAN WARNA KABEL LAN UTP]\n\n• Standar T568A: Putih Hijau, Hijau, Putih Orange, Biru, Putih Biru, Orange, Putih Cokelat, Cokelat.\n• Standar T568B: Putih Orange, Orange, Putih Hijau, Biru, Putih Biru, Hijau, Putih Cokelat, Cokelat.",
			"portrait": ""
		},
		{
			"speaker": "Mba Maya (Logistik Toko)",
			"text": "Halo Mas Rian! Butuh tambahan stok konektor RJ-45, kabel Cat6, atau kopi stamina?",
			"portrait": "res://assets/sprites/portraits/portrait_shopkeeper.png"
		},
		{
			"speaker": "Rian (Teknisi Jaringan)",
			"text": "Target persiapanku sebelum berangkat:\n1. Mandi di kamar mandi (gosok sabun antiseptik sampai 100%).\n2. Ganti pakaian dari piyama ke seragam teknisi di lemari.\n3. Seduh kopi & periksa perlengkapan teknisi.\nSaatnya bergerak!",
			"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png"
		},
		{
			"speaker": "Jam Weker & Jadwal Shift",
			"text": "[STATUS WAKTU & JADWAL DINAS]\n• Waktu Saat Ini: 07:15 WIB\n• Hari Dinas: Hari ke-1\n• Lokasi Tugas: Network Operations Center (NOC) Gedung Cyber Net\n• Jadwal Standby: 08:00 - 17:00 WIB",
			"portrait": ""
		},
		{
			"speaker": "Core Server Rack 42U",
			"text": "Rak Server Utama NOC (Core Switch L3 & Edge Router):\n\n• Status Port: 24/24 GIGABIT LINK UP\n• Throughput: 980 Mbps (Traffic Optimal)\n• Packet Loss: 0.00%\n• Suhu Ruang Server: 19°C (Pendingin AC Presisi Aktif)",
			"portrait": ""
		},
		{
			"speaker": "Radio Panggilan NOC",
			"text": "*BZZZZT! BZZZZT!* [BROADCAST DARI PAK JOKO - SUPERVISOR NOC]:\n'Panggilan darurat untuk seluruh personil teknisi! Link fiber backbone & patch panel switch rack lantai server terputus! Segera bersiap: mandi bersih, pakai seragam dinas teknisi, pastikan crimper & tester siap di meja kerja, lalu berangkat ke kantor secepatnya!'",
			"portrait": ""
		}
	]
	
	for entry in test_entries:
		dialogue.start_dialogue([entry])
		await process_frame
		await process_frame
		
		var spk_text = entry["speaker"]
		var font = speaker_lbl.get_theme_font("font")
		var font_sz = speaker_lbl.get_theme_font_size("font_size")
		var text_sz = font.get_string_size(spk_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz)
		
		print("\n--- Testing speaker: '%s' ---" % spk_text)
		print("Badge width: %.1f, Text width: %.1f, Margin slack: %.1f" % [badge.size.x, text_sz.x, badge.size.x - text_sz.x])
		_check(badge.size.x >= text_sz.x + 16.0, "Badge width (%.1f) exceeds text width (%.1f) by >= 16px" % [badge.size.x, text_sz.x])
		_check(badge.offset_right - badge.offset_left >= text_sz.x + 16.0, "Badge offsets encompass text")
		_check(badge.size.x <= 720.0, "Badge width does not exceed max constraint")
		
		# Check TextLabel bounds relative to Panel
		var right_edge = text_lbl.position.x + text_lbl.size.x
		print("TextLabel X: %.1f, Width: %.1f -> Right edge: %.1f (Panel width: %.1f)" % [text_lbl.position.x, text_lbl.size.x, right_edge, panel.size.x])
		_check(right_edge <= panel.size.x - 20.0, "TextLabel stays inside Panel right margin with >= 20px padding")
		_check(text_lbl.position.y >= 16.0, "TextLabel Y position has good top clearance")
		_check(text_lbl.position.y + text_lbl.size.y <= panel.size.y - 15.0, "TextLabel fits vertically inside Panel")
		
		# Check ContinueLabel bounds
		_check(continue_lbl.position.x + continue_lbl.size.x <= panel.size.x, "ContinueLabel fits horizontally")
		_check(continue_lbl.position.y + continue_lbl.size.y <= panel.size.y, "ContinueLabel fits vertically inside panel")

	print("\n==========================================")
	print("ALL DIALOGUE CHARACTERS TEST RESULT: FAIL = %d" % _fail)
	print("==========================================")
	quit(1 if _fail > 0 else 0)
