extends Node
# E2E main 1 -> 5 lewat scene runner dengan event mouse NYATA (drag chip, tarik tuas, seret tang).
# Jalankan: Godot --path <project> tests/e2e_workbench_play.tscn   (TANPA --headless)

var wb: Node
var fails: int = 0
var vp: Viewport

func _ready() -> void:
	wb = load("res://scenes/WiringWorkbench.tscn").instantiate()
	add_child(wb)
	vp = get_viewport()
	await _wait(12)
	await _run()
	print("E2E_RINGKASAN fails=", fails)
	get_tree().quit(1 if fails > 0 else 0)

func _wait(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _wait_until(cond: Callable, seconds: float) -> bool:
	var t := 0.0
	while t < seconds:
		if bool(cond.call()):
			return true
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	return bool(cond.call())

func _check(cond: bool, label: String) -> void:
	if cond:
		print("[PASS] ", label)
	else:
		fails += 1
		print("[FAIL] ", label)

var _last_mouse := Vector2.ZERO

func _move(p: Vector2, held: bool = false) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = p
	ev.global_position = p
	ev.relative = p - _last_mouse
	_last_mouse = p
	if held:
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT
	vp.push_input(ev)

func _btn(p: Vector2, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = p
	ev.global_position = p
	vp.push_input(ev)

func _drag(from: Vector2, to: Vector2) -> void:
	_move(from)
	await _wait(2)
	_last_mouse = from
	_btn(from, true)
	await _wait(3)
	for i in range(1, 9):
		_move(from.lerp(to, float(i) / 8.0), true)
		await _wait(1)
	_btn(to, false)
	await _wait(3)

func _center(c: Control) -> Vector2:
	return c.get_global_rect().get_center()

func _run() -> void:
	# ---------------- TAHAP 1 ----------------
	_check(wb.btn_step1_next.disabled, "T1: tombol lanjut terkunci di awal")
	_check(not wb.owned_tools["stripper"], "T1: stripper terkunci di awal (Opsi B)")
	wb._buy_tool(0) # beli stripper dengan 1 tiket awal
	_check(wb.owned_tools["stripper"], "T1: stripper terbuka setelah dibeli")
	_check(wb.active_inventory_slot == 0, "T1: stripper jadi tool aktif setelah dibeli")
	wb.call("_on_rotate_stripper_pressed")
	wb.call("_on_rotate_stripper_pressed")
	await _wait(4)
	_check(wb.is_stripped, "T1: jaket terkupas setelah 2 putaran")
	for key in ["orange", "green", "blue", "brown"]:
		wb.pair_untwist_counts[key] = 3
	wb.call("_on_straighten_wires_pressed")
	await _wait(4)
	_check(not wb.btn_step1_next.disabled, "T1: tombol lanjut terbuka setelah lurus")
	wb.btn_step1_next.pressed.emit()
	await _wait(6)
	_check(wb.current_step == 2, "T1 -> T2: pindah tahap")

	# ---------------- TAHAP 2 (drag & drop nyata) ----------------
	var t568b: Array = wb.T568B_PINOUT
	for side in ["A", "B"]:
		wb.call("_select_side", side)
		await _wait(4)
		for i in range(8):
			var key: String = t568b[i]
			var chip: Control = wb.wire_chips.get(key)
			var slot: Control = wb.slot_buttons[i]
			await _drag(_center(chip), _center(slot))
		var target = wb.slots_a if side == "A" else wb.slots_b
		_check(target == t568b, "T2: 8 kawat sisi %s tersusun T568B via drag" % side)

	# drag salah warna harus ditolak
	wb.call("_select_side", "A")
	await _wait(2)
	var wrong_key: String = t568b[3]
	wb.slots_a[3] = ""
	wb.call("_refresh_wire_slots")
	await _wait(2)
	await _drag(_center(wb.wire_chips[wrong_key]), _center(wb.slot_buttons[0]))
	_check(wb.slots_a[0] == t568b[0], "T2: warna salah ditolak (slot 0 tidak tertimpa)")
	# isi ulang slot 3
	await _drag(_center(wb.wire_chips[t568b[3]]), _center(wb.slot_buttons[3]))
	_check(wb.slots_a[3] == t568b[3], "T2: slot yang dikosongkan bisa diisi ulang")

	var cut_track: Control = wb.get("cutter_tool_rect").get_parent()
	await _drag(cut_track.get_global_rect().position + Vector2(40, 120), cut_track.get_global_rect().position + Vector2(340, 120))
	await _wait(4)
	_check(wb.is_cut_flush, "T2: tang potong menyeret -> potong rata 12 mm")
	_check(not wb.btn_step2_next.disabled, "T2: tombol lanjut terbuka")
	wb.btn_step2_next.pressed.emit()
	await _wait(6)
	_check(wb.current_step == 3, "T2 -> T3: pindah tahap")

	# ---------------- TAHAP 3 (tarik tuas ratchet nyata) ----------------
	var lever: Control = wb.get("pb_crimp_pressure").get_parent()
	lever = lever.get_parent()
	var lc: Vector2 = lever.get_global_rect().position + Vector2(150, 40)
	await _drag(lc, lc + Vector2(0, 80))
	await _wait(4)
	_check(wb.is_crimped_a, "T3: ujung A tercrimp lewat gestur tuas")
	await _drag(lc, lc + Vector2(0, 80))
	await _wait(4)
	_check(wb.is_crimped_b, "T3: ujung B tercrimp lewat gestur tuas")
	_check(not wb.btn_step3_next.disabled, "T3: tombol lanjut terbuka")
	wb.btn_step3_next.pressed.emit()
	await _wait(6)
	_check(wb.current_step == 4, "T3 -> T4: pindah tahap")

	# ---------------- TAHAP 4 ----------------
	wb.call("_toggle_plug_tester")
	await _wait(3)
	wb.call("_start_tester_cycle")
	await _wait_until(func(): return not wb.tester_running, 10.0)
	_check(not wb.tester_running, "T4: sekuen 8 LED tester selesai")
	_check(not wb.btn_step4_next.disabled, "T4: tombol lanjut terbuka setelah lulus uji")
	wb.btn_step4_next.pressed.emit()
	await _wait(8)
	_check(wb.current_step == 5, "T4 -> T5: pindah tahap")

	# ---------------- TAHAP 5 ----------------
	wb.call("_power_on_both_laptops")
	await _wait_until(func(): return wb.laptop1_state == "READY" and wb.laptop2_state == "READY", 20.0)
	_check(wb.laptop1_state == "READY" and wb.laptop2_state == "READY", "T5: kedua laptop boot selesai")
	wb.call("_toggle_plug_lan_cable")
	await _wait(4)
	_check(String(wb.lbl_lan_link_status.text).begins_with("LINK UP"), "T5: link LAN naik")
	wb.call("_start_ping_test")
	await _wait_until(func(): return not wb.ping_running, 20.0)
	_check(String(wb.lbl_ping_summary.text).findn("GAGAL") == -1, "T5: ping ICMP lulus")
	wb.call("_switch_subtab_step5", 2)
	await _wait(3)
	wb.call("_start_file_transfer")
	await _wait_until(func(): return wb.file_transfer_done, 20.0)
	_check(wb.file_transfer_done, "T5: transfer berkas SMB tuntas")
	await _wait(3)
	wb.call("_on_claim_reward_pressed")
	await _wait(4)
	_check(wb.is_reward_claimed, "T5: reward diklaim")
	print("E2E_SELESAI tahap=", wb.current_step)
