extends SceneTree

func _init() -> void:
	change_scene_to_file("res://scenes/WiringWorkbench.tscn")
	for i in range(15):
		await process_frame
	var vp = root.get_viewport()
	if vp:
		var img = vp.get_texture().get_image()
		if img:
			img.save_png("res://docs/screenshots/godot_runtime_workbench.png")
			print("[GodotCapture] Screenshot saved successfully!")
	quit(0)
