extends Node2D
## Latar parallax: gambar digeser pelan mengikuti kamera.

const ART := {
	"cursed": preload("res://assets/sprites/bg/bg_level_4_terkutuk.png"),
	"sky": preload("res://assets/sprites/bg/bg_level_5_langit.png"),
	"forest": preload("res://assets/sprites/bg/bg_level_1_hutan.png"),
	"cave": preload("res://assets/sprites/bg/bg_level_2_gua.png"),
	"temple": preload("res://assets/sprites/bg/bg_level_3_kuil.png"),
}

const LAYERS := {
	"cursed": [],
	"sky": [],
	"forest": [[preload("res://assets/sprites/decor/mid_forest.png"), 0.22], [preload("res://assets/sprites/decor/near_forest.png"), 0.45]],
	"cave": [[preload("res://assets/sprites/decor/mid_cave.png"), 0.3]],
	"temple": [],
}
const LIGHT := {"cursed": Color(0.75, 0.45, 1.0), "sky": Color(1.0, 0.95, 0.75), "forest": Color(1.0, 0.95, 0.65), "cave": Color(0.45, 0.65, 1.0), "temple": Color(1.0, 0.75, 0.4)}

var theme_name := "forest"
var level_width := 3000.0

func setup(value: String, width: float) -> void:
	theme_name = value
	level_width = width

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var view := get_viewport_rect().size
	var texture: Texture2D = ART[theme_name]
	var factor := maxf(view.x / texture.get_width(), view.y / texture.get_height()) * 1.25
	var size := texture.get_size() * factor
	var camera := get_viewport().get_camera_2d()
	var progress := 0.0
	if camera:
		progress = clampf(camera.get_screen_center_position().x / level_width, 0.0, 1.0)
	var at := Vector2(-(size.x - view.x) * progress, (view.y - size.y) * 0.5)
	var tint := Color(0.85, 0.85, 0.9)
	if theme_name == "temple":
		tint = Color(0.65, 0.65, 0.7) # lebih gelap agar platform menonjol
	if theme_name == "cursed" or theme_name == "sky":
		tint = Color.WHITE
	draw_texture_rect(texture, Rect2(at, size), false, tint)
	# Berkas cahaya yang berdenyut pelan.
	var time := Time.get_ticks_msec() * 0.001 if Game.effects_high else 0.0
	for i in 3:
		var x := fposmod(i * 370.0 - progress * level_width * 0.12, view.x + 300.0) - 150.0
		var color: Color = LIGHT[theme_name]
		color.a = 0.055 + 0.02 * sin(time * 0.8 + i * 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 70, 0),
			Vector2(x - 40, view.y), Vector2(x - 180, view.y)]), color)
	# Lapisan parallax: makin dekat, makin cepat bergeser.
	var scroll := camera.get_screen_center_position().x if camera else 0.0
	for entry in LAYERS[theme_name]:
		var strip: Texture2D = entry[0]
		var offset := fposmod(-scroll * float(entry[1]), 960.0) - 960.0
		while offset < view.x:
			draw_texture(strip, Vector2(offset, view.y - 96.0 - strip.get_height() + 36.0), Color(0.7, 0.55, 0.95, 0.55) if theme_name == "cursed" else Color(1, 1, 1, 0.55))
			offset += 960.0
