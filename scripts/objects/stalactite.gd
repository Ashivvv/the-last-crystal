extends Area2D
## Stalaktit: bergetar saat pemain di bawahnya, jatuh, lalu muncul lagi.

@onready var visual: Node2D = $Visual
var player: Node2D
var _start := Vector2.ZERO
var _state := 0 # 0 diam, 1 bergetar, 2 jatuh, 3 menunggu muncul
var _timer := 0.0
var _speed := 0.0

func _ready() -> void:
	_start = position

func _physics_process(delta: float) -> void:
	_timer += delta
	if _state == 0 and player:
		var offset := player.global_position - global_position
		if absf(offset.x) < 48.0 and offset.y > 0.0 and offset.y < 320.0:
			_set_state(1)
	elif _state == 1:
		visual.position.x = sin(_timer * 60.0) * 2.0
		if _timer > 0.5:
			visual.position.x = 0.0
			_speed = 0.0
			_set_state(2)
	elif _state == 2:
		_speed += 900.0 * delta
		position.y += _speed * delta
		if _timer > 1.0:
			visible = false
			_set_state(3)
	elif _state == 3 and _timer > 2.5:
		position = _start
		visible = true
		_set_state(0)
	if _state != 3:
		for body in get_overlapping_bodies():
			body.take_damage(global_position.x)

func _set_state(value: int) -> void:
	_state = value
	_timer = 0.0
