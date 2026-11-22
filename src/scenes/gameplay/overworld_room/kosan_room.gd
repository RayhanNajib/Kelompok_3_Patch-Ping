extends Node2D

@onready var player = $Props/PlayerRPG if has_node("Props/PlayerRPG") else $PlayerRPG
@onready var dialogue_box = $UI/DialogueBox
@onready var hud = $UI/RPGHUD
@onready var fade_rect = $UI/FadeRect
@onready var camera = $Camera2D
@onready var canvas_modulate = get_node_or_null("CanvasModulate")
@onready var light_desk = get_node_or_null("Props/StudyDesk/PointLight2D")
@onready var light_clock = get_node_or_null("Props/NightstandClock/PointLight2D")

var clothes_modal_scene = preload("res://src/ui/clothes_drag_modal.tscn")
var shower_modal_scene = preload("res://src/ui/shower_scrub_modal.tscn")
var active_modal: CanvasLayer = null

var cinematic_overlay: CanvasLayer = null

func _ready() -> void:
	# Setup camera limits & snap camera instan ke pemain agar tidak ada gerakan liar
	if camera:
		camera.zoom = Vector2(3.0, 3.0)
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = 640
		camera.limit_bottom = 360
		if is_instance_valid(player):
			camera.position = player.position
		camera.reset_smoothing()
	
	# Hubungkan cinematic overlay shader
	var cin_scene = load("res://src/ui/cinematic_overlay.tscn")
	if cin_scene:
		cinematic_overlay = cin_scene.instantiate()
		add_child(cinematic_overlay)
	
	_connect_props()
	
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	
	# Inisialisasi waktu ruangan (Siang atau Malam)
	if (GameState.has_meta("night_mode") and GameState.get_meta("night_mode")) or GameState.completed_quests_today > 0:
		set_time_of_day("night", false)
	else:
		set_time_of_day("day", false)
	
	# Fade in dari hitam
	fade_rect.modulate.a = 1.0
	var tw = create_tween()
	tw.tween_property(fade_rect, "modulate:a", 0.0, 0.8)
	tw.tween_callback(func():
		_check_day_prologue()
	)

func _process(_delta: float) -> void:
	if is_instance_valid(player) and camera:
		camera.position = player.position

func _connect_props() -> void:
	var props_node = get_node_or_null("Props")
	if not props_node:
		return
		
	for p in props_node.get_children():
		if p.has_signal("interacted"):
			match p.prop_type:
				"bed":
					p.interacted.connect(_on_bed_interacted)
				"clock":
					p.interacted.connect(_on_clock_interacted)
				"wardrobe":
					p.interacted.connect(_on_wardrobe_interacted)
				"mirror":
					p.interacted.connect(_on_mirror_interacted)
				"bath":
					p.interacted.connect(_on_bath_interacted)
				"coffee":
					p.interacted.connect(_on_coffee_interacted)
				"poster":
					p.interacted.connect(_on_poster_interacted)
				"pc":
					p.interacted.connect(_on_pc_interacted)
				"toolbox":
					p.interacted.connect(_on_toolbox_interacted)
				"fridge":
					p.interacted.connect(_on_fridge_interacted)
				"door":
					p.interacted.connect(_on_door_interacted)

func _focus_in_cam() -> void:
	# Tetap pertahankan zoom 3.0x yang stabil, tidak melompat mendadak saat dialog/cutscene
	if cinematic_overlay and cinematic_overlay.has_method("fade_in"):
		cinematic_overlay.fade_in(0.3)

func _focus_out_cam() -> void:
	if cinematic_overlay and cinematic_overlay.has_method("fade_out"):
		cinematic_overlay.fade_out(0.3)

func _check_day_prologue() -> void:
	if GameState.day == 1 and not GameState.has_meta("prologue_seen"):
		GameState.set_meta("prologue_seen", true)
		_trigger_prologue()
	elif GameState.day > 1 and not GameState.is_showered:
		_show_morning_reminder()

