extends Control

# RPG HUD - top bar + objective panel.
# Compact industrial style. Objective panel is collapsible via arrow toggle.

var lbl_day: Label
var lbl_tickets: Label
var lbl_clock: Label
var day_orb: Control
var obj_panel: Control
var obj_header: Label
var obj_box: VBoxContainer
var obj_footer: Label
var ticket_icon: Control

var obj_toggle_btn: Button
var obj_show_btn: Button
var _obj_visible: bool = true

var _last_day: int = -1

func _ready() -> void:
    set_anchors_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    _build_top_bar()
    _build_objective_panel()
    _build_show_button()
    _connect_signals()
    _refresh_all()

func _gs():
    return get_node_or_null("/root/GameState")

func _connect_signals() -> void:
    var gs = _gs()
    if gs == null:
        return
    if gs.has_signal("day_changed"):
        gs.day_changed.connect(func(_d): _refresh_all())
    if gs.has_signal("tickets_changed"):
        gs.tickets_changed.connect(func(_t): _refresh_all())
    if gs.has_signal("objectives_changed"):
        gs.objectives_changed.connect(_refresh_objectives)
    if gs.has_signal("quest_updated"):
        gs.quest_updated.connect(_refresh_objectives)

# ---------------------------------------------------------------------------
# TOP BAR
# ---------------------------------------------------------------------------
func _build_top_bar() -> void:
    var bar = Panel.new()
    bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
    bar.offset_bottom = 52
    var sb = StyleBoxFlat.new()
    sb.bg_color = Color(0.05, 0.07, 0.10, 0.94)
    sb.border_width_bottom = 2
    sb.border_color = Color(1.0, 0.72, 0.15, 0.95)
    sb.shadow_color = Color(0, 0, 0, 0.55)
    sb.shadow_size = 8
    bar.add_theme_stylebox_override("panel", sb)
    add_child(bar)

    var row = HBoxContainer.new()
    row.set_anchors_preset(Control.PRESET_FULL_RECT)
    row.offset_left = 12
    row.offset_right = -12
    row.offset_top = 4
    row.offset_bottom = -4
    row.add_theme_constant_override("separation", 10)
    bar.add_child(row)

    var day_badge = Panel.new()
    day_badge.custom_minimum_size = Vector2(128, 40)
    var db_sb = StyleBoxFlat.new()
    db_sb.bg_color = Color(0.07, 0.10, 0.15, 0.85)
    db_sb.border_color = Color(0.22, 0.55, 0.80, 0.85)
    db_sb.set_border_width_all(1)
    db_sb.set_corner_radius_all(6)
    day_badge.add_theme_stylebox_override("panel", db_sb)
    _add_corner_brackets(day_badge, Color(1.0, 0.72, 0.15, 0.9), 6)
    row.add_child(day_badge)

    var db_row = HBoxContainer.new()
    db_row.set_anchors_preset(Control.PRESET_FULL_RECT)
    db_row.offset_left = 6
    db_row.offset_right = -6
    db_row.offset_top = 3
    db_row.offset_bottom = -3
    db_row.add_theme_constant_override("separation", 6)
    day_badge.add_child(db_row)

    day_orb = Control.new()
    day_orb.custom_minimum_size = Vector2(30, 30)
    day_orb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    day_orb.draw.connect(func(): _draw_orb(day_orb))
    db_row.add_child(day_orb)

    var db_vbox = VBoxContainer.new()
    db_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    db_vbox.add_theme_constant_override("separation", 0)
    db_row.add_child(db_vbox)

    var cap_day = Label.new()
    cap_day.text = "HARI"
    cap_day.add_theme_font_size_override("font_size", 9)
    cap_day.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
    cap_day.add_theme_constant_override("outline_size", 1)
    cap_day.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    db_vbox.add_child(cap_day)

    lbl_day = Label.new()
    lbl_day.text = "01"
    lbl_day.add_theme_font_size_override("font_size", 16)
    lbl_day.add_theme_color_override("font_color", Color(1.0, 0.90, 0.55))
    lbl_day.add_theme_constant_override("outline_size", 2)
    lbl_day.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
    lbl_day.pivot_offset = Vector2(10, 9)
    db_vbox.add_child(lbl_day)

    var sp_l = Control.new()
    sp_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(sp_l)

    lbl_clock = Label.new()
    lbl_clock.add_theme_font_size_override("font_size", 14)
    lbl_clock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    lbl_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl_clock.add_theme_constant_override("outline_size", 1)
    lbl_clock.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    row.add_child(lbl_clock)

    var sp_r = Control.new()
    sp_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(sp_r)

    var tk_badge = Panel.new()
    tk_badge.custom_minimum_size = Vector2(108, 40)
    var tk_sb = StyleBoxFlat.new()
    tk_sb.bg_color = Color(0.07, 0.10, 0.15, 0.85)
    tk_sb.border_color = Color(1.0, 0.72, 0.15, 0.85)
    tk_sb.set_border_width_all(1)
    tk_sb.set_corner_radius_all(6)
    tk_badge.add_theme_stylebox_override("panel", tk_sb)
    _add_corner_brackets(tk_badge, Color(1.0, 0.72, 0.15, 0.9), 6)
    row.add_child(tk_badge)

    var tk_row = HBoxContainer.new()
    tk_row.set_anchors_preset(Control.PRESET_FULL_RECT)
    tk_row.offset_left = 6
    tk_row.offset_right = -6
    tk_row.offset_top = 3
    tk_row.offset_bottom = -3
    tk_row.add_theme_constant_override("separation", 6)
    tk_badge.add_child(tk_row)

    ticket_icon = Control.new()
    ticket_icon.custom_minimum_size = Vector2(18, 18)
    ticket_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    ticket_icon.draw.connect(func(): _draw_ticket(ticket_icon))
    tk_row.add_child(ticket_icon)

    var tk_vbox = VBoxContainer.new()
    tk_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    tk_vbox.add_theme_constant_override("separation", 0)
    tk_row.add_child(tk_vbox)

    var cap_tk = Label.new()
    cap_tk.text = "TIKET"
    cap_tk.add_theme_font_size_override("font_size", 9)
    cap_tk.add_theme_color_override("font_color", Color(1.0, 0.78, 0.30))
    cap_tk.add_theme_constant_override("outline_size", 1)
    cap_tk.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    tk_vbox.add_child(cap_tk)

    lbl_tickets = Label.new()
    lbl_tickets.text = "0"
    lbl_tickets.add_theme_font_size_override("font_size", 16)
    lbl_tickets.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
    lbl_tickets.add_theme_constant_override("outline_size", 2)
    lbl_tickets.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
    tk_vbox.add_child(lbl_tickets)

