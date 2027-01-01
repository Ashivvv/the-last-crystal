extends RefCounted
## Fungsi bantu agar gaya tombol, panel, dan teks konsisten.

static func label(text: String, size: int = 22, color: Color = Color("f4ecd0")) -> Label:
	var node := Label.new()
	node.text = text
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	return node

static func _button_style(texture_name: String, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = art(texture_name)
	# Sembilan-bagian menjaga sudut dan ornamen kristal tidak gepeng saat tombol diubah ukuran.
	style.texture_margin_left = 48
	style.texture_margin_right = 48
	style.texture_margin_top = 22
	style.texture_margin_bottom = 22
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	style.modulate_color = tint
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

static func button(text: String, action: Callable) -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size = Vector2(300, 50)
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.add_theme_font_size_override("font_size", 18)
	node.add_theme_color_override("font_color", Color("fff0c4"))
	node.add_theme_color_override("font_hover_color", Color.WHITE)
	node.add_theme_color_override("font_pressed_color", Color("d5eaff"))
	node.add_theme_color_override("font_disabled_color", Color("a5a9b5"))
	node.add_theme_stylebox_override("normal", _button_style("artset/button_primary"))
	node.add_theme_stylebox_override("hover", _button_style("artset/button_primary", Color(1.16, 1.16, 1.16, 1)))
	node.add_theme_stylebox_override("focus", _button_style("artset/button_primary", Color(1.12, 1.12, 1.12, 1)))
	node.add_theme_stylebox_override("pressed", _button_style("artset/button_secondary"))
	node.add_theme_stylebox_override("disabled", _button_style("artset/button_disabled"))
	node.pressed.connect(func() -> void: Audio.play("click"))
	node.pressed.connect(action)
	return node

## Panel di tengah layar; mengembalikan VBoxContainer untuk diisi.
static func center_box(parent: Node) -> VBoxContainer:
	# Semua halaman menu menggunakan satu panel yang ukuran tingginya
	# mengikuti isi. MarginContainer dan VBoxContainer ikut menentukan
	# minimum size sehingga CenterContainer benar-benar memusatkan panel.
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 560
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color(0.012, 0.028, 0.065, 0.94)
	base_style.set_corner_radius_all(18)
	base_style.set_border_width_all(2)
	base_style.border_color = Color(0.24, 0.48, 0.68, 0.9)
	base_style.set_content_margin_all(0)
	panel.add_theme_stylebox_override("panel", base_style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 38)
	margin.add_theme_constant_override("margin_right", 38)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	return box

static func art(name: String) -> Texture2D:
	return load("res://assets/sprites/ui/%s.png" % name)

## Tombol bergambar dengan tinggi tertentu.
static func image_button(name: String, height: float, action: Callable) -> TextureButton:
	var node := TextureButton.new()
	var texture := art(name)
	node.texture_normal = texture
	node.ignore_texture_size = true
	node.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = Vector2(height * texture.get_width() / texture.get_height(), height)
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.mouse_entered.connect(func() -> void: node.modulate = Color(1.2, 1.2, 1.2))
	node.mouse_exited.connect(func() -> void: node.modulate = Color.WHITE)
	node.focus_entered.connect(func() -> void: node.modulate = Color(1.2, 1.2, 1.2))
	node.focus_exited.connect(func() -> void: node.modulate = Color.WHITE)
	node.pressed.connect(func() -> void: Audio.play("click"))
	node.pressed.connect(action)
	return node

static func picture(texture: Texture2D, size: Vector2) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = size
	node.size = size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

## Meletakkan kontrol pada area (pecahan 0..1) di atas gambar panel.
static func place(parent: Control, node: Control, area: Rect2) -> void:
	node.custom_minimum_size = Vector2.ZERO
	parent.add_child(node)
	node.anchor_left = area.position.x
	node.anchor_top = area.position.y
	node.anchor_right = area.end.x
	node.anchor_bottom = area.end.y
	node.offset_left = 0
	node.offset_top = 0
	node.offset_right = 0
	node.offset_bottom = 0

## Tombol transparan di atas tombol yang sudah tergambar pada panel.
static func hotspot(parent: Control, area: Rect2, action: Callable) -> Button:
	var node := Button.new()
	var empty := StyleBoxEmpty.new()
	var glow := StyleBoxFlat.new()
	glow.bg_color = Color(1, 1, 1, 0.18)
	glow.set_corner_radius_all(8)
	for state in ["normal", "disabled"]:
		node.add_theme_stylebox_override(state, empty)
	for state in ["hover", "pressed", "focus"]:
		node.add_theme_stylebox_override(state, glow)
	node.pressed.connect(func() -> void: Audio.play("click"))
	node.pressed.connect(action)
	place(parent, node, area)
	return node
