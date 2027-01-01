extends Node2D
## Visual Arven. Animasi: idle, run, jump, fall, hurt, victory.

@onready var sprite: AnimatedSprite2D = $Sprite

func update_visual(state: String, facing: float) -> void:
	scale = Vector2(facing, 1.0)
	if sprite.animation != StringName(state):
		sprite.play(state)
