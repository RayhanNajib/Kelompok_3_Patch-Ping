extends Control

@onready var scroll_container: ScrollContainer = $VBoxMain/ScrollContainer
@onready var btn_main_menu: Button = $VBoxMain/BtmBar/BtnMainMenu
@onready var btn_replay: Button = $VBoxMain/BtmBar/BtnReplay
@onready var btn_speed: Button = get_node_or_null("VBoxMain/BtmBar/BtnSpeed")
@onready var btn_pause: Button = get_node_or_null("VBoxMain/BtmBar/BtnPause")
@onready var btn_reset_scroll: Button = get_node_or_null("VBoxMain/BtmBar/BtnResetScroll")

const BASE_SCROLL_SPEED: float = 48.0
const FAST_SCROLL_SPEED: float = 160.0

var auto_scroll_speed: float = BASE_SCROLL_SPEED
var scroll_acc: float = 0.0
var is_paused: bool = false
var is_user_scrolling: bool = false
var is_fast_mode: bool = false

func _ready() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_bgm("credits")
		AudioManager.play_sfx("quest_complete")
	else:
		var local_bgm = AudioStreamPlayer.new()
		local_bgm.bus = "Master"
		var s = load("res://assets/audio/bgm/bgm_menu.ogg")
		if not s:
			s = load("res://assets/audio/bgm/bgm_menu.wav")
		if s:
			local_bgm.stream = s
			local_bgm.volume_db = -6.0
			add_child(local_bgm)
			local_bgm.play()
	
	if btn_speed:
		btn_speed.pressed.connect(_on_speed_toggle)
		_style_cyber_button(btn_speed, Color(0.12, 0.18, 0.26), Color(0.35, 0.65, 0.95), Color(0.9, 0.95, 1.0))
	if btn_pause:
		btn_pause.pressed.connect(_on_pause_toggle)
		_style_cyber_button(btn_pause, Color(0.18, 0.16, 0.12), Color(0.85, 0.70, 0.25), Color(1.0, 0.95, 0.8))
	if btn_reset_scroll:
		btn_reset_scroll.pressed.connect(_on_reset_scroll_pressed)
		_style_cyber_button(btn_reset_scroll, Color(0.14, 0.14, 0.18), Color(0.45, 0.50, 0.65), Color(0.85, 0.9, 1.0))
	if btn_main_menu:
		btn_main_menu.pressed.connect(_on_main_menu_pressed)
		_style_cyber_button(btn_main_menu, Color(0.12, 0.16, 0.22), Color(0.35, 0.65, 0.95), Color(0.9, 0.95, 1.0))
	if btn_replay:
		btn_replay.pressed.connect(_on_replay_pressed)
		_style_cyber_button(btn_replay, Color(0.14, 0.22, 0.16), Color(0.32, 0.75, 0.40), Color(0.9, 1.0, 0.9))

	if scroll_container:
		scroll_container.scroll_vertical = 0

func _process(delta: float) -> void:
	if scroll_container and not is_paused and not is_user_scrolling:
		scroll_acc += auto_scroll_speed * delta
		if absf(scroll_acc) >= 1.0:
			var step = int(scroll_acc)
			scroll_container.scroll_vertical += step
			scroll_acc -= float(step)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		is_user_scrolling = true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_SPACE:
				_on_speed_toggle()
			elif event.keycode == KEY_P:
				_on_pause_toggle()
			elif event.keycode == KEY_R:
				_on_reset_scroll_pressed()
			elif event.keycode == KEY_ESCAPE:
				_on_main_menu_pressed()
			elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				_on_main_menu_pressed()

func _on_speed_toggle() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("click")
	is_fast_mode = not is_fast_mode
	auto_scroll_speed = FAST_SCROLL_SPEED if is_fast_mode else BASE_SCROLL_SPEED
	if btn_speed:
		btn_speed.text = "[<<] NORMAL (SPASI)" if is_fast_mode else "[>>] PERCEPAT (SPASI)"

func _on_pause_toggle() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("click")
	is_paused = not is_paused
	is_user_scrolling = false
	if btn_pause:
		btn_pause.text = "[>] LANJUT" if is_paused else "[||] JEDA / LANJUT"

func _on_reset_scroll_pressed() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("click")
	if scroll_container:
		scroll_container.scroll_vertical = 0
	scroll_acc = 0.0
	is_paused = false
	is_user_scrolling = false

func _on_main_menu_pressed() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("click")
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("change_scene"):
		sm.change_scene("res://src/scenes/main_menu/main_menu.tscn", "Kembali ke Menu Utama...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/main_menu/main_menu.tscn")

func _on_replay_pressed() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("click")
	var gs = get_node_or_null("/root/GameState")
	if gs:
		gs.unlocked_stage = 1
		gs.completed_stages.clear()
		gs.active_quest = {}
		gs.completed_quests_today = 0
		gs.set_meta("night_mode", false)
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("change_scene"):
		sm.change_scene("res://src/scenes/gameplay/overworld_room/kosan_room.tscn", "Memulai Hari Pertama Praktikum...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/overworld_room/kosan_room.tscn")

func _style_cyber_button(btn: Button, bg_col: Color, border_col: Color, text_col: Color) -> void:
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(6)
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	btn.add_theme_stylebox_override("normal", sb)
	var sb_h = sb.duplicate()
	sb_h.bg_color = bg_col.lightened(0.18)
	sb_h.border_color = Color(1.0, 0.85, 0.3)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_font_size_override("font_size", 15)
