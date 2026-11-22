extends Control
class_name QuestBoardModal

signal closed
signal quest_accepted(quest: Dictionary)

@onready var quest_list_container: VBoxContainer = get_node_or_null("Panel/Scroll/QuestList") if get_node_or_null("Panel/Scroll/QuestList") != null else get_node_or_null("Panel/Scroll/QuestListContainer")
@onready var scroll_container: ScrollContainer = $Panel/Scroll
@onready var close_btn: Button = $Panel/CloseBtn
@onready var title_label: Label = $Panel/Title

var font_main = preload("res://assets/fonts/ShareTechMono-Regular.ttf")
var tex_btn_normal = preload("res://assets/sprites/ui/btn_slate_normal.png")
var tex_btn_hover = preload("res://assets/sprites/ui/btn_slate_hover.png")
var tex_btn_pressed = preload("res://assets/sprites/ui/btn_slate_pressed.png")

func _get_audio() -> Node:
	var tree = Engine.get_main_loop() as SceneTree
	if tree and tree.root and tree.root.has_node("AudioManager"):
		return tree.root.get_node("AudioManager")
	return null

func _get_game_state() -> Node:
	var tree = Engine.get_main_loop() as SceneTree
	if tree and tree.root and tree.root.has_node("GameState"):
		return tree.root.get_node("GameState")
	return null

func _play_sfx(sfx_name: String) -> void:
	var am = _get_audio()
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)

func _ready() -> void:
	visible = false
	if close_btn:
		close_btn.text = "[ TUTUP PAPAN TUGAS (ESC) ]"
		if not close_btn.pressed.is_connected(_on_close_pressed):
			close_btn.pressed.connect(_on_close_pressed)
		_style_slate_button(close_btn, Color(0.95, 0.40, 0.40))
		close_btn.custom_minimum_size = Vector2(260, 42)
				
	if title_label and font_main:
		title_label.add_theme_font_override("font", font_main)
		title_label.add_theme_font_size_override("font_size", 17)
		title_label.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
		title_label.add_theme_constant_override("outline_size", 1)
		title_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		title_label.text = "PAPAN TUGAS TROUBLESHOOTING JARINGAN // NOC DIVISION"
		
	if scroll_container:
		scroll_container.offset_left = 32.0
		scroll_container.offset_top = 64.0
		scroll_container.offset_right = 848.0
		scroll_container.offset_bottom = 485.0

func _style_slate_button(btn: Button, hover_accent: Color = Color(1.0, 0.75, 0.20)) -> void:
	if not btn:
		return
	if tex_btn_normal and tex_btn_hover and tex_btn_pressed:
		var st_n = StyleBoxTexture.new()
		st_n.texture = tex_btn_normal
		st_n.texture_margin_left = 18.0
		st_n.texture_margin_top = 8.0
		st_n.texture_margin_right = 24.0
		st_n.texture_margin_bottom = 8.0
		btn.add_theme_stylebox_override("normal", st_n)

		var st_h = StyleBoxTexture.new()
		st_h.texture = tex_btn_hover
		st_h.texture_margin_left = 18.0
		st_h.texture_margin_top = 8.0
		st_h.texture_margin_right = 24.0
		st_h.texture_margin_bottom = 8.0
		btn.add_theme_stylebox_override("hover", st_h)

		var st_p = StyleBoxTexture.new()
		st_p.texture = tex_btn_pressed
		st_p.texture_margin_left = 18.0
		st_p.texture_margin_top = 8.0
		st_p.texture_margin_right = 24.0
		st_p.texture_margin_bottom = 8.0
		btn.add_theme_stylebox_override("pressed", st_p)
		btn.add_theme_stylebox_override("focus", st_h)

	if font_main:
		btn.add_theme_font_override("font", font_main)
		btn.add_theme_font_size_override("font_size", 13)

	btn.add_theme_color_override("font_color", Color(0.88, 0.91, 0.94))
	btn.add_theme_color_override("font_hover_color", hover_accent)
	btn.add_theme_color_override("font_pressed_color", Color(0.70, 0.75, 0.82))
	btn.add_theme_color_override("font_disabled_color", Color(0.38, 0.44, 0.52))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))

	if not btn.mouse_entered.is_connected(_on_btn_hover_sound):
		btn.mouse_entered.connect(_on_btn_hover_sound)

func _on_btn_hover_sound() -> void:
	_play_sfx("button_hover")

func open() -> void:
	visible = true
	_refresh_quests()
	if close_btn:
		close_btn.grab_focus()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_close_pressed()

func _on_close_pressed() -> void:
	_play_sfx("button_click")
	visible = false
	get_viewport().gui_release_focus()
	closed.emit()

