extends Control

@onready var timer: Timer = $Timer
@onready var logo_rect: TextureRect = $CenterBox/VBox/LogoRect
@onready var subtitle_label: Label = $CenterBox/VBox/SubTitle
@onready var status_boot: Label = $CenterBox/VBox/StatusBoot
@onready var boot_log: Label = $BootLog
@onready var audio_click: AudioStreamPlayer = $AudioBoot
@onready var audio_beep: AudioStreamPlayer = $AudioBeep

var is_transitioning: bool = false
var boot_lines: Array[String] = [
	">> PATCH & PING FIRMWARE SYSTEM BIOS v2.4 (REL: 1994)",
	">> MEMORY TEST: 640 KB WORKBENCH BUFFER ALLOCATED... [ OK ]",
	">> DETECTING HARDWARE INTERFACE: 8-PIN RJ-45 PHY... [ 8/8 PASS ]",
	">> CALIBRATING TIME-DOMAIN REFLECTOMETER BUS....... [ CALIBRATED ]",
	">> ESTABLISHING WORKBENCH TELEMETRY LINK.......... [ COMPLETE ]"
]

func _ready() -> void:
	print("[Patch & Ping] Cold Boot sequence initialized...")
	if logo_rect:
		logo_rect.modulate.a = 0.0
	if subtitle_label:
		subtitle_label.modulate.a = 0.0
	if status_boot:
		status_boot.modulate.a = 0.0
	if boot_log:
		boot_log.text = ""
	
	_run_boot_sequence()

func _run_boot_sequence() -> void:
	for line in boot_lines:
		if is_transitioning:
			return
		if boot_log:
			boot_log.text += line + "\n"
		if audio_click and audio_click.stream:
			audio_click.pitch_scale = randf_range(0.95, 1.05)
			audio_click.play()
		await get_tree().create_timer(0.22).timeout
	
	if is_transitioning:
		return
		
	if audio_beep and audio_beep.stream:
		audio_beep.play()
	
	if logo_rect:
		var tw = create_tween().set_parallel(true)
		tw.tween_property(logo_rect, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	if subtitle_label:
		var tw2 = create_tween()
		tw2.tween_property(subtitle_label, "modulate:a", 1.0, 0.5).set_delay(0.2)
		
	if status_boot:
		var tw3 = create_tween()
		tw3.tween_property(status_boot, "modulate:a", 1.0, 0.5).set_delay(0.3)
	
	if timer:
		timer.wait_time = 2.2
		timer.one_shot = true
		if not timer.timeout.is_connected(_on_timer_timeout):
			timer.timeout.connect(_on_timer_timeout)
		timer.start()

func _on_timer_timeout() -> void:
	_transition_to_main_menu()

func _transition_to_main_menu() -> void:
	if is_transitioning:
		return
	is_transitioning = true
	print("[Patch & Ping] Boot Sequence selesai. Transisi ke Menu Utama...")
	
	var tw = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	
	get_tree().change_scene_to_file("res://src/scenes/main_menu/main_menu.tscn")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_transition_to_main_menu()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		_transition_to_main_menu()

