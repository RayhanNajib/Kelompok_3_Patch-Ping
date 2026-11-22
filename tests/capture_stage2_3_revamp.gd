extends SceneTree
# Capture visual preview untuk Tahap 2 & Tahap 3 (Revamp Simulasi Praktikum TKJ)
var f := 0
var wb: Control
const OUT_DIR := "C:/Users/WA/.gemini/antigravity/brain/2e27d79c-1143-43a1-b0e9-f1864a4ffaa7/"

func _initialize() -> void:
	wb = Control.new()
	wb.set_script(load("res://scripts/WiringWorkbench.gd"))
	wb.size = Vector2(1920, 1080)
	root.add_child(wb)

func _process(_delta: float) -> bool:
	f += 1
	if f == 30:
		# 1. Tahap 2: Susun & Potong Rata
		wb.highest_unlocked_stage = 5
		wb._switch_step(2, true)
		wb._auto_wire_straight()
	elif f == 50:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage2_fixed.png")
		print("[SAVED] preview_wb_stage2_fixed.png")
		# 2. Pindah ke Tahap 3: Sub-langkah 1 (Ukur & Potong)
		wb._switch_step(3, true)
		wb._switch_step3_substep(1)
	elif f == 70:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub1_ukur.png")
		print("[SAVED] preview_wb_stage3_sub1_ukur.png")
		# 3. Sub-langkah 2 (Urut Pinout)
		wb._switch_step3_substep(2)
	elif f == 90:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub2_pinout.png")
		print("[SAVED] preview_wb_stage3_sub2_pinout.png")
		# 4. Sub-langkah 3 (Sisip ke RJ-45)
		wb._switch_step3_substep(3)
	elif f == 110:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub3_sisip.png")
		print("[SAVED] preview_wb_stage3_sub3_sisip.png")
		# 5. Sub-langkah 4: Posisi Awal (Rahang Terbuka di Atas)
		wb._switch_step3_substep(4)
		wb._apply_crimp_visuals(0.0)
	elif f == 125:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub4_crimp_open.png")
		print("[SAVED] preview_wb_stage3_sub4_crimp_open.png")
		# Sedang digencet dari atas ke bawah (65% stroke)
		wb._apply_crimp_visuals(65.0)
	elif f == 140:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub4_crimp_squeezing.png")
		print("[SAVED] preview_wb_stage3_sub4_crimp_squeezing.png")
		# 6. Crimp selesai kedua ujung (100% Ratchet Lock)
		wb._crimp_both_sides()
	elif f == 155:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_both_crimped.png")
		print("[SAVED] preview_wb_stage3_both_crimped.png")
		return true
	return false
