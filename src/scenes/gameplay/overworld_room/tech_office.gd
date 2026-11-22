extends Node2D

@onready var player = $PlayerRPG
@onready var dialogue_box = $UI/DialogueBox
@onready var hud = $UI/RPGHUD
@onready var quest_modal = $UI/QuestModal
@onready var shop_modal = $UI/ShopModal
@onready var fade_rect: ColorRect = $UI/FadeRect
@onready var camera: Camera2D = $Camera2D

var cinematic_overlay: CanvasLayer
var _last_purchased_tool_stage: int = 0
var _last_purchased_tool_name: String = ""

# Props
@onready var prop_supervisor = $Props/Supervisor
@onready var prop_board = $Props/QuestBoard
@onready var prop_shop = $Props/ShopCounter
@onready var prop_workbench = $Props/WorkbenchDesk
@onready var prop_door_exit = $Props/DoorExit
@onready var prop_server_rack = $Props/ServerRack

func _ready() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_bgm("office")

	# Tutorial boss hari 1 (sekali saja) - highlight objektif + alur alat/quest.
	var tut = load("res://src/ui/tutorial_boss.gd")
	if tut:
		tut.show_once(self)
		
	# Setup Cinematic Overlay
	cinematic_overlay = get_node_or_null("CinematicOverlay")
	if not cinematic_overlay:
		var scene = load("res://src/ui/cinematic_overlay.tscn")
		if scene:
			cinematic_overlay = scene.instantiate()
			add_child(cinematic_overlay)
		
	# Setup camera
	if camera:
		camera.zoom = Vector2(2.5, 2.5)
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = 640
		camera.limit_bottom = 360
		if is_instance_valid(player):
			camera.position = player.position
		camera.reset_smoothing()

	# Connect props
	prop_supervisor.interacted.connect(_on_supervisor_interacted)
	prop_board.interacted.connect(_on_board_interacted)
	prop_shop.interacted.connect(_on_shop_interacted)
	prop_workbench.interacted.connect(_on_workbench_interacted)
	prop_door_exit.interacted.connect(_on_door_exit_interacted)
	if prop_server_rack:
		prop_server_rack.interacted.connect(_on_server_rack_interacted)
	
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	quest_modal.closed.connect(func():
		player.can_move = true
		get_viewport().gui_release_focus()
		_focus_out_cam()
	)
	quest_modal.quest_accepted.connect(_on_quest_accepted)
	if shop_modal.has_signal("tool_purchased"):
		shop_modal.tool_purchased.connect(func(_tk: String, tname: String, tstage: int):
			_last_purchased_tool_stage = tstage
			_last_purchased_tool_name = tname
		)
	shop_modal.closed.connect(_on_shop_closed)
	
	fade_rect.modulate = Color(0, 0, 0, 1)
	var tw = create_tween()
	tw.tween_property(fade_rect, "modulate:a", 0.0, 0.6)
	
	# Sambutan supervisor di awal jika baru pertama kali datang
	if GameState and GameState.completed_quests_today == 0 and GameState.active_quest.is_empty():
		_play_office_welcome()

func _process(_delta: float) -> void:
	if is_instance_valid(player) and camera:
		camera.position = player.position

func _focus_in_cam() -> void:
	if cinematic_overlay:
		cinematic_overlay.fade_in(0.3)

func _focus_out_cam() -> void:
	if cinematic_overlay:
		cinematic_overlay.fade_out(0.3)

func _play_office_welcome() -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Pak Budi (Lead Network Engineer)",
			"portrait": "res://assets/sprites/portraits/portrait_supervisor.png",
			"text": "Selamat pagi Rian! Seragam teknisimu sudah terpasang rapi. Selamat datang di kantor divisi operasional jaringan!"
		},
		{
			"speaker": "Pak Budi (Lead Network Engineer)",
			"portrait": "res://assets/sprites/portraits/portrait_supervisor.png",
			"text": "Cek papan tugas di sebelah kiriku untuk melihat tiket komplain gangguan jaringan hari ini. Kalau stok kabel atau konektor RJ-45 habis, kamu bisa beli di Mba Maya (Counter Toko)!"
		}
	])

func _on_supervisor_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	var stage: int = GameState.unlocked_stage
	var owned := GameState.owned_tools
	dialogue_box.start_dialogue(_supervisor_lines(stage, owned))

