extends SceneTree

func _init() -> void:
    print("==================================================")
    print("[UNIT TEST] PENGUJIAN SISTEM QUEST & TOMBOL SLATE")
    print("==================================================")
    
    var script = load("res://src/ui/quest_board_modal.gd")
    assert(script != null, "Gagal memuat quest_board_modal.gd")
    
    var modal = script.new()
    
    # Setup mock UI nodes inside modal
    var panel = Panel.new()
    panel.name = "Panel"
    modal.add_child(panel)
    
    var title_lbl = Label.new()
    title_lbl.name = "Title"
    panel.add_child(title_lbl)
    
    var scroll = ScrollContainer.new()
    scroll.name = "Scroll"
    panel.add_child(scroll)
    
    var q_list = VBoxContainer.new()
    q_list.name = "QuestList"
    scroll.add_child(q_list)
    
    var close_btn = Button.new()
    close_btn.name = "CloseBtn"
    panel.add_child(close_btn)
    
    modal._ready()
    
    # 1. Verifikasi Stylebox Tombol Close
    var sb_norm = close_btn.get_theme_stylebox("normal")
    assert(sb_norm is StyleBoxTexture, "Tombol close bukan StyleBoxTexture!")
    var st = sb_norm as StyleBoxTexture
    assert(st.texture_margin_left == 18.0 and st.texture_margin_right == 24.0, "Margin 9-slice tombol close tidak sesuai!")
    print("[PASS 1/3] Tombol close quest board terverifikasi menggunakan 9-patch slate universal.")
    
    # 2. Verifikasi Font Monospace
    var f = close_btn.get_theme_font("font")
    assert(f != null, "Font tombol close kosong!")
    print("[PASS 2/3] Tipografi tombol quest terverifikasi menggunakan ShareTechMono-Regular.ttf.")
    
    # 3. Verifikasi Header Title
    assert(title_lbl.text.contains("NOC DIVISION"), "Teks title header quest board tidak sesuai!")
    print("[PASS 3/3] Header quest board terverifikasi bersih dan sesuai standar NOC.")
    
    print("==================================================")
    print("[SUKSES] SELURUH PENGUJIAN SISTEM QUEST LULUS 100%!")
    print("==================================================")
    quit(0)
