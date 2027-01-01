extends Node2D
## Dekorasi di belakang dunia. Hanya diletakkan di tanah yang bebas objek/jebakan.

const DIR := "res://assets/sprites/decor/"
const SETS := {
	"cursed": ["root", "mushroom_glow", "rune_stone", "fern", "mushroom_glow"],
	"sky": ["temple_rubble", "ruin_column", "temple_pillar", "temple_rubble"],
	"forest": ["fern", "mushroom_glow", "root", "fern", "rune_stone", "ruin_column"],
	"cave": ["cave_rock", "mushroom_glow", "cave_rock", "cave_rock"],
	"temple": ["temple_rubble", "temple_pillar", "temple_rubble", "rune_stone"],
}

var rows := PackedStringArray()
var theme_name := "forest"
var _sway: Array[Sprite2D] = []
var _float: Array[Sprite2D] = []
var _glows: Array[Sprite2D] = []
var _random := RandomNumberGenerator.new()
var _time := 0.0

func _ready() -> void:
	z_index = -1
	# Latar kuil dan langit sudah penuh detail: tanpa dekorasi tambahan.
	if theme_name == "temple" or theme_name == "sky":
		return
	_random.seed = hash(theme_name) # susunan sama setiap kali dimuat
	var names: Array = SETS[theme_name]
	var width := rows[0].length()
	var column := 2
	var index := 0
	while column < width - 2:
		var row := _surface_row(column)
		if row >= 0:
			_place(names[index % names.size()], column, row)
			index += 1
			column += _random.randi_range(4, 6)
		else:
			column += 1
	if theme_name == "forest" or theme_name == "cursed":
		_add_vines()
	elif theme_name == "temple" or theme_name == "sky":
		for x in range(10, width - 5, 17):
			var crystal := _sprite("res://assets/sprites/props/klaster_kristal_biru.png",
				Vector2(x * 32.0, _random.randf_range(130.0, 230.0)), 0.3)
			# Redup dan tinggi di udara agar tidak dikira kristal yang bisa diambil.
			crystal.modulate = Color(0.75, 0.6, 1.0, 0.4)
			_float.append(crystal)
			_add_glow(crystal.position, Color(0.6, 0.4, 1.0, 0.22), 1.3)

## Baris permukaan tanah yang lebarnya 3 petak dan tidak ada apa pun di atasnya.
func _surface_row(column: int) -> int:
	for row in range(2, rows.size()):
		if rows[row][column] != "#" or rows[row - 1][column] != ".":
			continue
		var clear := true
		for x in range(column - 1, column + 2):
			if rows[row][x] != "#" or rows[row - 1][x] != "." or rows[row - 2][x] != ".":
				clear = false
		if clear:
			return row
	return -1

func _place(kind: String, column: int, row: int) -> void:
	var sprite := _sprite(DIR + kind + ".png", Vector2.ZERO, 1.0)
	var height := sprite.texture.get_height()
	sprite.position = Vector2(column * 32.0 + 16.0, row * 32.0 + 3.0)
	sprite.offset = Vector2(0.0, -height * 0.5) # titik putar di dasar
	sprite.modulate = Color(0.82, 0.82, 0.88) # sedikit redup: ini latar, bukan rintangan
	if theme_name == "cursed":
		sprite.modulate = Color(0.68, 0.55, 0.95)
	elif theme_name == "sky":
		sprite.modulate = Color(1.1, 1.05, 0.95, 0.9)
	if kind == "fern":
		_sway.append(sprite)
	elif kind == "mushroom_glow":
		_add_glow(sprite.position + Vector2(0, -18), Color(0.3, 1.0, 0.85, 0.35), 0.8)
	elif kind == "temple_pillar":
		_add_glow(sprite.position + Vector2(0, -150), Color(1.0, 0.75, 0.35, 0.3), 1.4)
	elif kind == "rune_stone":
		_add_glow(sprite.position + Vector2(0, -20), Color(0.4, 1.0, 0.8, 0.2), 0.7)

func _add_vines() -> void:
	for row in range(1, rows.size() - 3):
		for column in rows[row].length():
			var open_below := rows[row][column] == "=" and rows[row + 1][column] == "." and rows[row + 2][column] == "."
			if open_below and column % 2 == 0:
				var vine := _sprite("res://assets/sprites/props/sulur_gantung.png", Vector2(column * 32.0 + 16.0, row * 32.0 + 8.0), 1.0)
				vine.scale = Vector2.ONE * (52.0 / vine.texture.get_height())
				vine.offset = Vector2(0.0, vine.texture.get_height() * 0.5)
				vine.modulate = Color(0.7, 0.8, 0.7, 0.8)
				_sway.append(vine)

func _sprite(path: String, at: Vector2, size: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.position = at
	sprite.scale = Vector2.ONE * size
	add_child(sprite)
	return sprite

func _add_glow(at: Vector2, color: Color, size: float) -> void:
	var glow := _sprite(DIR + "glow.png", at, size)
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = additive
	glow.modulate = color
	glow.set_meta("alpha", color.a)
	_glows.append(glow)

func _process(delta: float) -> void:
	if not Game.effects_high:
		return
	_time += delta
	for i in _sway.size():
		_sway[i].rotation = sin(_time * 1.6 + i) * 0.06
	for i in _float.size():
		_float[i].offset.y = sin(_time * 1.2 + i * 2.0) * 22.0
	for i in _glows.size():
		_glows[i].modulate.a = float(_glows[i].get_meta("alpha")) * (0.8 + 0.2 * sin(_time * 2.2 + i))
