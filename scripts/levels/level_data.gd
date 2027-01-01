extends Resource
## Data satu level. Arti karakter ada di documentation/PANDUAN_PENGEMBANGAN.md.

@export var title := ""
@export_enum("forest", "cave", "temple", "cursed", "sky") var theme := "forest"
@export var rows := PackedStringArray()
