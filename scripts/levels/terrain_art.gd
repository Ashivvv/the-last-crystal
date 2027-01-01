extends Node2D
## Menggambar aset tileset di atas tabrakan TileMapLayer.

const ART := {
	"forest": [preload("res://assets/sprites/tiles/hutan_atas.png"), preload("res://assets/sprites/tiles/hutan_isi.png"), preload("res://assets/sprites/props/hutan_platform_tipis.png")],
	"cave": [preload("res://assets/sprites/tiles/gua_atas.png"), preload("res://assets/sprites/tiles/gua_isi.png"), preload("res://assets/sprites/props/gua_platform_tengah.png")],
	"temple": [preload("res://assets/sprites/tiles/kuil_atas.png"), preload("res://assets/sprites/tiles/kuil_isi.png"), preload("res://assets/sprites/props/kuil_platform.png")],
	"sky": [preload("res://assets/sprites/tiles/langit_atas.png"), preload("res://assets/sprites/tiles/langit_isi.png"), preload("res://assets/sprites/props/langit_platform.png")],
}

const TINTS := {"cursed": Color(0.5, 0.55, 0.72)}

var terrain: TileMapLayer
var theme_name := "forest"

func _draw() -> void:
	var forest := theme_name == "forest" or theme_name == "cursed"
	var art: Array = ART["forest" if forest else theme_name]
	var tint: Color = TINTS.get(theme_name, Color.WHITE)
	for cell: Vector2i in terrain.get_used_cells():
		var at := Vector2(cell) * 32.0
		var left := cell + Vector2i.LEFT
		if terrain.get_cell_atlas_coords(cell).x == 0:
			var above := cell + Vector2i.UP
			if terrain.get_cell_source_id(above) != -1 and terrain.get_cell_atlas_coords(above).x == 0:
				if theme_name == "temple" or theme_name == "sky":
					_draw_quarter(art[1], at, Vector2(cell.x % 2, cell.y % 2))
				else:
					draw_texture_rect(art[1], Rect2(at, Vector2(32, 32)), false, tint)
			elif theme_name == "temple":
				# Bagian tengah gambar saja, agar tepinya tidak tampak bergerigi.
				draw_texture_rect_region(art[0], Rect2(at, Vector2(32, 32)), Rect2(10, 5, 44, 58))
			elif theme_name == "sky":
				_draw_quarter(art[0], at, Vector2(cell.x % 2, 0))
			elif forest:
				draw_texture_rect(art[0], Rect2(at + Vector2(0, -8), Vector2(32, 40)), false, tint)
			else:
				draw_texture_rect(art[0], Rect2(at + Vector2(0, -2), Vector2(32, 34)), false, tint)
		elif terrain.get_cell_source_id(left) == -1 or terrain.get_cell_atlas_coords(left).x != 1:
			# Sel pertama sebuah platform: gambar satu aset selebar deretannya.
			var length := 1
			while terrain.get_cell_source_id(cell + Vector2i(length, 0)) != -1 and terrain.get_cell_atlas_coords(cell + Vector2i(length, 0)).x == 1:
				length += 1
			var top := -8.0 if forest else -5.0
			draw_texture_rect(art[2], Rect2(at + Vector2(-2, top), Vector2(length * 32 + 4, 30)), false, tint)

## Satu gambar ubin dibagi ke 2x2 petak agar tidak terlihat berulang-ulang.
func _draw_quarter(texture: Texture2D, at: Vector2, part: Vector2) -> void:
	var half := texture.get_size() * 0.5
	draw_texture_rect_region(texture, Rect2(at, Vector2(32, 32)), Rect2(part * half, half))
