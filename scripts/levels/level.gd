extends Node2D
## Membangun level dari LevelData: TileMapLayer, objek, pemain, dan HUD.

const TILE := 32
const PLAYER := preload("res://scenes/player/player.tscn")
const HUD := preload("res://scenes/ui/hud.tscn")
const DECOR := preload("res://scripts/levels/decor.gd")
const ATMOSPHERE := preload("res://scripts/levels/atmosphere.gd")
const TERRAIN_ART := preload("res://scripts/levels/terrain_art.gd")

## Karakter peta -> [scene, setengah tinggi (agar berdiri di lantai)].
const OBJECTS := {
	"c": [preload("res://scenes/objects/coin.tscn"), 16.0],
	"K": [preload("res://scenes/objects/crystal.tscn"), 16.0],
	"L": [preload("res://scenes/objects/last_crystal.tscn"), 16.0],
	"F": [preload("res://scenes/objects/checkpoint.tscn"), 20.0],
	"E": [preload("res://scenes/objects/portal.tscn"), 32.0],
	"^": [preload("res://scenes/objects/spikes.tscn"), 16.0],
	"T": [preload("res://scenes/objects/fire_trap.tscn"), 16.0],
	"S": [preload("res://scenes/objects/stalactite.tscn"), 16.0],
	"M": [preload("res://scenes/objects/moving_platform.tscn"), 16.0],
	"s": [preload("res://scenes/enemies/slime.tscn"), 10.0],
	"m": [preload("res://scenes/enemies/mushroom.tscn"), 14.0],
	"b": [preload("res://scenes/enemies/bat.tscn"), 16.0],
	"g": [preload("res://scenes/enemies/golem.tscn"), 22.0],
	"v": [preload("res://scenes/enemies/bat.tscn"), 16.0],
	"w": [preload("res://scenes/enemies/bat.tscn"), 16.0],
	"N": [preload("res://scenes/objects/moving_platform.tscn"), 16.0],
	"V": [preload("res://scenes/objects/moving_platform.tscn"), 16.0],
	"X": [preload("res://scenes/objects/crumbling.tscn"), 32.0],
	"H": [preload("res://scenes/objects/fake_wall.tscn"), 16.0],
	"C": [preload("res://scenes/objects/chest.tscn"), 16.0],
	"U": [preload("res://scenes/objects/wind.tscn"), 16.0],
	"Y": [preload("res://scenes/objects/moving_platform.tscn"), 16.0],
	"G": [preload("res://scenes/objects/saw.tscn"), 8.0],
	"Z": [preload("res://scenes/objects/saw.tscn"), 8.0], # gergaji bergerak
}

## Keluarga aset yang dipakai objek pada tema baru.
const ART_THEME := {"cursed": "forest", "sky": "temple"}

const THEMES := {
	"cursed": [Color("3b2b4d"), Color("8a5fd0"), Color("6a5a7a")],
	"sky": [Color("8c8ba6"), Color("f0d58a"), Color("b0aac0")],
	"forest": [Color("5b4330"), Color("5fae4e"), Color("8a8f7a")],
	"cave": [Color("2c2752"), Color("6c63d9"), Color("4b7fc4")],
	"temple": [Color("6b5a43"), Color("e0bd66"), Color("8f7a55")],
}

@export var data: Resource

@onready var terrain: TileMapLayer = $Terrain
@onready var entities: Node2D = $Entities
@onready var background = $Background/Art

var player: CharacterBody2D
var hud
var _portals: Array = []
var _needs_last_crystal := false
var _level_height := 0.0
var _resume_at := Vector2.ZERO

