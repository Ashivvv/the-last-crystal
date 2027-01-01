extends AnimatableBody2D
## Platform bergerak bolak-balik (horizontal atau vertikal).

@export var distance := 64.0
@export var period := 4.0
@export var axis := Vector2.RIGHT

var _start := Vector2.ZERO
var _time := 0.0

func _ready() -> void:
	_start = position

func set_theme(theme: String) -> void:
	if theme == "forest" or theme == "cursed":
		$Visual/Sprite.texture = preload("res://assets/sprites/props/hutan_platform_tipis.png")
	elif theme == "temple" or theme == "sky":
		var sprite: Sprite2D = $Visual/Sprite
		sprite.texture = load("res://assets/sprites/props/%s_platform.png" % ("kuil" if theme == "temple" else "langit"))
		var size := 96.0 / sprite.texture.get_width()
		sprite.scale = Vector2(size, size)
		sprite.position.y = -8.0 + sprite.texture.get_height() * size * 0.5

func _physics_process(delta: float) -> void:
	_time += delta
	position = _start + axis * sin(_time * TAU / period) * distance
