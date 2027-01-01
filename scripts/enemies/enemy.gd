extends CharacterBody2D
## Musuh patroli (slime, jamur, golem, kelelawar). Atur lewat Inspector.

@export var speed := 50.0
@export var health := 1
@export var flying := false
@export var patrol_distance := 96.0
@export var half_width := 13.0
## Pola terbang: 0 mendatar, 1 naik-turun, 2 gelombang lebar.
@export var pattern := 0

@onready var visual: Node2D = $Visual
@onready var sprite: AnimatedSprite2D = $Visual/Sprite
@onready var hitbox: Area2D = $Hitbox

var _direction := -1.0
var _start := Vector2.ZERO
var _time := 0.0
var _hit_cooldown := 0.0
var _turn_cooldown := 0.0
var _dead := false

func _ready() -> void:
	_start = position

func _physics_process(delta: float) -> void:
	if _dead:
		return
	_time += delta
	_hit_cooldown = maxf(_hit_cooldown - delta, 0.0)
	_turn_cooldown = maxf(_turn_cooldown - delta, 0.0)
	if flying and pattern == 1:
		velocity = Vector2(0.0, _direction * speed)
	elif flying and pattern == 2:
		velocity = Vector2(_direction * speed * 1.4, cos(_time * 4.0) * 160.0)
	elif flying:
		velocity = Vector2(_direction * speed, cos(_time * 3.0) * 45.0)
	else:
		velocity.x = _direction * speed
		velocity.y = minf(velocity.y + 1300.0 * delta, 700.0)
	move_and_slide()

	var travelled := position.y - _start.y if pattern == 1 else position.x - _start.x
	var too_far := absf(travelled) > patrol_distance and signf(travelled) == _direction
	var ledge := not flying and is_on_floor() and not _ground_ahead()
	if _turn_cooldown <= 0.0 and (too_far or ledge or is_on_wall()):
		_direction = -_direction
		_turn_cooldown = 0.2
	visual.scale = Vector2(1.0 if pattern == 1 else _direction, 1.0)
	if _hit_cooldown <= 0.0 and sprite.animation != &"walk":
		sprite.play("walk")
		visual.modulate = Color.WHITE

	for body in hitbox.get_overlapping_bodies():
		if body.has_method("take_damage"):
			_touch(body)

func _ground_ahead() -> bool:
	var from := global_position + Vector2(_direction * (half_width + 4.0), 0.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, 40.0), 1)
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _touch(player: Node2D) -> void:
	if _hit_cooldown > 0.0:
		return
	var from_above: bool = player.velocity.y > 40.0 and player.global_position.y - player.velocity.y / 30.0 < global_position.y - 12.0
	if from_above:
		_hit_cooldown = 0.4
		health -= 1
		player.bounce()
		Game.play("stomp")
		Game.effect("hit", global_position)
		if health <= 0:
			_die()
		else:
			sprite.play("hurt")
			visual.modulate = Color(1.6, 0.7, 0.7)
	else:
		player.take_damage(global_position.x)

func _die() -> void:
	_dead = true
	sprite.play("dead")
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)
