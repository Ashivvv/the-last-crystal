extends Node2D
## Dinding palsu: tampak padat (sedikit lebih terang) dan memudar saat didekati.

var player: Node2D
var _texture: Texture2D = preload("res://assets/sprites/tiles/hutan_isi.png")
var _tint := Color(1.12, 1.12, 1.12)

func set_theme(theme: String) -> void:
	if theme != "forest":
		_texture = preload("res://assets/sprites/tiles/gua_isi.png")
	if theme == "temple":
		_texture = preload("res://assets/sprites/tiles/kuil_isi.png")
	queue_redraw()

func _ready() -> void:
	z_index = 3

func _process(delta: float) -> void:
	if player == null:
		return
	var target := 0.2 if global_position.distance_to(player.global_position) < 90.0 else 1.0
	modulate.a = move_toward(modulate.a, target, delta * 4.0)

func _draw() -> void:
	draw_texture_rect(_texture, Rect2(-16, -16, 32, 32), false, _tint)
