extends CanvasLayer
class_name CinematicOverlay

@onready var vignette_rect: ColorRect = $VignetteRect
var vignette_mat: ShaderMaterial

var current_camera: Camera2D
var original_zoom: Vector2 = Vector2(3.0, 3.0)
var active_tween: Tween

func _am_ok() -> Node:
	return get_node_or_null("/root/AudioManager")

func _ready() -> void:
	if vignette_rect and vignette_rect.material is ShaderMaterial:
		vignette_mat = vignette_rect.material
		vignette_mat.set_shader_parameter("vignette_intensity", 0.0)

func focus_in(cam: Camera2D = null, zoom_target: float = 3.4, duration: float = 0.35) -> void:
	if cam:
		current_camera = cam
		original_zoom = cam.zoom
	
	if active_tween and active_tween.is_valid():
		active_tween.kill()
	
	active_tween = create_tween().set_parallel(true)
	
	if vignette_mat:
		active_tween.tween_method(
			func(val: float): vignette_mat.set_shader_parameter("vignette_intensity", val),
			vignette_mat.get_shader_parameter("vignette_intensity"),
			1.0,
			duration
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	if current_camera:
		active_tween.tween_property(
			current_camera,
			"zoom",
			Vector2(zoom_target, zoom_target),
			duration
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	if _am_ok():
		_am_ok().play_sfx("zoom")

func focus_out(duration: float = 0.35) -> void:
	if active_tween and active_tween.is_valid():
		active_tween.kill()
	
	active_tween = create_tween().set_parallel(true)
	
	if vignette_mat:
		active_tween.tween_method(
			func(val: float): vignette_mat.set_shader_parameter("vignette_intensity", val),
			vignette_mat.get_shader_parameter("vignette_intensity"),
			0.0,
			duration
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	if current_camera:
		active_tween.tween_property(
			current_camera,
			"zoom",
			original_zoom,
			duration
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func fade_in(duration: float = 0.35) -> void:
	if active_tween and active_tween.is_valid():
		active_tween.kill()
	active_tween = create_tween()
	if vignette_mat:
		active_tween.tween_method(
			func(val: float): vignette_mat.set_shader_parameter("vignette_intensity", val),
			vignette_mat.get_shader_parameter("vignette_intensity"),
			0.5,
			duration
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func fade_out(duration: float = 0.35) -> void:
	if active_tween and active_tween.is_valid():
		active_tween.kill()
	active_tween = create_tween()
	if vignette_mat:
		active_tween.tween_method(
			func(val: float): vignette_mat.set_shader_parameter("vignette_intensity", val),
			vignette_mat.get_shader_parameter("vignette_intensity"),
			0.0,
			duration
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
