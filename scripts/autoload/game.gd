extends Node
## Autoload "Game": status permainan, penyimpanan, pengaturan, input, dan suara.

signal stats_changed
signal game_over
## Dikirim langsung oleh tombol lompat sentuh.
signal jump_pressed
## Tampilkan area sentuh dan indeks jari (diagnosis, tidak disimpan).
var touch_debug := false

const SAVE_PATH := "user://save.cfg"
const MAX_LIVES := 5
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const LEVELS: Array[String] = [
	"res://scenes/levels/level_1.tscn",
	"res://scenes/levels/level_2.tscn",
	"res://scenes/levels/level_3.tscn",
	"res://scenes/levels/level_4.tscn",
	"res://scenes/levels/level_5.tscn",
]

var lives := MAX_LIVES
var coins := 0
var crystals := 0
var crystal_total := 0
const MAP_VERSION := 4 # naikkan jika peta level diubah
var current_level := 0

var unlocked := 1
var best_coins: Array = [0, 0, 0, 0, 0]
var best_crystals: Array = [0, 0, 0, 0, 0]
var volume := 0.8
var fullscreen := false
var touch_mode := 0 # 0 = otomatis, 1 = selalu, 2 = mati
var muted := false
var music_volume := 0.8
var sfx_volume := 0.9
var effects_high := true
## Cuplikan permainan di checkpoint terakhir. Kosong = tidak ada.
var run: Dictionary = {}
var taken: Array = []
var _resume := false
## Menu utama langsung membuka Pilih Level (dipakai layar ending).
var open_level_select := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	load_game()
	apply_settings()

# --- Input (didaftarkan lewat kode agar mudah dibaca dan diubah) ---
func _setup_input() -> void:
	_add_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], -1.0)
	_add_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], 1.0)
	_add_action("jump", [KEY_SPACE, KEY_W, KEY_UP], [JOY_BUTTON_A], 0.0)
	_add_action("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START], 0.0)

func _add_action(action: String, keys: Array, buttons: Array, axis: float) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, 0.3)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
	for button in buttons:
		var joy := InputEventJoypadButton.new()
		joy.button_index = button
		InputMap.action_add_event(action, joy)
	if axis != 0.0:
		var motion := InputEventJoypadMotion.new()
		motion.axis = JOY_AXIS_LEFT_X
		motion.axis_value = axis
		InputMap.action_add_event(action, motion)

# --- Alur permainan ---
func start_level(index: int) -> void:
	current_level = clampi(index, 0, LEVELS.size() - 1)
	lives = MAX_LIVES
	coins = 0
	crystals = 0
	taken = []
	_resume = false
	clear_run()
	_change_scene(LEVELS[current_level])

func has_run() -> bool:
	return not run.is_empty()

## Lanjut dari checkpoint tersimpan.
func resume_run() -> void:
	if not has_run():
		return
	restore_run()
	_change_scene(LEVELS[current_level])

func restore_run() -> void:
	current_level = clampi(int(run.get("level", 0)), 0, LEVELS.size() - 1)
	lives = clampi(int(run.get("lives", MAX_LIVES)), 1, MAX_LIVES)
	coins = int(run.get("coins", 0))
	crystals = int(run.get("crystals", 0))
	taken = (run.get("taken", []) as Array).duplicate()
	_resume = true

## Dipakai level sekali saat dimuat: posisi lanjut, atau Vector2.ZERO.
func take_resume_position() -> Vector2:
	if not _resume or not has_run():
		return Vector2.ZERO
	_resume = false
	return run.get("position", Vector2.ZERO)

func save_checkpoint(at: Vector2) -> void:
	run = {"level": current_level, "position": at, "lives": lives, "coins": coins,
		"crystals": crystals, "version": MAP_VERSION, "taken": taken.duplicate()}
	save_game()

func clear_run() -> void:
	if not run.is_empty():
		run = {}
		save_game()

func go_to_ending() -> void:
	_change_scene("res://scenes/ui/ending.tscn")

func go_to_menu() -> void:
	_change_scene(MENU_SCENE)

func _change_scene(path: String) -> void:
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", path)

func add_coin() -> void:
	coins += 1
	play("coin")
	stats_changed.emit()

func add_crystal() -> void:
	crystals += 1
	play("crystal")
	stats_changed.emit()

func lose_life() -> void:
	if lives <= 0:
		return
	lives -= 1
	play("hurt")
	stats_changed.emit()
	if lives == 0:
		clear_run()
		game_over.emit()
	elif has_run() and int(run.get("level", -1)) == current_level:
		# Nyawa yang hilang tidak kembali walau game ditutup.
		run["lives"] = lives
		save_game()

func complete_level() -> void:
	best_coins[current_level] = maxi(best_coins[current_level], coins)
	best_crystals[current_level] = maxi(best_crystals[current_level], crystals)
	unlocked = clampi(maxi(unlocked, current_level + 2), 1, LEVELS.size())
	play("win")
	run = {}
	save_game()

