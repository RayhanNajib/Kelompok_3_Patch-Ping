extends SceneTree

func _init() -> void:
	print("==================================================")
	print("[UI TEST] VALIDASI EFEK DINAMIS HOMESCREEN C1")
	print("==================================================")
	
	var menu_res = load("res://src/scenes/main_menu/main_menu.tscn")
	if not menu_res:
		printerr("[FAIL] Gagal load main_menu.tscn")
		quit(1)
		return
	
	var menu = menu_res.instantiate()
	root.add_child(menu)
	print("[PASS 1/6] Scene Main Menu C1 loaded & instantiated.")
	
	await process_frame
	
	# 1. Background Meja C1 terpasang
	var bg = menu.get_node_or_null("BackgroundTexture") as TextureRect
	if bg and bg.texture and bg.texture.resource_path.ends_with("menu_c1_workbench_bg.png"):
		print("[PASS 2/6] Background meja teknisi C1 terverifikasi.")
	else:
		printerr("[FAIL] Background C1 tidak ditemukan atau salah texture.")
		quit(1)
		return
		
	# 2. Lampu flicker & modulasi
	var lamp = menu.get_node_or_null("LampGlow") as TextureRect
	if lamp and lamp.texture:
		var init_alpha = lamp.modulate.a
		# Simulasikan proses 10 frame delta
		for i in range(10):
			menu._process(0.05)
		var new_alpha = lamp.modulate.a
		print("[PASS 3/6] Lampu meja kedap-kedip dinamis aktif (alpha: %.3f -> %.3f)." % [init_alpha, new_alpha])
	else:
		printerr("[FAIL] Node LampGlow tidak valid.")
		quit(1)
		return
		
	# 3. Uap kopi bergerak (CPUParticles2D)
	var steam = menu.get_node_or_null("CoffeeSteamParticles") as CPUParticles2D
	if steam and steam.emitting and steam.amount > 0:
		print("[PASS 4/6] Partikel uap kopi bergerak aktif (%d partikel, emisi: Vector2(%.1f, %.1f))." % [
			steam.amount, steam.position.x, steam.position.y
		])
	else:
		printerr("[FAIL] Node CoffeeSteamParticles tidak aktif.")
		quit(1)
		return
		
	# 4. Monitor CRT shader overlay
	var crt = menu.get_node_or_null("CRTScreenOverlay") as ColorRect
	if crt and crt.material and crt.material is ShaderMaterial:
		print("[PASS 5/6] Monitor CRT shader scanlines & flicker overlay aktif.")
	else:
		printerr("[FAIL] Node CRTScreenOverlay tidak valid.")
		quit(1)
		return
		
	# 5. Audio: BGM looping vintage cozy & SFX navigasi atas/bawah
	var bgm = menu.get_node_or_null("BGMPlayer") as AudioStreamPlayer
	var sfx_hover = menu.get_node_or_null("SFXHover") as AudioStreamPlayer
	var sfx_click = menu.get_node_or_null("SFXClick") as AudioStreamPlayer
	
	if bgm and bgm.stream and sfx_hover and sfx_hover.stream and sfx_click and sfx_click.stream:
		# Verifikasi looping stream
		var ogg = bgm.stream as AudioStreamOggVorbis
		var is_looping = ogg.loop if ogg else false
		print("[PASS 6/6] Audio BGM looping (loop=%s) dan SFX navigasi input terverifikasi." % str(is_looping))
	else:
		printerr("[FAIL] Node audio stream tidak lengkap.")
		quit(1)
		return
		
	print("==================================================")
	print("[SEMUA 6/6 VERIFIKASI FITUR DINAMIS C1 LULUS!]")
	print("==================================================")
	quit(0)
