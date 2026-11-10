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

func _ready() -> void:
	visible = false
	_build_chat_layout()

func _build_chat_layout() -> void:
	# Fallback for speaker_label if named SpeakerName in older scene tree
	if speaker_label == null:
		speaker_label = find_child("SpeakerName", true, false) as Label

	# Ensure panel is styled and sized as a modern floating chat card
	if panel:
		panel.anchors_preset = Control.PRESET_BOTTOM_WIDE
		panel.anchor_left = 0.5
		panel.anchor_right = 0.5
		panel.anchor_top = 1.0
		panel.anchor_bottom = 1.0
		panel.offset_left = -460.0
		panel.offset_right = 460.0
		panel.offset_top = -215.0
		panel.offset_bottom = -35.0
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
		panel_style.content_margin_left = 14
		panel_style.content_margin_right = 14
		panel_style.content_margin_top = 12
		panel_style.content_margin_bottom = 12
		panel.add_theme_stylebox_override("panel", panel_style)

		# Reposition Portrait as Avatar Card inside panel
		if portrait:
			# If portrait parent is not an avatar frame, wrap it
			var current_parent = portrait.get_parent()
			if not (current_parent is PanelContainer and current_parent.name == "AvatarCard"):
				avatar_frame = PanelContainer.new()
				avatar_frame.name = "AvatarCard"
				avatar_frame.custom_minimum_size = Vector2(120, 130)
				avatar_frame.position = Vector2(14, 14)
				avatar_frame.size = Vector2(120, 130)
				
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
				portrait.custom_minimum_size = Vector2(110, 120)
				portrait.anchors_preset = Control.PRESET_FULL_RECT
				avatar_frame.add_child(portrait)
				panel.add_child(avatar_frame)
			else:
				avatar_frame = current_parent as PanelContainer

		# Build Speaker Header with pill and metadata
		if speaker_label:
			speaker_label.position = Vector2(150, 14)
			speaker_label.size = Vector2(300, 24)
			if font_header:
				speaker_label.add_theme_font_override("font", font_header)
				speaker_label.add_theme_font_size_override("font_size", 13)
			speaker_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35, 1.0))

		# Configure TextLabel for clean chat messaging
		if text_label:
			text_label.position = Vector2(150, 42)
			text_label.size = Vector2(740, 100)
			if font_body:
				text_label.add_theme_font_override("normal_font", font_body)
				text_label.add_theme_font_override("bold_font", font_body)
				text_label.add_theme_font_size_override("normal_font_size", 24)
				text_label.add_theme_font_size_override("bold_font_size", 24)
			text_label.add_theme_constant_override("line_separation", 4)
			text_label.add_theme_color_override("default_color", Color(0.91, 0.94, 0.97, 1.0))
			text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text_label.scroll_active = false
			text_label.bbcode_enabled = true

		# Configure Continue Prompt Badge
		if continue_label:
			continue_label.position = Vector2(740, 145)
			continue_label.size = Vector2(150, 20)
			continue_label.text = "[ E / SPASI v ]"
			if font_header:
				continue_label.add_theme_font_override("font", font_header)
				continue_label.add_theme_font_size_override("font_size", 11)
			continue_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.4, 0.9))
			
			_start_continue_blink()

		# Configure ChoiceContainer position right above chat box
		if choice_container:
			choice_container.anchors_preset = Control.PRESET_BOTTOM_RIGHT
			choice_container.anchor_left = 1.0
			choice_container.anchor_right = 1.0
			choice_container.anchor_top = 0.0
			choice_container.anchor_bottom = 0.0
			choice_container.offset_left = -480.0
			choice_container.offset_right = 0.0
			choice_container.offset_top = -140.0
			choice_container.offset_bottom = -10.0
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
		
	var full_text: String = current_entry.get("text", "")
	if text_label:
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
			# Layout with avatar
			if speaker_label:
				speaker_label.position.x = 150.0
			if text_label:
				text_label.position.x = 150.0
				text_label.size.x = 740.0
		else:
			avatar_frame.visible = false
			if portrait:
				portrait.visible = false
			# Expand text when no avatar
			if speaker_label:
				speaker_label.position.x = 24.0
			if text_label:
				text_label.position.x = 24.0
				text_label.size.x = 860.0
	elif portrait:
		if portrait_path != "":
			portrait.texture = load(portrait_path)
			portrait.visible = true
		else:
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
				btn.custom_minimum_size = Vector2(460, 42)
				
				# Modern Chat Reply Pill Style
				var s_normal = StyleBoxFlat.new()
				s_normal.bg_color = Color(0.12, 0.14, 0.19, 0.95)
				s_normal.border_color = Color(0.28, 0.34, 0.44, 0.9)
				s_normal.set_border_width_all(1)
				s_normal.set_corner_radius_all(6)
				s_normal.content_margin_left = 14
				s_normal.content_margin_right = 14
				s_normal.content_margin_top = 8
				s_normal.content_margin_bottom = 8
				
				var s_hover = StyleBoxFlat.new()
				s_hover.bg_color = Color(0.18, 0.22, 0.30, 0.98)
				s_hover.border_color = Color(1.0, 0.75, 0.2, 0.95)
				s_hover.set_border_width_all(1)
				s_hover.set_corner_radius_all(6)
				s_hover.content_margin_left = 14
				s_hover.content_margin_right = 14
				s_hover.content_margin_top = 8
				s_hover.content_margin_bottom = 8

				btn.add_theme_stylebox_override("normal", s_normal)
				btn.add_theme_stylebox_override("hover", s_hover)
				btn.add_theme_stylebox_override("focus", s_hover)
				btn.add_theme_stylebox_override("pressed", s_normal)
				
				if font_header:
					btn.add_theme_font_override("font", font_header)
					btn.add_theme_font_size_override("font_size", 12)
				btn.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98, 1.0))
				btn.add_theme_color_override("font_hover_color", Color(1.0, 0.88, 0.35, 1.0))
				
				var cb = c.get("callback", null)
				btn.pressed.connect(func(): _on_choice_clicked(cb))
				btn.mouse_entered.connect(func():
					if AudioManager:
						AudioManager.play_sfx("button_hover")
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
	if AudioManager:
		AudioManager.play_sfx("button_click")
	get_viewport().gui_release_focus()
	if callback != null:
		callback.call()
	_show_next_entry()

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
	dialog_queue.clear()
	visible = false
	is_active = false
	if get_viewport():
		get_viewport().gui_release_focus()
	dialogue_finished.emit()


func end_dialogue() -> void:
	close_dialogue()
