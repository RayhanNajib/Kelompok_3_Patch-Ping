extends Control

# SHOP - kartu alat berikon besar + inspector. Font & tombol diperbesar.
# Alat wajib stage terkunci di kiri, alat stage berikutnya ditandai TERKUNCI.

signal closed()
signal tool_purchased(tool_key: String, tool_name: String, tool_stage: int)

@onready var panel: Panel = $Panel
@onready var close_btn: Button = $Panel/CloseBtn
@onready var title_label: Label = $Panel/Title
@onready var cash_label: Label = $Panel/CashLabel
@onready var scroll_container: ScrollContainer = $Panel/Scroll
@onready var item_container: VBoxContainer = $Panel/Scroll/ItemContainer
var inspector_panel: Panel = null

var font_silver: FontFile = null
var selected_item_idx: int = 0
var preview_tex: TextureRect
var insp_title: Label
var inspector_name_lbl: Label
var inspector_category_lbl: Label
var inspector_specs_lbl: RichTextLabel
var inspector_buy_btn: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_setup_base_styles()
	_setup_split_pane_layout()
	hide()

func _setup_base_styles() -> void:
	var f = load("res://assets/fonts/Silver.ttf")
	if f:
		font_silver = f

	if close_btn:
		close_btn.offset_left = -160.0
		close_btn.offset_right = 160.0
		close_btn.offset_top = -68.0
		close_btn.offset_bottom = -14.0
		close_btn.custom_minimum_size = Vector2(320, 56)
		if font_silver:
			close_btn.add_theme_font_override("font", font_silver)
		close_btn.add_theme_font_size_override("font_size", 34)

	if title_label:
		if font_silver:
			title_label.add_theme_font_override("font", font_silver)
		title_label.add_theme_font_size_override("font_size", 47)

	if cash_label:
		if font_silver:
			cash_label.add_theme_font_override("font", font_silver)
		cash_label.add_theme_font_size_override("font_size", 39)

