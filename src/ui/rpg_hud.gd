extends Control

var day_label: Label
var cash_label: Label
var outfit_label: Label
var shower_label: Label
var quest_label: Label

func _ready() -> void:
	day_label = find_child("DayLabel", true, false)
	cash_label = find_child("CashLabel", true, false)
	if not cash_label:
		cash_label = find_child("MoneyLabel", true, false)
	outfit_label = find_child("OutfitLabel", true, false)
	shower_label = find_child("ShowerLabel", true, false)
	quest_label = find_child("QuestLabel", true, false)
	
	_update_all_labels()
	if GameState:
		GameState.day_changed.connect(func(_d): _update_all_labels())
		GameState.cash_changed.connect(func(_c): _update_all_labels())
		GameState.outfit_changed.connect(func(_o): _update_all_labels())
		GameState.status_changed.connect(func(): _update_all_labels())
		GameState.quest_updated.connect(func(): _update_all_labels())

func _update_all_labels() -> void:
	if not is_instance_valid(GameState):
		return
	if day_label:
		day_label.text = "[HARI KE-%d (Pagi)]" % GameState.day
	if cash_label:
		cash_label.text = "[DANA: Rp %s]" % _format_cash(GameState.cash)
	if outfit_label:
		var o_str = "Pakaian: Piyama" if GameState.outfit == "pajamas" else "Pakaian: Seragam Teknisi"
		outfit_label.text = "[%s]" % o_str
	if shower_label:
		var s_str = "Status: Bersih & Segar" if GameState.is_showered else "Status: Belum Mandi"
		shower_label.text = "[%s]" % s_str
	if quest_label:
		if GameState.active_quest.is_empty():
			quest_label.text = "Tugas: Belum ada (Menuju Kantor Divisi)"
		else:
			quest_label.text = "Tugas: %s" % GameState.active_quest.get("title", "")

func _format_cash(num: int) -> String:
	var s = str(num)
	var res = ""
	var cnt = 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			res = "." + res
		res = s[i] + res
		cnt += 1
	return res
