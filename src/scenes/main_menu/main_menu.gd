extends Control

# Nodes - Menu Buttons in MenuContainer (Left-Wing 1x4 Console)
@onready var menu_container: Container = $MenuContainer
@onready var btn_start: Button = $MenuContainer/ButtonStart
@onready var btn_settings: Button = $MenuContainer/ButtonSettings
@onready var btn_credits: Button = $MenuContainer/ButtonCredits
@onready var btn_quit: Button = $MenuContainer/ButtonQuit

# Backward compatibility accessors (if queried by older scripts)
@onready var btn_workbench: Button = get_node_or_null("MenuContainer/ButtonWorkbench")
@onready var btn_manual: Button = get_node_or_null("MenuContainer/ButtonManual")

# Nodes - Workspace Monitor
@onready var workspace_deck: Control = $WorkspaceDeck
@onready var center_monitor: Control = $WorkspaceDeck/CenterMonitor
@onready var monitor_display: Control = $WorkspaceDeck/CenterMonitor/MonitorDisplay
@onready var screen_wiring: Control = $WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenWiring
@onready var screen_topology: Control = $WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenTopology
@onready var screen_terminal: Control = $WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenTerminal
@onready var tab_wiring: Button = get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorHeader/TabWiring")
@onready var tab_topology: Button = get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorHeader/TabTopology")
@onready var tab_terminal: Button = get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorHeader/TabTerminal")

# Nodes - Dynamic Visual Effects
@onready var lamp_glow: TextureRect = $LampGlow
@onready var coffee_steam: CPUParticles2D = $CoffeeSteamParticles
@onready var crt_overlay: ColorRect = $CRTScreenOverlay

# Nodes - Audio Streams
@onready var bgm_player: AudioStreamPlayer = $BGMPlayer
@onready var sfx_hover: AudioStreamPlayer = $SFXHover
@onready var sfx_click: AudioStreamPlayer = $SFXClick

# Nodes - Modals
@onready var modal_manual: Control = get_node_or_null("ModalManual")
@onready var modal_settings: Control = $ModalSettings
@onready var modal_credits: Control = $ModalCredits

# Nodes - Settings Controls
@onready var slider_bgm: HSlider = get_node_or_null("ModalSettings/SettingsPanel/Margin/VBox/BgmContainer/SliderBGM")
@onready var slider_sfx: HSlider = get_node_or_null("ModalSettings/SettingsPanel/Margin/VBox/SfxContainer/SliderSFX")
@onready var check_fullscreen: CheckBox = get_node_or_null("ModalSettings/SettingsPanel/Margin/VBox/CheckFullscreen")
@onready var check_crt: CheckBox = get_node_or_null("ModalSettings/SettingsPanel/Margin/VBox/CheckCRT")
@onready var btn_reset_settings: Button = get_node_or_null("ModalSettings/SettingsPanel/Margin/VBox/HBoxBtn/BtnResetSettings")

# Nodes - Credits Dossier Personnel
@onready var btn_tech_rayhan: Button = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/LeftBay/BtnTechRayhan")
@onready var btn_tech_luigy: Button = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/LeftBay/BtnTechLuigy")
@onready var btn_tech_faizun: Button = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/LeftBay/BtnTechFaizun")
@onready var credit_photo: TextureRect = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/LeftCol/PhotoFrame/TextureRectPhoto")
@onready var credit_stamp: TextureRect = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/LeftCol/PhotoFrame/TextureRectStamp")
@onready var credit_reg: Label = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/LeftCol/LabelRegNo")
@onready var credit_name: Label = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/RightCol/LabelTechName")
@onready var credit_id: Label = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/RightCol/LabelTechID")
@onready var credit_role: Label = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/RightCol/LabelTechRole")
@onready var credit_spec: Label = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/RightCol/LabelTechSpec")
@onready var credit_desc: Label = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/RightCol/LabelTechDesc")
@onready var credit_oros: Label = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/RightCol/LabelTechOros")

# Nodes - Top and Bottom UI
@onready var label_clock: Label = get_node_or_null("TopBar/RightMeta/LabelClock")
@onready var label_status_ticker: Label = get_node_or_null("BottomStrip/LabelStatusTicker")