func _setup_split_pane_layout() -> void:
	panel.offset_left = -520.0
	panel.offset_top = -340.0
	panel.offset_right = 520.0
	panel.offset_bottom = 340.0

	var f = _mk_font()

	# Kolom Kiri: Daftar kartu item
	scroll_container.offset_left = 28.0
	scroll_container.offset_top = 80.0
	scroll_container.offset_right = 540.0
	scroll_container.offset_bottom = 592.0

	# Kolom Kiri Bawah: Tombol Tutup Toko di bawah scroll list (tidak menabrak inspector)
	if close_btn:
		close_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
		close_btn.offset_left = 28.0
		close_btn.offset_right = 540.0
		close_btn.offset_top = 604.0
		close_btn.offset_bottom = 660.0
		close_btn.custom_minimum_size = Vector2(512, 56)
		if font_silver:
			close_btn.add_theme_font_override("font", font_silver)
		close_btn.add_theme_font_size_override("font_size", 34)
		close_btn.text = "TUTUP KATALOG (ESC)"

		var cb_normal = StyleBoxFlat.new()
		cb_normal.bg_color = Color(0.12, 0.15, 0.20, 0.98)
		cb_normal.border_color = Color(0.24, 0.32, 0.44, 1.0)
		cb_normal.set_border_width_all(2)
		cb_normal.set_corner_radius_all(6)

		var cb_hover = StyleBoxFlat.new()
		cb_hover.bg_color = Color(0.16, 0.22, 0.30, 1.0)
		cb_hover.border_color = Color(0.22, 0.74, 0.97, 1.0)
		cb_hover.set_border_width_all(2)
		cb_hover.set_corner_radius_all(6)

		var cb_pressed = StyleBoxFlat.new()
		cb_pressed.bg_color = Color(0.08, 0.10, 0.14, 1.0)
		cb_pressed.border_color = Color(0.18, 0.24, 0.32, 1.0)
		cb_pressed.set_border_width_all(2)
		cb_pressed.set_corner_radius_all(6)

		close_btn.add_theme_stylebox_override("normal", cb_normal)
		close_btn.add_theme_stylebox_override("hover", cb_hover)
		close_btn.add_theme_stylebox_override("focus", cb_hover)
		close_btn.add_theme_stylebox_override("pressed", cb_pressed)

		close_btn.add_theme_color_override("font_color", Color(0.88, 0.92, 0.96, 1.0))
		close_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.88, 0.35, 1.0))
		close_btn.add_theme_color_override("font_focus_color", Color(1.0, 0.88, 0.35, 1.0))
		close_btn.add_theme_color_override("font_pressed_color", Color(0.70, 0.74, 0.80, 1.0))

		close_btn.mouse_entered.connect(func():
			if is_instance_valid(AudioManager):
				AudioManager.play_sfx("button_hover")
		)

	# Kolom Kanan: Panel spesifikasi perangkat (tinggi 580, cukup untuk semua info + tombol beli)
	inspector_panel = Panel.new()
	inspector_panel.offset_left = 560.0
	inspector_panel.offset_top = 80.0
	inspector_panel.offset_right = 1012.0
	inspector_panel.offset_bottom = 660.0
	var ips = StyleBoxFlat.new()
	ips.bg_color = Color(0.07, 0.08, 0.11, 0.98)
	ips.border_color = Color(0.22, 0.74, 0.97, 0.85)
	ips.set_border_width_all(2)
	ips.set_corner_radius_all(8)
	inspector_panel.add_theme_stylebox_override("panel", ips)
	panel.add_child(inspector_panel)

	insp_title = Label.new()
	insp_title.text = "SPESIFIKASI PERANGKAT"
	insp_title.position = Vector2(18, 14)
	insp_title.size = Vector2(416, 28)
	if f:
		insp_title.add_theme_font_override("font", f)
	insp_title.add_theme_font_size_override("font_size", 29)
	insp_title.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
	inspector_panel.add_child(insp_title)

	var frame = Panel.new()
	frame.position = Vector2(18, 48)
	frame.custom_minimum_size = Vector2(416, 160)
	frame.size = Vector2(416, 160)
	var fs = StyleBoxFlat.new()
	fs.bg_color = Color(0.05, 0.06, 0.08, 1.0)
	fs.border_color = Color(0.16, 0.19, 0.24, 1.0)
	fs.set_border_width_all(1)
	frame.add_theme_stylebox_override("panel", fs)
	inspector_panel.add_child(frame)

	preview_tex = TextureRect.new()
	preview_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(preview_tex)

	inspector_name_lbl = Label.new()
	inspector_name_lbl.position = Vector2(18, 218)
	inspector_name_lbl.size = Vector2(416, 36)
	inspector_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if f:
		inspector_name_lbl.add_theme_font_override("font", f)
	inspector_name_lbl.add_theme_font_size_override("font_size", 34)
	inspector_name_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	inspector_panel.add_child(inspector_name_lbl)

	inspector_category_lbl = Label.new()
	inspector_category_lbl.position = Vector2(18, 258)
	inspector_category_lbl.size = Vector2(416, 26)
	if f:
		inspector_category_lbl.add_theme_font_override("font", f)
	inspector_category_lbl.add_theme_font_size_override("font_size", 26)
	inspector_category_lbl.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
	inspector_panel.add_child(inspector_category_lbl)

	inspector_specs_lbl = RichTextLabel.new()
	inspector_specs_lbl.position = Vector2(18, 288)
	inspector_specs_lbl.size = Vector2(416, 196)
	inspector_specs_lbl.bbcode_enabled = true
	inspector_specs_lbl.scroll_active = false
	inspector_specs_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if f:
		inspector_specs_lbl.add_theme_font_override("normal_font", f)
		inspector_specs_lbl.add_theme_font_override("bold_font", f)
	inspector_specs_lbl.add_theme_font_size_override("normal_font_size", 24)
	inspector_specs_lbl.add_theme_font_size_override("bold_font_size", 24)
	inspector_panel.add_child(inspector_specs_lbl)

	inspector_buy_btn = Button.new()
	inspector_buy_btn.focus_mode = Control.FOCUS_NONE
	inspector_buy_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	inspector_buy_btn.position = Vector2(18, 502)
	inspector_buy_btn.size = Vector2(416, 60)
	inspector_buy_btn.custom_minimum_size = Vector2(416, 60)
	if f:
		inspector_buy_btn.add_theme_font_override("font", f)
	inspector_buy_btn.add_theme_font_size_override("font_size", 34)
	var bs = StyleBoxFlat.new()
	bs.bg_color = Color(0.10, 0.42, 0.30, 1.0)
	bs.border_color = Color(0.20, 0.80, 0.55, 1.0)
	bs.set_border_width_all(2)
	bs.set_corner_radius_all(6)
	inspector_buy_btn.add_theme_stylebox_override("normal", bs)
	inspector_buy_btn.add_theme_stylebox_override("hover", bs)
	inspector_buy_btn.mouse_entered.connect(func():
		if not inspector_buy_btn.disabled and is_instance_valid(AudioManager):
			AudioManager.play_sfx("button_hover")
	)
	inspector_panel.add_child(inspector_buy_btn)

