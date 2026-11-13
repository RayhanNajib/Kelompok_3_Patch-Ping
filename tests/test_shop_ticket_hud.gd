extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gs = root.get_node_or_null("GameState")
	gs.tickets = 1
	var n = load("res://src/scenes/gameplay/overworld_room/tech_office.tscn").instantiate()
	root.add_child(n)
	await process_frame
	await process_frame
	var shop = n.get_node_or_null("UI/ShopModal")
	var lbl = shop.get_node_or_null("Panel/CashLabel")
	shop.open()
	await process_frame
	print("shop visible=", shop.visible, " label=", lbl.text)
	var ic = shop.get_node("Panel/Scroll/ItemContainer")
	print("cards=", ic.get_child_count(), " catalog=", gs.shop_catalog.size(), " tickets=", gs.tickets)
	if ic.get_child_count() > 0:
		for c in ic.get_children()[0].get_children():
			if c is Label:
				print("  text=", c.text)
	for c in ic.get_children()[0].find_children("*", "Label", true, false):
		print("  lbl=", c.text)
	var hud = n.get_node_or_null("UI/RPGHUD")
	var cl = hud.find_child("CashLabel", true, false) if hud else null
	print("HUD=", cl.text if cl else "MISSING")
	print("DONE")
	quit(0)
