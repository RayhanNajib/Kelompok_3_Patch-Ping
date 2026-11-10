extends CanvasLayer

signal shower_completed()
signal modal_closed()
signal shower_closed(showered: bool)

@onready var modal_root: Control = $Root
@onready var scrub_zone: Control = $Root/Panel/VBoxMain/HBox/ScrubArea
@onready var mc_avatar_rect: TextureRect = $Root/Panel/VBoxMain/HBox/ScrubArea/MCAvatarRect
@onready var soap_rect: TextureRect = $Root/Panel/VBoxMain/HBox/ScrubArea/SoapRect
@onready var cleanliness_bar: ProgressBar = $Root/Panel/VBoxMain/BottomArea/HBoxBar/CleanlinessBar
@onready var percent_label: Label = $Root/Panel/VBoxMain/BottomArea/HBoxBar/PercentLabel
@onready var hint_label: Label = $Root/Panel/VBoxMain/BottomArea/HintLabel
@onready var btn_finish: Button = $Root/Panel/VBoxMain/BottomArea/BtnFinish
@onready var bubble_container: Control = $Root/Panel/VBoxMain/HBox/ScrubArea/BubbleContainer

var is_scrubbing: bool = false
var scrub_progress: float = 0.0
var last_mouse_pos: Vector2 = Vector2.ZERO
var was_completed: bool = false

# Shower MC Animation Frames (384x96 sheet -> 6 frames of 64x96)
var shower_sheet_tex: Texture2D
var shower_frames: Array[AtlasTexture] = []
var current_frame_idx: int = 0
var return_idle_timer: float = 0.0
var scrub_count: int = 0

func _ready() -> void:
	shower_sheet_tex = load("res://assets/sprites/ui/mc_shower_sheet.png")
	_init_shower_frames()
	
	cleanliness_bar.value = 0.0
	percent_label.text = "0%"
	btn_finish.disabled = true
	btn_finish.text = "GOSOK SABUN HINGGA 100%"
	btn_finish.pressed.connect(_on_btn_finish_pressed)
	_setup_button_hover(btn_finish)
	
	if scrub_zone:
		scrub_zone.gui_input.connect(_on_scrub_gui_input)
		
	_set_mc_frame(0)

func _init_shower_frames() -> void:
	shower_frames.clear()
	for i in range(6):
		var atlas = AtlasTexture.new()
		atlas.atlas = shower_sheet_tex
		atlas.region = Rect2(i * 64, 0, 64, 96)
		shower_frames.append(atlas)

func _set_mc_frame(idx: int) -> void:
	if idx < 0 or idx >= shower_frames.size():
		return
	current_frame_idx = idx
	if mc_avatar_rect:
		mc_avatar_rect.texture = shower_frames[idx]

func _process(delta: float) -> void:
	if was_completed:
		return
	if not is_scrubbing and current_frame_idx != 0:
		return_idle_timer += delta
		if return_idle_timer >= 0.4:
			return_idle_timer = 0.0
			_set_mc_frame(0) # Return to water idle frame

func _setup_button_hover(btn: Button) -> void:
	btn.pivot_offset = btn.custom_minimum_size / 2.0
	btn.mouse_entered.connect(func():
		if not btn.disabled:
			var tw = btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(1.04, 1.04), 0.1)
	)
	btn.mouse_exited.connect(func():
		var tw = btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.1)
	)