# Dialog Pak Budi berubah tiap tahap alur: beli alat -> ambil tiket -> kerjakan -> tidur.
func _supervisor_lines(stage: int, owned: Dictionary) -> Array:
	var portrait := "res://assets/sprites/portraits/portrait_supervisor.png"
	var boss := "Pak Budi (Lead Network Engineer)"

	if not GameState.active_quest.is_empty():
		var q = GameState.active_quest
		var need := String(q.get("requires_tool", q.get("tool_required", "")))
		var hint := ""
		if need != "" and not GameState.is_tool_owned(need):
			hint = "\n\nTapi tunggu - alat wajibnya (%s) belum kamu miliki. Beli dulu di Toko Mba Maya." % GameState.tool_label(need)
		return [{
			"speaker": boss, "portrait": portrait,
			"text": "Tiket '%s' ada di tanganmu. Alat wajib: %s.%s\n\nPergi ke Meja Kerja Crimping di sebelah kanan dan kerjakan sesuai standar %s!" % [
				String(q.get("title", "")), GameState.tool_label(need), hint,
				String(q.get("standard_needed", "EIA/TIA-568B"))],
			"choices": [
				{
					"text": "Siap Pak, saya langsung kerjakan di Meja Kerja!",
					"callback": null
				},
				{
					"text": "[TRICK RAHASIA] Pak Budi, saya menyerah dan ingin resign...",
					"callback": Callable(self, "_on_boss_resign_requested")
				}
			]
		}]

	if GameState.completed_quests_today > 0:
		return [{
			"speaker": boss, "portrait": portrait,
			"text": "Kerja bagus, Rian! Tahap %d sudah tuntas dan tiketmu masuk kantong.\n\nKuota harimu habis - pulang ke kosan dan tidur di kasur. Besok alat tahap %d menanti di toko." % [
				stage - 1, stage],
			"choices": [
				{
					"text": "Baik Pak, saya akan pulang ke kosan.",
					"callback": null
				},
				{
					"text": "[TRICK RAHASIA] Pak Budi, saya lelah dan ingin resign saja...",
					"callback": Callable(self, "_on_boss_resign_requested")
				}
			]
		}]

	# Belum ambil quest: arahkan sesuai progres alat.
	var tool_name := GameState.stage_tool_name(stage)
	if stage > 5:
		return [{
			"speaker": boss, "portrait": portrait,
			"text": "Semua 5 tahap praktikum sudah kamu selesaikan, Rian. Tidak ada tiket tersisa di papan. Kamu resmi lulus program magang jaringan! \n\nTerima kasih sudah menjaga backbone NOC tetap hijau.",
			"choices": [
				{
					"text": "Terima kasih banyak atas bimbingannya, Pak Budi!",
					"callback": null
				},
				{
					"text": "[TRICK RAHASIA] Pak Budi, walau sudah lulus saya mau resign formal...",
					"callback": Callable(self, "_on_boss_resign_requested")
				}
			]
		}]
	if not GameState.has_stage_tools(stage):
		return [{
			"speaker": boss, "portrait": portrait,
			"text": "Hari ini kita masuk Tahap %d. Tapi tanganmu masih kosong - alat wajibnya belum kamu beli.\n\nBuka SHOP Mba Maya dan beli: %s. Kalau tiketmu kurang, kerjakan dulu sisa tahap sebelumnya." % [
				stage, tool_name],
			"choices": [
				{
					"text": "Siap Pak, saya beli alatnya dulu di Mba Maya.",
					"callback": null
				},
				{
					"text": "[TRICK RAHASIA] Pak Budi, beli alatnya susah, saya mau resign...",
					"callback": Callable(self, "_on_boss_resign_requested")
				}
			]
		}]
		
	# Alat sudah lengkap: tawarkan untuk langsung ambil tiket tugas
	var q_target: Dictionary = {}
	for item in GameState.quest_templates:
		if int(item.get("stage", 0)) == stage:
			q_target = item
			break
	if not q_target.is_empty() and GameState.can_accept_quest_for(q_target):
		return [{
			"speaker": boss, "portrait": portrait,
			"text": "Alatmu sudah lengkap untuk Tahap %d (%s)! Tiket tugas '%s' siap kamu kerjakan. Mau langsung ambil tugasnya sekarang?" % [
				stage, tool_name, q_target.get("title", "")
			],
			"choices": [
				{
					"text": "Ambil Tiket Tugas & Menuju Meja Kerja",
					"callback": Callable(self, "_accept_quest_and_go_workbench").bind(q_target)
				},
				{
					"text": "Siap Pak, Nanti Saya Ambil di Papan",
					"callback": null
				},
				{
					"text": "[TRICK RAHASIA] Pak Budi, tugasnya berat, saya resign saja...",
					"callback": Callable(self, "_on_boss_resign_requested")
				}
			]
		}]

	return [{
		"speaker": boss, "portrait": portrait,
		"text": "Alatmu sudah lengkap untuk Tahap %d. Sekarang buka Papan Tugas di sebelah kiriku dan ambil tiketnya.\n\nStandar yang dipakai tetap EIA/TIA-568B." % stage,
		"choices": [
			{
				"text": "Siap Pak, saya buka papan tugas sekarang.",
				"callback": null
			},
			{
				"text": "[TRICK RAHASIA] Pak Budi, saya menyerah dan mau resign...",
				"callback": Callable(self, "_on_boss_resign_requested")
			}
		]
	}]

