extends Area2D
## Gergaji berputar di lantai: lompati.

@onready var sprite: Sprite2D = $Sprite

## Jarak geser kiri-kanan dalam piksel (0 = diam).
var travel := 0.0
var _time := 0.0
@onready var _start_x := position.x

func _physics_process(delta: float) -> void:
	_time += delta
	position.x = _start_x + sin(_time * 2.2) * travel
	sprite.rotation += delta * 7.0
	for body in get_overlapping_bodies():
		body.take_damage(global_position.x)
