extends Node2D
## Tombol sentuh Android (mendukung multi-sentuh).

func _ready() -> void:
	_make("move_left", preload("res://assets/sprites/ui/btn_kontrol_kiri.png"))
	_make("move_right", preload("res://assets/sprites/ui/btn_kontrol_kanan.png"))
	_make("jump", preload("res://assets/sprites/ui/btn_kontrol_lompat.png"))
	get_viewport().size_changed.connect(_layout)
	_layout()

func _make(action: String, texture: Texture2D) -> void:
	var button := TouchScreenButton.new()
	button.name = action
	button.action = action
	button.texture_normal = texture
	# Lompat tetap 0,6; tombol arah diperkecil.
	button.scale = Vector2(0.6, 0.6) if action == "jump" else Vector2(0.45, 0.45)
	# Jari bisa digeser dari tombol kiri ke kanan tanpa diangkat.
	button.passby_press = action != "jump"
	button.modulate.a = 0.75
	var shape := RectangleShape2D.new()
	shape.size = texture.get_size()
	button.shape = shape
	add_child(button)

func _layout() -> void:
	var view := get_viewport_rect().size
	# Posisi TouchScreenButton bertekstur dihitung dari sudut kiri atas.
	var margins := Game.safe_margins()
	get_node("move_left").position = Vector2(40 + margins.x, view.y - 103)
	get_node("move_right").position = Vector2(184 + margins.x, view.y - 103)
	get_node("jump").position = Vector2(view.x - 147 - margins.y, view.y - 147)