func _on_boss_resign_requested() -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Pak Budi (Lead Network Engineer)",
			"portrait": "res://assets/sprites/portraits/portrait_supervisor.png",
			"text": "APA?! Kamu beneran mau MENYERAH & RESIGN di hari pertama magang, Rian?!\n\nMeja kerja dan rak server NOC masih membutuhkan kabel buatanmu. Kamu yakin mau angkat kaki sekarang juga?",
			"choices": [
				{
					"text": "Ya, saya yakin 100% ingin resign sekarang. (GAME OVER)",
					"callback": Callable(self, "_trigger_resign_game_over")
				},
				{
					"text": "Maaf Pak, saya cuma bercanda! Saya kembali bekerja.",
					"callback": null
				}
			]
		}
	])

func _trigger_resign_game_over() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("test_fail")
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("change_scene"):
		sm.change_scene("res://src/scenes/end_game/game_over_scene.tscn", "Memproses Pengunduran Diri...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/end_game/game_over_scene.tscn")

func _on_server_rack_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("ui_click")
	dialogue_box.start_dialogue([
		{
			"speaker": "Core Server Rack 42U",
			"portrait": "",
			"text": "Rak Server Utama NOC (Core Switch L3 & Edge Router):\n\n• Status Port: 24/24 GIGABIT LINK UP\n• Throughput: 980 Mbps (Traffic Optimal)\n• Packet Loss: 0.00%\n• Suhu Ruang Server: 19°C (Pendingin AC Presisi Aktif)"
		},
		{
			"speaker": "Core Server Rack 42U",
			"portrait": "",
			"text": "Lampu LED aktivitas berkedip ritmis warna hijau terang. Seluruh backbone jaringan kantor beroperasi dengan normal."
		}
	])

func _on_board_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	quest_modal.open()

func _on_quest_accepted(q: Dictionary) -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Papan Tugas (Helpdesk)",
			"portrait": "",
			"text": "Tiket diterima: '%s'!\nStandar Target: %s.\nHadiah: %d Tiket.\nSilakan menuju Meja Kerja Perakitan untuk memulai crimping!" % [q.get("title", ""), q.get("standard_needed", "EIA/TIA-568B"), q.get("ticket_reward", 1)],
			"choices": [
				{
					"text": "Langsung Masuk ke Meja Kerja Perakitan",
					"callback": Callable(self, "_go_to_workbench")
				},
				{
					"text": "Jalan Kaki ke Meja Kerja Nanti",
					"callback": null
				}
			]
		}
	])

func _on_shop_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Mba Maya (Logistik Toko)",
			"portrait": "res://assets/sprites/portraits/portrait_shopkeeper.png",
			"text": "Halo Mas Rian! Butuh tambahan stok konektor RJ-45, kabel Cat6, atau kopi stamina?",
			"choices": [
				{
					"text": "Buka Katalog Toko Logistik",
					"callback": Callable(self, "_open_shop")
				},
				{
					"text": "Tidak, Terima Kasih",
					"callback": null
				}
			]
		}
	])

func _open_shop() -> void:
	player.can_move = false
	_focus_in_cam()
	shop_modal.open()

