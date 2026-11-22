extends SceneTree

var f := 0
var wb: Control
var shower_modal: CanvasLayer
const OUT_DIR := "C:/Users/WA/.gemini/antigravity/brain/2e27d79c-1143-43a1-b0e9-f1864a4ffaa7/"

func _initialize() -> void:
	wb = Control.new()
	wb.set_script(load("res://scripts/WiringWorkbench.gd"))
	wb.size = Vector2(1920, 1080)
	root.add_child(wb)

func _process(_delta: float) -> bool:
	f += 1
	if f == 20:
		# Pindah ke Tahap 3: Sub 1 (Ukur & Potong - Timing 1.2s)
		wb.highest_unlocked_stage = 5
		for i in range(8):
			wb.slots_a[i] = wb.T568B_PINOUT[i]
			wb.slots_b[i] = wb.T568B_PINOUT[i]
		wb._switch_step(3, true)
		wb._switch_step3_substep(1)
		wb._update_step3_blade_visual(13.2) # Sweet spot
	elif f == 35:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub1_timing.png")
		print("[SAVED] preview_wb_stage3_sub1_timing.png")
		# Sub 2: Penyelarasan Kawat (3px tolerance)
		wb._switch_step3_substep(2)
		wb.s3_wire_align_offset = 0.0 # Snap tepat
		wb._update_step2_align_visual()
	elif f == 50:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub2_align.png")
		print("[SAVED] preview_wb_stage3_sub2_align.png")
		# Sub 3: Sisip ke RJ-45 (Mouse Drag Mentok 100%)
		wb._switch_step3_substep(3)
		wb.s3_insert_wire_x = 150.0 # Mentok
		wb._update_step3_insert_visual()
	elif f == 65:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub3_drag_insert.png")
		print("[SAVED] preview_wb_stage3_sub3_drag_insert.png")
		# Sub 4: Crimp Ratchet Chamber
		wb._switch_step3_substep(4)
		wb._apply_crimp_visuals(75.0) # Sedang ngegencet ke bawah
	elif f == 80:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage3_sub4_crimp_compact.png")
		print("[SAVED] preview_wb_stage3_sub4_crimp_compact.png")
		# Crimp both sides & buka Tahap 4
		wb._crimp_both_sides()
		wb._switch_step(4, true)
	elif f == 100:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage4_elevated.png")
		print("[SAVED] preview_wb_stage4_elevated.png")
		# Pindah ke Tahap 5: Dual Laptop Interconnect
		wb._switch_step(5, true)
	elif f == 120:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_wb_stage5_elevated.png")
		print("[SAVED] preview_wb_stage5_elevated.png")
		# Uji modal kamar mandi (Shower Scrub Modal)
		wb.visible = false
		shower_modal = load("res://src/ui/shower_scrub_modal.tscn").instantiate()
		root.add_child(shower_modal)
	elif f == 140:
		root.get_texture().get_image().save_png(OUT_DIR + "preview_shower_modal_elevated.png")
		print("[SAVED] preview_shower_modal_elevated.png")
		return true
	return false
