extends Area2D
## Koin, kristal, atau Kristal Terakhir.

signal collected(kind: String)

@export_enum("coin", "crystal", "last_crystal", "chest") var kind := "coin"

@onready var visual: Node2D = $Visual
var _time := 0.0
var _taken := false

func _ready() -> void:
	_time = position.x * 0.01
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta
	visual.position.y = sin(_time * 3.0) * 3.0

func set_theme(theme: String) -> void:
	if kind == "crystal" and theme == "forest":
		$Visual/Sprite.texture = preload("res://assets/sprites/ui/hud_ikon_kristal_merah.png")

func _on_body_entered(_body: Node2D) -> void:
	if _taken:
		return
	_taken = true
	Game.taken.append(get_meta("cell", ""))
	if kind == "chest":
		for i in 5:
			Game.add_coin()
		Game.effect("shine", global_position)
	elif kind == "coin":
		Game.add_coin()
		Game.effect("shine", global_position)
	else:
		Game.add_crystal()
		Game.effect("crystal", global_position)
	collected.emit(kind)

	queue_free()