func _mk_font() -> FontFile:
	return font_silver

func open() -> void:
	visible = true
	if selected_item_idx < 0:
		selected_item_idx = 0
	_refresh_shop()
	if close_btn:
		close_btn.focus_mode = Control.FOCUS_NONE

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_close_pressed()

func _on_close_pressed() -> void:
	visible = false
	closed.emit()

func _format_rp(amount: int) -> String:
	if amount == 0:
		return "GRATIS"
	return "%d TIKET" % amount

# ---------------------------------------------------------------------------
func _refresh_shop() -> void:
	if not is_instance_valid(GameState):
		return
	if cash_label:
		cash_label.text = "TIKET: %d" % GameState.tickets

	for child in item_container.get_children():
		child.queue_free()

	var catalog = GameState.shop_catalog
	if catalog.is_empty():
		return
	if selected_item_idx >= catalog.size():
		selected_item_idx = 0

	for idx in range(catalog.size()):
		var item = catalog[idx]
		var is_selected = (idx == selected_item_idx)
		var owned := _is_owned(item)
		var tool_stage: int = int(GameState.TOOL_STAGE.get(String(item.get("tool_key", "")), 0))
		var locked: bool = tool_stage > 0 and tool_stage > GameState.unlocked_stage and not owned

		var card = Button.new()
		card.custom_minimum_size = Vector2(0, 96)
		card.focus_mode = Control.FOCUS_NONE
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		var i_copy = idx
		card.pressed.connect(func(): _select_item(i_copy))

		var cs = StyleBoxFlat.new()
		if owned:
			cs.bg_color = Color(0.08, 0.16, 0.12, 0.98)
			cs.border_color = Color(0.20, 0.75, 0.45, 1.0)
		elif locked:
			cs.bg_color = Color(0.09, 0.09, 0.11, 0.95)
			cs.border_color = Color(0.20, 0.20, 0.24, 1.0)
		elif is_selected:
			cs.bg_color = Color(0.15, 0.18, 0.23, 0.98)
			cs.border_color = Color(1.0, 0.72, 0.15, 1.0)
		else:
			cs.bg_color = Color(0.118, 0.133, 0.165, 0.95)
			cs.border_color = Color(0.184, 0.212, 0.267, 1.0)
		cs.set_border_width_all(2 if (is_selected or owned) else 1)
		cs.set_corner_radius_all(8)
		card.add_theme_stylebox_override("normal", cs)

		var cs_hover = cs.duplicate() as StyleBoxFlat
		if not is_selected and not owned:
			cs_hover.border_color = Color(0.35, 0.75, 1.0, 1.0)
			cs_hover.bg_color = Color(0.14, 0.16, 0.21, 0.98)
		card.add_theme_stylebox_override("hover", cs_hover)
		card.add_theme_stylebox_override("pressed", cs)
		card.mouse_entered.connect(func():
			if is_instance_valid(AudioManager):
				AudioManager.play_sfx("button_hover")
		)

		var row = HBoxContainer.new()
		row.set_anchors_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 12
		row.offset_top = 8
		row.offset_right = -12
		row.offset_bottom = -8
		row.add_theme_constant_override("separation", 16)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)

		# Ikon alat besar
		var icon_tex = TextureRect.new()
		icon_tex.custom_minimum_size = Vector2(76, 76)
		icon_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon_path = String(item.get("icon", ""))
		if ResourceLoader.exists(icon_path):
			icon_tex.texture = load(icon_path)
		if locked:
			icon_tex.modulate = Color(0.35, 0.35, 0.40, 1.0)
		row.add_child(icon_tex)

		var info_box = VBoxContainer.new()
		info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_box.add_theme_constant_override("separation", 4)
		info_box.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var name_lbl = Label.new()
		name_lbl.text = String(item.get("name", "Item"))
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if font_silver:
			name_lbl.add_theme_font_override("font", font_silver)
		name_lbl.add_theme_font_size_override("font_size", 34)
		var name_col = Color(1.0, 0.72, 0.15) if is_selected else Color(0.88, 0.91, 0.94)
		if owned:
			name_col = Color(0.45, 0.95, 0.60)
		if locked:
			name_col = Color(0.50, 0.50, 0.55)
		name_lbl.add_theme_color_override("font_color", name_col)
		info_box.add_child(name_lbl)

		var sub_row = HBoxContainer.new()
		sub_row.add_theme_constant_override("separation", 14)
		sub_row.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var cat_lbl = Label.new()
		cat_lbl.text = String(item.get("category", "[KOMPONEN]"))
		cat_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if font_silver:
			cat_lbl.add_theme_font_override("font", font_silver)
		cat_lbl.add_theme_font_size_override("font_size", 26)
		cat_lbl.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
		sub_row.add_child(cat_lbl)

		var price_lbl = Label.new()
		price_lbl.text = _format_rp(int(item.get("price", 0)))
		price_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if font_silver:
			price_lbl.add_theme_font_override("font", font_silver)
		price_lbl.add_theme_font_size_override("font_size", 26)
		price_lbl.add_theme_color_override("font_color", Color(0.1, 0.85, 0.55))
		sub_row.add_child(price_lbl)

		var stock_lbl = Label.new()
		stock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if owned:
			stock_lbl.text = "[SUDAH DIMILIKI]"
			stock_lbl.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55))
		elif locked:
			stock_lbl.text = "[TERKUNCI - TAHAP %d]" % tool_stage
			stock_lbl.add_theme_color_override("font_color", Color(0.85, 0.55, 0.30))
		else:
			stock_lbl.text = "[BELUM DIBELI]"
			stock_lbl.add_theme_color_override("font_color", Color(0.95, 0.80, 0.35))
		if font_silver:
			stock_lbl.add_theme_font_override("font", font_silver)
		stock_lbl.add_theme_font_size_override("font_size", 26)
		sub_row.add_child(stock_lbl)

		info_box.add_child(sub_row)
		row.add_child(info_box)
		item_container.add_child(card)

	_update_inspector_display()

