extends Node2D

@onready var player = $PlayerRPG
@onready var dialogue_box = $UI/DialogueBox
@onready var hud = $UI/RPGHUD
@onready var quest_modal = $UI/QuestModal
@onready var shop_modal = $UI/ShopModal
@onready var fade_rect: ColorRect = $UI/FadeRect
@onready var camera: Camera2D = $Camera2D

var cinematic_overlay: CanvasLayer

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
	shop_modal.closed.connect(func():
		player.can_move = true
		get_viewport().gui_release_focus()
		_focus_out_cam()
	)
	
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
	if not GameState.active_quest.is_empty():
		dialogue_box.start_dialogue([
			{
				"speaker": "Pak Budi (Lead Engineer)",
				"portrait": "res://assets/sprites/portraits/portrait_supervisor.png",
				"text": "Tugasmu saat ini: '%s'. Pergi ke Meja Kerja Crimping di sebelah kanan untuk merakit kabel sesuai standar!" % GameState.active_quest.get("title", "")
			}
		])
	elif GameState.completed_quests_today > 0:
		dialogue_box.start_dialogue([
			{
				"speaker": "Pak Budi (Lead Engineer)",
				"portrait": "res://assets/sprites/portraits/portrait_supervisor.png",
				"text": "Kerja bagus hari ini, Rian! Sudah %d tugas terselesaikan dengan tuntas. Kamu bisa pulang ke kosan untuk istirahat, atau ambil tugas tambahan di papan!" % GameState.completed_quests_today
			}
		])
	else:
		dialogue_box.start_dialogue([
			{
				"speaker": "Pak Budi (Lead Engineer)",
				"portrait": "res://assets/sprites/portraits/portrait_supervisor.png",
				"text": "Ingat prinsip penting: Standar EIA/TIA-568B paling sering dipakai (Putih-Orange, Orange, Putih-Hijau, Biru...). Jangan sampai salah urutan pin!"
			}
		])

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

func _on_workbench_interacted(_p) -> void:
	player.can_move = false
	_focus_in_cam()
	if GameState.active_quest.is_empty():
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
