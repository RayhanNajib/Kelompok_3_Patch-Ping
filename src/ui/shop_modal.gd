extends Control
class_name ShopModal

signal closed

@onready var panel: Panel = $Panel
@onready var item_container: VBoxContainer = $Panel/Scroll/ItemContainer
@onready var scroll_container: ScrollContainer = $Panel/Scroll
@onready var close_btn: Button = $Panel/CloseBtn
@onready var cash_label: Label = $Panel/CashLabel
@onready var title_label: Label = $Panel/Title

var font_silver = preload("res://assets/fonts/Silver.ttf")
var style_card = preload("res://assets/styles/style_card_panel.tres")
var style_btn_normal = preload("res://assets/styles/style_btn_normal.tres")
var style_btn_hover = preload("res://assets/styles/style_btn_hover.tres")
var style_btn_pressed = preload("res://assets/styles/style_btn_pressed.tres")
var style_btn_focus = preload("res://assets/styles/style_btn_focus.tres")

# Split-pane inspector UI elements
var inspector_panel: PanelContainer
var preview_tex: TextureRect
var inspector_name_lbl: Label
var inspector_category_lbl: Label
var inspector_specs_lbl: RichTextLabel
var inspector_buy_btn: Button
var selected_item_idx: int = 0

func _ready() -> void:
	visible = false
	_setup_base_styles()
	_setup_split_pane_layout()

func _setup_base_styles() -> void:
	if close_btn:
		close_btn.text = "[ KELUAR DARI TOKO (ESC) ]"
		close_btn.pressed.connect(_on_close_pressed)
		if style_btn_normal:
			close_btn.add_theme_stylebox_override("normal", style_btn_normal)
			close_btn.add_theme_stylebox_override("hover", style_btn_hover)
			close_btn.add_theme_stylebox_override("pressed", style_btn_pressed)
			close_btn.add_theme_stylebox_override("focus", style_btn_focus)
		if font_silver:
			close_btn.add_theme_font_override("font", font_silver)
			close_btn.add_theme_font_size_override("font_size", 22)
		close_btn.add_theme_color_override("font_color", Color(0.88, 0.91, 0.94))
			
	if title_label and font_silver:
		title_label.add_theme_font_override("font", font_silver)
		title_label.add_theme_font_size_override("font_size", 24)
		title_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.15))
		title_label.text = "TOKO LOGISTIK & PERALATAN TEKNISI NOC"
		
	if cash_label:
		if font_silver:
			cash_label.add_theme_font_override("font", font_silver)
			cash_label.add_theme_font_size_override("font_size", 20)
		cash_label.add_theme_color_override("font_color", Color(0.1, 0.75, 0.5))