func _trigger_prologue() -> void:
	player.can_move = false
	_focus_in_cam()
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("alarm")
		
	dialogue_box.start_dialogue([
		{
			"speaker": "Narator Cerita",
			"portrait": "",
			"text": "Pukul 07:15 WIB - Kamar Kos Rian.\nSuara dering jam weker memecah keheningan pagi. Hari ini adalah hari pertama Rian memulai masa dinas sebagai Teknisi Jaringan Lapangan di Network Operations Center (NOC)."
		},
		{
			"speaker": "Rian (Masih Mengantuk)",
			"portrait": "res://assets/sprites/portraits/portrait_player_pajamas.png",
			"text": "*Hoaaam...* Sudah pukul tujuh lewat! Kepala masih agak berat, tapi hari ini hari perdana dinas di NOC. Aku tidak boleh terlambat semenit pun."
		},
		{
			"speaker": "Radio Panggilan NOC",
			"portrait": "res://assets/sprites/portraits/portrait_supervisor.png",
			"text": "*BZZZZT! BZZZZT!* [BROADCAST DARI PAK JOKO - SUPERVISOR NOC]:\n'Panggilan darurat untuk seluruh personil teknisi! Link fiber backbone & patch panel switch rack lantai server terputus! Segera bersiap: mandi bersih, pakai seragam dinas teknisi, pastikan crimper & tester siap di meja kerja, lalu berangkat ke kantor secepatnya!'"
		},
		{
			"speaker": "Rian (Siap Beraksi)",
			"portrait": "res://assets/sprites/portraits/portrait_player_pajamas.png",
			"text": "Gawat, insiden besar di hari pertama! Target persiapanku sebelum berangkat:\n1. Mandi di kamar mandi (gosok sabun antiseptik sampai 100%).\n2. Ganti pakaian dari piyama ke seragam teknisi di lemari.\n3. Seduh kopi & periksa perlengkapan teknisi.\nSaatnya bergerak!"
		}
	])

func _show_morning_reminder() -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Rian (Teknisi Jaringan)",
			"portrait": "res://assets/sprites/portraits/portrait_player_pajamas.png" if GameState.outfit == "pajamas" else "res://assets/sprites/portraits/portrait_player_uniform.png",
			"text": "Hari ke-%d telah tiba. Sebelum menuju ke kantor: mandi dulu biar segar, lalu ganti seragam kerja teknisi!" % GameState.day
		}
	])

func _on_bed_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	if GameState.completed_quests_today > 0 or GameState.active_quest.is_empty():
		dialogue_box.start_dialogue([
			{
				"speaker": "Kasur Kos",
				"portrait": "",
				"text": "Kasur empuk dan rapi. Apakah kamu ingin tidur untuk mengakhiri hari ini dan lanjut ke giliran kerja berikutnya?",
				"choices": [
					{
						"text": "Ya, Tidur & Istirahat (Ganti Hari)",
						"callback": Callable(self, "_sleep_and_next_day")
					},
					{
						"text": "Belum, masih mau beraktivitas",
						"callback": null
					}
				]
			}
		])
	else:
		dialogue_box.start_dialogue([
			{
				"speaker": "Rian (Teknisi)",
				"portrait": "res://assets/sprites/portraits/portrait_player_pajamas.png" if GameState.outfit == "pajamas" else "res://assets/sprites/portraits/portrait_player_uniform.png",
				"text": "Masih ada tiket misi gangguan jaringan di kantor yang belum diselesaikan! Segera tuntaskan tiket troubleshooting terlebih dahulu."
			}
		])

