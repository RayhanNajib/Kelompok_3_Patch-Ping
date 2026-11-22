extends Control
class_name RPGDialogueBox

signal dialogue_finished

@onready var panel: Panel = find_child("Panel", true, false)
@onready var portrait: TextureRect = find_child("Portrait", true, false)
@onready var speaker_label: Label = find_child("SpeakerLabel", true, false)
@onready var text_label: RichTextLabel = find_child("TextLabel", true, false)
@onready var continue_label: Label = find_child("ContinueLabel", true, false)
@onready var choice_container: VBoxContainer = find_child("ChoiceContainer", true, false)

# Modern Chat UI Nodes
var avatar_frame: PanelContainer
var role_label: Label
var status_label: Label
var continue_badge: PanelContainer
var continue_badge_label: Label
var header_hbox: HBoxContainer
var speaker_badge: PanelContainer

var dialog_queue: Array = []
var current_entry: Dictionary = {}
var is_active: bool = false
var text_tween: Tween
var blink_tween: Tween

var font_header = preload("res://assets/fonts/Kenney Future.ttf")
var font_body = preload("res://assets/fonts/Silver.ttf")

func _am_ok() -> Node:
	return get_node_or_null("/root/AudioManager")

func _ready() -> void:
	visible = false
	_build_chat_layout()

func _build_chat_layout() -> void:
	# Fallback for speaker_label if named SpeakerName in older scene tree
	if speaker_label == null:
		speaker_label = find_child("SpeakerName", true, false) as Label

	# Resolve or wrap SpeakerBadge
	speaker_badge = find_child("SpeakerBadge", true, false) as PanelContainer
	if speaker_badge == null and speaker_label != null:
		var parent_node = speaker_label.get_parent()
		if parent_node is PanelContainer and parent_node.name == "SpeakerBadge":
			speaker_badge = parent_node
		elif panel != null:
			speaker_badge = PanelContainer.new()
			speaker_badge.name = "SpeakerBadge"
			if speaker_label.get_parent():
				speaker_label.get_parent().remove_child(speaker_label)
			speaker_badge.add_child(speaker_label)
			panel.add_child(speaker_badge)

	# Ensure panel is styled and sized as a modern floating chat card
	if panel:
		panel.anchors_preset = Control.PRESET_BOTTOM_WIDE
		panel.anchor_left = 0.5
		panel.anchor_right = 0.5
		panel.anchor_top = 1.0
		panel.anchor_bottom = 1.0
		panel.offset_left = -520.0
		panel.offset_right = 520.0
		panel.offset_top = -210.0
		panel.offset_bottom = -20.0
		panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN

		var panel_style = StyleBoxFlat.new()
		panel_style.bg_color = Color(0.09, 0.11, 0.15, 0.96)
		panel_style.border_color = Color(0.26, 0.31, 0.40, 1.0)
		panel_style.border_width_left = 1
		panel_style.border_width_top = 1
		panel_style.border_width_right = 1
		panel_style.border_width_bottom = 1
		panel_style.corner_radius_top_left = 12
		panel_style.corner_radius_top_right = 12
		panel_style.corner_radius_bottom_right = 12
		panel_style.corner_radius_bottom_left = 12
		panel_style.shadow_color = Color(0, 0, 0, 0.55)
		panel_style.shadow_size = 12
		panel_style.shadow_offset = Vector2(0, 4)
		panel_style.content_margin_left = 16
		panel_style.content_margin_right = 16
		panel_style.content_margin_top = 14
		panel_style.content_margin_bottom = 14
		panel.add_theme_stylebox_override("panel", panel_style)

		# Reposition Portrait as Avatar Card inside panel
		if portrait:
			var current_parent = portrait.get_parent()
			if not (current_parent is PanelContainer and current_parent.name == "AvatarCard"):
				avatar_frame = PanelContainer.new()
				avatar_frame.name = "AvatarCard"
				avatar_frame.custom_minimum_size = Vector2(116, 140)
				avatar_frame.position = Vector2(20, 20)
				avatar_frame.size = Vector2(116, 140)
				
				var av_style = StyleBoxFlat.new()
				av_style.bg_color = Color(0.05, 0.07, 0.10, 0.98)
				av_style.border_color = Color(1.0, 0.72, 0.15, 0.95)
				av_style.border_width_left = 1
				av_style.border_width_top = 1
				av_style.border_width_right = 1
				av_style.border_width_bottom = 1
				av_style.corner_radius_top_left = 8
				av_style.corner_radius_top_right = 8
				av_style.corner_radius_bottom_right = 8
				av_style.corner_radius_bottom_left = 8
				avatar_frame.add_theme_stylebox_override("panel", av_style)

				if portrait.get_parent():
					portrait.get_parent().remove_child(portrait)
				
				portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				portrait.custom_minimum_size = Vector2(104, 124)
				portrait.anchors_preset = Control.PRESET_FULL_RECT
				avatar_frame.add_child(portrait)
				panel.add_child(avatar_frame)
			else:
				avatar_frame = current_parent as PanelContainer
				avatar_frame.position = Vector2(20, 20)
				avatar_frame.size = Vector2(116, 140)

		# Setup SpeakerBadge initial position and style
		if speaker_badge:
			speaker_badge.layout_mode = 0
			speaker_badge.offset_left = 24.0
			speaker_badge.offset_top = -36.0
			speaker_badge.offset_bottom = -2.0
			speaker_badge.offset_right = 360.0
			speaker_badge.custom_minimum_size = Vector2(200, 34)

		if speaker_label:
			speaker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			speaker_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			speaker_label.autowrap_mode = TextServer.AUTOWRAP_OFF
			speaker_label.clip_text = false
			speaker_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			if font_header:
				speaker_label.add_theme_font_override("font", font_header)
				speaker_label.add_theme_font_size_override("font_size", 14)
			speaker_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35, 1.0))

		# Configure TextLabel for clean chat messaging (safe margins, no panel overflow)
		if text_label:
			text_label.position = Vector2(156, 20)
			text_label.size = Vector2(850, 138)
			if font_body:
				text_label.add_theme_font_override("normal_font", font_body)
				text_label.add_theme_font_override("bold_font", font_body)
				text_label.add_theme_font_size_override("normal_font_size", 22)
				text_label.add_theme_font_size_override("bold_font_size", 22)
				text_label.add_theme_constant_override("line_separation", 3)
			text_label.add_theme_color_override("default_color", Color(0.91, 0.94, 0.97, 1.0))
			text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text_label.scroll_active = false
			text_label.bbcode_enabled = true

		# Configure Continue Prompt Badge inside panel bottom-right
		if continue_label:
			continue_label.position = Vector2(810, 156)
			continue_label.size = Vector2(200, 22)
			continue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			continue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			continue_label.text = "[ E / SPASI ▾ ]"
			if font_header:
				continue_label.add_theme_font_override("font", font_header)
				continue_label.add_theme_font_size_override("font_size", 12)
			continue_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.4, 0.9))
			
			_start_continue_blink()

		# Configure ChoiceContainer: full-width strip sitting just above the chat card
		if choice_container:
			choice_container.anchor_left = 0.5
			choice_container.anchor_right = 0.5
			choice_container.anchor_top = 1.0
			choice_container.anchor_bottom = 1.0
			choice_container.offset_left = -560.0
			choice_container.offset_right = 560.0
			choice_container.offset_top = -320.0
			choice_container.offset_bottom = -190.0
			choice_container.grow_horizontal = Control.GROW_DIRECTION_BOTH
			choice_container.grow_vertical = Control.GROW_DIRECTION_BEGIN
			choice_container.add_theme_constant_override("separation", 6)

