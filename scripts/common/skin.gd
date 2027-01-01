extends Node2D
## Pengganti visual: jika Sprite2D "Sprite" punya texture, placeholder disembunyikan.

func _ready() -> void:
	var sprite := get_node_or_null("Sprite") as Sprite2D
	var placeholder := get_node_or_null("Placeholder") as Node2D
	if sprite and placeholder:
		placeholder.visible = sprite.texture == null