func _ready() -> void:
	terrain.tile_set = _make_tile_set()
	var spawn := Vector2(64, 64)
	var objects: Array = []
	var width := 0
	for row in data.rows.size():
		var line: String = data.rows[row]
		width = maxi(width, line.length())
		for column in line.length():
			var symbol := line[column]
			var cell := Vector2i(column, row)
			if symbol == "#":
				terrain.set_cell(cell, 0, Vector2i(0, 0))
			elif symbol == "=":
				terrain.set_cell(cell, 0, Vector2i(1, 0))
			elif symbol == "P":
				spawn = Vector2(column * TILE + 16.0, (row + 1) * TILE - 20.0)
			elif OBJECTS.has(symbol):
				objects.append([symbol, column, row])
				if symbol == "L":
					_needs_last_crystal = true

	# TileMapLayer hanya untuk tabrakan; tampilannya digambar oleh TerrainArt.
	terrain.self_modulate.a = 0.0
	var art := TERRAIN_ART.new()
	art.terrain = terrain
	art.theme_name = data.theme
	add_child(art)
	move_child(art, terrain.get_index() + 1)

	_resume_at = Game.take_resume_position()
	Game.crystal_total = 0
	for item in objects:
		if item[0] == "K" or item[0] == "L":
			Game.crystal_total += 1
	var decor := DECOR.new()
	decor.rows = data.rows
	decor.theme_name = data.theme
	add_child(decor)
	var atmosphere := ATMOSPHERE.new()
	atmosphere.theme_name = data.theme
	add_child(atmosphere)
	Audio.play_music(data.theme)
	Audio.play_ambience("forest" if data.theme == "cursed" else data.theme)

	for item in objects:
		_spawn(item[0], item[1], item[2])

	_add_wind_art()

	var level_size := Vector2(width * TILE, data.rows.size() * TILE)
	_add_wall(-16.0, level_size.y)
	_add_wall(level_size.x + 16.0, level_size.y)

	player = PLAYER.instantiate()
	if _resume_at != Vector2.ZERO:
		spawn = _resume_at
	player.position = spawn
	player.spawn_position = spawn
	player.fall_limit = level_size.y + 64.0
	entities.add_child(player)
	player.camera.limit_left = 0
	player.camera.limit_top = 0
	player.camera.limit_right = int(level_size.x)
	player.camera.limit_bottom = int(level_size.y)
	_level_height = level_size.y
	get_viewport().size_changed.connect(_update_camera)
	_update_camera()
	player.camera.reset_smoothing()

	for child in entities.get_children():
		if "player" in child:
			child.player = player

	background.setup(data.theme, level_size.x)
	hud = HUD.instantiate()
	add_child(hud)
	hud.set_title(data.title)
	hud.set_theme(ART_THEME.get(data.theme, data.theme))
	Game.game_over.connect(_on_game_over)

func _spawn(symbol: String, column: int, row: int) -> void:
	var info: Array = OBJECTS[symbol]
	var id := "%d,%d" % [column, row]
	if (symbol == "c" or symbol == "K" or symbol == "L" or symbol == "C") and Game.taken.has(id):
		return # sudah diambil sebelum checkpoint
	var node: Node2D = info[0].instantiate()
	node.position = Vector2(column * TILE + 16.0, (row + 1) * TILE - info[1])
	node.set_meta("cell", id)
	if symbol == "T":
		node.time_offset = float(column % 3)
	# Varian diatur sebelum node masuk ke scene.
	if symbol == "v":
		node.pattern = 1
		node.patrol_distance = 64.0
	elif symbol == "w":
		node.pattern = 2
		node.patrol_distance = 112.0
	elif symbol == "N":
		node.distance = 96.0
		node.period = 3.2
	elif symbol == "V":
		node.axis = Vector2.DOWN
		node.distance = 48.0
		node.period = 3.5
	elif symbol == "Y":
		node.axis = Vector2.DOWN
		node.distance = 96.0
		node.period = 5.0
	if symbol == "Z":
		node.travel = 48.0
	if symbol == "X":
		var line: String = data.rows[row]
		var start := column
		while start > 0 and line[start - 1] == "X":
			start -= 1
		var end := column
		while end + 1 < line.length() and line[end + 1] == "X":
			end += 1
		node.segment = column - start
		node.segments = end - start + 1
	entities.add_child(node)
	if node.has_method("set_theme"):
		node.set_theme(data.theme if symbol in ["H", "M", "N", "V", "Y"] else ART_THEME.get(data.theme, data.theme))
	if symbol == "E":
		node.locked = _needs_last_crystal
		node.entered.connect(_on_portal_entered)
		_portals.append(node)
		if Game.taken.any(_is_last_crystal_cell):
			node.locked = false
	elif symbol == "F" and node.position.is_equal_approx(_resume_at):
		node.activate_silently()
	elif symbol == "L":
		node.collected.connect(_on_last_crystal)

