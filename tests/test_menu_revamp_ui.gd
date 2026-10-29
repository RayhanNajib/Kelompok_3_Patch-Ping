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
	print("[PASS 1/5] Scene Main Menu instantiated.")
	
	# Tunggu frame agar _ready() terpanggil penuh
	await process_frame
	
	# Verifikasi 6 tombol navigasi
	var btn_start = menu.get_node_or_null("MenuContainer/ButtonStart")
	var btn_bench = menu.get_node_or_null("MenuContainer/ButtonWorkbench")
	var btn_manual = menu.get_node_or_null("MenuContainer/ButtonManual")
	var btn_settings = menu.get_node_or_null("MenuContainer/ButtonSettings")
	var btn_credits = menu.get_node_or_null("MenuContainer/ButtonCredits")
	var btn_quit = menu.get_node_or_null("MenuContainer/ButtonQuit")
	
	if btn_start and btn_bench and btn_manual and btn_settings and btn_credits and btn_quit:
		print("[PASS 2/5] 6 Tombol Navigasi terverifikasi.")
	else:
		printerr("[FAIL] Tombol navigasi tidak lengkap.")
		quit(1)
		return
		
	# Verifikasi Center Diagnostic Monitor Panels
	var wiring_screen = menu.get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenWiring")
	var topo_screen = menu.get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenTopology")
	var term_screen = menu.get_node_or_null("WorkspaceDeck/CenterMonitor/MonitorDisplay/ScreenTerminal")
	
	if wiring_screen and topo_screen and term_screen:
		print("[PASS 3/5] 3 Sub-layar Center Monitor terverifikasi.")
	else:
		printerr("[FAIL] Layar monitor center tidak lengkap.")
		quit(1)
		return
		
	# Verifikasi Tab Switching
	menu._switch_monitor_tab(1)
	if topo_screen.visible and not wiring_screen.visible:
		print("[PASS 4/5] Tab Switching ke Topologi berfungsi.")
	else:
		printerr("[FAIL] Tab switching gagal.")
		quit(1)
		return
		
	menu._switch_monitor_tab(2)
	if term_screen.visible and not topo_screen.visible:
		print("[PASS 5/5] Tab Switching ke Terminal Telemetri berfungsi.")
	else:
		printerr("[FAIL] Tab switching ke terminal gagal.")
		quit(1)
		return
		
	menu._switch_monitor_tab(0)
	print("==================================================")
	print("[REVAMP UI TEST] SEMUA 5/5 PENGUJIAN LULUS")
	print("==================================================")
	quit(0)