func _setup_split_pane_layout() -> void:
	if not panel:
		return
		
	# Adjust left catalog scroll width
	if scroll_container:
		scroll_container.offset_left = 30.0
		scroll_container.offset_top = 68.0
		scroll_container.offset_right = 470.0
		scroll_container.offset_bottom = 490.0

	# Create Right-hand Inspector Panel Container
	if not inspector_panel:
		inspector_panel = PanelContainer.new()
		inspector_panel.name = "InspectorShowcase"
		panel.add_child(inspector_panel)
		
		inspector_panel.offset_left = 485.0
		inspector_panel.offset_top = 68.0
		inspector_panel.offset_right = 850.0
		inspector_panel.offset_bottom = 490.0
		
		var inspector_style = StyleBoxFlat.new()
		inspector_style.bg_color = Color(0.086, 0.098, 0.133, 0.96)
		inspector_style.border_width_left = 1
		inspector_style.border_width_top = 1
		inspector_style.border_width_right = 1
		inspector_style.border_width_bottom = 1
		inspector_style.border_color = Color(0.243, 0.275, 0.337, 1.0)
		inspector_style.corner_radius_top_left = 6
		inspector_style.corner_radius_top_right = 6
		inspector_style.corner_radius_bottom_right = 6
		inspector_style.corner_radius_bottom_left = 6
		inspector_style.content_margin_left = 16.0
		inspector_style.content_margin_top = 14.0
		inspector_style.content_margin_right = 16.0
		inspector_style.content_margin_bottom = 14.0
		inspector_panel.add_theme_stylebox_override("panel", inspector_style)
		
		var vbox = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 8)
		inspector_panel.add_child(vbox)
		
		var insp_title = Label.new()
		insp_title.text = "PREVIEW VISUAL ITEM:"
		if font_silver:
			insp_title.add_theme_font_override("font", font_silver)
			insp_title.add_theme_font_size_override("font_size", 18)
		insp_title.add_theme_color_override("font_color", Color(1.0, 0.72, 0.15))
		vbox.add_child(insp_title)
		
		# Picture Frame
		var frame = PanelContainer.new()
		var frame_style = StyleBoxFlat.new()
		frame_style.bg_color = Color(0.063, 0.071, 0.086, 1.0)
		frame_style.border_width_left = 1
		frame_style.border_width_top = 1
		frame_style.border_width_right = 1
		frame_style.border_width_bottom = 1
		frame_style.border_color = Color(0.243, 0.275, 0.337, 1.0)
		frame_style.corner_radius_top_left = 4
		frame_style.corner_radius_top_right = 4
		frame_style.corner_radius_bottom_right = 4
		frame_style.corner_radius_bottom_left = 4
		frame.add_theme_stylebox_override("panel", frame_style)
		frame.custom_minimum_size = Vector2(0, 160)
		vbox.add_child(frame)
		
		preview_tex = TextureRect.new()
		preview_tex.custom_minimum_size = Vector2(140, 140)
		preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview_tex.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		preview_tex.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		frame.add_child(preview_tex)
		
		# Metadata
		inspector_name_lbl = Label.new()
		if font_silver:
			inspector_name_lbl.add_theme_font_override("font", font_silver)
			inspector_name_lbl.add_theme_font_size_override("font_size", 22)
		inspector_name_lbl.add_theme_color_override("font_color", Color(0.88, 0.91, 0.94))
		vbox.add_child(inspector_name_lbl)
		
		inspector_category_lbl = Label.new()
		if font_silver:
			inspector_category_lbl.add_theme_font_override("font", font_silver)
			inspector_category_lbl.add_theme_font_size_override("font_size", 16)
		inspector_category_lbl.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
		vbox.add_child(inspector_category_lbl)
		
		inspector_specs_lbl = RichTextLabel.new()
		inspector_specs_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		inspector_specs_lbl.bbcode_enabled = true
		if font_silver:
			inspector_specs_lbl.add_theme_font_override("normal_font", font_silver)
			inspector_specs_lbl.add_theme_font_size_override("normal_font_size", 16)
		inspector_specs_lbl.add_theme_color_override("default_color", Color(0.72, 0.78, 0.86))
		vbox.add_child(inspector_specs_lbl)
		
		# Buy Button
		inspector_buy_btn = Button.new()
		inspector_buy_btn.custom_minimum_size = Vector2(0, 42)
		if style_btn_normal:
			inspector_buy_btn.add_theme_stylebox_override("normal", style_btn_normal)
			inspector_buy_btn.add_theme_stylebox_override("hover", style_btn_hover)
			inspector_buy_btn.add_theme_stylebox_override("pressed", style_btn_pressed)
			inspector_buy_btn.add_theme_stylebox_override("focus", style_btn_focus)
		if font_silver:
			inspector_buy_btn.add_theme_font_override("font", font_silver)
			inspector_buy_btn.add_theme_font_size_override("font_size", 22)
		inspector_buy_btn.add_theme_color_override("font_color", Color(1.0, 0.72, 0.15))
		vbox.add_child(inspector_buy_btn)

func open() -> void:
	visible = true
	_refresh_shop()
	if close_btn:
		close_btn.grab_focus()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_close_pressed()

func _on_close_pressed() -> void:
	visible = false
	get_viewport().gui_release_focus()
	closed.emit()

func _format_rp(amount: int) -> String:
	var s = str(amount)
	var res = ""
	var cnt = 0
	for i in range(s.length() - 1, -1, -1):
		res = s[i] + res
		cnt += 1
		if cnt % 3 == 0 and i > 0:
			res = "." + res
	return "Rp " + res

