extends CanvasLayer
## HUD, menu pause, Game Over, dan Level Complete.

const UI := preload("res://scripts/ui/ui_kit.gd")
const SETTINGS := preload("res://scenes/ui/settings_panel.tscn")
const TOUCH := preload("res://scripts/ui/touch_controls.gd")

var _lives: Label
var _coins: Label
var _crystals: Label
var _crystal_icon: TextureRect
var _message: Label
var _title := ""
var _overlay: Control
var _touch: Node2D
var _finished := false
var _in_settings := false
var _settings_panel: Control
var _bar: Control
var _pause_button: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bar = Control.new()
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar)
	var frame := UI.picture(UI.art("hud_frame_kosong"), Vector2(330, 62))
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.position = Vector2(10, 8)
	_bar.add_child(frame)
	_lives = _counter(UI.art("hud_ikon_nyawa_hati"), 40)
	_coins = _counter(UI.art("hud_ikon_koin"), 138)
	_crystal_icon = UI.picture(UI.art("hud_ikon_kristal_biru"), Vector2(32, 32))
	_crystals = _counter(null, 236)
	_message = UI.label("", 22, Color("8fe8ff"))
	_message.add_theme_constant_override("outline_size", 6)
	_message.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(_message)
	_message.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_message.offset_top = 80
	_touch = TOUCH.new()
	add_child(_touch)
	_touch.visible = Game.show_touch_controls()
	var pause := UI.image_button("btn_pause", 58, toggle_pause)
	pause.focus_mode = Control.FOCUS_NONE
	add_child(pause)
	pause.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause.offset_left = -70
	pause.offset_right = -12
	pause.offset_top = 10
	pause.offset_bottom = 68
	_pause_button = pause
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	Game.stats_changed.connect(_refresh)
	_refresh()

func _apply_safe_area() -> void:
	var margins := Game.safe_margins()
	_bar.position.x = margins.x
	_pause_button.offset_left = -70.0 - margins.y
	_pause_button.offset_right = -12.0 - margins.y

func _counter(icon: Texture2D, x: float) -> Label:
	var picture := _crystal_icon if icon == null else UI.picture(icon, Vector2(32, 32))
	picture.position = Vector2(x, 23)
	_bar.add_child(picture)
	var label := UI.label("0", 24)
	label.position = Vector2(x + 40, 21)
	_bar.add_child(label)
	return label

func set_theme(theme: String) -> void:
	if theme == "forest":
		_crystal_icon.texture = UI.art("hud_ikon_kristal_merah")

func set_title(text: String) -> void:
	_title = text
	_refresh()
	show_message(text)

func _refresh() -> void:
	_lives.text = str(Game.lives)
	_coins.text = str(Game.coins)
	_crystals.text = "%d/%d" % [Game.crystals, Game.crystal_total]

func show_message(text: String) -> void:
	_message.text = text
	var tween := create_tween()
	_message.modulate.a = 1.0
	tween.tween_interval(2.5)
	tween.tween_property(_message, "modulate:a", 0.0, 0.5)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _finished:
			Game.go_to_menu() # tombol Back di Game Over / Level Selesai
		else:
			toggle_pause()
	elif what == NOTIFICATION_APPLICATION_PAUSED and not _overlay and not _finished:
		toggle_pause()

func toggle_pause() -> void:
	if _finished:
		return
	if _in_settings:
		_settings_panel._on_back() # Esc / Back menutup Pengaturan
		return
	if _overlay:
		_close_overlay()
		Audio.play("unpause")
		Audio.set_ducked(false)
		return
	Audio.play("pause")
	Audio.set_ducked(true)
	var panel := _open_panel("panel_jeda", Vector2(501, 500))
	var resume := UI.hotspot(panel, Rect2(0.284, 0.479, 0.446, 0.093), toggle_pause)
	UI.hotspot(panel, Rect2(0.284, 0.612, 0.446, 0.101), Game.start_level.bind(Game.current_level))
	UI.hotspot(panel, Rect2(0.284, 0.754, 0.446, 0.112), Game.go_to_menu)
	UI.hotspot(panel, Rect2(0.792, 0.780, 0.096, 0.091), toggle_pause)
	var mute := UI.picture(UI.art("btn_audio_mute"), Vector2.ZERO)
	UI.place(panel, mute, Rect2(0.118, 0.774, 0.102, 0.103))
	mute.visible = Game.muted or Game.volume <= 0.0
	UI.hotspot(panel, Rect2(0.125, 0.780, 0.088, 0.091), _toggle_mute.bind(mute))
	var settings := UI.image_button("btn_setting", 58, _open_settings)
	_overlay.add_child(settings)
	settings.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	settings.offset_left = -74
	settings.offset_top = -74
	settings.offset_right = -16
	settings.offset_bottom = -16
	resume.grab_focus()

