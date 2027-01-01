extends Area2D

@onready var visual: Node2D = $Visual
var _active := false

func _ready() -> void:
	visual.modulate = Color(0.5, 0.5, 0.55)
	body_entered.connect(_on_body_entered)

## Dipanggil saat permainan dilanjutkan dari checkpoint ini.
func activate_silently() -> void:
	_active = true
	visual.modulate = Color.WHITE

func _on_body_entered(body: Node2D) -> void:
	if _active:
		return
	_active = true
	body.spawn_position = global_position
	visual.modulate = Color.WHITE
	Game.play("checkpoint")
	Game.save_checkpoint(global_position)
