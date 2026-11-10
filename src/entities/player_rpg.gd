extends CharacterBody2D
class_name PlayerRPG

@export var speed: float = 160.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var interact_detector: Area2D = $InteractDetector
@onready var prompt_label: Label = $PromptLabel

var current_dir: int = 0 # 0=Down, 1=Left, 2=Right, 3=Up
var anim_step: int = 1
var step_timer: float = 0.0
var step_interval: float = 0.16
var is_moving: bool = false
var can_move: bool = true:
	set(val):
		can_move = val
		if not val:
			velocity = Vector2.ZERO
			is_moving = false
			is_idling_with_prop = false
			_update_sprite_frame()
		else:
			interaction_cooldown = 0.25

var interaction_cooldown: float = 0.0
var nearby_interactable = null

# Textures
var tex_pajamas: Texture2D
var tex_technician: Texture2D
var tex_idle_props: Texture2D

# Multi-Item Idle Animation System
var idle_timer: float = 0.0
var idle_threshold: float = 3.2 # Seconds before pulling out a prop
var is_idling_with_prop: bool = false
var current_idle_prop: int = 0 # 0=Tester, 1=Phone/HT, 2=Coffee, 3=Lanyard
var idle_prop_frame: int = 0 # 0..3
var idle_frame_timer: float = 0.0
var idle_frame_duration: float = 0.45
var idle_repeat_count: int = 0
var breath_t: float = 0.0

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	
	tex_pajamas = load("res://assets/sprites/characters/player_pajamas.png")
	tex_technician = load("res://assets/sprites/characters/player_technician.png")
	tex_idle_props = load("res://assets/sprites/characters/player_idle_props.png")
	
	_update_outfit_texture()
	if GameState:
		GameState.outfit_changed.connect(func(_o): _update_outfit_texture())
		
	if interact_detector:
		add_to_group("player")
		interact_detector.add_to_group("player_detector")
		interact_detector.collision_layer = 2
		interact_detector.area_entered.connect(_on_interact_area_entered)
		interact_detector.area_exited.connect(_on_interact_area_exited)
		
	if prompt_label:
		prompt_label.visible = false

func _update_outfit_texture() -> void:
	if not sprite:
		return
	if is_idling_with_prop and tex_idle_props and (GameState and GameState.outfit == "technician"):
		sprite.texture = tex_idle_props
	else:
		if GameState and GameState.outfit == "technician":
			sprite.texture = tex_technician
		else:
			sprite.texture = tex_pajamas
	_update_sprite_frame()

func _process(delta: float) -> void:
	if interaction_cooldown > 0.0:
		interaction_cooldown -= delta

func _draw() -> void:
	# ponytail: contact shadow = generated ellipse (no extra .png)
	draw_set_transform(Vector2(0, 4), 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.28))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _unhandled_input(event: InputEvent) -> void:
	if not can_move or interaction_cooldown > 0.0:
		return
		
	var is_interact_action = false
	if event.is_action_pressed("ui_accept"):
		is_interact_action = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.physical_keycode == KEY_E or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			is_interact_action = true
			
	if is_interact_action:
		if nearby_interactable and nearby_interactable.has_method("interact"):
			get_viewport().set_input_as_handled()
			interaction_cooldown = 0.3
			nearby_interactable.interact(self)

func _physics_process(delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		is_moving = false
		is_idling_with_prop = false
		_update_sprite_frame()
		return
		
	var input_vec = Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		input_vec.x += 1
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		input_vec.x -= 1
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		input_vec.y += 1
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		input_vec.y -= 1
		
	if input_vec != Vector2.ZERO:
		# Player is moving -> Cancel idle animation immediately
		if is_idling_with_prop:
			is_idling_with_prop = false
			_update_outfit_texture()
		idle_timer = 0.0
		idle_repeat_count = 0
		
		input_vec = input_vec.normalized()
		velocity = input_vec * speed
		is_moving = true
		if sprite:
			sprite.scale = Vector2.ONE
		
		# Tentukan arah hadap
		if abs(input_vec.x) > abs(input_vec.y):
			current_dir = 2 if input_vec.x > 0 else 1
		else:
			current_dir = 0 if input_vec.y > 0 else 3
			
		# Update step walk timer
		step_timer += delta
		if step_timer >= step_interval:
			step_timer = 0.0
			anim_step = (anim_step + 1) % 4
	else:
		velocity = Vector2.ZERO
		is_moving = false
		anim_step = 1 # frame diam
		step_timer = 0.0
		breath_t += delta
		if sprite:
			sprite.scale = Vector2(1.0, 1.0 + 0.02 * sin(breath_t * 2.0))
		
		# Update Idle with Props System
		if current_dir == 0 and (GameState and GameState.outfit == "technician"): # Facing down
			if not is_idling_with_prop:
				idle_timer += delta
				if idle_timer >= idle_threshold:
					is_idling_with_prop = true
					current_idle_prop = randi() % 4 # Randomly pick between Tester, Phone, Coffee, Lanyard
					idle_prop_frame = 0
					idle_frame_timer = 0.0
					_update_outfit_texture()
			else:
				# Advance idle animation frames
				idle_frame_timer += delta
				if idle_frame_timer >= idle_frame_duration:
					idle_frame_timer = 0.0
					idle_prop_frame += 1
					if idle_prop_frame >= 4:
						idle_prop_frame = 0
						idle_repeat_count += 1
						if idle_repeat_count >= 2: # After 2 loops, pick another prop or pause
							current_idle_prop = (current_idle_prop + 1) % 4
							idle_repeat_count = 0
					_update_sprite_frame()
		else:
			if is_idling_with_prop:
				is_idling_with_prop = false
				_update_outfit_texture()
		
	move_and_slide()
	_update_sprite_frame()

func _update_sprite_frame() -> void:
	if not sprite:
		return
	if is_idling_with_prop and tex_idle_props and (GameState and GameState.outfit == "technician"):
		sprite.texture = tex_idle_props
		sprite.region_enabled = true
		sprite.region_rect = Rect2(idle_prop_frame * 32, current_idle_prop * 32, 32, 32)
	else:
		if GameState and GameState.outfit == "technician":
			sprite.texture = tex_technician
		else:
			sprite.texture = tex_pajamas
		var walk_idx = 1
		if is_moving:
			walk_idx = 0 if anim_step == 0 else (2 if anim_step == 2 else 1)
		
		# Set region rect untuk frame 32x32 dari spritesheet 96x128
		sprite.region_enabled = true
		sprite.region_rect = Rect2(walk_idx * 32, current_dir * 32, 32, 32)

func _on_interact_area_entered(area: Area2D) -> void:
	if area.is_in_group("interactable"):
		nearby_interactable = area.get_parent()
		if prompt_label:
			prompt_label.visible = false

func _on_interact_area_exited(area: Area2D) -> void:
	if area.get_parent() == nearby_interactable:
		nearby_interactable = null
		if prompt_label:
			prompt_label.visible = false
