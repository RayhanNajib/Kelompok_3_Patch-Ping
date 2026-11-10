extends Panel
# Chip kawat Tahap 2: tekan = mulai seret (drag ditangani WiringWorkbench lewat _input).

var wire_key: String = ""
var wire_label: String = ""
signal press_started(key: String)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if wire_key != "":
			press_started.emit(wire_key)
			accept_event()
