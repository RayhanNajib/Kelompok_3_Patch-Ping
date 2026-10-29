extends Control

# Audio Player Nodes
@onready var bgm_player: AudioStreamPlayer = $BGMPlayer
@onready var sfx_hover: AudioStreamPlayer = $SFXHover
@onready var sfx_click: AudioStreamPlayer = $SFXClick

# Navigation Buttons in MenuContainer
@onready var btn_start: Button = $MenuContainer/ButtonStart
@onready var btn_workbench: Button = $MenuContainer/ButtonWorkbench
@onready var btn_manual: Button = $MenuContainer/ButtonManual
@onready var btn_settings: Button = $MenuContainer/ButtonSettings
@onready var btn_credits: Button = $MenuContainer/ButtonCredits
@onready var btn_quit: Button = $MenuContainer/ButtonQuit

# Center Monitor Screen Panels & Header Tabs
@onready var screen_wiring: Control = $WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenWiring
@onready var screen_topology: Control = $WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenTopology
@onready var screen_terminal: Control = $WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenTerminal
@onready var btn_tab_wiring: Button = $WorkspaceDeck/CenterMonitor/MonitorHeader/TabWiring
@onready var btn_tab_topology: Button = $WorkspaceDeck/CenterMonitor/MonitorHeader/TabTopology
@onready var btn_tab_terminal: Button = $WorkspaceDeck/CenterMonitor/MonitorHeader/TabTerminal

# Dynamic Labels & Ticker
@onready var label_clock: Label = $TopBar/RightMeta/LabelClock
@onready var label_status_ticker: Label = $BottomStrip/LabelStatusTicker

# Modals
@onready var modal_manual: Control = $ModalManual
@onready var modal_settings: Control = $ModalSettings
@onready var modal_credits: Control = $ModalCredits

# Settings Controls
@onready var slider_bgm: HSlider = $ModalSettings/SettingsPanel/VBox/BgmContainer/SliderBGM
@onready var slider_sfx: HSlider = $ModalSettings/SettingsPanel/VBox/SfxContainer/SliderSFX
@onready var check_fullscreen: CheckBox = $ModalSettings/SettingsPanel/VBox/CheckFullscreen

var current_tab_index: int = 0
var simulated_time_seconds: float = 30600.0 # 08:30:00

func _ready() -> void:
	print("[MainMenu] Inisialisasi Revamp Tactical Menu Utama Patch & Ping...")
	
	# Hubungkan tombol navigasi utama
	_connect_button(btn_start, _on_btn_start_pressed, 1)
	_connect_button(btn_workbench, _on_btn_workbench_pressed, 0)
	_connect_button(btn_manual, _on_btn_manual_pressed, 0)
	_connect_button(btn_settings, _on_btn_settings_pressed, 2)
	_connect_button(btn_credits, _on_btn_credits_pressed, 2)
	_connect_button(btn_quit, _on_btn_quit_pressed, 2)
	
	# Hubungkan tombol tab monitor center
	if btn_tab_wiring:
		btn_tab_wiring.pressed.connect(func(): _switch_monitor_tab(0))
	if btn_tab_topology:
		btn_tab_topology.pressed.connect(func(): _switch_monitor_tab(1))
	if btn_tab_terminal:
		btn_tab_terminal.pressed.connect(func(): _switch_monitor_tab(2))
		
	# Tombol tutup modal
	if has_node("ModalManual/BtnCloseManual"):
		$ModalManual/BtnCloseManual.pressed.connect(_on_close_modals)
	if has_node("ModalSettings/SettingsPanel/BtnCloseSettings"):
		$ModalSettings/SettingsPanel/BtnCloseSettings.pressed.connect(_on_close_modals)
	if has_node("ModalCredits/CreditsPanel/BtnCloseCredits"):
		$ModalCredits/CreditsPanel/BtnCloseCredits.pressed.connect(_on_close_modals)
		
	# Hubungkan slider pengaturan
	if slider_bgm:
		slider_bgm.value_changed.connect(_on_bgm_volume_changed)
	if slider_sfx:
		slider_sfx.value_changed.connect(_on_sfx_volume_changed)
	if check_fullscreen:
		check_fullscreen.toggled.connect(_on_fullscreen_toggled)

	# Pastikan tab default aktif
	_switch_monitor_tab(0)
	_on_close_modals()
	
	# Berikan fokus awal pada tombol Start agar gamepad/keyboard navigasi responsif
	if btn_start:
		btn_start.grab_focus()

