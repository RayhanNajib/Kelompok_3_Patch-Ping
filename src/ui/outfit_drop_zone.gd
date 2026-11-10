extends Control

signal outfit_dropped(outfit_id: String)
signal hover_state_changed(is_hovered: bool)

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	var can_drop = (typeof(data) == TYPE_DICTIONARY and data.get("type") == "outfit")
	hover_state_changed.emit(can_drop)
	return can_drop

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	hover_state_changed.emit(false)
	var id = data.get("id", "")
	print("[DropZone] Pakaian didrop ke Rian:", id)
	outfit_dropped.emit(id)

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		hover_state_changed.emit(false)