func _on_scrub_gui_input(event: InputEvent) -> void:
	if was_completed:
		return
		
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_scrubbing = true
				last_mouse_pos = event.position
				_move_soap_to(event.position)
				_react_to_scrub(event.position)
			else:
				is_scrubbing = false
				
	elif event is InputEventMouseMotion and is_scrubbing:
		var cur_pos = event.position
		var delta_dist = (cur_pos - last_mouse_pos).length()
		last_mouse_pos = cur_pos
		_move_soap_to(cur_pos)
		
		if delta_dist > 4.0:
			scrub_count += 1
			# Tambah progress gosok sabun
			scrub_progress += delta_dist * 0.16
			_spawn_foam_bubble(cur_pos)
			_react_to_scrub(cur_pos)
			
			# Micro-bounce shake on MC avatar to simulate real physical washing
			var jitter_x = randf_range(-1.5, 1.5)
			var jitter_y = randf_range(-1.0, 1.0)
			mc_avatar_rect.position = (scrub_zone.size / 2.0) - (mc_avatar_rect.size / 2.0) + Vector2(jitter_x, jitter_y)
			
			if scrub_progress >= 100.0:
				scrub_progress = 100.0
				_on_shower_completed()
				
			cleanliness_bar.value = scrub_progress
			percent_label.text = "%d%%" % int(scrub_progress)

func _react_to_scrub(pos: Vector2) -> void:
	return_idle_timer = 0.0
	var center = scrub_zone.size / 2.0
	var rel_y = pos.y - center.y
	var rel_x = pos.x - center.x
	
	if scrub_count % 18 == 0:
		# Occasional shivering refresh frame
		_set_mc_frame(4)
		hint_label.text = "Rian: *Brrr... air hangatnya segar sekali!*"
	elif rel_y < -45.0:
		# Scrubbing head / hair
		_set_mc_frame(2)
		hint_label.text = "Menggosok shampoo di rambut Rian hingga berbusa tebal..."
	elif abs(rel_x) > 35.0:
		# Scrubbing shoulder / arms
		_set_mc_frame(1)
		hint_label.text = "Mengusap sabun antiseptik di bahu dan lengan Rian..."
	else:
		# Scrubbing chest / torso
		_set_mc_frame(3)
		hint_label.text = "Menggosok busa sabun melingkar di badan Rian..."

func _move_soap_to(pos: Vector2) -> void:
	if soap_rect:
		soap_rect.position = pos - (soap_rect.size / 2.0)

func _spawn_foam_bubble(pos: Vector2) -> void:
	if not bubble_container:
		return
	var bubble = TextureRect.new()
	bubble.texture = load("res://assets/sprites/ui/icons/bubble_particle.png")
	var sz = randf_range(16.0, 34.0)
	bubble.custom_minimum_size = Vector2(sz, sz)
	bubble.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bubble.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bubble.position = pos + Vector2(randf_range(-18, 18), randf_range(-18, 18)) - Vector2(sz/2.0, sz/2.0)
	bubble_container.add_child(bubble)
	
	# Animate float up and fade out
	var tw = bubble.create_tween()
	tw.set_parallel(true)
	tw.tween_property(bubble, "position:y", bubble.position.y - randf_range(30.0, 60.0), 0.85)
	tw.tween_property(bubble, "modulate:a", 0.0, 0.85)
	tw.finished.connect(func():
		if is_instance_valid(bubble):
			bubble.queue_free()
	)

func _on_shower_completed() -> void:
	was_completed = true
	is_scrubbing = false
	if GameState:
		GameState.take_shower()
		
	_set_mc_frame(5) # 100% Clean sparkle pose!
	mc_avatar_rect.position = (scrub_zone.size / 2.0) - (mc_avatar_rect.size / 2.0)
	
	hint_label.text = "MANDI SELESAI! TUBUH RIAN 100% BERSIH, HARUM & SIAP BERDINAS!"
	hint_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1))
	btn_finish.disabled = false
	btn_finish.text = "SELESAI MANDI (KELUAR)"
	
	var tw = create_tween()
	mc_avatar_rect.scale = Vector2(1.1, 1.1)
	tw.tween_property(mc_avatar_rect, "scale", Vector2(1.0, 1.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_btn_finish_pressed() -> void:
	if was_completed:
		shower_completed.emit()
	shower_closed.emit(was_completed)
	modal_closed.emit()
	queue_free()
