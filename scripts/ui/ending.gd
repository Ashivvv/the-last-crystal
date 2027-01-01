extends Control
## Layar kemenangan sinematik dengan latar bergaya lukisan.

const UI := preload("res://scripts/ui/ui_kit.gd")

func _ready() -> void:
	get_tree().paused = false
	Audio.play_music("menu")
	Audio.play_ambience("")
	_build_ending()

func _build_ending() -> void:
	# Latar penuh layar.
	var background := TextureRect.new()
	background.texture = load("res://assets/sprites/bg/bg_level_5_langit.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Lapisan tipis agar teks dan tombol mudah dibaca.
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.075, 0.25)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Arven menggunakan sprite kemenangan asli dari proyek.
	var hero := TextureRect.new()
	hero.texture = load("res://assets/sprites/arven/arven_collect_victory_02.png")
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.custom_minimum_size = Vector2(118, 142)
	hero.size = Vector2(118, 142)
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hero)
	# Menempel di kiri bawah pada semua rasio layar.
	hero.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hero.offset_left = 54
	hero.offset_right = 172
	hero.offset_top = -175
	hero.offset_bottom = -33
	var hero_tween := create_tween().set_loops()
	hero_tween.tween_property(hero, "position:y", -6.0, 1.1).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hero_tween.tween_property(hero, "position:y", 6.0, 1.1).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# CenterContainer menjaga panel tetap di tengah, berapa pun tinggi isinya.
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 440
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.018, 0.035, 0.09, 0.88)
	panel_style.border_color = Color(0.38, 0.68, 0.95, 0.95)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 28
	panel_style.content_margin_right = 28
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(content)

	var title := UI.label("THE LAST CRYSTAL", 28, Color("a9eaff"))
	content.add_child(title)
	content.add_child(UI.label("THE WORLD RESTORED", 15, Color("ffd98b")))

	var divider := UI.picture(UI.art("artset/divider_crystal"), Vector2(300, 18))
	content.add_child(divider)
	content.add_child(UI.label("SELAMAT!", 24, Color("fff0c4")))
	content.add_child(UI.label("Kamu telah menyelamatkan dunia\ndan mengembalikan cahaya Kristal.", 16))

	var coins := 0
	var crystals := 0
	for i in Game.LEVELS.size():
		coins += int(Game.best_coins[i])
		crystals += int(Game.best_crystals[i])
	content.add_child(UI.label("Koin: %d     Kristal: %d" % [coins, crystals], 16, Color("b9dcff")))

	var again := UI.button("MAIN LAGI", func() -> void: Game.start_level(0))
	content.add_child(again)
	again.grab_focus()
	content.add_child(UI.button("PILIH LEVEL", _open_levels))
	content.add_child(UI.button("MENU UTAMA", Game.go_to_menu))

	# Animasi masuk singkat untuk memberi kesan adegan penutup.
	panel.modulate.a = 0.0
	var intro := create_tween()
	intro.tween_property(panel, "modulate:a", 1.0, 0.65)

func _open_levels() -> void:
	Game.open_level_select = true
	Game.go_to_menu()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go_to_menu()