func _sleep_and_next_day() -> void:
	player.can_move = false
	var tw = create_tween()
	tw.tween_property(fade_rect, "modulate:a", 1.0, 0.5)
	tw.tween_callback(func():
		GameState.start_new_day()
		set_time_of_day("day", false)
		if is_instance_valid(AudioManager):
			AudioManager.play_sfx("alarm")
		player.position = Vector2(160, 180)
	)
	tw.tween_interval(0.4)
	tw.tween_property(fade_rect, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		player.can_move = true
		_focus_in_cam()
		dialogue_box.start_dialogue([
			{
				"speaker": "Alarm Weker Digital",
				"portrait": "",
				"text": "*BEEP! BEEP! BEEP!* Jam weker berdering! Hari kerja baru telah dimulai (Hari ke-%d). Ayo mandi dan bersiap berangkat kerja!" % GameState.day
			}
		])
	)

func set_time_of_day(time: String, animate: bool = true) -> void:
	if not canvas_modulate:
		return
	var is_night = (time == "night")
	var target_color = Color(0.10, 0.12, 0.22, 1.0) if is_night else Color(1.0, 0.98, 0.95, 1.0)
	var desk_energy = 1.2 if is_night else 0.0
	var clock_energy = 0.85 if is_night else 0.0
	
	if animate:
		var tw = create_tween().set_parallel(true)
		tw.tween_property(canvas_modulate, "color", target_color, 1.5)
		if is_instance_valid(light_desk):
			tw.tween_property(light_desk, "energy", desk_energy, 1.2)
		if is_instance_valid(light_clock):
			tw.tween_property(light_clock, "energy", clock_energy, 1.2)
	else:
		canvas_modulate.color = target_color
		if is_instance_valid(light_desk):
			light_desk.energy = desk_energy
		if is_instance_valid(light_clock):
			light_clock.energy = clock_energy

func _set_day_mode() -> void:
	GameState.set_meta("night_mode", false)
	set_time_of_day("day", true)
	dialogue_box.close_dialogue()

func _set_night_mode() -> void:
	GameState.set_meta("night_mode", true)
	set_time_of_day("night", true)
	dialogue_box.close_dialogue()

func _on_clock_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	var is_night = (GameState.has_meta("night_mode") and GameState.get_meta("night_mode")) or GameState.completed_quests_today > 0
	var current_time = "20:45 WIB (Malam Hari)" if is_night else "07:30 WIB (Pagi Hari)"
	dialogue_box.start_dialogue([
		{
			"speaker": "Jam Weker & Jadwal Shift",
			"portrait": "",
			"text": "[STATUS WAKTU & JADWAL DINAS]\n• Waktu Saat Ini: %s\n• Hari Dinas: Hari ke-%d\n• Lokasi Tugas: Network Operations Center (NOC) Gedung Cyber Net\n• Jadwal Standby: 08:00 - 17:00 WIB" % [current_time, GameState.day],
			"choices": [
				{
					"text": "[1] Ganti Waktu: Pagi Cerah (Siang)",
					"callback": Callable(self, "_set_day_mode")
				},
				{
					"text": "[2] Ganti Waktu: Malam Hari (Lembur Belajar)",
					"callback": Callable(self, "_set_night_mode")
				},
				{
					"text": "[3] Tutup Jam Weker",
					"callback": Callable(dialogue_box, "close_dialogue")
				}
			]
		}
	])

func _on_bath_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	
	if GameState.is_showered:
		dialogue_box.start_dialogue([
			{
				"speaker": "Kamar Mandi",
				"portrait": "",
				"text": "Kamu sudah mandi pagi ini! Badanmu sudah segar, harum sabun antiseptik, dan siap beraktivitas di kantor."
			}
		])
		return
		
	# Buka modal interaktif mandi & gosok sabun
	if shower_modal_scene:
		active_modal = shower_modal_scene.instantiate()
		add_child(active_modal)
		active_modal.shower_completed.connect(_on_shower_completed)
		active_modal.modal_closed.connect(_on_modal_closed)

func _on_shower_completed() -> void:
	GameState.take_shower()
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("shower")
	dialogue_box.start_dialogue([
		{
			"speaker": "Rian (Segar Bugar)",
			"portrait": "res://assets/sprites/portraits/portrait_player_pajamas.png" if GameState.outfit == "pajamas" else "res://assets/sprites/portraits/portrait_player_uniform.png",
			"text": "*BYUURRR! Ssshhhh...* Busa sabun dibilas bersih! Badan terasa sangat segar dan berenergi. Sekarang tinggal ganti seragam kerja di lemari!"
		}
	])