func _on_shop_closed() -> void:
	player.can_move = true
	get_viewport().gui_release_focus()
	_focus_out_cam()
	
	# Jika pemain baru saja membeli alat wajib untuk tahap quest yang tersedia
	if _last_purchased_tool_stage > 0:
		var st := _last_purchased_tool_stage
		var tname := _last_purchased_tool_name
		_last_purchased_tool_stage = 0
		_last_purchased_tool_name = ""
		
		var q_target: Dictionary = {}
		for item in GameState.quest_templates:
			if int(item.get("stage", 0)) == st:
				q_target = item
				break
				
		if not q_target.is_empty() and GameState.active_quest.is_empty() and GameState.can_accept_quest_for(q_target):
			player.can_move = false
			_focus_in_cam()
			dialogue_box.start_dialogue([
				{
					"speaker": "Mba Maya (Logistik Toko)",
					"portrait": "res://assets/sprites/portraits/portrait_shopkeeper.png",
					"text": "Alat '%s' sudah berhasil kamu beli! Tiket tugas Tahap %d ('%s') sekarang sudah siap dikerjakan. Mau langsung ambil tiketnya sekarang?" % [
						tname, st, q_target.get("title", "")
					],
					"choices": [
						{
							"text": "Ya, Ambil Tiket & Menuju Meja Kerja",
							"callback": Callable(self, "_accept_quest_and_go_workbench").bind(q_target)
						},
						{
							"text": "Nanti Dulu, Mau Cek Sendiri",
							"callback": null
						}
					]
				}
			])

func _accept_quest_and_go_workbench(q: Dictionary) -> void:
	GameState.accept_quest(q)
	_go_to_workbench()

func _on_workbench_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	if GameState.active_quest.is_empty():
		var stage = GameState.unlocked_stage
		var q_target: Dictionary = {}
		for item in GameState.quest_templates:
			if int(item.get("stage", 0)) == stage:
				q_target = item
				break
		if not q_target.is_empty() and GameState.can_accept_quest_for(q_target):
			dialogue_box.start_dialogue([
				{
					"speaker": "Meja Kerja Crimping",
					"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png",
					"text": "Tiket tugas Tahap %d ('%s') belum diambil dari Papan Tugas, tapi alat wajibmu (%s) sudah lengkap! Mau langsung ambil tugas ini dan mulai merakit kabel?" % [stage, q_target.get("title", ""), GameState.stage_tool_name(stage)],
					"choices": [
						{
							"text": "Ambil Tiket & Masuk ke Meja Kerja (Minigame)",
							"callback": Callable(self, "_accept_quest_and_go_workbench").bind(q_target)
						},
						{
							"text": "Nanti Dulu",
							"callback": null
						}
					]
				}
			])
			return
		elif not q_target.is_empty() and not GameState.has_stage_tools(stage):
			var req_tool = GameState.stage_tool_name(stage)
			dialogue_box.start_dialogue([
				{
					"speaker": "Meja Kerja Crimping",
					"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png",
					"text": "Belum ada tiket tugas aktif dan alat wajib Tahap %d (%s) belum kamu miliki! Beli alatnya di Toko Mba Maya dulu." % [stage, req_tool]
				}
			])
			return
		dialogue_box.start_dialogue([
			{
				"speaker": "Meja Kerja Crimping",
				"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png",
				"text": "Belum ada tiket tugas aktif! Ambil dulu tiket komplain di Papan Tugas atau bicara dengan Pak Budi sebelum mulai merakit kabel."
			}
		])
	else:
		dialogue_box.start_dialogue([
			{
				"speaker": "Meja Kerja Crimping",
				"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png",
				"text": "Mulai merakit kabel untuk tugas '%s'?" % GameState.active_quest.get("title", ""),
				"choices": [
					{
						"text": "Masuk ke Meja Kerja Perakitan (Minigame)",
						"callback": Callable(self, "_go_to_workbench")
					},
					{
						"text": "Nanti Dulu",
						"callback": null
					}
				]
			}
		])

func _go_to_workbench() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("snip")
	if SceneManager:
		SceneManager.change_scene("res://src/scenes/gameplay/workbench_crimp/workbench_crimp.tscn", "Mempersiapkan Meja Kerja Crimping & Tang Tester...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/workbench_crimp/workbench_crimp.tscn")

func _on_door_exit_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	dialogue_box.start_dialogue([
		{
			"speaker": "Pintu Keluar Kantor",
			"portrait": "res://assets/sprites/portraits/portrait_player_uniform.png",
			"text": "Mau pulang ke kamar kos sekarang?",
			"choices": [
				{
					"text": "Ya, Pulang ke Kosan",
					"callback": Callable(self, "_return_to_kos")
				},
				{
					"text": "Tetap di Kantor",
					"callback": null
				}
			]
		}
	])

func _return_to_kos() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("door")
	if SceneManager:
		SceneManager.change_scene("res://src/scenes/gameplay/overworld_room/kosan_room.tscn", "Perjalanan Pulang Menuju Kamar Kos...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/overworld_room/kosan_room.tscn")

func _on_dialogue_finished() -> void:
	if not quest_modal.visible and not shop_modal.visible:
		player.can_move = true
		get_viewport().gui_release_focus()
		_focus_out_cam()
