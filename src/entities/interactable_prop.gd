extends StaticBody2D
class_name InteractableProp

@export var prop_name: String = "Prop"
@export var prompt_text: String = "Periksa"
@export var prop_type: String = "custom"

signal interacted(player: Node2D)

@onready var interact_area: Area2D = $InteractArea
var sprite: Sprite2D
var floating_bubble: PanelContainer
var bubble_label: Label
var key_label: Label

var is_mouse_hovered: bool = false
var is_player_nearby: bool = false
var original_sprite_scale: Vector2 = Vector2.ONE
var hover_tween: Tween
var bubble_base_y: float = -28.0

func _ready() -> void:
	for child in get_children():
		if child is Sprite2D:
			sprite = child
			original_sprite_scale = sprite.scale
			break
	
	if not interact_area:
		interact_area = Area2D.new()
		interact_area.name = "InteractArea"
		add_child(interact_area)
	
	interact_area.collision_layer = 4
	interact_area.collision_mask = 2
	interact_area.input_pickable = true
	interact_area.add_to_group("interactable")
	
	interact_area.mouse_entered.connect(_on_mouse_entered)
	interact_area.mouse_exited.connect(_on_mouse_exited)
	interact_area.area_entered.connect(_on_area_entered)
	interact_area.area_exited.connect(_on_area_exited)
	
	_create_floating_bubble()

func _get_concise_prompt() -> String:
	var clean = prompt_text.strip_edges()
	if clean.begins_with("[E]"):
		clean = clean.substr(3).strip_edges()
	elif clean.begins_with("E "):
		clean = clean.substr(2).strip_edges()
	elif clean.begins_with("E"):
		clean = clean.substr(1).strip_edges()
	
	if "(" in clean:
		clean = clean.split("(")[0].strip_edges()
	if "/" in clean:
		clean = clean.split("/")[0].strip_edges()
	
	var lower = clean.to_lower()
	if "mandi" in lower:
		return "Mandi"
	if "workbench" in lower or "rakit" in lower:
		return "Workbench"
	if "server" in lower or "rak" in lower:
		return "Server"
	if "tugas" in lower or "quest" in lower:
		return "Quest"
	if "supervisor" in lower or "budi" in lower:
		return "Supervisor"
	if "toko" in lower or "logistik" in lower:
		return "Toko"
	if "pintu" in lower or "keluar" in lower or "pulang" in lower:
		return "Pintu"
	if "kantor" in lower or "berangkat" in lower:
		return "Kantor"
	if "ganti baju" in lower or "lemari" in lower or "baju" in lower:
		return "Baju"
	if "cermin" in lower or "kerapian" in lower:
		return "Cermin"
	if "kopi" in lower or "seduh" in lower:
		return "Kopi"
	if "jam" in lower or "jadwal" in lower or "weker" in lower:
		return "Jam"
	if "tidur" in lower or "kasur" in lower:
		return "Tidur"
	if "diagram" in lower or "poster" in lower or "pinout" in lower:
		return "Diagram"
	if "modul" in lower or "teori" in lower or "pc" in lower or "komputer" in lower:
		return "PC Teori"
	if "perkakas" in lower or "toolkit" in lower:
		return "Toolkit"
	if "kulkas" in lower or "minuman" in lower:
		return "Kulkas"
	if "lab" in lower or "test" in lower:
		return "Lab Test"
	
	return clean

