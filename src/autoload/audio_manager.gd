extends Node

# Singleton AudioManager - Memainkan BGM Ambient & Sound Effects
var bgm_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

var current_bgm_track: String = ""

var sfx_streams: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = "Master"
	add_child(bgm_player)
	
	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "Master"
	add_child(sfx_player)
	
	_load_audio_assets()

func _load_audio_assets() -> void:
	var sfx_files = {
		"alarm": "res://assets/audio/sfx/sfx_alarm.wav",
		"shower": "res://assets/audio/sfx/sfx_shower.wav",
		"cloth": "res://assets/audio/sfx/sfx_cloth.wav",
		"door": "res://assets/audio/sfx/sfx_door.wav",
		"coin": "res://assets/audio/sfx/sfx_coin.wav",
		"quest_accept": "res://assets/audio/sfx/sfx_quest_accept.wav",
		"quest_complete": "res://assets/audio/sfx/sfx_quest_complete.wav",
		"snip": "res://assets/audio/sfx/sfx_snip.wav",
		"ui_hover": "res://assets/audio/sfx/sfx_hover.wav",
		"zoom": "res://assets/audio/sfx/sfx_zoom.wav",
		"strip": "res://assets/audio/sfx/sfx_wire_strip.wav",
		"straighten": "res://assets/audio/sfx/sfx_wire_straighten.wav",
		"cut_flush": "res://assets/audio/sfx/sfx_wire_cut_flush.wav",
		"plug_click": "res://assets/audio/sfx/sfx_rj45_plug_click.wav",
		"crimp": "res://assets/audio/sfx/sfx_crimp_action.wav",
		"tester_pass": "res://assets/audio/sfx/sfx_tester_beep_pass.wav",
		"tester_fail": "res://assets/audio/sfx/sfx_tester_buzz_fail.wav",
		"ping_reply": "res://assets/audio/sfx/sfx_ping_echo_reply.wav",
		"test_pass": "res://assets/audio/sfx/sfx_test_pass.wav",
		"test_fail": "res://assets/audio/sfx/sfx_test_fail.wav",
		"click": "res://assets/audio/sfx/sfx_button_click.wav",
		"hover": "res://assets/audio/sfx/sfx_button_hover.wav",
		"rotary_spin": "res://assets/audio/sfx/sfx_stripper_spin.wav",
		"gauge_tick": "res://assets/audio/sfx/sfx_gauge_tick.wav",
		"untwist": "res://assets/audio/sfx/sfx_wire_untwist.wav",
		"quick_untwist": "res://assets/audio/sfx/sfx_quick_untwist.wav",
		"stage_advance": "res://assets/audio/sfx/sfx_stage_advance.wav"
	}
	for key in sfx_files:
		var path = sfx_files[key]
		if ResourceLoader.exists(path):
			sfx_streams[key] = load(path)

func play_bgm(track_name: String) -> void:
	if bgm_player == null:
		bgm_player = AudioStreamPlayer.new()
		bgm_player.bus = "Master"
		add_child(bgm_player)
	if current_bgm_track == track_name and bgm_player.playing:
		return
	
	var path = ""
	if track_name == "kos":
		path = "res://assets/audio/bgm/bgm_kos_morning.wav"
	elif track_name == "office":
		path = "res://assets/audio/bgm/bgm_office_tech.wav"
	elif track_name == "credits" or track_name == "menu":
		path = "res://assets/audio/bgm/bgm_menu.ogg"
		if not ResourceLoader.exists(path):
			path = "res://assets/audio/bgm/bgm_menu.wav"
	elif track_name == "lab":
		path = "res://assets/audio/bgm/bgm_lab_ambient.ogg"
		if not ResourceLoader.exists(path):
			path = "res://assets/audio/bgm/bgm_lab_ambient.wav"
	
	if path != "" and ResourceLoader.exists(path):
		var stream = load(path)
		bgm_player.stream = stream
		bgm_player.volume_db = -6.0
		bgm_player.play()
		current_bgm_track = track_name

func play_sfx(sfx_name: String, pitch_scale: float = 1.0) -> void:
	if sfx_player == null:
		sfx_player = AudioStreamPlayer.new()
		sfx_player.bus = "Master"
		add_child(sfx_player)
	if sfx_streams.has(sfx_name):
		sfx_player.pitch_scale = pitch_scale
		sfx_player.stream = sfx_streams[sfx_name]
		sfx_player.volume_db = -3.0
		sfx_player.play()
