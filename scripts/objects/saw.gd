extends Area2D
## Gergaji berputar di lantai: lompati.

@onready var sprite: Sprite2D = $Sprite

func _physics_process(delta: float) -> void:
	sprite.rotation += delta * 7.0
	for body in get_overlapping_bodies():
		body.take_damage(global_position.x)