func _toggle_mute(icon: Control) -> void:
	Game.muted = not (Game.muted or Game.volume <= 0.0)
	if not Game.muted and Game.volume <= 0.0:
		Game.volume = 0.8
	Game.apply_settings()
	Game.save_game()
	icon.visible = Game.muted

func _open_panel(image: String, size: Vector2) -> Control:
	get_tree().paused = true
	_touch.visible = false
	_overlay = Control.new()
	add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	_overlay.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := UI.picture(UI.art(image), size)
	center.add_child(panel)
	return panel

func _close_overlay() -> void:
	_overlay.queue_free()
	_overlay = null
	get_tree().paused = false
	_touch.visible = Game.show_touch_controls()

func _open_settings() -> void:
	# Lapisan gelap tetap tampil; hanya panel jeda yang disembunyikan.
	for i in range(1, _overlay.get_child_count()):
		_overlay.get_child(i).visible = false
	_in_settings = true
	var panel := SETTINGS.instantiate()
	add_child(panel)
	_settings_panel = panel
	panel.closed.connect(_on_settings_closed)

func _on_settings_closed() -> void:
	# Bangun ulang menu jeda.
	_in_settings = false
	_close_overlay()
	toggle_pause()

func show_game_over() -> void:
	if not _begin_end():
		return
	var panel := _open_panel("panel_game_over", Vector2(594, 500))
	UI.hotspot(panel, Rect2(0.157, 0.764, 0.298, 0.107), Game.go_to_menu)
	UI.hotspot(panel, Rect2(0.529, 0.764, 0.318, 0.107), Game.start_level.bind(Game.current_level)).grab_focus()

func show_level_complete() -> void:
	if not _begin_end():
		return
	var last := Game.current_level == Game.LEVELS.size() - 1
	var panel := _open_panel("panel_selesai", Vector2(640, 480))
	UI.place(panel, _centered("LEVEL SELESAI" if not last else "TAMAT", 25, Color("ffe7a3")), Rect2(0.28, 0.11, 0.44, 0.1))
	# Tiga kristal sebagai bintang: yang belum diraih digelapkan.
	var stars := 3 if Game.crystal_total == 0 else floori(3.0 * Game.crystals / Game.crystal_total)
	for i in 3:
		var star := UI.picture(UI.art("hud_ikon_kristal_biru"), Vector2.ZERO)
		if i >= stars:
			star.modulate = Color(0.2, 0.2, 0.3)
		UI.place(panel, star, Rect2(0.27 + i * 0.165, 0.26, 0.13, 0.24))
	UI.place(panel, _centered("Koin: %d      Kristal: %d/%d" % [Game.coins, Game.crystals, Game.crystal_total], 22), Rect2(0.15, 0.54, 0.7, 0.1))
	var menu := UI.image_button("btn_menu_utama", 58, Game.go_to_menu)
	UI.place(panel, menu, Rect2(0.13, 0.69, 0.35, 0.15))
	var next := UI.image_button("btn_main_lagi" if last else "btn_lanjut", 58,
			Game.start_level.bind(0 if last else Game.current_level + 1))
	UI.place(panel, next, Rect2(0.52, 0.69, 0.35, 0.15))
	next.grab_focus()

func _centered(text: String, size: int, color := Color("f4ecd0")) -> Label:
	var label := UI.label(text, size, color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func _begin_end() -> bool:
	if _finished:
		return false
	if _overlay:
		_close_overlay()
	_finished = true
	return true
