extends Node
## Buka uji_otomatis.tscn lalu tekan F6. Hasil muncul di panel Output.
## File simpanan dicadangkan dan dikembalikan setelah uji selesai.

var _failed := 0

func _ready() -> void:
	var had_save := FileAccess.file_exists(Game.SAVE_PATH)
	var backup := FileAccess.get_file_as_bytes(Game.SAVE_PATH) if had_save else PackedByteArray()

	for i in Game.LEVELS.size():
		await _test_level(i)

	var ending: Control = load("res://scenes/ui/ending.tscn").instantiate()
	add_child(ending)
	await get_tree().process_frame
	_check("Ending punya 3 tombol", ending.find_children("*", "Button", true, false).size() == 3)
	ending.queue_free()

	Audio.play_music("menu")
	Audio.play_music("forest")
	Audio.play_music("forest")
	await get_tree().create_timer(1.2).timeout
	var playing := 0
	for child in Audio.get_children():
		if child.bus == "Music" and child.playing:
			playing += 1
	_check("Hanya satu musik berbunyi setelah berpindah", playing == 1 and Audio.current_music == "forest")
	var old_music := Game.music_volume
	Game.music_volume = 0.0
	Game.apply_settings()
	_check("Volume musik 0 membisukan bus Music", AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	_check("Bus SFX tetap aktif", not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")) or Game.sfx_volume <= 0.0)
	Game.music_volume = old_music
	Game.apply_settings()

	Game.current_level = 0
	Game.unlocked = 1
	Game.coins = 3
	Game.complete_level()
	Game.unlocked = 1
	Game.load_game()
	_check("Level selesai membuka Level 2 dan tersimpan", Game.unlocked == 2)

	Game.coins = 4
	Game.lives = 3
	Game.save_checkpoint(Vector2(100, 200))
	Game.run = {}
	Game.load_game()
	Game.coins = 0
	Game.restore_run()
	_check("Checkpoint bertahan setelah dimuat ulang", Game.coins == 4 and Game.lives == 3 and Game.take_resume_position() == Vector2(100, 200))

	if had_save:
		var file := FileAccess.open(Game.SAVE_PATH, FileAccess.WRITE)
		file.store_buffer(backup)
		file.close()
	else:
		DirAccess.remove_absolute(Game.SAVE_PATH)
	Game.run = {}
	Game.load_game()
	print("=== SELESAI: %d gagal ===" % _failed)
	get_tree().quit(_failed)

func _test_level(index: int) -> void:
	Game.current_level = index
	Game.lives = Game.MAX_LIVES
	Game.taken = []
	Game.run = {}
	var level: Node = load(Game.LEVELS[index]).instantiate()
	add_child(level)
	for i in 60:
		await get_tree().physics_frame
	var player: CharacterBody2D = level.player
	_check("Level %d: Arven mendarat di tanah" % (index + 1), player.is_on_floor())
	player.die_and_respawn()
	player.die_and_respawn()
	_check("Level %d: dua duri sekaligus = 1 nyawa" % (index + 1), Game.lives == Game.MAX_LIVES - 1)

	var coin := _find(level, "pickup.gd", "coin")
	var before := Game.coins
	await _touch(player, coin)
	_check("Level %d: koin bisa diambil" % (index + 1), Game.coins == before + 1)
	var checkpoint := _find(level, "checkpoint.gd")
	var at := checkpoint.global_position
	await _touch(player, checkpoint)
	_check("Level %d: checkpoint aktif" % (index + 1), player.spawn_position == at)
	var portal := _find(level, "portal.gd")
	var last := _find(level, "pickup.gd", "last_crystal")
	if last:
		await _touch(player, portal)
		_check("Level %d: portal terkunci tanpa Kristal Terakhir" % (index + 1), not portal._used)
		player.global_position = level.player.spawn_position
		await _touch(player, last)
	await _touch(player, portal)
	_check("Level %d: portal menyelesaikan level" % (index + 1), portal._used)
	level.queue_free()
	await get_tree().process_frame
	Game.run = {}

func _find(level: Node, script: String, kind := "") -> Node2D:
	for child in level.entities.get_children():
		if child.get_script().resource_path.ends_with(script) and (kind == "" or child.kind == kind):
			return child
	return null

## Pindahkan Arven ke sebuah objek lalu tunggu fisika mendeteksinya.
func _touch(player: CharacterBody2D, target: Node2D) -> void:
	player.velocity = Vector2.ZERO
	player.global_position = target.global_position
	for i in 4:
		await get_tree().physics_frame

func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame

func _check(title: String, ok: bool) -> void:
	print(("LULUS  " if ok else "GAGAL  ") + title)
	if not ok:
		_failed += 1