func _draw_ticket(c: Control) -> void:
    var w = c.size.x
    var h = c.size.y
    if w <= 0 or h <= 0:
        return
    var r = Rect2(1, 2, w - 2, h - 4)
    c.draw_rect(r, Color(1.0, 0.78, 0.25, 0.95))
    c.draw_rect(Rect2(1, 2, w - 2, 2), Color(1.0, 0.92, 0.55, 0.9))
    c.draw_circle(Vector2(1, h * 0.5), 2.0, Color(0.05, 0.07, 0.10, 1.0))
    c.draw_circle(Vector2(w - 1, h * 0.5), 2.0, Color(0.05, 0.07, 0.10, 1.0))

# ---------------------------------------------------------------------------
# OBJECTIVE PANEL
# ---------------------------------------------------------------------------
func _build_objective_panel() -> void:
    obj_panel = Panel.new()
    obj_panel.name = "ObjPanel"
    obj_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
    obj_panel.offset_left = 12
    obj_panel.offset_top = 40
    obj_panel.offset_right = 260
    obj_panel.offset_bottom = 230
    var sb = StyleBoxFlat.new()
    sb.bg_color = Color(0.04, 0.06, 0.09, 0.88)
    sb.border_color = Color(0.28, 0.62, 0.85, 0.85)
    sb.set_border_width_all(2)
    sb.set_corner_radius_all(6)
    sb.shadow_color = Color(0, 0, 0, 0.45)
    sb.shadow_size = 6
    obj_panel.add_theme_stylebox_override("panel", sb)
    _add_corner_brackets(obj_panel, Color(0.30, 0.70, 1.0, 0.85), 6)
    add_child(obj_panel)

    obj_header = Label.new()
    obj_header.name = "ObjHeader"
    obj_header.text = "OBJEKTIF HARI INI"
    obj_header.position = Vector2(12, 6)
    obj_header.add_theme_font_size_override("font_size", 13)
    obj_header.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
    obj_header.add_theme_constant_override("outline_size", 1)
    obj_header.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    obj_panel.add_child(obj_header)

    obj_toggle_btn = Button.new()
    obj_toggle_btn.name = "ObjToggleBtn"
    obj_toggle_btn.text = "◀"
    obj_toggle_btn.custom_minimum_size = Vector2(24, 20)
    obj_toggle_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    obj_toggle_btn.offset_left = -34
    obj_toggle_btn.offset_right = -8
    obj_toggle_btn.offset_top = 6
    obj_toggle_btn.offset_bottom = 32
    obj_toggle_btn.pressed.connect(_on_toggle_pressed)
    obj_panel.add_child(obj_toggle_btn)

    obj_box = VBoxContainer.new()
    obj_box.name = "ObjBox"
    obj_box.set_anchors_preset(Control.PRESET_FULL_RECT)
    obj_box.offset_left = 12
    obj_box.offset_top = 28
    obj_box.offset_right = -12
    obj_box.offset_bottom = -22
    obj_box.add_theme_constant_override("separation", 2)
    obj_panel.add_child(obj_box)

    obj_footer = Label.new()
    obj_footer.name = "ObjFooter"
    obj_footer.text = ""
    obj_footer.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    obj_footer.offset_left = 12
    obj_footer.offset_right = 200
    obj_footer.offset_top = -22
    obj_footer.offset_bottom = -6
    obj_footer.add_theme_font_size_override("font_size", 11)
    obj_footer.add_theme_color_override("font_color", Color(0.55, 0.65, 0.75))
    obj_footer.add_theme_constant_override("outline_size", 1)
    obj_footer.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
    obj_panel.add_child(obj_footer)

