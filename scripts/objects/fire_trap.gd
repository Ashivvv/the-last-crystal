extends Area2D
## Semburan api: menyala dan padam bergantian. Aman dilewati saat padam.

@export var on_time := 1.2
@export var off_time := 1.8

@onready var flame: Sprite2D = $Visual/Sprite
var time_offset := 0.0
var _time := 0.0
var _frames: Array[Texture2D] = []

func _ready() -> void:
	_time = time_offset
	for i in 6:
		_frames.append(load("res://assets/sprites/trap/api_%02d.png" % (i + 1)))

func _physics_process(delta: float) -> void:
	_time = fmod(_time + delta, on_time + off_time)
	var active := _time >= off_time
	var frame := 0                                   # padam
	if active:
		frame = 2 + int(_time * 10.0) % 2            # menyala penuh
	elif _time > off_time - 0.5:
		frame = 1                                    # peringatan
	elif _time < 0.3:
		frame = 4                                    # mereda
	flame.texture = _frames[frame]
	if active:
		for body in get_overlapping_bodies():
			body.take_damage(global_position.x)