# Dossier Data
const TECH_DATA = [
	{
		"name": "Muhammad Rayhan Najib",
		"id": "CALLSIGN: TECH-01 // FilesXins (NIM. 2405336)",
		"role": "PERAN: Lead Systems Architect & Core Simulation Engine",
		"spec": "SPESIALISASI: Godot 4.7, Arsitektur Kabel T568A/B, Telemetri Patch & Ping",
		"desc": "KONTRIBUSI: Merancang arsitektur simulasi meja kerja crimping, pipeline verifikasi automated testing, dynamic workbench environment, dan perombakan menyeluruh antarmuka sasis analog C1.",
		"oros": "KREDIT OROS: Adaptasi arsitektur modular dari OROS MicroGame ke format simulasi telekomunikasi retro industri Patch & Ping.",
		"reg": "NO. REG: PP-2405336",
		"photo": "res://assets/sprites/ui/credits/photo_tech_rayhan.png"
	},
	{
		"name": "Luigy Antonio",
		"id": "CALLSIGN: TECH-02 // Audio & Level Designer",
		"role": "PERAN: Audio Specialist & Level Co-Architect",
		"spec": "SPESIALISASI: FMOD/Interactive Audio, Sound Synthesis, Level Structuring",
		"desc": "KONTRIBUSI: Mengembangkan arsitektur audio taktil sakelar mekanikal, ambience loop workshop, dan perancangan level navigasi.",
		"oros": "KREDIT OROS: Audio engineer & visual assets co-developer pada proyek OROS MicroGame.",
		"reg": "NO. REG: PP-2405337",
		"photo": "res://assets/sprites/ui/credits/photo_tech_luigy.png"
	},
	{
		"name": "Ahmad Faizun",
		"id": "CALLSIGN: TECH-03 // Visual Artist & UI",
		"role": "PERAN: 2D Pixel Asset Specialist & Hardware Modeling",
		"spec": "SPESIALISASI: Pixel Art, Hardware Rigging, Schematic Illustration",
		"desc": "KONTRIBUSI: Mengembangkan ilustrasi aset kabel UTP, pinout RJ-45, modul tester LED, dan skematik pegboard workshop C1.",
		"oros": "KREDIT OROS: Lead visual artist & character sprite designer pada proyek OROS MicroGame.",
		"reg": "NO. REG: PP-2405338",
		"photo": "res://assets/sprites/ui/credits/photo_tech_faizun.png"
	}
]

# State Variables
var _current_monitor_tab: int = -1
var _lamp_time: float = 0.0
var _clock_timer: float = 0.0
var _last_nav_frame: int = -1
var simulated_time_seconds: float = 30600.0 # 08:30:00

func _ready() -> void:
	print("[MainMenu] Inisialisasi Homescreen C1 Meja Teknisi Patch & Ping...")
	
	_init_cozy_bgm()
	_setup_button_signals()
	_setup_monitor_tabs()
	_setup_modals()
	_setup_settings_controls()
	
	_on_close_modals()
	_update_clock()
	
	# Start with overview mode (C1 screen visible with CRT scanline & flicker)
	_switch_monitor_tab(0)
	
	# Default initial focus on Start button
	if btn_start:
		btn_start.grab_focus()

func _process(delta: float) -> void:
	# 1. Dynamic warm incandescent lamp flicker
	if lamp_glow:
		_lamp_time += delta
		var breathe = sin(_lamp_time * 2.7) * 0.04
		var hum = sin(_lamp_time * 9.2) * 0.02
		var jitter = (randf() - 0.5) * 0.025
		lamp_glow.modulate.a = clampf(0.38 + breathe + hum + jitter, 0.22, 0.52)
	
	# 2. Simulated time clock
	simulated_time_seconds += delta
	_clock_timer += delta
	if _clock_timer >= 1.0:
		_clock_timer = 0.0
		_update_clock()
	
	# 3. Looping BGM failsafe: Ensure cozy vintage music never dies
	if bgm_player and not bgm_player.playing and not bgm_player.stream_paused:
		bgm_player.play()

