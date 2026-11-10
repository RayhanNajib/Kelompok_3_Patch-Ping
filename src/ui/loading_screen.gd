extends CanvasLayer
class_name LoadingScreen

@onready var root: Control = $Root
@onready var bg_rect: ColorRect = $Root/BgRect
@onready var status_label: Label = $Root/CenterBox/VBox/StatusLabel
@onready var progress_bar: ProgressBar = $Root/CenterBox/VBox/ProgressBar
@onready var percent_label: Label = $Root/CenterBox/VBox/PercentLabel
@onready var tip_label: Label = $Root/TipBox/TipLabel
@onready var led_container: HBoxContainer = $Root/CenterBox/VBox/TesterPanel/VBox/LEDContainer
@onready var tester_status: Label = $Root/CenterBox/VBox/TesterPanel/VBox/TesterStatus

var target_scene_path: String = ""
var tips_list: Array[String] = [
	"Standar T568B diawali dengan urutan: Putih-Orange, Orange, Putih-Hijau, Biru, Putih-Biru, Hijau, Putih-Cokelat, Cokelat.",
	"Kabel Straight-Through (T568B kedua ujung) digunakan untuk perangkat beda level: PC ke Switch atau Switch ke Router.",
	"Kabel Crossover (T568A ke T568B) membalik pin 1-3 dan 2-6 untuk menghubungkan perangkat setara (PC ke PC).",
	"Selalu periksa pin 4 dan 5 (Biru & Putih-Biru) karena membawa transmisi sinyal primer & daya PoE pada Cat6.",
	"Jangan lupa mandi pagi di kos dan ganti seragam teknisi di lemari sebelum berangkat ke kantor!",
	"Pastikan jaket pelindung kabel masuk ke dalam leher konektor RJ-45 sebelum ditekan dengan tang crimper.",
	"Klaim tiket gangguan di Papan Quest kantor untuk mendapatkan upah cash dan meningkatkan reputasi teknisi.",
	"Selesaikan crimping kabel di Meja Workbench untuk menguji hasil rakitanmu pada LAN Tester digital."
]

var led_nodes: Array[PanelContainer] = []
var led_labels: Array[Label] = []
var current_led_index: int = 0
var led_timer: float = 0.0
var load_timer: float = 0.0
var is_loading_finished: bool = false
var min_display_time: float = 0.85
var elapsed_time: float = 0.0

signal load_completed

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 120
	if root:
		root.modulate.a = 0.0
	visible = false
	_cache_led_nodes()
	_pick_random_tip()

func _cache_led_nodes() -> void:
	led_nodes.clear()
	led_labels.clear()
	if not led_container:
		return
	for child in led_container.get_children():
		if child is PanelContainer:
			led_nodes.append(child)
			var lbl = child.get_node_or_null("Label")
			if lbl is Label:
				led_labels.append(lbl)

func _pick_random_tip() -> void:
	if tip_label and tips_list.size() > 0:
		tip_label.text = tips_list[randi() % tips_list.size()]

func start_loading(scene_path: String, custom_tip: String = "") -> void:
	target_scene_path = scene_path
	is_loading_finished = false
	elapsed_time = 0.0
	current_led_index = 0
	led_timer = 0.0
	
	if custom_tip != "":
		tip_label.text = custom_tip
	else:
		_pick_random_tip()
	
	visible = true
	var tw = create_tween()
	if root:
		tw.tween_property(root, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# Request background thread loading
	ResourceLoader.load_threaded_request(target_scene_path)

func _process(delta: float) -> void:
	if not visible:
		return
		
	elapsed_time += delta
	_update_tester_animation(delta)
	
	if not is_loading_finished and target_scene_path != "":
		var progress = []
		var status = ResourceLoader.load_threaded_get_status(target_scene_path, progress)
		
		var raw_pct = 0.0
		if progress.size() > 0:
			raw_pct = progress[0]
			
		# Visual progress smooth advance
		var visual_pct = min(1.0, max(raw_pct, elapsed_time / min_display_time))
		if progress_bar:
			progress_bar.value = visual_pct * 100.0
		if percent_label:
			percent_label.text = "%d%%" % int(visual_pct * 100.0)
			
		if status == ResourceLoader.THREAD_LOAD_LOADED and elapsed_time >= min_display_time:
			is_loading_finished = true
			_finish_loading()
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			# Fallback direct load
			is_loading_finished = true
			get_tree().change_scene_to_file(target_scene_path)
			_close_loading()

func _update_tester_animation(delta: float) -> void:
	led_timer += delta
	if led_timer >= 0.09: # 90ms per pin
		led_timer = 0.0
		current_led_index += 1
		if current_led_index > 9: # 1-8, then all on, then restart
			current_led_index = 0
		
		_render_led_state()

func _render_led_state() -> void:
	var pin_colors = [
		Color(1.0, 0.65, 0.2), # 1: W-Org
		Color(1.0, 0.45, 0.0), # 2: Org
		Color(0.3, 0.85, 0.3), # 3: W-Grn
		Color(0.1, 0.55, 1.0), # 4: Blu
		Color(0.2, 0.75, 1.0), # 5: W-Blu
		Color(0.0, 0.75, 0.2), # 6: Grn
		Color(0.7, 0.45, 0.2), # 7: W-Brn
		Color(0.45, 0.25, 0.1) # 8: Brn
	]
	
	for i in range(led_nodes.size()):
		var node = led_nodes[i]
		var style: StyleBoxFlat = node.get_theme_stylebox("panel")
		if not style:
			style = StyleBoxFlat.new()
			node.add_theme_stylebox_override("panel", style)
		
		var is_on = false
		if current_led_index == 9:
			is_on = true # All flash together
		elif current_led_index == (i + 1):
			is_on = true
			
		if is_on:
			style.bg_color = Color(1.0, 0.75, 0.18, 1.0) # Warm incandescent amber
			style.border_color = Color(1.0, 0.92, 0.65, 1.0) # Golden filament rim
			if i < led_labels.size():
				led_labels[i].add_theme_color_override("font_color", Color(0.2, 0.12, 0.02, 1.0))
		else:
			style.bg_color = Color(0.14, 0.11, 0.09, 0.85) # Off retro socket
			style.border_color = pin_colors[i] if i < pin_colors.size() else Color(0.35, 0.28, 0.20)
			if i < led_labels.size():
				led_labels[i].add_theme_color_override("font_color", Color(0.72, 0.65, 0.52, 0.7))
				
	if tester_status:
		if current_led_index == 9:
			tester_status.text = "DIAGNOSTIK: 8/8 PIN PASS - WORKBENCH SIAP DIGUNAKAN"
			tester_status.add_theme_color_override("font_color", Color(0.95, 0.85, 0.45, 1.0))
		else:
			tester_status.text = "DIAGNOSTIK: MENGUJI KONTINUITAS PIN %d..." % max(1, current_led_index)
			tester_status.add_theme_color_override("font_color", Color(1.0, 0.76, 0.22, 1.0))

func _finish_loading() -> void:
	var packed_scene = ResourceLoader.load_threaded_get(target_scene_path) as PackedScene
	if packed_scene:
		get_tree().change_scene_to_packed(packed_scene)
	else:
		get_tree().change_scene_to_file(target_scene_path)
	
	load_completed.emit()
	
	# Smooth fade out
	var tw = create_tween()
	tw.tween_interval(0.1)
	if root:
		tw.tween_property(root, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_close_loading)

func _close_loading() -> void:
	visible = false
	target_scene_path = ""
