extends Control
## Pengaturan volume, layar penuh, dan kontrol sentuh.

signal closed

const UI := preload("res://scripts/ui/ui_kit.gd")
const TOUCH_NAMES := ["Otomatis", "Selalu", "Mati"]

var _touch_button: Button

func _ready() -> void:
	var box := UI.center_box(self)
	box.add_child(UI.label("PENGATURAN", 30))
	_slider(box, "Utama", Game.volume, _on_volume)
	_slider(box, "Musik", Game.music_volume, _on_music)
	_slider(box, "Efek", Game.sfx_volume, _on_sfx)
	var effects := CheckButton.new()
	effects.text = "Dekorasi & partikel"
	effects.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	effects.button_pressed = Game.effects_high
	effects.toggled.connect(_on_effects)
	box.add_child(effects)
	if not OS.has_feature("mobile"):
		var check := CheckButton.new()
		check.text = "Layar penuh"
		check.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		check.button_pressed = Game.fullscreen
		check.toggled.connect(_on_fullscreen)
		box.add_child(check)
	_touch_button = UI.button("", _on_touch)
	box.add_child(_touch_button)
	_refresh()
	var back := UI.button("KEMBALI", _on_back)
	box.add_child(back)
	back.grab_focus()

func _on_volume(value: float) -> void:
	Game.volume = value
	Game.muted = false
	Game.apply_settings()

func _slider(box: VBoxContainer, title: String, value: float, changed: Callable) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var label := UI.label(title, 18)
	label.custom_minimum_size = Vector2(80, 0)
	row.add_child(label)
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(220, 30)
	slider.value_changed.connect(changed)
	row.add_child(slider)
	box.add_child(row)

func _on_music(value: float) -> void:
	Game.music_volume = value
	Game.apply_settings()

func _on_sfx(value: float) -> void:
	Game.sfx_volume = value
	Game.apply_settings()
	Game.play("coin") # contoh bunyi

func _on_effects(value: bool) -> void:
	Game.effects_high = value

func _on_fullscreen(value: bool) -> void:
	Game.fullscreen = value
	Game.apply_settings()

func _on_touch() -> void:
	Game.touch_mode = (Game.touch_mode + 1) % 3
	_refresh()

func _refresh() -> void:
	_touch_button.text = "Kontrol : " + TOUCH_NAMES[Game.touch_mode]

func _on_back() -> void:
	Game.save_game()
	closed.emit()
	queue_free()
