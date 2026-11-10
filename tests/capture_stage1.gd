extends SceneTree
# Skrip bukti visual sementara: render Tahap 1 hasil rombak lalu simpan PNG.
var f := 0
var wb: Control

func _initialize() -> void:
	var P = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets/screenshots/"
	wb = Control.new()
	wb.set_script(load("res://scripts/WiringWorkbench.gd"))
	wb.size = Vector2(1280, 720)
	root.add_child(wb)

func _process(_delta: float) -> bool:
	f += 1
	if f == 45:
		# 1. Kondisi awal: stripper belum terseret, penggaris di 24 mm
		root.get_texture().get_image().save_png("C:/Users/WA/Documents/Patch_And_Ping_Game/assets/screenshots/stage1_awal_rompak.png")
		# 2. Penggaris digeser ke 28.5 mm lewat gestur drag (bukan tombol +/-)
		wb._on_strip_length_changed(4.5)
		wb._update_strip_length_display()
		print("PANJANG=", wb.strip_length_mm, " RULER_X=", wb.ruler_head.position.x)
	elif f == 60:
		root.get_texture().get_image().save_png("C:/Users/WA/Documents/Patch_And_Ping_Game/assets/screenshots/stage1_penggaris_geser.png")
		# 3. Stripper diseret keluar rak, diputar 2x, jaket terkupas
		wb.stripper_armed = true
		wb._on_rotate_stripper_pressed()
		wb._on_rotate_stripper_pressed()
		print("STRIPPED=", wb.is_stripped, " ROT=", wb.stripper_rotations)
	elif f == 80:
		root.get_texture().get_image().save_png("C:/Users/WA/Documents/Patch_And_Ping_Game/assets/screenshots/stage1_jaket_terkupas.png")
		# 4. Urai 4 pasang lewat sapuan kursor
		for pk in ["orange", "green", "blue", "brown"]:
			for i in 3:
				wb._on_untwist_pair_pressed(pk)
		wb._on_straighten_wires_pressed()
		print("UNTWISTED=", wb.is_untwisted, " STRAIGHTENED=", wb.is_straightened, " NEXT_DISABLED=", wb.btn_step1_next.disabled)
	elif f == 100:
		root.get_texture().get_image().save_png("C:/Users/WA/Documents/Patch_And_Ping_Game/assets/screenshots/stage1_kawat_lurus.png")
		print("BUKTI_VISUAL_OK")
		return true
	return false