func _format_rp(amount: int) -> String:
	return "%d TIKET" % amount

func _refresh_quests() -> void:
	if quest_list_container:
		quest_list_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for child in quest_list_container.get_children():
		child.queue_free()
		
	var gs = _get_game_state()
	if not gs:
		return
		
	var quests = gs.get_quest_board_list() if gs.has_method("get_quest_board_list") else gs.daily_quests
	var active_q = gs.active_quest
	
	for idx in range(quests.size()):
		var q = quests[idx]
		var card = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(520, 0)

		var is_completed = q.get("is_completed", false)
		var is_active = (active_q.get("id", "") == q.get("id", ""))
		
		var card_style = StyleBoxFlat.new()
		card_style.bg_color = Color(0.07, 0.09, 0.12, 0.98)
		card_style.border_width_left = 1
		card_style.border_width_right = 1
		card_style.border_width_bottom = 1
		card_style.border_width_top = 2
		
		if is_completed:
			card_style.border_color = Color(0.24, 0.28, 0.35, 1.0)
		elif is_active:
			card_style.border_color = Color(0.22, 0.74, 0.97, 1.0)
		else:
			card_style.border_color = Color(1.0, 0.75, 0.18, 1.0)
			
		card_style.corner_radius_top_left = 6
		card_style.corner_radius_top_right = 6
		card_style.corner_radius_bottom_right = 6
		card_style.corner_radius_bottom_left = 6
		card_style.content_margin_left = 16.0
		card_style.content_margin_top = 12.0
		card_style.content_margin_right = 16.0
		card_style.content_margin_bottom = 12.0
		card.add_theme_stylebox_override("panel", card_style)
		
		var vbox = VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 8)
		card.add_child(vbox)
		
		# Baris atas: ikon alat wajib + nomor tiket + judul + status.
		var head_row = HBoxContainer.new()
		head_row.add_theme_constant_override("separation", 12)
		vbox.add_child(head_row)

		var tool_icon = String(q.get("tool_icon", ""))
		if tool_icon != "" and ResourceLoader.exists(tool_icon):
			var icon_rect = TextureRect.new()
			icon_rect.texture = load(tool_icon)
			icon_rect.custom_minimum_size = Vector2(30, 30)
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			if not bool(q.get("tool_owned", false)):
				icon_rect.modulate = Color(0.42, 0.42, 0.48, 1.0)
			head_row.add_child(icon_rect)

		# Top header row: Ticket Number + Title + Status Pill
		var top_row = HBoxContainer.new()
		top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_row.add_theme_constant_override("separation", 10)
		head_row.add_child(top_row)
		
		var ticket_no = Label.new()
		ticket_no.text = "TIKET #" + str(idx + 1).pad_zeros(2) + " // "
		if font_main:
			ticket_no.add_theme_font_override("font", font_main)
			ticket_no.add_theme_font_size_override("font_size", 14)
		ticket_no.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
		ticket_no.add_theme_constant_override("outline_size", 1)
		ticket_no.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		top_row.add_child(ticket_no)
			
		var title_lbl = Label.new()
		title_lbl.text = q.get("title", "Tugas Jaringan")
		title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if font_main:
			title_lbl.add_theme_font_override("font", font_main)
			title_lbl.add_theme_font_size_override("font_size", 15)
		title_lbl.add_theme_color_override("font_color", Color(0.88, 0.91, 0.94))
		title_lbl.add_theme_constant_override("outline_size", 1)
		title_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		top_row.add_child(title_lbl)
			
		var status_pill = Label.new()
		if is_completed:
			status_pill.text = "[ SELESAI ]"
			status_pill.add_theme_color_override("font_color", Color(0.45, 0.52, 0.60))
		elif is_active:
			status_pill.text = "[ SEDANG DIKERJAKAN ]"
			status_pill.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
		else:
			status_pill.text = "[ TERSEDIA ]"
			status_pill.add_theme_color_override("font_color", Color(0.25, 0.85, 0.45))
		if font_main:
			status_pill.add_theme_font_override("font", font_main)
			status_pill.add_theme_font_size_override("font_size", 13)
		status_pill.add_theme_constant_override("outline_size", 1)
		status_pill.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		top_row.add_child(status_pill)
			
		# Metadata row: Client & Wiring Standard
		var meta_row = HBoxContainer.new()
		meta_row.add_theme_constant_override("separation", 18)
		vbox.add_child(meta_row)
			
		var client_lbl = Label.new()
		client_lbl.text = "Klien: " + q.get("client", "Umum")
		if font_main:
			client_lbl.add_theme_font_override("font", font_main)
			client_lbl.add_theme_font_size_override("font_size", 13)
		client_lbl.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
		client_lbl.add_theme_constant_override("outline_size", 1)
		client_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		meta_row.add_child(client_lbl)
			
		var std_lbl = Label.new()
		std_lbl.text = "Standar Target: " + q.get("standard_needed", "EIA/TIA-568B")
		if font_main:
			std_lbl.add_theme_font_override("font", font_main)
			std_lbl.add_theme_font_size_override("font_size", 13)
		std_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.18))
		std_lbl.add_theme_constant_override("outline_size", 1)
		std_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		meta_row.add_child(std_lbl)

		# Alat wajib: nama + status milik/belum.
		var tn := String(q.get("tool_name", ""))
		if tn != "":
			var tool_lbl = Label.new()
			var owned_now := bool(q.get("tool_owned", false))
			tool_lbl.text = ("[ALAT: %s [OK]]" % tn) if owned_now else ("[ALAT WAJIB: %s - BELI DI SHOP]" % tn)
			if font_main:
				tool_lbl.add_theme_font_override("font", font_main)
			tool_lbl.add_theme_font_size_override("font_size", 14)
			tool_lbl.add_theme_color_override("font_color",
				Color(0.45, 0.95, 0.60) if owned_now else Color(1.0, 0.66, 0.28))
			tool_lbl.add_theme_constant_override("outline_size", 1)
			tool_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
			meta_row.add_child(tool_lbl)
			
		# Description Box
		var desc_lbl = Label.new()
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		desc_lbl.text = q.get("desc", "")
		if font_main:
			desc_lbl.add_theme_font_override("font", font_main)
			desc_lbl.add_theme_font_size_override("font_size", 12)
		desc_lbl.add_theme_color_override("font_color", Color(0.70, 0.76, 0.84))
		vbox.add_child(desc_lbl)
			
		# Bottom Action Row: Reward + Action Button
		var bot_row = HBoxContainer.new()
		bot_row.add_theme_constant_override("separation", 16)
		vbox.add_child(bot_row)
			
		var rew_lbl = Label.new()
		rew_lbl.text = "Hadiah: " + _format_rp(q.get("ticket_reward", 1))
		rew_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if font_main:
			rew_lbl.add_theme_font_override("font", font_main)
			rew_lbl.add_theme_font_size_override("font_size", 14)
		rew_lbl.add_theme_color_override("font_color", Color(0.25, 0.85, 0.45))
		rew_lbl.add_theme_constant_override("outline_size", 1)
		rew_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		bot_row.add_child(rew_lbl)
			
		var act_btn = Button.new()
		act_btn.custom_minimum_size = Vector2(230, 40)
		_style_slate_button(act_btn, Color(1.0, 0.75, 0.20))
				
		if is_completed:
			act_btn.text = "[ PEKERJAAN SELESAI ]"
			act_btn.disabled = true
			act_btn.add_theme_color_override("font_color", Color(0.40, 0.46, 0.54))
		elif is_active:
			act_btn.text = "[ MENUJU MEJA KERJA >> ]"
			act_btn.disabled = false
			act_btn.add_theme_color_override("font_color", Color(0.22, 0.74, 0.97))
			var quest_copy = q
			act_btn.pressed.connect(func():
				_play_sfx("button_click")
				visible = false
				get_viewport().gui_release_focus()
				quest_accepted.emit(quest_copy)
			)
		elif not bool(q.get("is_available", true)):
			var reason := String(q.get("gate_reason", "Terkunci."))
			act_btn.text = "[ TERKUNCI ]"
			act_btn.disabled = true
			act_btn.add_theme_color_override("font_color", Color(0.60, 0.42, 0.42))
			var r_lbl = Label.new()
			r_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			r_lbl.text = reason
			r_lbl.add_theme_font_size_override("font_size", 13)
			r_lbl.add_theme_color_override("font_color", Color(0.95, 0.62, 0.35))
			bot_row.add_child(r_lbl)
		else:
			act_btn.text = "[ AMBIL TUGAS INI ]"
			act_btn.add_theme_color_override("font_color", Color(1.0, 0.82, 0.30))
			var quest_copy = q
			act_btn.pressed.connect(func(): 
				_play_sfx("button_click")
				_on_take_quest(quest_copy)
			)
		bot_row.add_child(act_btn)
		
		quest_list_container.add_child(card)

func _on_take_quest(q: Dictionary) -> void:
	var gs = _get_game_state()
	if gs and gs.has_method("accept_quest"):
		gs.accept_quest(q)
	_play_sfx("quest_accept")
	_refresh_quests()
	visible = false
	get_viewport().gui_release_focus()
	quest_accepted.emit(q)
