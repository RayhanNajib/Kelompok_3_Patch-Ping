extends SceneTree

var _fail := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		_fail += 1
		print("FAIL: ", message)

func _run() -> void:
	var scene: Node = load("res://src/scenes/gameplay/overworld_room/tech_office.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	var dialogue = scene.get_node("UI/DialogueBox")
	var done_count := [0]
	dialogue.dialogue_finished.connect(func(): done_count[0] += 1)
	dialogue.start_dialogue([{
		"speaker": "Regression",
		"text": "Pilih satu.",
		"choices": [{
			"text": "Tutup dialog",
			"callback": Callable(dialogue, "close_dialogue")
		}]
	}])
	await process_frame
	await process_frame

	_check(dialogue.choice_container.visible, "choice menu aktif")
	_check(dialogue.choice_container.get_child_count() == 1, "pilihan tampil satu kali")
	_check(dialogue.has_method("_unhandled_key_input"), "dialogue punya guard input menu")
	if dialogue.has_method("_unhandled_key_input"):
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		dialogue.call("_unhandled_key_input", escape)
		_check(root.is_input_handled(), "Escape dikonsumsi selama menu pilihan")

	# Callback dapat menutup dialog; handler pilihan tidak boleh meng-advance lagi.
	dialogue.call("_on_choice_clicked", Callable(dialogue, "close_dialogue"))
	_check(not dialogue.is_active and not dialogue.visible, "callback close tidak dibuka ulang")
	_check(done_count[0] == 1, "dialogue_finished hanya emit sekali")

	var panel = dialogue.get_node("Panel")
	_check(is_equal_approx(panel.size.x, 1040.0), "panel dialog lebar terkontrol")
	_check(panel.size.y <= 200.0, "panel dialog tidak terlalu tinggi")
	print("DONE fail=%d" % _fail)
	quit(1 if _fail else 0)