func _start_continue_blink() -> void:
	if not continue_label:
		return
	if blink_tween and blink_tween.is_valid():
		blink_tween.kill()
	blink_tween = create_tween().set_loops()
	blink_tween.tween_property(continue_label, "modulate:a", 0.4, 0.6).set_trans(Tween.TRANS_SINE)
	blink_tween.tween_property(continue_label, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)

func start_dialogue(entries: Array) -> void:
	dialog_queue = entries.duplicate()
	visible = true
	is_active = true
	_show_next_entry()

func _resolve_portrait_path(path: String) -> String:
	if path == "":
		return ""
	if ResourceLoader.exists(path):
		return path
	# Fallback: remove "_npc_" if present
	var alt_path = path.replace("_npc_", "_")
	if ResourceLoader.exists(alt_path):
		return alt_path
	return ""

func _show_next_entry() -> void:
	if choice_container:
		for child in choice_container.get_children():
			child.queue_free()
		choice_container.visible = false
	
	if dialog_queue.is_empty():
		visible = false
		is_active = false
		get_viewport().gui_release_focus()
		dialogue_finished.emit()
		return
		
	current_entry = dialog_queue.pop_front()
	
	var raw_speaker: String = current_entry.get("speaker", "INFO")
	var accent_color: Color = _get_speaker_accent(raw_speaker)
	
	if speaker_label:
		speaker_label.text = raw_speaker
		speaker_label.add_theme_color_override("font_color", accent_color)
		
		# Auto font size for clean badge readability
		var spk_font_size = 14
		if raw_speaker.length() > 28:
			spk_font_size = 13
		elif raw_speaker.length() <= 16:
			spk_font_size = 14
		if font_header:
			speaker_label.add_theme_font_override("font", font_header)
			speaker_label.add_theme_font_size_override("font_size", spk_font_size)
		
		# Measure text width to size the speaker badge dynamically
		var font_to_use = font_header if font_header else speaker_label.get_theme_font("font")
		var measured_width = 160.0
		if font_to_use:
			measured_width = font_to_use.get_string_size(raw_speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, spk_font_size).x
		var badge_width = clamp(measured_width + 42.0, 140.0, 720.0)
		
		if speaker_badge:
			speaker_badge.visible = (raw_speaker != "")
			speaker_badge.offset_left = 24.0
			speaker_badge.offset_top = -36.0
			speaker_badge.offset_bottom = -2.0
			speaker_badge.offset_right = 24.0 + badge_width
			speaker_badge.custom_minimum_size = Vector2(badge_width, 34.0)
			speaker_badge.size = Vector2(badge_width, 34.0)
			
			var badge_style = StyleBoxFlat.new()
			badge_style.bg_color = Color(0.10, 0.13, 0.18, 0.98)
			badge_style.border_color = accent_color
			badge_style.border_width_left = 1
			badge_style.border_width_top = 1
			badge_style.border_width_right = 1
			badge_style.border_width_bottom = 1
			badge_style.corner_radius_top_left = 6
			badge_style.corner_radius_top_right = 6
			badge_style.corner_radius_bottom_right = 6
			badge_style.corner_radius_bottom_left = 6
			badge_style.content_margin_left = 16.0
			badge_style.content_margin_right = 16.0
			badge_style.content_margin_top = 4.0
			badge_style.content_margin_bottom = 4.0
			badge_style.shadow_color = Color(0, 0, 0, 0.4)
			badge_style.shadow_size = 4
			speaker_badge.add_theme_stylebox_override("panel", badge_style)
		else:
			speaker_label.position.x = 156.0
		
	var full_text: String = current_entry.get("text", "")
	if text_label:
		var body_size = 22
		if full_text.length() > 220:
			body_size = 20
		text_label.add_theme_font_size_override("normal_font_size", body_size)
		text_label.add_theme_font_size_override("bold_font_size", body_size)
		text_label.text = full_text
		text_label.visible_ratio = 0.0
		if text_tween and text_tween.is_valid():
			text_tween.kill()
		text_tween = create_tween()
		var duration = clamp(full_text.length() * 0.012, 0.2, 1.2)
		text_tween.tween_property(text_label, "visible_ratio", 1.0, duration)
	
	var portrait_path = _resolve_portrait_path(current_entry.get("portrait", ""))
	if avatar_frame:
		if portrait_path != "":
			avatar_frame.visible = true
			if portrait:
				portrait.texture = load(portrait_path)
				portrait.visible = true
			# Update border color of avatar frame to match speaker
			var av_style = avatar_frame.get_theme_stylebox("panel") as StyleBoxFlat
			if av_style:
				av_style.border_color = accent_color
			# Layout with avatar (strict safe margins)
			if text_label:
				text_label.position = Vector2(156.0, 20.0)
				text_label.size = Vector2(850.0, 138.0)
		else:
			avatar_frame.visible = false
			if portrait:
				portrait.visible = false
			# Expand text when no avatar (strict safe margins)
			if text_label:
				text_label.position = Vector2(28.0, 20.0)
				text_label.size = Vector2(978.0, 138.0)
	elif portrait:
		if portrait_path != "":
			portrait.texture = load(portrait_path)
			portrait.visible = true
			if text_label:
				text_label.position = Vector2(156.0, 20.0)
				text_label.size = Vector2(850.0, 138.0)
		else:
			portrait.visible = false
			if text_label:
				text_label.position = Vector2(28.0, 20.0)
				text_label.size = Vector2(978.0, 138.0)
			portrait.visible = false
		
	var choices = current_entry.get("choices", [])
	if choices.size() > 0:
		if continue_label:
			continue_label.visible = false
		if choice_container:
			choice_container.visible = true
			var first_btn: Button = null
			
			for i in range(choices.size()):
				var c = choices[i]
				var btn = Button.new()
				btn.text = " [ %d ]  %s" % [i + 1, c.get("text", "Pilihan")]
				btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
				btn.custom_minimum_size = Vector2(520, 44)
				
				# Modern Chat Reply Pill Style
				var s_normal = StyleBoxFlat.new()
				s_normal.bg_color = Color(0.12, 0.14, 0.19, 0.95)
				s_normal.border_color = Color(0.28, 0.34, 0.44, 0.9)
				s_normal.set_border_width_all(1)
				s_normal.set_corner_radius_all(6)
				s_normal.content_margin_left = 18
				s_normal.content_margin_right = 18
				s_normal.content_margin_top = 10
				s_normal.content_margin_bottom = 10
				
				var s_hover = StyleBoxFlat.new()
				s_hover.bg_color = Color(0.18, 0.22, 0.30, 0.98)
				s_hover.border_color = Color(1.0, 0.75, 0.2, 0.95)
				s_hover.set_border_width_all(1)
				s_hover.set_corner_radius_all(6)
				s_hover.content_margin_left = 18
				s_hover.content_margin_right = 18
				s_hover.content_margin_top = 10
				s_hover.content_margin_bottom = 10

				btn.add_theme_stylebox_override("normal", s_normal)
				btn.add_theme_stylebox_override("hover", s_hover)
				btn.add_theme_stylebox_override("focus", s_hover)
				btn.add_theme_stylebox_override("pressed", s_normal)
				
				if font_header:
					btn.add_theme_font_override("font", font_header)
					btn.add_theme_font_size_override("font_size", 18)
				btn.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98, 1.0))
				btn.add_theme_color_override("font_hover_color", Color(1.0, 0.88, 0.35, 1.0))
				
				var cb = c.get("callback", null)
				btn.pressed.connect(func(): _on_choice_clicked(cb))
				btn.mouse_entered.connect(func():
					if _am_ok():
						_am_ok().play_sfx("button_hover")
				)
				choice_container.add_child(btn)
				if first_btn == null:
					first_btn = btn
			if first_btn:
				first_btn.call_deferred("grab_focus")
	else:
		if continue_label:
			continue_label.visible = true