func _build_show_button() -> void:
    obj_show_btn = Button.new()
    obj_show_btn.name = "ObjShowBtn"
    obj_show_btn.text = "▶ MISI"
    obj_show_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
    obj_show_btn.offset_left = 12
    obj_show_btn.offset_top = 60
    obj_show_btn.offset_right = 84
    obj_show_btn.offset_bottom = 84
    obj_show_btn.visible = false
    obj_show_btn.pressed.connect(_on_show_pressed)
    add_child(obj_show_btn)

func _on_toggle_pressed() -> void:
    set_objective_visible(false)

func _on_show_pressed() -> void:
    set_objective_visible(true)

func set_objective_visible(v: bool) -> void:
    if _obj_visible == v:
        return
    _obj_visible = v
    if obj_panel != null and is_instance_valid(obj_panel):
        if v:
            obj_panel.visible = true
            obj_panel.modulate.a = 0.0
            var show_tween := create_tween()
            show_tween.tween_property(obj_panel, "modulate:a", 1.0, 0.18)
        else:
            var hide_tween := create_tween()
            hide_tween.tween_property(obj_panel, "modulate:a", 0.0, 0.18)
            hide_tween.tween_callback(func():
                if is_instance_valid(obj_panel) and not _obj_visible:
                    obj_panel.visible = false
            )
    if is_instance_valid(obj_show_btn):
        obj_show_btn.visible = not v
    if is_instance_valid(obj_toggle_btn):
        obj_toggle_btn.text = "◀" if v else "▶"

func toggle_objective() -> void:
    set_objective_visible(not _obj_visible)

func toggle_objectives() -> void:
    toggle_objective()

func toggle_objective_panel() -> void:
    toggle_objective()

func hide_objective() -> void:
    set_objective_visible(false)

func show_objective() -> void:
    set_objective_visible(true)

func is_objective_visible() -> bool:
    return _obj_visible

var objective_visible: bool = true:
    set(v): set_objective_visible(v)
    get(): return _obj_visible

var obj_visible: bool = true:
    set(v): set_objective_visible(v)
    get(): return _obj_visible

var objective_hidden: bool = false:
    set(v): set_objective_visible(not v)
    get(): return not _obj_visible

func _add_corner_brackets(parent: Control, color: Color, sz: int) -> void:
    var ov = Control.new()
    ov.set_anchors_preset(Control.PRESET_FULL_RECT)
    ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ov.draw.connect(func(): _draw_brackets(ov, color, sz))
    ov.resized.connect(func(): ov.queue_redraw())
    parent.add_child(ov)

func _draw_brackets(c: Control, color: Color, sz: int) -> void:
    var w = c.size.x
    var h = c.size.y
    if w <= 0 or h <= 0:
        return
    var t = 2.0
    var L = float(sz)
    c.draw_rect(Rect2(4, 4, L, t), color)
    c.draw_rect(Rect2(4, 4, t, L), color)
    c.draw_rect(Rect2(w - 4 - L, 4, L, t), color)
    c.draw_rect(Rect2(w - 4 - t, 4, t, L), color)
    c.draw_rect(Rect2(4, h - 4 - t, L, t), color)
    c.draw_rect(Rect2(4, h - 4 - L, t, L), color)
    c.draw_rect(Rect2(w - 4 - L, h - 4 - t, L, t), color)
    c.draw_rect(Rect2(w - 4 - t, h - 4 - L, t, L), color)

