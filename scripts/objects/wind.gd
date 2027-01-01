extends Area2D
## Pusaran angin ke atas. Satu petak; beberapa petak membentuk kolom.

var _time := 0.0

func _physics_process(delta: float) -> void:
	_time += delta
	for body in get_overlapping_bodies():
		# Dorongan hanya sekali per frame walau menyentuh beberapa petak.
		if body.get_meta("wind_frame", -1) == Engine.get_physics_frames():
			continue
		body.set_meta("wind_frame", Engine.get_physics_frames())
		if body.velocity.y > -300.0:
			body.velocity.y = maxf(body.velocity.y - 2600.0 * delta, -300.0)
