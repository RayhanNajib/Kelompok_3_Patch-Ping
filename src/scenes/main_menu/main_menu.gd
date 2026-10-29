extends Control

# Audio Player Nodes
@onready var bgm_player: AudioStreamPlayer = $BGMPlayer
@onready var sfx_hover: AudioStreamPlayer = $SFXHover
@onready var sfx_click: AudioStreamPlayer = $SFXClick

# Buttons
@onready var btn_start: Button = $MenuContainer/ButtonStart
@onready var btn_workbench: Button = $MenuContainer/ButtonWorkbench
@onready var btn_manual: Button = $MenuContainer/ButtonManual
@onready var btn_settings: Button = $MenuContainer/ButtonSettings
@onready var btn_credits: Button = $MenuContainer/ButtonCredits
@onready var btn_quit: Button = $MenuContainer/ButtonQuit

# Modals
@onready var modal_manual: Control = $ModalManual
@onready var modal_settings: Control = $ModalSettings
@onready var modal_credits: Control = $ModalCredits

# Settings Controls
@onready var slider_bgm: HSlider = $ModalSettings/SettingsPanel/VBox/BgmContainer/SliderBGM
@onready var slider_sfx: HSlider = $ModalSettings/SettingsPanel/VBox/SfxContainer/SliderSFX
@onready var check_fullscreen: CheckBox = $ModalSettings/SettingsPanel/VBox/CheckFullscreen

func _ready() -> void:
	print("[MainMenu] Inisialisasi Menu Utama Patch & Ping...")
	
	# Hubungkan sinyal tombol menu utama
	_connect_button(btn_start, _on_btn_start_pressed)
	_connect_button(btn_workbench, _on_btn_workbench_pressed)
	_connect_button(btn_manual, _on_btn_manual_pressed)
	_connect_button(btn_settings, _on_btn_settings_pressed)
	_connect_button(btn_credits, _on_btn_credits_pressed)
	_connect_button(btn_quit, _on_btn_quit_pressed)
	
	# Tombol tutup modal
	$ModalManual/BtnCloseManual.pressed.connect(_on_close_modals)
	$ModalSettings/SettingsPanel/BtnCloseSettings.pressed.connect(_on_close_modals)
	$ModalCredits/CreditsPanel/BtnCloseCredits.pressed.connect(_on_close_modals)
	
	# Hubungkan slider pengaturan volume
	if slider_bgm:
		slider_bgm.value_changed.connect(_on_bgm_volume_changed)
	if slider_sfx:
		slider_sfx.value_changed.connect(_on_sfx_volume_changed)
	if check_fullscreen:
		check_fullscreen.toggled.connect(_on_fullscreen_toggled)

	# Pastikan semua modal tertutup di awal
	_on_close_modals()

func _connect_button(btn: Button, pressed_callback: Callable) -> void:
	if btn:
		btn.mouse_entered.connect(_play_hover_sound)
		btn.pressed.connect(_play_click_sound)
		btn.pressed.connect(pressed_callback)

func _play_hover_sound() -> void:
	if sfx_hover and sfx_hover.stream:
		sfx_hover.play()

func _play_click_sound() -> void:
	if sfx_click and sfx_click.stream:
		sfx_click.play()

func _on_btn_start_pressed() -> void:
	print("[MainMenu] Memulai simulasi shift teknisi...")
	# Buka meja kerja wiring untuk shift kerja Sprint 1
	get_tree().change_scene_to_file("res://scenes/WiringWorkbench.tscn")

func _on_btn_workbench_pressed() -> void:
	print("[MainMenu] Membuka Meja Kerja Wiring RJ-45...")
	get_tree().change_scene_to_file("res://scenes/WiringWorkbench.tscn")

func _on_btn_manual_pressed() -> void:
	_on_close_modals()
	modal_manual.visible = true

func _on_btn_settings_pressed() -> void:
	_on_close_modals()
	modal_settings.visible = true

func _on_btn_credits_pressed() -> void:
	_on_close_modals()
	modal_credits.visible = true

func _on_btn_quit_pressed() -> void:
	print("[MainMenu] Keluar dari aplikasi.")
	get_tree().quit()

func _on_close_modals() -> void:
	if modal_manual:
		modal_manual.visible = false
	if modal_settings:
		modal_settings.visible = false
	if modal_credits:
		modal_credits.visible = false

func _on_bgm_volume_changed(value: float) -> void:
	# Konversi slider 0 - 100 ke dB (-40dB s.d. 0dB)
	if value <= 0.0:
		bgm_player.volume_db = -80.0 # Mute
	else:
		bgm_player.volume_db = lerpf(-30.0, 6.0, value / 100.0)

func _on_sfx_volume_changed(value: float) -> void:
	var vol_db = -80.0 if value <= 0.0 else lerpf(-30.0, 6.0, value / 100.0)
	sfx_hover.volume_db = vol_db - 4.0
	sfx_click.volume_db = vol_db

func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			if modal_manual.visible or modal_settings.visible or modal_credits.visible:
				_on_close_modals()