func _refresh_shop() -> void:
	if not is_instance_valid(GameState):
		return
	if cash_label:
		cash_label.text = "DOMPET: " + _format_rp(GameState.cash)
		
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
		
		var card = PanelContainer.new()
		var card_style = StyleBoxFlat.new()
		if is_selected:
			card_style.bg_color = Color(0.15, 0.18, 0.23, 0.98)
			card_style.border_color = Color(1.0, 0.72, 0.15, 1.0)
			card_style.border_width_left = 2
			card_style.border_width_top = 2
			card_style.border_width_right = 2
			card_style.border_width_bottom = 2
		else:
			card_style.bg_color = Color(0.118, 0.133, 0.165, 0.95)
			card_style.border_color = Color(0.184, 0.212, 0.267, 1.0)
			card_style.border_width_left = 1
			card_style.border_width_top = 1
			card_style.border_width_right = 1
			card_style.border_width_bottom = 1
			
		card_style.corner_radius_top_left = 6
		card_style.corner_radius_top_right = 6
		card_style.corner_radius_bottom_right = 6
		card_style.corner_radius_bottom_left = 6
		card_style.content_margin_left = 12.0
		card_style.content_margin_top = 8.0
		card_style.content_margin_right = 12.0
		card_style.content_margin_bottom = 8.0
		card.add_theme_stylebox_override("panel", card_style)
		
		var btn = Button.new()
		btn.flat = true
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var item_idx_copy = idx
		btn.pressed.connect(func(): _select_item(item_idx_copy))
		card.add_child(btn)
		
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)
		
		# Mini icon
		var icon_tex = TextureRect.new()
		icon_tex.custom_minimum_size = Vector2(36, 36)
		icon_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_path = item.get("icon", "")
		if ResourceLoader.exists(icon_path):
			icon_tex.texture = load(icon_path)
		row.add_child(icon_tex)
		
		var info_box = VBoxContainer.new()
		info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_box.add_theme_constant_override("separation", 2)
		
		var name_lbl = Label.new()
		name_lbl.text = item.get("name", "Item")
		if font_silver:
			name_lbl.add_theme_font_override("font", font_silver)
			name_lbl.add_theme_font_size_override("font_size", 20)
		name_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.15) if is_selected else Color(0.88, 0.91, 0.94))
		info_box.add_child(name_lbl)
		
		var sub_row = HBoxContainer.new()
		sub_row.add_theme_constant_override("separation", 10)
		
		var cat_lbl = Label.new()
		cat_lbl.text = item.get("category", "[KOMPONEN]")
		if font_silver:
			cat_lbl.add_theme_font_override("font", font_silver)
			cat_lbl.add_theme_font_size_override("font_size", 16)
		cat_lbl.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
		sub_row.add_child(cat_lbl)
		
		var price_lbl = Label.new()
		price_lbl.text = _format_rp(item.get("price", 0))
		if font_silver:
			price_lbl.add_theme_font_override("font", font_silver)
			price_lbl.add_theme_font_size_override("font_size", 16)
		price_lbl.add_theme_color_override("font_color", Color(0.1, 0.75, 0.5))
		sub_row.add_child(price_lbl)
		
		var current_stock = GameState.inventory.get(item.get("item_key", ""), 0)
		var stock_lbl = Label.new()
		if typeof(current_stock) == TYPE_BOOL:
			stock_lbl.text = "[DIMILIKI]" if current_stock else "[BELUM]"
		else:
			stock_lbl.text = "[Stok: " + str(current_stock) + "]"
		if font_silver:
			stock_lbl.add_theme_font_override("font", font_silver)
			stock_lbl.add_theme_font_size_override("font_size", 15)
		stock_lbl.add_theme_color_override("font_color", Color(0.58, 0.64, 0.72))
		sub_row.add_child(stock_lbl)
		
		info_box.add_child(sub_row)
		row.add_child(info_box)
		item_container.add_child(card)

	_update_inspector_display()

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
	
	# Preview Image
	var preview_path = item.get("preview_image", item.get("icon", ""))
	if ResourceLoader.exists(preview_path):
		preview_tex.texture = load(preview_path)
	else:
		preview_tex.texture = null
		
	inspector_name_lbl.text = item.get("name", "Item")
	inspector_category_lbl.text = item.get("category", "[KOMPONEN]") + " // " + _format_rp(item.get("price", 0))
	
	# Rich text specs
	var bb = "[color=#f8fafc][b]" + item.get("desc", "") + "[/b][/color]\n\n"
	var specs = item.get("specs", [])
	for sp in specs:
		if sp.begins_with("+"):
			bb += "[color=#10b981]" + sp + "[/color]\n"
		else:
			bb += "[color=#94a3b8]- " + sp + "[/color]\n"
	inspector_specs_lbl.text = bb
	
	var price: int = item.get("price", 0)
	var can_afford = (GameState.cash >= price)
	
	# If already owned tool
	var current_stock = GameState.inventory.get(item.get("item_key", ""), 0)
	if typeof(current_stock) == TYPE_BOOL and current_stock == true:
		inspector_buy_btn.text = "[ ALAT SUDAH DIMILIKI ]"
		inspector_buy_btn.disabled = true
	else:
		inspector_buy_btn.text = "[ BELI ITEM - " + _format_rp(price) + " ]"
		inspector_buy_btn.disabled = not can_afford
		
	# Disconnect prior connections to prevent duplicates
	if inspector_buy_btn.pressed.is_connected(_on_buy_selected_item):
		inspector_buy_btn.pressed.disconnect(_on_buy_selected_item)
	inspector_buy_btn.pressed.connect(_on_buy_selected_item)

func _on_buy_selected_item() -> void:
	var catalog = GameState.shop_catalog
	if catalog.is_empty() or selected_item_idx >= catalog.size():
		return
	var item = catalog[selected_item_idx]
	var item_id: String = item.get("id", "")
	if GameState.buy_item(item_id):
		if is_instance_valid(AudioManager):
			AudioManager.play_sfx("coin")
		_refresh_shop()
