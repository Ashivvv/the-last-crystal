extends CharacterBody2D
## Arven: gerak, lompat, gravitasi, damage, dan respawn.

@export var speed := 220.0
@export var jump_velocity := -520.0
@export var gravity := 1300.0
@export var max_fall_speed := 700.0

@onready var visual = $Visual
@onready var camera: Camera2D = $Camera2D

var spawn_position := Vector2.ZERO
var fall_limit := 10000.0
var _facing := 1.0
var _coyote := 0.0       # masih bisa lompat sesaat setelah meninggalkan tepi
var _jump_buffer := 0.0  # tombol lompat yang ditekan sedikit terlalu cepat tetap dihitung
var _invulnerable := 0.0
var _knockback := 0.0
var _hurt := 0.0
var _celebrating := false
var _respawn_lock := 0.0
var _step_timer := 0.0
var _step_side := 1
var _was_on_floor := true
var _fall_speed := 0.0

## Ubah ke true untuk menampilkan diagnosis lompat di layar.
const SHOW_JUMP_DEBUG := false
var touch_presses := 0 # sentuhan tombol lompat yang sampai ke Arven
var jump_count := 0    # lompatan yang benar-benar terjadi
var _debug: Label

func _ready() -> void:
	Game.jump_pressed.connect(_on_touch_jump)
	_debug = Label.new()
	_debug.position = Vector2(-90, -70)
	add_child(_debug)

## Jalur sentuh: tidak bergantung pada waktu frame seperti is_action_just_pressed.
func _on_touch_jump() -> void:
	touch_presses += 1
	_jump_buffer = 0.12

func _physics_process(delta: float) -> void:
	if _celebrating:
		velocity = Vector2(0.0, minf(velocity.y + gravity * delta, max_fall_speed))
		move_and_slide()
		visual.update_visual("victory", _facing)
		return
	_hurt = maxf(_hurt - delta, 0.0)
	_respawn_lock = maxf(_respawn_lock - delta, 0.0)
	_invulnerable = maxf(_invulnerable - delta, 0.0)
	_knockback = maxf(_knockback - delta, 0.0)
	_coyote = 0.1 if is_on_floor() else maxf(_coyote - delta, 0.0)
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer = 0.12

	velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	var direction := Input.get_axis("move_left", "move_right")
	if _knockback <= 0.0:
		velocity.x = direction * speed
		if direction != 0.0:
			_facing = signf(direction)
	if _jump_buffer > 0.0 and _coyote > 0.0:
		velocity.y = jump_velocity
		_jump_buffer = 0.0
		_coyote = 0.0
		jump_count += 1
		Game.play("jump")
		Game.effect("dust", global_position + Vector2(0.0, 12.0))
	move_and_slide()
	_play_movement_sounds(delta)
	_debug.visible = SHOW_JUMP_DEBUG or Game.touch_debug
	if _debug.visible:
		_debug.text = "sentuh %d | lompat %d | di tanah %s" % [touch_presses, jump_count, "ya" if is_on_floor() else "tidak"]

	var state := "idle"
	if not is_on_floor():
		state = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 1.0:
		state = "run"
	if _hurt > 0.0:
		state = "hurt"
	visual.update_visual(state, _facing)
	visual.modulate.a = 0.4 if _invulnerable > 0.0 and int(_invulnerable * 12.0) % 2 == 0 else 1.0

	if global_position.y > fall_limit:
		die_and_respawn()

func _play_movement_sounds(delta: float) -> void:
	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor and _fall_speed > 250.0:
		Game.play("land")
		Game.effect("dust", global_position + Vector2(0.0, 14.0))
	_was_on_floor = on_floor
	_fall_speed = 0.0 if on_floor else velocity.y
	if on_floor and absf(velocity.x) > 40.0 and not is_on_wall():
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = 0.28
			_step_side = 3 - _step_side
			Game.play("step_%d" % _step_side)
	else:
		_step_timer = 0.05

## Damage dari musuh atau jebakan: kurangi nyawa dan terpental.
func take_damage(source_x: float) -> void:
	if _celebrating or _invulnerable > 0.0 or Game.lives <= 0:
		return
	_invulnerable = 1.2
	_knockback = 0.2
	_hurt = 0.35
	Game.effect("hit", global_position)
	var away := signf(global_position.x - source_x)
	if away == 0.0:
		away = -_facing
	velocity = Vector2(away * 220.0, -300.0)
	Game.lose_life()

## Jatuh ke jurang atau kena duri: kurangi nyawa lalu kembali ke checkpoint.
func die_and_respawn() -> void:
	if _celebrating or _respawn_lock > 0.0 or Game.lives <= 0:
		return
	_respawn_lock = 0.2 # dua duri bersebelahan hanya dihitung sekali
	Game.lose_life()
	global_position = spawn_position
	velocity = Vector2.ZERO
	_invulnerable = 1.5
	_knockback = 0.0
	camera.reset_smoothing()

func celebrate() -> void:
	_celebrating = true
	visual.modulate.a = 1.0

func bounce() -> void:
	velocity.y = jump_velocity * 0.7