func _create_floating_bubble() -> void:
	floating_bubble = PanelContainer.new()
	floating_bubble.name = "HoverBubble"
	floating_bubble.visible = false
	floating_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	floating_bubble.z_index = 25
	
	var outer_style = StyleBoxFlat.new()
	outer_style.bg_color = Color(0.09, 0.11, 0.15, 0.95)
	outer_style.border_color = Color(0.28, 0.34, 0.44, 0.95)
	outer_style.set_border_width_all(1)
	outer_style.set_corner_radius_all(4)
	outer_style.content_margin_left = 3
	outer_style.content_margin_right = 5
	outer_style.content_margin_top = 2
	outer_style.content_margin_bottom = 2
	floating_bubble.add_theme_stylebox_override("panel", outer_style)
	
	var hbox = HBoxContainer.new()
	hbox.name = "BubbleHBox"
	hbox.add_theme_constant_override("separation", 4)
	floating_bubble.add_child(hbox)
	
	# Compact Keycap [E] Badge
	var key_panel = PanelContainer.new()
	var key_style = StyleBoxFlat.new()
	key_style.bg_color = Color(0.18, 0.22, 0.28, 1.0)
	key_style.border_color = Color(1.0, 0.72, 0.15, 0.95)
	key_style.set_border_width_all(1)
	key_style.set_corner_radius_all(3)
	key_style.content_margin_left = 4
	key_style.content_margin_right = 4
	key_style.content_margin_top = 0
	key_style.content_margin_bottom = 1
	key_panel.add_theme_stylebox_override("panel", key_style)
	
	key_label = Label.new()
	key_label.text = "E"
	key_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35, 1.0))
	key_label.add_theme_font_size_override("font_size", 9)
	var font_header = load("res://assets/fonts/Kenney Future.ttf")
	if font_header:
		key_label.add_theme_font_override("font", font_header)
	key_panel.add_child(key_label)
	hbox.add_child(key_panel)
	
	# Action text
	bubble_label = Label.new()
	bubble_label.text = _get_concise_prompt()
	bubble_label.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98, 1.0))
	bubble_label.add_theme_font_size_override("font_size", 19)
	var font_body = load("res://assets/fonts/Silver.ttf")
	if font_body:
		bubble_label.add_theme_font_override("font", font_body)
	hbox.add_child(bubble_label)
	
	add_child(floating_bubble)
	
	var bounds_y = -32.0
	if sprite and sprite.texture:
		bounds_y = -(sprite.texture.get_height() * sprite.scale.y * 0.6) - 12.0
	bubble_base_y = bounds_y
	floating_bubble.position = Vector2(-24.0, bubble_base_y)

func _process(_delta: float) -> void:
	if floating_bubble:
		var tree = get_tree()
		if tree:
			var player_node = tree.get_first_node_in_group("player")
			if player_node and ("can_move" in player_node) and not player_node.can_move:
				floating_bubble.visible = false
				return
		if is_player_nearby or is_mouse_hovered:
			floating_bubble.visible = true
			var bob = sin(Time.get_ticks_msec() * 0.006) * 2.5
			floating_bubble.position.y = bubble_base_y + bob
			if floating_bubble.size.x > 0:
				floating_bubble.position.x = -floating_bubble.size.x * 0.5
		else:
			floating_bubble.visible = false

func _on_mouse_entered() -> void:
	is_mouse_hovered = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	_apply_hover_visual(true)
	var _am = get_node_or_null("/root/AudioManager")
	if _am and _am.has_method("play_sfx"):
		_am.play_sfx("ui_hover")

func _on_mouse_exited() -> void:
	is_mouse_hovered = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	if not is_player_nearby:
		_apply_hover_visual(false)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_detector") or area.owner is PlayerRPG or area.get_parent() is PlayerRPG:
		is_player_nearby = true
		_apply_hover_visual(true)

func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("player_detector") or area.owner is PlayerRPG or area.get_parent() is PlayerRPG:
		is_player_nearby = false
		if not is_mouse_hovered:
			_apply_hover_visual(false)

func _apply_hover_visual(active: bool) -> void:
	if hover_tween and hover_tween.is_valid():
		hover_tween.kill()
	
	hover_tween = create_tween().set_parallel(true)
	
	if sprite:
		var target_scale = original_sprite_scale * (1.08 if active else 1.0)
		var target_mod = Color(1.28, 1.28, 1.35, 1.0) if active else Color.WHITE
		hover_tween.tween_property(sprite, "scale", target_scale, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		hover_tween.tween_property(sprite, "modulate", target_mod, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	if floating_bubble:
		if active:
			floating_bubble.visible = true
			floating_bubble.modulate.a = 0.0
			hover_tween.tween_property(floating_bubble, "modulate:a", 1.0, 0.15)
		else:
			hover_tween.tween_property(floating_bubble, "modulate:a", 0.0, 0.15)
			hover_tween.chain().tween_callback(func(): floating_bubble.visible = false)

func get_interact_prompt() -> String:
	return _get_concise_prompt()

func interact(player: Node2D) -> void:
	interacted.emit(player)
