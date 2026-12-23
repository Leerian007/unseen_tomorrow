class_name Guard
extends CharacterBody2D

enum State { PATROL, CHASE, ATTACK, HURT, DEAD }

@export var patrol_distance: float = 36.0
@export var notice_distance: float = 110.0
@export var attack_distance: float = 25.0
@export var speed: float = 65.0
@export var max_health: int = 2

@onready var visual: AnimatedSprite2D = $Visual
@onready var _hurtbox: Area2D = $Hurtbox
@onready var _attack_pivot: Node2D = $AttackPivot
@onready var _attack: AttackHitbox = $AttackPivot/Hitbox
@onready var _player: Player = get_tree().get_first_node_in_group(&"player") as Player

var health: int
var _state: State = State.PATROL
var _spawn: Vector2
var _facing: int = -1
var _patrol_direction: int = -1
var _hurt_time_left: float


func _ready() -> void:
	_spawn = global_position
	reset_at_spawn()


func _physics_process(delta: float) -> void:
	if _state == State.DEAD:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + 900.0 * delta, 420.0)

	match _state:
		State.PATROL, State.CHASE:
			_roam()
		State.ATTACK:
			if _attack.advance(visual, delta, _facing):
				_state = State.PATROL
		State.HURT:
			_hurt_time_left -= delta
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
			if _hurt_time_left <= 0.0:
				_state = State.PATROL
	move_and_slide()


func _roam() -> void:
	if is_instance_valid(_player) and _player.health > 0:
		var offset := _player.global_position - global_position
		var in_patrol_area := absf(_player.global_position.x - _spawn.x) <= notice_distance
		if in_patrol_area and absf(offset.x) <= notice_distance and absf(offset.y) <= 20.0:
			_chase(offset.x)
			return

	_state = State.PATROL
	if global_position.x <= _spawn.x - patrol_distance:
		_patrol_direction = 1
	elif global_position.x >= _spawn.x + patrol_distance:
		_patrol_direction = -1
	_walk(_patrol_direction)


func _chase(distance: float) -> void:
	var direction := _facing if is_zero_approx(distance) else (1 if distance > 0.0 else -1)
	if absf(distance) <= attack_distance and is_on_floor():
		_face(direction)
		_state = State.ATTACK
		velocity.x = 0.0
		_attack.begin(visual)
	else:
		_state = State.CHASE
		_walk(direction)


func _walk(direction: int) -> void:
	_face(direction)
	velocity.x = direction * speed
	if visual.animation != &"patrol":
		visual.play(&"patrol")


func _face(direction: int) -> void:
	_facing = direction
	visual.flip_h = direction < 0
	_attack_pivot.position.x = direction * 16.0


func take_damage(amount: int, direction: int) -> void:
	if _state == State.DEAD or amount <= 0:
		return
	health = maxi(health - amount, 0)
	if health == 0:
		_state = State.DEAD
		velocity = Vector2.ZERO
		_hurtbox.set_deferred(&"monitorable", false)
		visual.play(&"death")
	else:
		_state = State.HURT
		_hurt_time_left = 0.23
		velocity.x = direction * 95.0
		visual.play(&"hurt")


func reset_at_spawn() -> void:
	global_position = _spawn
	health = max_health
	_state = State.PATROL
	_patrol_direction = -1
	velocity = Vector2.ZERO
	_hurtbox.set_deferred(&"monitorable", true)
	_face(_patrol_direction)
	visual.play(&"idle")
