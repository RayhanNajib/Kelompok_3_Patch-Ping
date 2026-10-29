extends Control

@onready var timer: Timer = $Timer
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $VBoxContainer/SubtitleLabel

func _ready() -> void:
	print("[Patch & Ping] Splash Screen Initialized - Godot Engine 4.7")
	timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout() -> void:
	print("[Patch & Ping] Splash Timeout reached. Transisi ke Menu Utama...")
	get_tree().change_scene_to_file("res://src/scenes/main_menu/main_menu.tscn")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_on_timer_timeout()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		_on_timer_timeout()
