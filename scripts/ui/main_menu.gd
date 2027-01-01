extends Control
## Menu utama dan pemilihan level.

const UI := preload("res://scripts/ui/ui_kit.gd")
const SETTINGS := preload("res://scenes/ui/settings_panel.tscn")
const NAMES := ["Hutan Misterius", "Gua Kristal", "Kuil Kristal Kuno", "Hutan Kristal Terkutuk", "Benteng Kristal Langit"]

var _page: Control
var _settings: Control
var _on_main := true
var _confirm_reset := false

func _ready() -> void:
	get_tree().paused = false
	Audio.play_music("menu")
	Audio.play_ambience("")
	_ready_background()
	_show_main()
	if Game.open_level_select:
		Game.open_level_select = false
		_show_levels()

func _ready_background() -> void:
	# Latar hutan bergaya lukisan, tetap memenuhi seluruh layar.
	var background := UI.picture(load("res://assets/sprites/bg/bg_menu_utama.png"), Vector2.ZERO)
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.z_index = -20

func _clear_page() -> void:
	_on_main = false
	if _page:
		_page.queue_free()
	_page = Control.new()
	_page.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_page)
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _new_page() -> VBoxContainer:
	_clear_page()
	return UI.center_box(_page)

func _show_main() -> void:
	_clear_page()
	_on_main = true

	# Logo dan semua tombol tetap berada di tengah; tombol memakai satu gaya UI.
	var center := CenterContainer.new()
	_page.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 320
	center.add_child(box)
	var logo := UI.picture(UI.art("logo"), Vector2(300, 170))
	box.add_child(logo)
	box.add_child(UI.picture(UI.art("artset/divider_crystal"), Vector2(280, 34)))

	var play_text := "LANJUTKAN" if Game.has_run() else "MULAI PETUALANGAN"
	var play := UI.button(play_text, _continue)
	box.add_child(play)
	if Game.has_run():
		box.add_child(UI.label("Checkpoint: Level %d" % (int(Game.run.get("level", 0)) + 1), 14))

	box.add_child(UI.button("PILIH LEVEL", _show_levels))
	box.add_child(UI.button("PENGATURAN", _show_settings))
	if not OS.has_feature("web"):
		box.add_child(UI.button("KELUAR", get_tree().quit))
	play.grab_focus()

func _continue() -> void:
	if Game.has_run():
		Game.resume_run()
	else:
		Game.start_level(Game.unlocked - 1)

func _show_levels() -> void:
	_confirm_reset = false
	var box := _new_page()
	var heading := UI.label("PILIH LEVEL", 30)
	heading.custom_minimum_size = Vector2(440, 42)
	box.add_child(heading)
	for i in NAMES.size():
		var text := "%d. %s" % [i + 1, NAMES[i]]
		var button := UI.button(text, Game.start_level.bind(i))
		button.disabled = i >= Game.unlocked
		if button.disabled:
			button.text = "%d. Terkunci" % (i + 1)
		button.custom_minimum_size = Vector2(440, 50)
		box.add_child(button)
	var reset := UI.button("Hapus Progres", func() -> void: pass)
	reset.pressed.connect(_reset.bind(reset))
	box.add_child(reset)
	var back := UI.button("KEMBALI", _show_main)
	box.add_child(back)
	back.grab_focus()

## Perlu dua kali tekan agar progres tidak terhapus tanpa sengaja.
func _reset(button: Button) -> void:
	if not _confirm_reset:
		_confirm_reset = true
		button.text = "Yakin? Tekan lagi"
		return
	Game.reset_progress()
	_show_levels()

func _show_settings() -> void:
	if _page:
		_page.visible = false
	var panel := SETTINGS.instantiate()
	add_child(panel)
	_settings = panel
	_on_main = false
	panel.closed.connect(_show_main)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(_settings) and not _settings.is_queued_for_deletion():
			_settings._on_back()
		elif _on_main:
			get_tree().quit()
		else:
			_show_main()