func _process(delta: float) -> void:
	simulated_time_seconds += delta
	var total_secs: int = int(simulated_time_seconds)
	var hrs: int = (total_secs / 3600) % 24
	var mins: int = (total_secs / 60) % 60
	var secs: int = total_secs % 60
	if label_clock:
		label_clock.text = "CLOCK: %02d:%02d:%02d WIB" % [hrs, mins, secs]

func _connect_button(btn: Button, pressed_callback: Callable, preview_tab: int) -> void:
	if btn:
		btn.mouse_entered.connect(func():
			_play_hover_sound()
			_switch_monitor_tab(preview_tab)
		)
		btn.focus_entered.connect(func():
			_play_hover_sound()
			_switch_monitor_tab(preview_tab)
		)
		btn.pressed.connect(_play_click_sound)
		btn.pressed.connect(pressed_callback)

func _switch_monitor_tab(index: int) -> void:
	current_tab_index = index
	if screen_wiring:
		screen_wiring.visible = (index == 0)
	if screen_topology:
		screen_topology.visible = (index == 1)
	if screen_terminal:
		screen_terminal.visible = (index == 2)
		
	# Update highlight tombol tab
	if btn_tab_wiring:
		btn_tab_wiring.modulate = Color(1.0, 0.8, 0.2, 1.0) if index == 0 else Color(0.7, 0.7, 0.7, 0.8)
	if btn_tab_topology:
		btn_tab_topology.modulate = Color(1.0, 0.8, 0.2, 1.0) if index == 1 else Color(0.7, 0.7, 0.7, 0.8)
	if btn_tab_terminal:
		btn_tab_terminal.modulate = Color(1.0, 0.8, 0.2, 1.0) if index == 2 else Color(0.7, 0.7, 0.7, 0.8)
		
	if label_status_ticker:
		match index:
			0: label_status_ticker.text = "MODE: WIRING SCHEMATIC // TIA/EIA-568-B PINOUT ACTIVE // NEXT/FEXT NOMINAL"
			1: label_status_ticker.text = "MODE: TOPOLOGY MAP // WORKSTATION ALPHA -> PATCH PANEL 01 -> CORE SWITCH"
			2: label_status_ticker.text = "MODE: TELEMETRY FEED // 1000BASE-T GIGABIT LINK MONITORED // ICMP 0% LOSS"

func _play_hover_sound() -> void:
	if not is_inside_tree():
		return
	if sfx_hover and sfx_hover.stream:
		sfx_hover.play()

func _play_click_sound() -> void:
	if not is_inside_tree():
		return
	if sfx_click and sfx_click.stream:
		sfx_click.play()

func _on_btn_start_pressed() -> void:
	print("[MainMenu] Memulai simulasi shift teknisi...")
	get_tree().change_scene_to_file("res://scenes/WiringWorkbench.tscn")

func _on_btn_workbench_pressed() -> void:
	print("[MainMenu] Membuka Meja Kerja Wiring RJ-45...")
	get_tree().change_scene_to_file("res://scenes/WiringWorkbench.tscn")

func _on_btn_manual_pressed() -> void:
	_on_close_modals()
	if modal_manual:
		modal_manual.visible = true

func _on_btn_settings_pressed() -> void:
	_on_close_modals()
	if modal_settings:
		modal_settings.visible = true

func _on_btn_credits_pressed() -> void:
	_on_close_modals()
	if modal_credits:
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
	if not bgm_player:
		return
	if value <= 0.0:
		bgm_player.volume_db = -80.0
	else:
		bgm_player.volume_db = lerpf(-30.0, 6.0, value / 100.0)

func _on_sfx_volume_changed(value: float) -> void:
	var vol_db = -80.0 if value <= 0.0 else lerpf(-30.0, 6.0, value / 100.0)
	if sfx_hover:
		sfx_hover.volume_db = vol_db - 4.0
	if sfx_click:
		sfx_click.volume_db = vol_db

func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			if (modal_manual and modal_manual.visible) or (modal_settings and modal_settings.visible) or (modal_credits and modal_credits.visible):
				_on_close_modals()
		elif event.keycode == KEY_F1:
			_switch_monitor_tab(0)
		elif event.keycode == KEY_F2:
			_switch_monitor_tab(1)
		elif event.keycode == KEY_F3:
			_switch_monitor_tab(2)
		elif event.keycode == KEY_M:
			if bgm_player:
				bgm_player.stream_paused = not bgm_player.stream_paused