func _unhandled_input(event: InputEvent) -> void:
	# Menu navigation sounds when pressing Up/Down/Left/Right/Tab
	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or 	   event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or 	   event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev"):
		_play_nav_sound()
	
	# Keyboard shortcuts
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F1:
				_play_click_sound()
				_switch_monitor_tab(0 if _current_monitor_tab != 0 else -1)
			KEY_F2:
				_play_click_sound()
				_switch_monitor_tab(1 if _current_monitor_tab != 1 else -1)
			KEY_F3:
				_play_click_sound()
				_switch_monitor_tab(2 if _current_monitor_tab != 2 else -1)
			KEY_ESCAPE:
				if _is_any_modal_open():
					_on_close_modals()
				elif _current_monitor_tab != -1:
					_switch_monitor_tab(0)
			KEY_M:
				_toggle_bgm()
			KEY_F11:
				_toggle_fullscreen()

# ------------------------------------------------------------------------------
# Audio Functions
# ------------------------------------------------------------------------------
func _init_cozy_bgm() -> void:
	if not bgm_player:
		return
	if bgm_player.stream == null:
		bgm_player.stream = load("res://assets/audio/bgm/bgm_menu.ogg")
	
	var ogg = bgm_player.stream as AudioStreamOggVorbis
	if ogg:
		ogg.loop = true
	
	if not bgm_player.finished.is_connected(_on_bgm_finished):
		bgm_player.finished.connect(_on_bgm_finished)
	
	if not bgm_player.playing:
		bgm_player.play()

func _on_bgm_finished() -> void:
	if bgm_player and is_inside_tree():
		bgm_player.play()

func _toggle_bgm() -> void:
	if not bgm_player:
		return
	bgm_player.stream_paused = not bgm_player.stream_paused

func _play_nav_sound() -> void:
	var cur_frame = Engine.get_process_frames()
	if cur_frame == _last_nav_frame:
		return
	_last_nav_frame = cur_frame
	if sfx_hover and sfx_hover.stream and is_inside_tree():
		sfx_hover.stop()
		sfx_hover.play()

func _play_click_sound() -> void:
	if sfx_click and sfx_click.stream and is_inside_tree():
		sfx_click.stop()
		sfx_click.play()

# ------------------------------------------------------------------------------
# Menu Button Signals & Handlers (Strictly 4 Buttons)
# ------------------------------------------------------------------------------
func _setup_button_signals() -> void:
	var buttons = [
		btn_start,
		btn_settings,
		btn_credits,
		btn_quit
	]
	
	for btn in buttons:
		if btn:
			btn.pivot_offset = btn.custom_minimum_size / 2.0
			btn.focus_entered.connect(_on_menu_button_focus_entered)
			btn.mouse_entered.connect(_on_menu_button_mouse_entered.bind(btn))
			btn.mouse_exited.connect(_on_menu_button_mouse_exited.bind(btn))

	# Setup vertical cyclic focus navigation for Left-Wing 1x4 Rack
	for i in range(buttons.size()):
		var cur_btn = buttons[i]
		if cur_btn:
			var prev_btn = buttons[(i - 1 + buttons.size()) % buttons.size()]
			var next_btn = buttons[(i + 1) % buttons.size()]
			if prev_btn:
				cur_btn.focus_neighbor_top = prev_btn.get_path()
			if next_btn:
				cur_btn.focus_neighbor_bottom = next_btn.get_path()
	
	if btn_start:
		btn_start.pressed.connect(_on_btn_start_pressed)
	if btn_settings:
		btn_settings.pressed.connect(_on_btn_settings_pressed)
	if btn_credits:
		btn_credits.pressed.connect(_on_btn_credits_pressed)
	if btn_quit:
		btn_quit.pressed.connect(_on_btn_quit_pressed)

func _on_menu_button_focus_entered() -> void:
	_play_nav_sound()

func _on_menu_button_mouse_entered(btn: Button) -> void:
	if btn:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
		btn.grab_focus()
		var tw = btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_menu_button_mouse_exited(btn: Button) -> void:
	if btn:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		var tw = btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_btn_start_pressed() -> void:
	_play_click_sound()
	print("[MainMenu] Memulai simulasi RPG petualangan teknisi (Kosan Room)...")
	if is_inside_tree() and (Engine.has_singleton("SceneManager") or has_node("/root/SceneManager")):
		get_node("/root/SceneManager").change_scene("res://src/scenes/gameplay/overworld_room/kosan_room.tscn", "Memulai Shift Pagi Teknisi Jaringan...")
	else:
		get_tree().change_scene_to_file("res://src/scenes/gameplay/overworld_room/kosan_room.tscn")

