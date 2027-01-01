extends Area2D
## Portal finis. Jika terkunci, baru aktif setelah Kristal Terakhir diambil.

signal entered

@onready var visual: Node2D = $Visual
var locked := false
var _used := false
var _hum: AudioStreamPlayer2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_hum = AudioStreamPlayer2D.new()
	_hum.stream = Audio.stream("portal_hum")
	_hum.bus = "SFX"
	_hum.max_distance = 450.0
	add_child(_hum)

func _process(_delta: float) -> void:
	if _hum.playing == locked:
		if locked:
			_hum.stop()
		else:
			_hum.play()
	visual.modulate = Color(0.35, 0.35, 0.4) if locked else Color.WHITE
	if not locked:
		visual.scale.x = 1.0 + sin(Time.get_ticks_msec() * 0.005) * 0.08

func unlock() -> void:
	locked = false
	# Jika pemain sudah berdiri di portal saat kunci terbuka.
	for body in get_overlapping_bodies():
		_on_body_entered(body)

func _on_body_entered(_body: Node2D) -> void:
	if locked or _used or Game.lives <= 0:
		return
	_used = true
	entered.emit()