# --- Penyimpanan ---
func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked", unlocked)
	config.set_value("progress", "best_coins", best_coins)
	config.set_value("progress", "best_crystals", best_crystals)
	config.set_value("settings", "volume", volume)
	config.set_value("settings", "fullscreen", fullscreen)
	config.set_value("settings", "touch_mode", touch_mode)
	config.set_value("settings", "muted", muted)
	config.set_value("settings", "music_volume", music_volume)
	config.set_value("settings", "sfx_volume", sfx_volume)
	config.set_value("settings", "effects_high", effects_high)
	config.set_value("run", "data", run)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Gagal menyimpan progres: %s" % error_string(error))

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	unlocked = clampi(int(config.get_value("progress", "unlocked", 1)), 1, LEVELS.size())
	var saved_coins: Array = config.get_value("progress", "best_coins", [])
	var saved_crystals: Array = config.get_value("progress", "best_crystals", [])
	# Simpanan lama (3 level) disalin, sisanya tetap 0.
	for i in mini(saved_coins.size(), best_coins.size()):
		best_coins[i] = int(saved_coins[i])
	for i in mini(saved_crystals.size(), best_crystals.size()):
		best_crystals[i] = int(saved_crystals[i])
	# Sudah menamatkan Level 3 di versi lama: buka Level 4.
	if saved_crystals.size() == 3 and unlocked == 3 and best_crystals[2] >= 1:
		unlocked = 4
	volume = float(config.get_value("settings", "volume", 0.8))
	fullscreen = bool(config.get_value("settings", "fullscreen", false))
	touch_mode = int(config.get_value("settings", "touch_mode", 0))
	muted = bool(config.get_value("settings", "muted", false))
	music_volume = float(config.get_value("settings", "music_volume", 0.8))
	sfx_volume = float(config.get_value("settings", "sfx_volume", 0.9))
	effects_high = bool(config.get_value("settings", "effects_high", true))
	var saved_run: Variant = config.get_value("run", "data", {})
	run = saved_run if saved_run is Dictionary else {}
	# Checkpoint dari peta lama bisa berada di dalam tembok: buang.
	var version := int(run.get("version", 0))
	# Versi 3 mengubah Level 1; versi 4 mengubah Level 3-5.
	var level := int(run.get("level", 0))
	if version < 2 or (version < 3 and level == 0) or (version < 4 and level >= 2):
		run = {}

func reset_progress() -> void:
	unlocked = 1
	best_coins = [0, 0, 0, 0, 0]
	best_crystals = [0, 0, 0, 0, 0]
	run = {}
	save_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

## Jarak aman kiri (x) dan kanan (y) akibat notch, dalam satuan viewport.
func safe_margins() -> Vector2:
	if not OS.has_feature("mobile"):
		return Vector2.ZERO
	var screen := Vector2(DisplayServer.screen_get_size())
	var safe := DisplayServer.get_display_safe_area()
	var ratio := get_viewport().get_visible_rect().size.x / maxf(screen.x, 1.0)
	return Vector2(maxf(safe.position.x, 0.0), maxf(screen.x - safe.end.x, 0.0)) * ratio

# --- Pengaturan ---
func apply_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(0, muted or volume <= 0.0)
	Audio.set_volumes(music_volume, sfx_volume)
	if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		var target := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		DisplayServer.window_set_mode(target)

func show_touch_controls() -> bool:
	if touch_mode == 1:
		return true
	if touch_mode == 2:
		return false
	return DisplayServer.is_touchscreen_available()

# --- Suara ---
func play(sound: String) -> void:
	Audio.play(sound)

# --- Efek visual sekali putar ---
const FX := {
	"dust": ["debu", 4, 0.4],
	"hit": ["hit_fx", 3, 0.7],
	"shine": ["kilau_fx", 4, 0.6],
	"crystal": ["kristal_fx", 4, 0.8],
}

var _fx_cache := {}

func _fx_frames(kind: String) -> SpriteFrames:
	if not _fx_cache.has(kind):
		var info: Array = FX[kind]
		var frames := SpriteFrames.new()
		frames.set_animation_loop("default", false)
		frames.set_animation_speed("default", 14.0)
		for i in info[1]:
			frames.add_frame("default", load("res://assets/sprites/fx/%s_%02d.png" % [info[0], i + 1]))
		_fx_cache[kind] = frames
	return _fx_cache[kind]

func effect(kind: String, at: Vector2) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = _fx_frames(kind)
	sprite.scale = Vector2.ONE * float(FX[kind][2])
	sprite.z_index = 5
	scene.add_child(sprite)
	sprite.global_position = at
	sprite.animation_finished.connect(sprite.queue_free)
	sprite.play("default")
