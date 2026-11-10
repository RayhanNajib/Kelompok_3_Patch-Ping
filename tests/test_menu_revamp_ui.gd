extends SceneTree

func _init() -> void:
	print("==================================================")
	print("[UI TEST] MEMULAI VALIDASI REVAMP MENU UTAMA")
	print("==================================================")
	
	var menu_res = load("res://src/scenes/main_menu/main_menu.tscn")
	if not menu_res:
		printerr("[FAIL] Gagal memuat scene main_menu.tscn")
		quit(1)
		return
	
	var menu = menu_res.instantiate()
	root.add_child(menu)
	print("[PASS 1/7] Scene Main Menu instantiated.")
	
	# Tunggu frame agar _ready() terpanggil penuh
	await process_frame
	
	# Verifikasi 4 tombol navigasi sasis konsol
	var btn_start = menu.get_node_or_null("MenuContainer/ButtonStart")
	var btn_settings = menu.get_node_or_null("MenuContainer/ButtonSettings")
	var btn_credits = menu.get_node_or_null("MenuContainer/ButtonCredits")
	var btn_quit = menu.get_node_or_null("MenuContainer/ButtonQuit")
	
	if btn_start and btn_settings and btn_credits and btn_quit:
		print("[PASS 2/7] 4 Tombol Navigasi Sasis Konsol terverifikasi.")
	else:
		printerr("[FAIL] 4 Tombol navigasi tidak lengkap.")
		quit(1)
		return

	# Verifikasi siklus navigasi fokus vertikal (cyclic 1x4)
	if btn_start.focus_neighbor_top == btn_quit.get_path() and btn_quit.focus_neighbor_bottom == btn_start.get_path():
		print("[PASS 3/7] Siklus navigasi fokus vertikal (cyclic 1x4) terverifikasi.")
	else:
		printerr("[FAIL] Siklus navigasi fokus vertikal tidak sesuai.")
		quit(1)
		return
		
	# Verifikasi Center Diagnostic Monitor Panels
	var wiring_screen = menu.get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenWiring")
	var topo_screen = menu.get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenTopology")
	var term_screen = menu.get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenTerminal")
	
	if wiring_screen and topo_screen and term_screen:
		print("[PASS 4/7] 3 Sub-layar Center Monitor terverifikasi.")
	else:
		printerr("[FAIL] Layar monitor center tidak lengkap.")
		quit(1)
		return
		
	# Verifikasi Tab Switching
	menu._switch_monitor_tab(1)
	if topo_screen.visible and not wiring_screen.visible:
		print("[PASS 5/7] Tab Switching ke Topologi berfungsi.")
	else:
		printerr("[FAIL] Tab switching gagal.")
		quit(1)
		return
		
	# Verifikasi ModalSettings (Sasis Slate Bezel & Fader Slider)
	menu._on_btn_settings_pressed()
	var modal_set = menu.get_node_or_null("ModalSettings")
	var slider_bgm = menu.get_node_or_null("ModalSettings/SettingsPanel/Margin/VBox/BgmContainer/SliderBGM")
	var slider_sfx = menu.get_node_or_null("ModalSettings/SettingsPanel/Margin/VBox/SfxContainer/SliderSFX")
	if modal_set and modal_set.visible and slider_bgm and slider_sfx:
		print("[PASS 6/7] Dialog ModalSettings sasis industrial slate bezel & fader slider terverifikasi.")
	else:
		printerr("[FAIL] ModalSettings tidak valid atau tidak terbuka.")
		quit(1)
		return
	menu._on_close_modals()

	# Verifikasi ModalCredits (Dossier Arsip Personil & Foto Analog)
	menu._on_btn_credits_pressed()
	var modal_cred = menu.get_node_or_null("ModalCredits")
	var photo_rect = menu.get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/LeftCol/PhotoFrame/TextureRectPhoto")
	var tech_name = menu.get_node_or_null("ModalCredits/CreditsPanel/Margin/VBox/HBoxContent/RightBay/Margin/HBoxCard/RightCol/LabelTechName")
	if modal_cred and modal_cred.visible and photo_rect and photo_rect.texture and tech_name and tech_name.text.contains("Rayhan"):
		# Test personil tab switching
		menu._select_tech(1)
		if tech_name.text.contains("Luigy") and photo_rect.texture.resource_path.contains("luigy"):
			print("[PASS 7/7] Dialog ModalCredits dossier kartu teknisi & foto analog OROS terverifikasi.")
		else:
			printerr("[FAIL] Tab switching personil credits gagal.")
			quit(1)
			return
	else:
		printerr("[FAIL] ModalCredits tidak valid atau tidak terbuka.")
		quit(1)
		return
	menu._on_close_modals()
		
	print("==================================================")
	print("[REVAMP UI TEST] SEMUA 7/7 PENGUJIAN LULUS")
	print("==================================================")
	quit(0)
