extends CanvasLayer

signal outfit_changed(new_outfit: String)
signal modal_closed()

@onready var chip_uniform: PanelContainer = $Root/Panel/Margin/VBoxMain/HBox/ChipUniform
@onready var chip_pajamas: PanelContainer = $Root/Panel/Margin/VBoxMain/HBox/ChipPajamas
@onready var status_label: Label = $Root/Panel/Margin/VBoxMain/Status
@onready var btn_close: Button = $Root/Panel/Margin/VBoxMain/BtnClose

var _active_box: StyleBoxFlat
var _idle_box: StyleBoxFlat

func _ready() -> void:
	_active_box = _make_box(Color(0.24, 0.18, 0.08, 0.95), Color(1, 0.72, 0.2, 1))
	_idle_box = _make_box(Color(0.13, 0.145, 0.17, 0.9), Color(0.25, 0.28, 0.32, 1))

	if chip_uniform:
		chip_uniform.gui_input.connect(_on_chip_input.bind("technician"))
	if chip_pajamas:
		chip_pajamas.gui_input.connect(_on_chip_input.bind("pajamas"))
	if btn_close:
		btn_close.pressed.connect(_on_close_pressed)

	_refresh_active()

func _make_box(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_border_width_all(2)
	sb.border_color = border
	sb.set_corner_radius_all(8)
	return sb

func _on_chip_input(event: InputEvent, outfit_id: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if GameState and GameState.outfit == outfit_id:
			return
		outfit_changed.emit(outfit_id)
		_refresh_active()

func _refresh_active() -> void:
	var cur: String = GameState.outfit if GameState else "pajamas"
	_apply(chip_uniform, cur == "technician")
	_apply(chip_pajamas, cur == "pajamas")
	if status_label:
		status_label.text = "[ SEDANG DIPAKAI: %s ]" % ("SERAGAM TEKNISI" if cur == "technician" else "PIYAMA SANTAI")

func _apply(chip: Control, active: bool) -> void:
	if not chip:
		return
	chip.add_theme_stylebox_override("panel", _active_box if active else _idle_box)

func _on_close_pressed() -> void:
	modal_closed.emit()