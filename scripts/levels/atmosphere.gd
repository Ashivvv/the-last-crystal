extends CanvasLayer
## Partikel dan kabut. Lapisan -5: di atas latar, DI BELAKANG platform dan karakter.

const DIR := "res://assets/sprites/decor/"

var theme_name := "forest"
var _emitters: Array[CPUParticles2D] = []
var _mist: Array[Sprite2D] = []
var _time := 0.0

func _ready() -> void:
	layer = -5
	if theme_name == "cursed":
		_emitter("dot", 22, Color(0.8, 0.45, 1.0), 6.0, Vector2(0, -6), 12.0, 0.8, true, 0.6)
		_emitter("leaf", 8, Color(0.45, 0.25, 0.55), 9.0, Vector2(-10, 14), 26.0, 1.0, false, -0.05)
	elif theme_name == "sky":
		_emitter("dot", 20, Color(1.0, 1.0, 0.95), 7.0, Vector2(-14, -2), 16.0, 0.6, true, 0.5)
		_emitter("leaf", 7, Color(0.85, 0.95, 1.0), 8.0, Vector2(-40, 6), 30.0, 0.8, false, 0.35)
	elif theme_name == "forest":
		_emitter("dot", 18, Color(0.85, 1.0, 0.45), 5.0, Vector2(0, -2), 14.0, 0.7, true, 0.6)
		_emitter("leaf", 10, Color(0.72, 0.62, 0.25), 9.0, Vector2(8, 12), 24.0, 1.0, false, -0.05)
	elif theme_name == "cave":
		_emitter("dot", 22, Color(0.45, 0.75, 1.0), 6.0, Vector2(0, -5), 8.0, 0.55, true, 0.55)
		_emitter("drop", 6, Color(0.6, 0.85, 1.0), 1.6, Vector2(0, 420), 0.0, 1.0, false, -0.05)
		for i in 2:
			var mist := Sprite2D.new()
			mist.texture = load(DIR + "glow.png")
			mist.scale = Vector2(9.0, 1.4)
			mist.modulate = Color(0.55, 0.55, 0.9, 0.16)
			add_child(mist)
			_mist.append(mist)
	else:
		_emitter("dot", 24, Color(1.0, 0.82, 0.4), 6.0, Vector2(0, -9), 8.0, 0.6, true, 0.65)
		_emitter("dot", 10, Color(0.75, 0.5, 1.0), 7.0, Vector2(0, -4), 14.0, 1.0, true, 0.5)
	get_viewport().size_changed.connect(_layout)
	_layout()

func _emitter(texture: String, amount: int, color: Color, life: float, gravity: Vector2,
		speed: float, size: float, additive: bool, height: float) -> void:
	var particles := CPUParticles2D.new()
	particles.texture = load(DIR + texture + ".png")
	particles.amount = amount
	particles.lifetime = life
	particles.preprocess = life
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.direction = Vector2(1, 0)
	particles.spread = 180.0
	particles.gravity = gravity
	particles.initial_velocity_min = speed * 0.4
	particles.initial_velocity_max = speed
	particles.scale_amount_min = size * 0.6
	particles.scale_amount_max = size
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	fade.colors = PackedColorArray([Color(color, 0.0), Color(color, 0.85), Color(color, 0.85), Color(color, 0.0)])
	particles.color_ramp = fade
	if additive:
		var material_add := CanvasItemMaterial.new()
		material_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		particles.material = material_add
	particles.set_meta("height", height) # posisi vertikal; negatif = muncul dari atas
	add_child(particles)
	_emitters.append(particles)

func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	for particles in _emitters:
		var height: float = particles.get_meta("height")
		var from_top := height < 0.0
		particles.position = Vector2(view.x * 0.5, -10.0 if from_top else view.y * height)
		particles.emission_rect_extents = Vector2(view.x * 0.55, 8.0 if from_top else view.y * 0.3)

func _process(delta: float) -> void:
	visible = Game.effects_high
	if not visible:
		return
	_time += delta
	var view := get_viewport().get_visible_rect().size
	for i in _mist.size():
		var x := fposmod(_time * (14.0 + i * 9.0) + i * view.x * 0.6, view.x + 900.0) - 450.0
		_mist[i].position = Vector2(x, view.y - 140.0 - i * 90.0)