func _on_wardrobe_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	
	# Buka modal interaktif drag & drop ganti pakaian
	if clothes_modal_scene:
		active_modal = clothes_modal_scene.instantiate()
		add_child(active_modal)
		active_modal.outfit_changed.connect(_on_outfit_changed)
		active_modal.modal_closed.connect(_on_modal_closed)

func _on_outfit_changed(new_outfit: String) -> void:
	GameState.change_outfit(new_outfit)
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("cloth")
	var msg = ""
	var port = ""
	if new_outfit == "technician":
		port = "res://assets/sprites/portraits/portrait_player_uniform.png"
		msg = "Seragam dinas lapangan dan ID Badge teknisi telah terpasang rapi! Penampilan gagah dan profesional."
	else:
		port = "res://assets/sprites/portraits/portrait_player_pajamas.png"
		msg = "Piyama tidur santai telah terpakai. Nyaman untuk rebahan dan beristirahat."
		
	dialogue_box.start_dialogue([
		{
			"speaker": "Rian (Ganti Pakaian)",
			"portrait": port,
			"text": msg
		}
	])

func _on_modal_closed() -> void:
	if is_instance_valid(active_modal):
		active_modal.queue_free()
		active_modal = null
	player.can_move = true
	_focus_out_cam()

func _on_mirror_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	if GameState.outfit == "technician":
		dialogue_box.start_dialogue([
			{
				"speaker": "Cermin Dinding",
				"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png",
				"text": "Rian menatap cermin:\nSeragam Teknisi Jaringan berwarna biru tua terpasang rapi. ID Card berkalung di dada dan senyum percaya diri terpancar. Siap menghadapi kabel serumit apa pun!"
			}
		])
	else:
		dialogue_box.start_dialogue([
			{
				"speaker": "Cermin Dinding",
				"portrait": "res://assets/sprites/portraits/portrait_player_pajamas.png",
				"text": "Rian menatap cermin:\nRambut masih sedikit berantakan dan masih mengenakan piyama tidur santai. Ayo segera mandi dan kenakan seragam dinas di lemari!"
			}
		])

func _on_coffee_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("click")
	dialogue_box.start_dialogue([
		{
			"speaker": "Mesin Kopi Otomatis",
			"portrait": "",
			"text": "*Gling-gling... Ssssshhhh...* Mesin kopi meneteskan espresso hitam pekat yang harum semerbak."
		},
		{
			"speaker": "Rian (Menikmati Kopi)",
			"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png" if GameState.outfit == "technician" else "res://assets/sprites/portraits/portrait_player_pajamas.png",
			"text": "*Sluuuuurp... Aahhh!* Rasa pahit nikmat langsung membangunkan sel-sel saraf otak. Fokus berpikir dan analisa kabel melonjak drastis!"
		}
	])

func _on_poster_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Poster Diagram Standar Kabel",
			"portrait": "",
			"text": "[STANDAR SUSUNAN WARNA KABEL LAN UTP]\n\n• Standar T568A: Putih Hijau, Hijau, Putih Orange, Biru, Putih Biru, Orange, Putih Cokelat, Cokelat.\n• Standar T568B: Putih Orange, Orange, Putih Hijau, Biru, Putih Biru, Hijau, Putih Cokelat, Cokelat."
		},
		{
			"speaker": "Poster Diagram Standar Kabel",
			"portrait": "",
			"text": "[PRINSIP TRANSMISI DATA 10/100 BASE-T]\n• Pin 1 & 2 = Transmit (TX+ dan TX-)\n• Pin 3 & 6 = Receive (RX+ dan RX-)\n• Pin 4, 5, 7, 8 = Cadangan / PoE (Power over Ethernet)\nIngat: Urutan pin dihitung dari kiri ke kanan dengan klip RJ-45 menghadap ke bawah!"
		}
	])