func _get_speaker_accent(speaker_name: String) -> Color:
	var lower = speaker_name.to_lower()
	if "budi" in lower or "supervisor" in lower:
		return Color(1.0, 0.75, 0.2, 1.0) # Amber
	elif "rian" in lower or "teknisi" in lower:
		return Color(0.25, 0.72, 1.0, 1.0) # Sky Blue
	elif "maya" in lower or "toko" in lower or "logistik" in lower:
		return Color(0.2, 0.85, 0.55, 1.0) # Emerald
	elif "radio" in lower or "alarm" in lower:
		return Color(1.0, 0.45, 0.45, 1.0) # Coral
	return Color(0.85, 0.88, 0.93, 1.0) # Slate Silver

func _on_choice_clicked(callback) -> void:
	var _am = get_node_or_null("/root/AudioManager")
	if _am and _am.has_method("play_sfx"):
		_am.play_sfx("button_click")
	get_viewport().gui_release_focus()
	if callback != null:
		callback.call()
	if is_active:
		_show_next_entry()

func _unhandled_key_input(event: InputEvent) -> void:
	if not is_active or choice_container == null or not choice_container.visible:
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var handled := true
	var opts := choice_container.get_children()
	if key.keycode == KEY_ESCAPE:
		close_dialogue()
	elif key.keycode == KEY_UP or key.keycode == KEY_DOWN:
		_focus_step(-1 if key.keycode == KEY_UP else 1)
	elif key.keycode >= KEY_1 and key.keycode <= KEY_9:
		var idx := key.keycode - KEY_1
		if idx < opts.size() and opts[idx] is Button:
			(opts[idx] as Button).pressed.emit()
		else:
			handled = false
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()

