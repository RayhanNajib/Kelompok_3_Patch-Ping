extends SceneTree

func _init() -> void:
	print("==================================================")
	print("[ASSET AUDIT] MEMULAI VERIFIKASI ASET TERKURASI & TERMODIFIKASI")
	print("==================================================")
	
	# 1. Verifikasi Font Berdaya Baca Tinggi (WCAG AAA)
	var font_future = load("res://assets/fonts/Kenney Future.ttf")
	var font_mono = load("res://assets/fonts/ShareTechMono-Regular.ttf")
	if font_future and font_mono:
		print("[PASS 1/4] Font Kenney Future dan ShareTechMono berhasil dimuat sebagai resource font.")
	else:
		printerr("[FAIL] Gagal memuat resource font.")
		quit(1)
		return
		
	# 2. Verifikasi Audio SFX Taktis
	var sfx_list = [
		"res://assets/audio/sfx/sfx_button_click.wav",
		"res://assets/audio/sfx/sfx_button_hover.wav",
		"res://assets/audio/sfx/sfx_rj45_plug_click.wav",
		"res://assets/audio/sfx/sfx_crimp_action.wav",
		"res://assets/audio/sfx/sfx_ping_echo_reply.wav",
		"res://assets/audio/sfx/sfx_test_pass.wav",
		"res://assets/audio/sfx/sfx_test_fail.wav",
		"res://assets/audio/sfx/sfx_wire_cut_flush.wav",
		"res://assets/audio/sfx/sfx_wire_straighten.wav",
		"res://assets/audio/sfx/sfx_wire_strip.wav"
	]
	var sfx_loaded = 0
	for path in sfx_list:
		var stream = load(path)
		if stream is AudioStream:
			sfx_loaded += 1
	if sfx_loaded == sfx_list.size():
		print("[PASS 2/4] Seluruh 10/10 SFX taktis termodifikasi valid sebagai AudioStream.")
	else:
		printerr("[FAIL] Hanya %d/%d SFX yang berhasil dimuat." % [sfx_loaded, sfx_list.size()])
		quit(1)
		return
		
	# 3. Verifikasi Audio BGM
	var bgm_stream = load("res://assets/audio/bgm/bgm_lab_ambient.wav")
	if bgm_stream is AudioStream:
		print("[PASS 3/4] BGM Server Room Lab Ambient valid sebagai AudioStream.")
	else:
		printerr("[FAIL] BGM gagal dimuat.")
		quit(1)
		return
		
	# 4. Verifikasi Tekstur & Ikon UI Kontras Tinggi
	var ui_textures = [
		"res://assets/sprites/ui/btn_tactical_normal.png",
		"res://assets/sprites/ui/btn_tactical_hover.png",
		"res://assets/sprites/ui/btn_tactical_pressed.png",
		"res://assets/sprites/ui/panel_tactical_cyber.png",
		"res://assets/sprites/ui/icon_settings.png",
		"res://assets/sprites/ui/icon_home.png",
		"res://assets/sprites/ui/icon_trophy.png",
		"res://assets/sprites/ui/icon_plus.png"
	]
	var tex_loaded = 0
	for path in ui_textures:
		var tex = load(path)
		if tex is Texture2D:
			tex_loaded += 1
	if tex_loaded == ui_textures.size():
		print("[PASS 4/4] Seluruh 8/8 Tekstur UI dan Ikon Kontras Tinggi valid sebagai Texture2D.")
	else:
		printerr("[FAIL] Hanya %d/%d Tekstur UI yang valid." % [tex_loaded, ui_textures.size()])
		quit(1)
		return

	print("==================================================")
	print("[ASSET AUDIT] 4/4 PENGUJIAN ASET 100% SUKSES")
	print("==================================================")
	quit(0)
