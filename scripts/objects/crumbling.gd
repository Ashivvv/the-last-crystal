extends StaticBody2D
## Platform retak: bergetar setelah diinjak, runtuh, lalu muncul lagi.

const DELAY := 0.5
const RESPAWN := 2.5
const ART := [preload("res://assets/sprites/trap/retak_01.png"), preload("res://assets/sprites/trap/retak_02.png"), preload("res://assets/sprites/trap/retak_03.png")]

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var sensor: Area2D = $Sensor
var _state := 0 # 0 utuh, 1 bergetar, 2 runtuh
var _timer := 0.0
var segment := 0  # urutan petak dalam deretan
var segments := 1 # panjang deretan

func _physics_process(delta: float) -> void:
	_timer += delta
	if _state == 0:
		for body in sensor.get_overlapping_bodies():
			if body.is_on_floor():
				_set_state(1)
				Game.play("crumble")
				return
	elif _state == 1 and _timer >= DELAY:
		shape.set_deferred("disabled", true)
		_set_state(2)
	elif _state == 2 and _timer >= RESPAWN:
		shape.set_deferred("disabled", false)
		_set_state(0)
	queue_redraw()

func _set_state(value: int) -> void:
	_state = value
	_timer = 0.0

func _draw() -> void:
	if _state == 2 and _timer > 0.35:
		return
	var offset := Vector2.ZERO
	var tint := Color.WHITE
	if _state == 1:
		offset.x = sin(_timer * 70.0) * 2.0
	elif _state == 2:
		offset.y = _timer * _timer * 500.0
		tint.a = 1.0 - _timer / 0.35
	var texture: Texture2D = ART[_state]
	# Tiap petak hanya menggambar bagiannya dari satu gambar platform.
	var part := texture.get_width() / float(segments)
	var height := minf(32.0 * segments * texture.get_height() / texture.get_width(), 34.0)
	draw_texture_rect_region(texture, Rect2(offset + Vector2(-16, -3), Vector2(32, height)),
			Rect2(segment * part, 0, part, texture.get_height()), tint)