func _on_btn_workbench_pressed() -> void:
	_play_click_sound()
	print("[MainMenu] Membuka Meja Kerja Wiring RJ-45...")
	if is_inside_tree() and (Engine.has_singleton("SceneManager") or has_node("/root/SceneManager")):
		get_node("/root/SceneManager").change_scene("res://scenes/WiringWorkbench.tscn", "Menyiapkan Meja Praktik Crimping & Tester LAN...")
	else:
		get_tree().change_scene_to_file("res://scenes/WiringWorkbench.tscn")

func _on_btn_manual_pressed() -> void:
	_play_click_sound()
	if modal_manual:
		_open_modal(modal_manual)

func _on_btn_settings_pressed() -> void:
	_play_click_sound()
	_open_modal(modal_settings)
	if check_fullscreen:
		check_fullscreen.button_pressed = (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)

func _on_btn_credits_pressed() -> void:
	_play_click_sound()
	_select_tech(0)
	_open_modal(modal_credits)

func _on_btn_quit_pressed() -> void:
	_play_click_sound()
	print("[MainMenu] Keluar dari aplikasi.")
	get_tree().quit()

# ------------------------------------------------------------------------------
# Monitor Tabs Logic
# ------------------------------------------------------------------------------
func _setup_monitor_tabs() -> void:
	if tab_wiring:
		tab_wiring.pressed.connect(func():
			_play_click_sound()
			_switch_monitor_tab(0)
		)
	if tab_topology:
		tab_topology.pressed.connect(func():
			_play_click_sound()
			_switch_monitor_tab(1)
		)
	if tab_terminal:
		tab_terminal.pressed.connect(func():
			_play_click_sound()
			_switch_monitor_tab(2)
		)

func _switch_monitor_tab(tab_idx: int) -> void:
	_current_monitor_tab = tab_idx
	if screen_wiring:
		screen_wiring.visible = (tab_idx == 0)
	if screen_topology:
		screen_topology.visible = (tab_idx == 1)
	if screen_terminal:
		screen_terminal.visible = (tab_idx == 2)
	
	_update_ticker_text(tab_idx)

func _update_ticker_text(tab_idx: int) -> void:
	if not label_status_ticker:
		return
	match tab_idx:
		0:
			label_status_ticker.text = "MODE: WIRING BLUEPRINT // STANDAR TIA/EIA-568-B // NEXT/FEXT NOMINAL"
		1:
			label_status_ticker.text = "MODE: TOPOLOGY DIAGNOSTIC // STAR TOPOLOGY LAB // 1000BASE-T GIGABIT"
		2:
			label_status_ticker.text = "MODE: LIVE TERMINAL // ETH0 UP // ICMP ECHO REPLIES: PASS (0.3ms)"
		_:
			label_status_ticker.text = "WORKBENCH READY // SYSTEM STATUS: NOMINAL // TEKNISI ON DUTY"

# ------------------------------------------------------------------------------
# Modals, Settings & Dossier Credits Logic
# ------------------------------------------------------------------------------
func _setup_modals() -> void:
	var close_manual = get_node_or_null("ModalManual/BtnCloseManual") as Button
	if not close_manual and modal_manual:
		close_manual = modal_manual.find_child("BtnCloseManual", true, false) as Button
	if close_manual:
		close_manual.pressed.connect(func():
			_play_click_sound()
			_on_close_modals()
			if btn_start:
				btn_start.grab_focus()
		)
	
	var close_settings = get_node_or_null("ModalSettings/SettingsPanel/Margin/VBox/HBoxBtn/BtnCloseSettings") as Button
	if not close_settings and modal_settings:
		close_settings = modal_settings.find_child("BtnCloseSettings", true, false) as Button
	if close_settings:
		close_settings.pressed.connect(func():
			_play_click_sound()
			_on_close_modals()
			if btn_settings:
				btn_settings.grab_focus()
		)
	
	var close_credits = get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxBtn/BtnCloseCredits") as Button
	if not close_credits and modal_credits:
		close_credits = modal_credits.find_child("BtnCloseCredits", true, false) as Button
	if close_credits:
		close_credits.pressed.connect(func():
			_play_click_sound()
			_on_close_modals()
			if btn_credits:
				btn_credits.grab_focus()
		)

	# Technician Tabs in Credits
	if btn_tech_rayhan:
		btn_tech_rayhan.pressed.connect(func():
			_play_click_sound()
			_select_tech(0)
		)
	if btn_tech_luigy:
		btn_tech_luigy.pressed.connect(func():
			_play_click_sound()
			_select_tech(1)
		)
	if btn_tech_faizun:
		btn_tech_faizun.pressed.connect(func():
			_play_click_sound()
			_select_tech(2)
		)