func _is_owned(item: Dictionary) -> bool:
	var tk := String(item.get("tool_key", ""))
	if tk != "":
		return GameState.is_tool_owned(tk)
	var ik := String(item.get("item_key", ""))
	var v = GameState.inventory.get(ik, 0)
	if typeof(v) == TYPE_BOOL:
		return bool(v)
	return false

func _select_item(idx: int) -> void:
	selected_item_idx = idx
	if AudioManager:
		AudioManager.play_sfx("button_hover")
	_refresh_shop()

func _update_inspector_display() -> void:
	var catalog = GameState.shop_catalog
	if catalog.is_empty() or selected_item_idx >= catalog.size():
		return
	var item = catalog[selected_item_idx]

	var preview_path = String(item.get("preview_image", item.get("icon", "")))
	if ResourceLoader.exists(preview_path):
		preview_tex.texture = load(preview_path)
	else:
		preview_tex.texture = null

	inspector_name_lbl.text = String(item.get("name", "Item"))
	inspector_category_lbl.text = String(item.get("category", "[KOMPONEN]")) + " // " + _format_rp(int(item.get("price", 0)))

	var bb = "[color=#f8fafc][b]" + String(item.get("desc", "")) + "[/b][/color]\n\n"
	for sp in item.get("specs", []):
		var s := String(sp)
		if s.begins_with("+"):
			bb += "[color=#10b981]" + s + "[/color]\n"
		else:
			bb += "[color=#94a3b8]- " + s + "[/color]\n"
	inspector_specs_lbl.text = bb

	var price: int = int(item.get("price", 0))
	var can_afford = GameState.tickets >= price
	var owned := _is_owned(item)
	var tool_stage: int = int(GameState.TOOL_STAGE.get(String(item.get("tool_key", "")), 0))
	var locked: bool = tool_stage > 0 and tool_stage > GameState.unlocked_stage and not owned

	var buy_style = StyleBoxFlat.new()
	buy_style.set_corner_radius_all(6)
	buy_style.set_border_width_all(2)

	var buy_hover = StyleBoxFlat.new()
	buy_hover.set_corner_radius_all(6)
	buy_hover.set_border_width_all(2)

	var buy_disabled = StyleBoxFlat.new()
	buy_disabled.set_corner_radius_all(6)
	buy_disabled.set_border_width_all(2)

	if owned:
		inspector_buy_btn.text = "[ SUDAH DIMILIKI ]"
		inspector_buy_btn.disabled = true
		buy_disabled.bg_color = Color(0.08, 0.16, 0.12, 0.95)
		buy_disabled.border_color = Color(0.20, 0.65, 0.35, 0.8)
		inspector_buy_btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.85, 0.55, 1.0))
		inspector_buy_btn.add_theme_stylebox_override("disabled", buy_disabled)
	elif locked:
		inspector_buy_btn.text = "[ TERKUNCI - BUKA TAHAP %d ]" % tool_stage
		inspector_buy_btn.disabled = true
		buy_disabled.bg_color = Color(0.09, 0.09, 0.12, 0.95)
		buy_disabled.border_color = Color(0.25, 0.25, 0.30, 0.8)
		inspector_buy_btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.55, 0.60, 1.0))
		inspector_buy_btn.add_theme_stylebox_override("disabled", buy_disabled)
	elif not can_afford:
		inspector_buy_btn.text = "[ TIKET KURANG - BUTUH %s ]" % _format_rp(price)
		inspector_buy_btn.disabled = true
		buy_disabled.bg_color = Color(0.18, 0.10, 0.10, 0.95)
		buy_disabled.border_color = Color(0.55, 0.22, 0.22, 0.8)
		inspector_buy_btn.add_theme_color_override("font_disabled_color", Color(0.95, 0.55, 0.55, 1.0))
		inspector_buy_btn.add_theme_stylebox_override("disabled", buy_disabled)
	else:
		if price == 0:
			inspector_buy_btn.text = "[ AMBIL STOK (GRATIS) ]"
		else:
			inspector_buy_btn.text = "[ BELI %s ]" % _format_rp(price)
		inspector_buy_btn.disabled = false
		buy_style.bg_color = Color(0.10, 0.45, 0.30, 1.0)
		buy_style.border_color = Color(0.20, 0.85, 0.55, 1.0)
		buy_hover.bg_color = Color(0.14, 0.55, 0.38, 1.0)
		buy_hover.border_color = Color(0.35, 1.0, 0.65, 1.0)
		inspector_buy_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		inspector_buy_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.6, 1.0))
		inspector_buy_btn.add_theme_stylebox_override("normal", buy_style)
		inspector_buy_btn.add_theme_stylebox_override("hover", buy_hover)
		inspector_buy_btn.add_theme_stylebox_override("focus", buy_hover)
		inspector_buy_btn.add_theme_stylebox_override("pressed", buy_style)

	if inspector_buy_btn.pressed.is_connected(_on_buy_selected_item):
		inspector_buy_btn.pressed.disconnect(_on_buy_selected_item)
	inspector_buy_btn.pressed.connect(_on_buy_selected_item)

func _on_buy_selected_item() -> void:
	var catalog = GameState.shop_catalog
	if catalog.is_empty() or selected_item_idx < 0 or selected_item_idx >= catalog.size():
		return
	var item = catalog[selected_item_idx]
	var item_id = String(item.get("id", ""))
	if item_id.is_empty():
		return
	var tk := String(item.get("tool_key", ""))
	var tname := String(item.get("name", ""))
	var tstage := int(GameState.TOOL_STAGE.get(tk, 0))
	if GameState.buy_item(item_id):
		if is_instance_valid(AudioManager):
			AudioManager.play_sfx("coin")
		if tk != "":
			tool_purchased.emit(tk, tname, tstage)
		_refresh_shop()
		return
	_refresh_shop()