func _is_last_crystal_cell(id: String) -> bool:
	var parts := id.split(",")
	if parts.size() != 2:
		return false
	var line: String = data.rows[int(parts[1])]
	return line[int(parts[0])] == "L"

## Layar tinggi (mis. tablet 4:3): tanah tetap di bawah, langit bertambah di atas.
func _update_camera() -> void:
	var view := get_viewport().get_visible_rect().size
	player.camera.limit_top = mini(0, int(_level_height - view.y / player.camera.zoom.y))

func _on_last_crystal(_kind: String) -> void:
	for portal in _portals:
		portal.call_deferred("unlock")
	hud.show_message("Kristal Terakhir ditemukan! Portal terbuka.")

func _on_portal_entered() -> void:
	Audio.play("portal")
	Game.complete_level()
	player.celebrate()
	var tween := create_tween()
	tween.tween_interval(1.2)
	if Game.current_level == Game.LEVELS.size() - 1:
		tween.tween_callback(Game.go_to_ending)
	else:
		tween.tween_callback(hud.show_level_complete)

func _on_game_over() -> void:
	Audio.play("gameover")
	hud.call_deferred("show_game_over")

## Satu pusaran bergambar untuk tiap kolom angin (lebar 2 petak).
func _add_wind_art() -> void:
	var frames := SpriteFrames.new()
	frames.set_animation_speed("default", 9.0)
	for i in 4:
		frames.add_frame("default", load("res://assets/sprites/trap/angin_%02d.png" % (i + 1)))
	var texture := frames.get_frame_texture("default", 0)
	for row in data.rows.size():
		for column in data.rows[row].length():
			var top: bool = data.rows[row][column] == "U" and (row == 0 or data.rows[row - 1][column] != "U")
			if not top or (column > 0 and data.rows[row][column - 1] == "U"):
				continue
			var length := 1
			while row + length < data.rows.size() and data.rows[row + length][column] == "U":
				length += 1
			var sprite := AnimatedSprite2D.new()
			sprite.sprite_frames = frames
			sprite.position = Vector2((column + 1) * TILE, (row + length * 0.5) * TILE)
			sprite.scale = Vector2(104.0 / texture.get_width(), (length * TILE + 32.0) / texture.get_height())
			sprite.modulate.a = 0.65
			add_child(sprite)
			sprite.play("default")

func _add_wall(x: float, height: float) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(32.0, height + 600.0)
	shape.shape = rectangle
	body.add_child(shape)
	body.position = Vector2(x, height * 0.5 - 300.0)
	add_child(body)

func _make_tile_set() -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE, TILE)
	tile_set.add_physics_layer()
	tile_set.set_physics_layer_collision_layer(0, 1)
	var source := TileSetAtlasSource.new()
	source.texture = _placeholder_atlas()
	source.texture_region_size = Vector2i(TILE, TILE)
	source.create_tile(Vector2i(0, 0))
	source.create_tile(Vector2i(1, 0))
	tile_set.add_source(source, 0)
	var box := PackedVector2Array([Vector2(-16, -16), Vector2(16, -16), Vector2(16, 16), Vector2(-16, 16)])
	for x in 2:
		var tile := source.get_tile_data(Vector2i(x, 0), 0)
		tile.add_collision_polygon(0)
		tile.set_collision_polygon_points(0, 0, box)
		tile.set_collision_polygon_one_way(0, 0, x == 1)
	return tile_set

func _placeholder_atlas() -> ImageTexture:
	var colors: Array = THEMES[data.theme]
	var image := Image.create(TILE * 2, TILE, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(0, 0, 32, 32), colors[0])
	image.fill_rect(Rect2i(0, 0, 32, 5), colors[1])
	image.fill_rect(Rect2i(6, 12, 8, 4), colors[0].darkened(0.3))
	image.fill_rect(Rect2i(18, 22, 9, 4), colors[0].darkened(0.3))
	image.fill_rect(Rect2i(32, 0, 32, 12), colors[2])
	image.fill_rect(Rect2i(32, 0, 32, 3), colors[1])
	return ImageTexture.create_from_image(image)
