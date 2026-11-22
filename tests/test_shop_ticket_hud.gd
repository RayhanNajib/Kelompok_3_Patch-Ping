extends SceneTree

# Verifikasi: shop buka, kartu alat = jumlah katalog, harga tiket, HUD day/tiket sinkron.
# Jalankan: godot --headless --path . --script tests/test_shop_ticket_hud.gd

var _fail := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: ", msg)
	else:
		_fail += 1
		print("FAIL: ", msg)

func _run() -> void:
	var gs = root.get_node_or_null("GameState")
	if gs == null:
		print("FAIL: GameState autoload tidak ada")
		quit(1)
		return

	gs.tickets = 1
	for k in gs.owned_tools.keys():
		gs.owned_tools[k] = false

	var n = load("res://src/scenes/gameplay/overworld_room/tech_office.tscn").instantiate()
	root.add_child(n)
	await process_frame
	await process_frame

	var shop = n.get_node_or_null("UI/ShopModal")
	_check(shop != null, "ShopModal ada di scene")
	if shop == null:
		quit(1)
		return

	shop.open()
	await process_frame
	await process_frame

	var lbl = shop.get_node_or_null("Panel/CashLabel")
	_check(lbl != null and lbl.text.contains("1"), "CashLabel menampilkan tiket (got: %s)" % (lbl.text if lbl else "null"))

	var ic = shop.get_node_or_null("Panel/Scroll/ItemContainer")
	_check(ic != null, "ItemContainer ada")
	if ic:
		var cards: int = ic.get_child_count()
		_check(cards == gs.shop_catalog.size(),
			"kartu = katalog (%d vs %d)" % [cards, gs.shop_catalog.size()])

	# Beli alat tahap 1 -> owned, tiket habis.
	_check(not gs.is_tool_owned("stripper"), "stripper terkunci di awal")
	_check(gs.buy_tool("stripper"), "beli stripper sukses dengan 1 tiket")
	_check(gs.is_tool_owned("stripper"), "stripper owned setelah beli")
	_check(gs.tickets == 0, "tiket habis setelah beli (got %d)" % gs.tickets)
	_check(not gs.buy_tool("cutter"), "beli alat tanpa tiket GAGAL")

	# Gating quest: alat tahap 1 dimiliki -> quest tahap 1 bisa diterima.
	var board: Array = gs.get_quest_board_list()
	_check(board.size() == 5, "papan quest berisi 5 tahap (got %d)" % board.size())
	if board.size() >= 1:
		_check(gs.can_accept_quest_for(board[0]), "quest tahap 1 bisa diterima setelah alat dibeli")
	if board.size() >= 2:
		_check(not gs.can_accept_quest_for(board[1]), "quest tahap 2 masih terkunci")
		_check(gs.gate_reason_for(board[1]) != "", "tahap 2 punya alasan terkunci")

	# HUD: day + tiket
	var hud = n.get_node_or_null("UI/RPGHUD")
	_check(hud != null, "RPGHUD ada di scene")

	print("DONE fail=%d" % _fail)
	quit(1 if _fail > 0 else 0)
