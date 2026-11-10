extends Control

@export var outfit_id: String = "technician"
@export var outfit_name: String = "Seragam Teknisi Resmi"
@export var preview_texture: Texture2D

var icon_rect: TextureRect = null
var name_label: Label = null
var btn_quick_equip: Button = null

func _ready() -> void:
	icon_rect = get_node_or_null("Margin/HBox/Icon") as TextureRect
	if not icon_rect:
		icon_rect = find_child("Icon*", true, false) as TextureRect

	name_label = get_node_or_null("Margin/HBox/VBox/Name") as Label
	if not name_label:
		name_label = find_child("Name*", true, false) as Label

	btn_quick_equip = find_child("BtnEquip*", true, false) as Button

	if icon_rect and icon_rect.texture and preview_texture == null:
		preview_texture = icon_rect.texture
	elif preview_texture and icon_rect and icon_rect.texture == null:
		icon_rect.texture = preview_texture

	if name_label:
		if not outfit_name.is_empty() and name_label.text.is_empty():
			name_label.text = outfit_name
		elif outfit_name.is_empty() and not name_label.text.is_empty():
			outfit_name = name_label.text

	if btn_quick_equip:
		btn_quick_equip.pressed.connect(func():
			var modal = _find_parent_modal()
			if modal and modal.has_method("_on_outfit_dropped"):
				modal._on_outfit_dropped(outfit_id)
		)

func _get_drag_data(_at_position: Vector2) -> Variant:
	print("[Drag] Memulai drag pakaian:", outfit_id)
	var preview = Control.new()
	var rect = TextureRect.new()
	var tex = preview_texture
	if tex == null and icon_rect:
		tex = icon_rect.texture
	rect.texture = tex
	rect.custom_minimum_size = Vector2(72, 72)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.position = -Vector2(36, 36) # center under cursor
	preview.add_child(rect)
	set_drag_preview(preview)
	return {"type": "outfit", "id": outfit_id}

func _find_parent_modal() -> Node:
	var p = get_parent()
	while p:
		if p.has_method("_on_outfit_dropped"):
			return p
		p = p.get_parent()
	return null
