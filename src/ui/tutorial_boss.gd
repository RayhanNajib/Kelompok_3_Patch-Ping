extends CanvasLayer

# TUTORIAL BOSS - pembuka hari 1: highlight teks objektif + penjelasan alur.
# Dipanggil sekali dari scene pertama (tech_office). Skip kalau sudah dilihat.

var _dim: ColorRect
var _spot: ColorRect
var _card: Panel
var _title: Label
var _body: RichTextLabel
var _hint: Label
var _step: int = 0

var steps: Array[Dictionary] = [
	{
		"title": "SELAMAT DATANG, TEKNISI BARU!",
		"body": "Kamu Rian, teknisi jaringan magang di [b]FilesXins Network Solutions[/b].\n\nHari ini hari pertamamu. Ada [b]5 quest[/b] menanti - masing-masing mewakili [b]1 tahap[/b] praktikum perakitan kabel LAN.\n\nAturan mainnya gampang: [b]1 hari = 1 quest = 1 tiket[/b].",
		"hint": "Klik untuk lanjut",
		"focus": ""
	},
	{
		"title": "SATU: BELI ALAT DI SHOP",
		"body": "Semua alatmu masih [b]TERKUNCI[/b]. Kamu dapat [b]1 TIKET[/b] modal awal.\n\nLangkah pertama: buka [b]SHOP[/b] dan beli [b]Tang Pengupas Kabel UTP[/b] (1 tiket).\n\nTanpa alat ini, quest Tahap 1 tidak bisa diambil.",
		"hint": "Klik untuk lanjut",
		"focus": "shop"
	},
	{
		"title": "DUA: AMBIL TIKET DI PAPAN QUEST",
		"body": "Setelah alat dibeli, buka [b]PAPAN TUGAS[/b].\n\nQuest [b]Tahap 1[/b] akan terbuka. Ambil tiketnya, lalu kerjakan praktikumnya di [b]MEJA KERJA[/b].\n\nQuest tahap 2-5 tetap terkunci sampai kamu membeli alat masing-masing tahap.",
		"hint": "Klik untuk lanjut",
		"focus": "board"
	},
	{
		"title": "TIGA: SELESAI = QUOTA HABIS",
		"body": "Satu quest selesai = [b]1 tiket masuk kantong[/b], tapi kuota harimu habis.\n\nUntuk membuka hari berikutnya, [b]pulang ke kosan dan tidur di kasur[/b].\n\nHari baru = 1 quest baru = 1 tiket baru.",
		"hint": "Klik untuk mulai bekerja",
		"focus": "bed"
	}
]

func _ready() -> void:
	layer = 220
	_build()
	_render()

func _build() -> void:
	var root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	_dim = ColorRect.new()
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(0, 0, 0, 0.62)
	root.add_child(_dim)

	# Highlight kotak kuning di area yang disorot
	_spot = ColorRect.new()
	_spot.color = Color(1.0, 0.85, 0.25, 0.18)
	_spot.visible = false
	_spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_spot)

	_card = Panel.new()
	_card.set_anchors_preset(Control.PRESET_CENTER)
	_card.offset_left = -520
	_card.offset_top = 130
	_card.offset_right = 520
	_card.offset_bottom = 470
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.10, 0.97)
	sb.border_color = Color(0.28, 0.72, 1.0, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(24)
	_card.add_theme_stylebox_override("panel", sb)
	root.add_child(_card)

	var vb = VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 26
	vb.offset_top = 22
	vb.offset_right = -26
	vb.offset_bottom = -22
	vb.add_theme_constant_override("separation", 14)
	_card.add_child(vb)

	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 38)
	_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_title.add_theme_constant_override("outline_size", 5)
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	vb.add_child(_title)

	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.fit_content = true
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.add_theme_font_size_override("normal_font_size", 24)
	_body.add_theme_font_size_override("bold_font_size", 26)
	vb.add_child(_body)

	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 24)
	_hint.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
	vb.add_child(_hint)

	# Klik di mana saja untuk lanjut
	var catcher = Button.new()
	catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	catcher.flat = true
	catcher.focus_mode = Control.FOCUS_NONE
	catcher.pressed.connect(_next)
	root.add_child(catcher)

func _render() -> void:
	var s = steps[_step]
	_title.text = s["title"]
	_body.text = String(s["body"])
	_hint.text = "[ %s ]  (%d/%d)" % [String(s["hint"]), _step + 1, steps.size()]
	_update_highlight(String(s.get("focus", "")))

	_card.modulate.a = 0.0
	var tw = create_tween()
	tw.tween_property(_card, "modulate:a", 1.0, 0.25)

func _update_highlight(target: String) -> void:
	_spot.visible = target != ""
	if not _spot.visible:
		return
	# Posisi kotak sorot kira-kira untuk tiap area di tech_office.
	var vp = get_viewport().get_visible_rect().size
	var r := Rect2()
	match target:
		"shop":
			r = Rect2(vp.x * 0.70, vp.y * 0.30, vp.x * 0.26, vp.y * 0.40)
		"board":
			r = Rect2(vp.x * 0.04, vp.y * 0.28, vp.x * 0.26, vp.y * 0.42)
		"bed":
			r = Rect2(vp.x * 0.34, vp.y * 0.24, vp.x * 0.32, vp.y * 0.36)
		_:
			r = Rect2(0, 0, 0, 0)
	_spot.position = r.position
	_spot.size = r.size
	var tw = create_tween().set_loops()
	tw.tween_property(_spot, "color:a", 0.42, 0.55)
	tw.tween_property(_spot, "color:a", 0.12, 0.55)

func _next() -> void:
	_step += 1
	if _step >= steps.size():
		_finish()
		return
	_render()

func _finish() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs and "tutorial_seen" in gs:
		gs.tutorial_seen = true
	if gs and gs.has_signal("objectives_changed"):
		gs.objectives_changed.emit()
	queue_free()

# Panggil sekali dari scene pertama.
static func show_once(host: Node) -> void:
	var gs = host.get_node_or_null("/root/GameState")
	if gs and bool(gs.tutorial_seen):
		return
	if host.get_tree().root.has_node("TutorialBoss"):
		return
	var inst := CanvasLayer.new()
	inst.name = "TutorialBoss"
	inst.set_script(load("res://src/ui/tutorial_boss.gd"))
	host.get_tree().root.add_child(inst)