func _select_tech(idx: int) -> void:
	if idx < 0 or idx >= TECH_DATA.size():
		return
	var d = TECH_DATA[idx]
	if credit_name:
		credit_name.text = d["name"]
	if credit_id:
		credit_id.text = d["id"]
	if credit_role:
		credit_role.text = d["role"]
	if credit_spec:
		credit_spec.text = d["spec"]
	if credit_desc:
		credit_desc.text = d["desc"]
	if credit_oros:
		credit_oros.text = d["oros"]
	if credit_reg:
		credit_reg.text = d["reg"]
	if credit_photo:
		var tex = load(d["photo"]) as Texture2D
		if tex:
			credit_photo.texture = tex

func _setup_settings_controls() -> void:
	if not slider_bgm and modal_settings:
		slider_bgm = modal_settings.find_child("SliderBGM", true, false) as HSlider
	if slider_bgm:
		slider_bgm.value_changed.connect(_on_bgm_volume_changed)

	if not slider_sfx and modal_settings:
		slider_sfx = modal_settings.find_child("SliderSFX", true, false) as HSlider
	if slider_sfx:
		slider_sfx.value_changed.connect(_on_sfx_volume_changed)

	if not check_fullscreen and modal_settings:
		check_fullscreen = modal_settings.find_child("CheckFullscreen", true, false) as CheckBox
	if check_fullscreen:
		var is_fs = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		check_fullscreen.button_pressed = is_fs
		check_fullscreen.toggled.connect(_on_fullscreen_toggled)

	if not check_crt and modal_settings:
		check_crt = modal_settings.find_child("CheckCRT", true, false) as CheckBox
	if check_crt:
		check_crt.toggled.connect(_on_crt_toggled)

	if not btn_reset_settings and modal_settings:
		btn_reset_settings = modal_settings.find_child("BtnResetSettings", true, false) as Button
	if btn_reset_settings:
		btn_reset_settings.pressed.connect(_on_reset_settings_pressed)

func _on_crt_toggled(toggled_on: bool) -> void:
	if crt_overlay:
		crt_overlay.visible = toggled_on

func _on_reset_settings_pressed() -> void:
	_play_click_sound()
	if slider_bgm:
		slider_bgm.value = 80.0
	if slider_sfx:
		slider_sfx.value = 85.0
	if check_crt:
		check_crt.button_pressed = true
	if check_fullscreen:
		check_fullscreen.button_pressed = false

func _open_modal(modal: Control) -> void:
	_on_close_modals()
	if modal:
		modal.visible = true
		var close_btn = modal.find_child("BtnClose*", true, false) as Button
		if close_btn:
			close_btn.grab_focus()

func _on_close_modals() -> void:
	if modal_manual:
		modal_manual.visible = false
	if modal_settings:
		modal_settings.visible = false
	if modal_credits:
		modal_credits.visible = false

func _is_any_modal_open() -> bool:
	return (modal_manual and modal_manual.visible) or 	       (modal_settings and modal_settings.visible) or 	       (modal_credits and modal_credits.visible)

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

# ------------------------------------------------------------------------------
# Helper Utilities
# ------------------------------------------------------------------------------
func _update_clock() -> void:
	var total_secs: int = int(simulated_time_seconds)
	var hrs: int = int(float(total_secs) / 3600.0) % 24
	var mins: int = int(float(total_secs) / 60.0) % 60
	var secs: int = total_secs % 60
	if label_clock:
		label_clock.text = "CLOCK: %02d:%02d:%02d WIB" % [hrs, mins, secs]

func _toggle_fullscreen() -> void:
	var mode = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