func _draw_orb(c: Control) -> void:
    var center = Vector2(c.size.x * 0.5, c.size.y * 0.5)
    var radius = min(c.size.x, c.size.y) * 0.42
    var gs = _gs()
    var is_night := false
    if gs:
        is_night = bool(gs.get_meta("night_mode", false))
    c.draw_arc(center, radius, 0, TAU, 48, Color(0.30, 0.40, 0.50, 0.45), 2.0)

    var sun_ang := -PI * 0.5 if is_night else 0.0
    var moon_ang := PI * 0.5 if is_night else -PI * 0.5

    var sun_pos = center + Vector2(cos(sun_ang), sin(sun_ang)) * radius
    var sun_dim := Color(1.0, 0.78, 0.25, 0.30 if is_night else 1.0)
    c.draw_circle(sun_pos, 12.0, Color(1.0, 0.72, 0.15, 0.18 if is_night else 0.30))
    c.draw_circle(sun_pos, 9.0, sun_dim)
    for i in range(8):
        var a = TAU * float(i) / 8.0
        c.draw_line(sun_pos + Vector2(cos(a), sin(a)) * 11.0,
            sun_pos + Vector2(cos(a), sin(a)) * 16.0, sun_dim, 1.5)

    var moon_pos = center + Vector2(cos(moon_ang), sin(moon_ang)) * radius
    var moon_dim := Color(0.85, 0.92, 1.0, 1.0 if is_night else 0.30)
    c.draw_circle(moon_pos, 10.0, Color(0.60, 0.75, 0.95, 0.28 if is_night else 0.15))
    c.draw_circle(moon_pos, 7.0, moon_dim)

    if is_night:
        for i in range(6):
            var a2 = TAU * float(i) / 6.0
            var sp = center + Vector2(cos(a2), sin(a2)) * (radius * 0.65)
            c.draw_circle(sp, 1.5, Color(1, 1, 1, 0.75))

func _refresh_objectives() -> void:
    if obj_box == null:
        return
    for ch in obj_box.get_children():
        ch.queue_free()
    var gs = _gs()
    if gs == null or not gs.has_method("get_objectives"):
        return
    var total := 0
    var done_n := 0
    for o in gs.get_objectives():
        total += 1
        var done := bool(o.get("done", false))
        if done:
            done_n += 1
        var row = HBoxContainer.new()
        row.add_theme_constant_override("separation", 6)

        var mark = Label.new()
        mark.text = "[x]" if done else "[ ]"
        mark.add_theme_font_size_override("font_size", 14)
        mark.add_theme_color_override("font_color",
        	Color(0.40, 0.95, 0.55) if done else Color(0.70, 0.78, 0.88))
        mark.custom_minimum_size = Vector2(14, 0)
        row.add_child(mark)

        var txt = Label.new()
        txt.text = String(o.get("text", ""))
        txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        txt.add_theme_font_size_override("font_size", 13)
        txt.add_theme_color_override("font_color",
        	Color(0.42, 0.50, 0.58) if done else Color(0.92, 0.95, 1.0))
        txt.add_theme_constant_override("outline_size", 1)
        txt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
        row.add_child(txt)
        obj_box.add_child(row)

        if done:
            _animate_strike(txt)

    obj_header.text = "OBJEKTIF HARI INI  (%d/%d)" % [done_n, total]
    obj_footer.text = "SELESAI %d/%d  |  tekan [O]" % [done_n, total]

func _animate_strike(txt: Label) -> void:
    var line = ColorRect.new()
    line.color = Color(0.45, 1.0, 0.60, 0.95)
    line.custom_minimum_size = Vector2(0, 2)
    txt.add_child(line)
    line.set_anchors_preset(Control.PRESET_CENTER_LEFT)
    txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
    if not is_inside_tree():
        return
    var tw = txt.create_tween()
    tw.tween_property(line, "size:x", txt.size.x, 0.35).set_delay(0.05)

func _refresh_all() -> void:
    _refresh_top()
    _refresh_objectives()

func _refresh_top() -> void:
    var gs = _gs()
    if gs == null:
        return
    var is_night := bool(gs.get_meta("night_mode", false))
    var new_day := int(gs.day)
    var first := _last_day == -1
    if new_day != _last_day:
        _last_day = new_day
        if not first:
            _pulse_day()
    lbl_day.text = "%02d" % new_day
    lbl_tickets.text = "%d" % int(gs.tickets)
    lbl_clock.text = "MALAM" if is_night else "SIANG"
    lbl_clock.add_theme_color_override("font_color",
        Color(0.60, 0.72, 1.0) if is_night else Color(1.0, 0.86, 0.45))
    if day_orb and is_instance_valid(day_orb):
        day_orb.queue_redraw()
    if ticket_icon and is_instance_valid(ticket_icon):
        ticket_icon.queue_redraw()

func _pulse_day() -> void:
    if lbl_day == null or not is_instance_valid(lbl_day):
        return
    lbl_day.scale = Vector2(1.0, 1.0)
    var tw = lbl_day.create_tween()
    tw.tween_property(lbl_day, "scale", Vector2(1.2, 1.2), 0.14)
    tw.tween_property(lbl_day, "scale", Vector2(1.0, 1.0), 0.22)