func _on_pc_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "PC Belajar Jaringan",
			"portrait": "",
			"text": "[TERMINAL PUSAT DATA JARINGAN]\nMenampilkan modul materi:\n1. Kabel Straight-Through: Kedua ujung menggunakan standar yang sama (T568B - T568B), digunakan menghubungkan perangkat berbeda (PC ke Switch, Switch ke Router).\n2. Kabel Crossover: Ujung A memakai T568A dan Ujung B memakai T568B, digunakan menghubungkan perangkat sejenis (PC ke PC, Switch ke Switch lama)."
		}
	])

func _on_toolbox_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Meja Toolkit Lapangan",
			"portrait": "",
			"text": "[INSPEKSI PERLENGKAPAN FISIK TEKNISI]\n[OK] Tang Crimping RJ-45: Mata pisau dan slot presisi 8P8C prima.\n[OK] Cable Stripper: Penyetel kupas jaket PVC kabel UTP siap.\n[OK] Network Cable Tester: Indikator LED pin 1-8 aktif.\n[OK] Konektor RJ-45 Cat6 tersedia di kantong logistik.\n\nBuka Workbench Simulasi Crimping & LAN Tester sekarang?",
			"choices": [
				{
					"text": "Buka Workbench Simulasi",
					"callback": Callable(self, "_open_workbench_from_kosan")
				},
				{
					"text": "Tutup Toolkit",
					"callback": null
				}
			]
		}
	])

func _open_workbench_from_kosan() -> void:
	if SceneManager:
		SceneManager.change_scene("res://src/scenes/gameplay/workbench_crimp/workbench_crimp.tscn", "Mempersiapkan Meja Kerja Crimping...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/workbench_crimp/workbench_crimp.tscn")

func _on_fridge_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Kulkas Mini",
			"portrait": "",
			"text": "*Cklek...* Udara sejuk keluar dari kulkas mini kamar kos. Ada botol air mineral dingin dan minuman isotonik penambah elektrolit tubuh. Sangat menyegarkan!"
		}
	])

func _on_door_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	
	if GameState.completed_quests_today > 0:
		dialogue_box.start_dialogue([
			{
				"speaker": "Rian (Lelah Setelah Dinas)",
				"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png",
				"text": "Dinas hari ini sudah selesai (+1 Tiket didapatkan)! Tubuh terasa lelah setelah seharian bekerja. Ayo istirahat dan tidur di kasur kosan untuk memulai hari kerja baru besok pagi."
			}
		])
		return

	if not GameState.is_showered:
		dialogue_box.start_dialogue([
			{
				"speaker": "Pintu Keluar Kos",
				"portrait": "res://assets/sprites/portraits/portrait_player_pajamas.png" if GameState.outfit == "pajamas" else "res://assets/sprites/portraits/portrait_player_uniform.png",
				"text": "Eits! Kamu belum mandi pagi! Mandi dulu di kamar mandi, gosok sabun antiseptik sampai bersih biar segar dan profesional di kantor."
			}
		])
		return
		
	if GameState.outfit != "technician":
		dialogue_box.start_dialogue([
			{
				"speaker": "Pintu Keluar Kos",
				"portrait": "res://assets/sprites/portraits/portrait_player_pajamas.png",
				"text": "Waduh! Kamu masih pakai piyama tidur santai! Jangan berangkat ke kantor pakai piyama, ganti seragam kerja teknisi di lemari pakaian dulu!"
			}
		])
		return
		
	# Boleh berangkat ke kantor via SceneManager!
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("door")
	if SceneManager:
		SceneManager.change_scene("res://src/scenes/gameplay/overworld_room/tech_office.tscn", "Menuju Kantor Divisi Operasional Jaringan (NOC)...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/overworld_room/tech_office.tscn")

func _on_dialogue_finished() -> void:
	player.can_move = true
	_focus_out_cam()
