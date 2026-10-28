extends Control

@onready var timer: Timer = $Timer
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $VBoxContainer/SubtitleLabel

func _ready() -> void:
	print("[Patch & Ping] Splash Screen Initialized - Godot Engine 4.3")
	timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout() -> void:
	print("[Patch & Ping] Splash Timeout reached. Engine & Assets ready.")
