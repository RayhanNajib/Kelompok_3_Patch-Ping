extends Control

@onready var btn_retry: Button = $VBoxMain/BtmBar/BtnRetry
@onready var btn_main_menu: Button = $VBoxMain/BtmBar/BtnMainMenu

func _ready() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("test_fail")
	
	if btn_retry:
		btn_retry.pressed.connect(_on_retry_pressed)
		_style_game_over_button(btn_retry, Color(0.24, 0.12, 0.12), Color(0.85, 0.35, 0.35), Color(1.0, 0.9, 0.9))
	if btn_main_menu:
		btn_main_menu.pressed.connect(_on_main_menu_pressed)
		_style_game_over_button(btn_main_menu, Color(0.14, 0.14, 0.18), Color(0.40, 0.45, 0.55), Color(0.85, 0.90, 1.0))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_on_main_menu_pressed()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_on_retry_pressed()

func _on_retry_pressed() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("click")
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("change_scene"):
		sm.change_scene("res://src/scenes/gameplay/overworld_room/tech_office.tscn", "Batal Resign - Kembali ke Kantor NOC...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/overworld_room/tech_office.tscn")

func _on_main_menu_pressed() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx("click")
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("change_scene"):
		sm.change_scene("res://src/scenes/main_menu/main_menu.tscn", "Kembali ke Menu Utama...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/main_menu/main_menu.tscn")

func _style_game_over_button(btn: Button, bg_col: Color, border_col: Color, text_col: Color) -> void:
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(6)
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	btn.add_theme_stylebox_override("normal", sb)
	var sb_h = sb.duplicate()
	sb_h.bg_color = bg_col.lightened(0.2)
	sb_h.border_color = Color(1.0, 0.4, 0.4)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_color_override("font_color", text_col)
