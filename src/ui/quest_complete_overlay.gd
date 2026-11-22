extends CanvasLayer

signal overlay_closed

# QUEST COMPLETE OVERLAY - layar dramatis: vignette hijau + teks besar fade in/out.
# One-shot guard: hanya tampil satu kali per sesi kemenangan, tidak looping,
# dan pemain bisa klik/ESC kapan saja untuk langsung keluar.

const HOLD := 2.2
const FADE_IN := 0.45
const FADE_OUT := 0.6

static var _active: CanvasLayer = null

var _vignette: ColorRect
var _vig_tex: TextureRect
var _panel: Panel
var _title: Label
var _sub: Label
var _tickets: Label
var _hint: Label
var _is_finishing: bool = false

# Isi via show_for() sebelum node masuk tree.
var pending_stage: int = 1
var pending_title: String = ""

func _ready() -> void:
	layer = 200
	_build()
	_sub.text = "Tahap %d - %s" % [pending_stage, pending_title]
	_tickets.text = "+1 TIKET DITERIMA"
	_play()

func _unhandled_input(event: InputEvent) -> void:
	if _is_finishing:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		if get_viewport():
			get_viewport().set_input_as_handled()
		_finish()
	elif event is InputEventMouseButton and event.pressed:
		if get_viewport():
			get_viewport().set_input_as_handled()
		_finish()

func _build() -> void:
	var root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	_vignette = ColorRect.new()
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.color = Color(0.10, 0.85, 0.40, 0.0)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_vignette)

	var gm = Gradient.new()
	gm.set_color(0, Color(0.05, 0.35, 0.18, 0.0))
	gm.set_color(1, Color(0.05, 0.55, 0.28, 0.80))
	var gt = GradientTexture2D.new()
	gt.gradient = gm
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 1.0)
	gt.width = 256
	gt.height = 256
	_vig_tex = TextureRect.new()
	_vig_tex.texture = gt
	_vig_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vig_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vig_tex.stretch_mode = TextureRect.STRETCH_SCALE
	_vig_tex.modulate = Color(1, 1, 1, 0)
	_vig_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_vig_tex)

	_panel = Panel.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -480
	_panel.offset_top = -180
	_panel.offset_right = 480
	_panel.offset_bottom = 180
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.10, 0.06, 0.95)
	sb.border_color = Color(0.25, 0.95, 0.55, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_panel)

	var vb = VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 30
	vb.offset_top = 22
	vb.offset_right = -30
	vb.offset_bottom = -22
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	_panel.add_child(vb)

	_title = Label.new()
	_title.text = "QUEST SELESAI!"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 56)
	_title.add_theme_color_override("font_color", Color(0.45, 1.0, 0.62))
	_title.add_theme_constant_override("outline_size", 8)
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_title.pivot_offset = Vector2(480, 40)
	vb.add_child(_title)

	_sub = Label.new()
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub.add_theme_font_size_override("font_size", 28)
	_sub.add_theme_color_override("font_color", Color(0.92, 0.97, 1.0))
	_sub.add_theme_constant_override("outline_size", 3)
	_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	vb.add_child(_sub)

	_tickets = Label.new()
	_tickets.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tickets.add_theme_font_size_override("font_size", 32)
	_tickets.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
	_tickets.add_theme_constant_override("outline_size", 4)
	_tickets.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	vb.add_child(_tickets)

	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.text = "[ KLIK ATAU TEKAN ESC/SPACE UNTUK KEMBALI KE KAMAR KOS ]"
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_color", Color(0.55, 0.85, 0.70))
	_hint.add_theme_constant_override("outline_size", 2)
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	vb.add_child(_hint)

	# Tombol full-screen transparan untuk menangkap klik keluar
	var click_dismiss = Button.new()
	click_dismiss.set_anchors_preset(Control.PRESET_FULL_RECT)
	click_dismiss.flat = true
	click_dismiss.focus_mode = Control.FOCUS_NONE
	click_dismiss.mouse_filter = Control.MOUSE_FILTER_PASS
	click_dismiss.pressed.connect(_finish)
	root.add_child(click_dismiss)

	_panel.modulate.a = 0.0
	_title.scale = Vector2(0.6, 0.6)

func _play() -> void:
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(_panel, "modulate:a", 1.0, FADE_IN)
	tw.tween_property(_vignette, "color:a", 0.30, FADE_IN)
	tw.tween_property(_vig_tex, "modulate:a", 1.0, FADE_IN)

	var tw2 = create_tween()
	tw2.tween_property(_title, "scale", Vector2(1.0, 1.0), FADE_IN + 0.30)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var tw3 = create_tween()
	tw3.tween_interval(HOLD)
	tw3.tween_property(_panel, "modulate:a", 0.0, FADE_OUT)
	tw3.parallel().tween_property(_vignette, "color:a", 0.0, FADE_OUT)
	tw3.parallel().tween_property(_vig_tex, "modulate:a", 0.0, FADE_OUT)
	tw3.tween_callback(_finish)

func _finish() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	overlay_closed.emit()
	if _active == self:
		_active = null
	queue_free()

# Panggil dari scene mana pun. Aman bila host belum masuk tree, dan one-shot guard aktif.
static func show_for(host: Node, stage: int, title: String) -> CanvasLayer:
	if host == null or not host.is_inside_tree():
		return null
	if _active != null and is_instance_valid(_active):
		return _active
	var inst := CanvasLayer.new()
	inst.set_script(load("res://src/ui/quest_complete_overlay.gd"))
	inst.pending_stage = stage
	inst.pending_title = title
	var tree = host.get_tree()
	if tree and tree.root:
		tree.root.add_child(inst)
		_active = inst
	return inst
