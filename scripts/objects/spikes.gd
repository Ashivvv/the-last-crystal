extends Area2D

func set_theme(theme: String) -> void:
	if theme != "forest":
		$Visual/Sprite.texture = preload("res://assets/sprites/props/duri_gua_3_kristal.png")

func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		body.die_and_respawn()