func _focus_step(dir: int) -> void:
	var opts := choice_container.get_children()
	if opts.is_empty():
		return
	var cur := -1
	for i in opts.size():
		if opts[i] is Control and (opts[i] as Control).has_focus():
			cur = i
			break
	var nxt := 0 if dir > 0 else opts.size() - 1
	if cur >= 0:
		nxt = (cur + dir + opts.size()) % opts.size()
	if opts[nxt] is Control:
		(opts[nxt] as Control).grab_focus()

func _input(event: InputEvent) -> void:
	if not is_active:
		return
	if choice_container and choice_container.visible:
		return
		
	var is_advance = false
	if event.is_action_pressed("ui_accept"):
		is_advance = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.physical_keycode == KEY_E or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			is_advance = true
			
	if is_advance:
		get_viewport().set_input_as_handled()
		if text_label and text_label.visible_ratio < 0.95:
			if text_tween and text_tween.is_valid():
				text_tween.kill()
			text_label.visible_ratio = 1.0
			return
		_show_next_entry()

func close_dialogue() -> void:
	if not is_active:
		return
	dialog_queue.clear()
	visible = false
	is_active = false
	if get_viewport():
		get_viewport().gui_release_focus()
	dialogue_finished.emit()


func end_dialogue() -> void:
	close_dialogue()
