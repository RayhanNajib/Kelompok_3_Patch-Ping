extends Node
# Capture preview GDD: splash, menu, kosan, office (jalankan TANPA --headless).

const OUT := "res://assets/screenshots/"

func _ready() -> void:
	await _cap("res://src/scenes/main_menu/splash_screen.tscn", "preview_gdd_splash", 45)
	await _cap("res://src/scenes/main_menu/main_menu.tscn", "preview_gdd_menu", 45)
	await _cap("res://src/scenes/gameplay/overworld_room/kosan_room.tscn", "preview_gdd_kosan", 50)
	await _cap("res://src/scenes/gameplay/overworld_room/tech_office.tscn", "preview_gdd_office", 50)
	get_tree().quit(0)

func _cap(path: String, name: String, frames: int) -> void:
	var res := load(path) as PackedScene
	if res == null:
		printerr("MISSING: ", path)
		return
	var inst := res.instantiate()
	add_child(inst)
	for i in range(frames):
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	if img and not img.is_empty():
		var out := ProjectSettings.globalize_path(OUT + name + ".png")
		img.save_png(out)
		print("SAVED ", name, " ", img.get_size())
	else:
		printerr("EMPTY IMG: ", name)
	inst.queue_free()
	await get_tree().process_frame
