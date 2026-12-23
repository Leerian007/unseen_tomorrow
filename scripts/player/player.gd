class_name Player
extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal respawned

enum State { MOVE, ATTACK, HURT, DEAD }

@export_group("Movement")
@export var max_speed: float = 150.0
@export var ground_acceleration: float = 1000.0
@export var ground_deceleration: float = 1400.0
@export var jump_velocity: float = -320.0
@export var gravity: float = 900.0
@export var max_fall_speed: float = 420.0
@export var coyote_time: float = 0.08
@export var jump_buffer_time: float = 0.10
@export_range(0.1, 1.0) var short_jump_factor: float = 0.45

@export_group("Combat")
@export var max_health: int = 5
@export var invulnerability_time: float = 0.7
@export var respawn_delay: float = 0.85

@export_group("Checkpoint")
@export_file("*.tscn") var respawn_scene: String
@export var respawn_entry: StringName

@onready var body_collision: CollisionShape2D = $BodyCollision
@onready var visual: AnimatedSprite2D = $Visual
@onready var _camera: Camera2D = $Camera2D
@onready var _hurtbox: Area2D = $Hurtbox
@onready var _attack_pivot: Node2D = $AttackPivot
@onready var _attack: AttackHitbox = $AttackPivot/Hitbox
@onready var _world := WorldSession.from(self)

var health: int
var _state: State = State.MOVE
var _facing: int = 1
var _checkpoint: Vector2
var _coyote_left: float
var _jump_buffer_left: float
var _invulnerability_left: float
var _state_time_left: float
var _can_cut_jump: bool


func _ready() -> void:
	_checkpoint = global_position
	health = max_health
	var room := get_parent()
	var arrival := _world.take_arrival(room.scene_file_path)
	if arrival == null:
		return
	if arrival.entry != &"":
		var marker := room.get_node_or_null(NodePath("Entrances/%s" % arrival.entry)) as Marker2D
		if marker == null:
			push_error("房间缺少入口 %s：%s" % [arrival.entry, room.scene_file_path])
		else:
			global_position = marker.global_position
	if arrival.health > 0:
		health = mini(arrival.health, max_health)
	_camera.reset_smoothing()
	_camera.force_update_scroll()


func _physics_process(delta: float) -> void:
	_invulnerability_left = maxf(_invulnerability_left - delta, 0.0)
	if _state == State.DEAD:
		_state_time_left -= delta
		if _state_time_left <= 0.0:
			_respawn()
		return

	_apply_gravity(delta)
	match _state:
		State.MOVE:
			_handle_move(delta)
		State.ATTACK:
			velocity.x = move_toward(velocity.x, 0.0, ground_deceleration * delta)
			if _attack.advance(visual, delta, _facing):
				_state = State.MOVE
		State.HURT:
			_state_time_left -= delta
			velocity.x = move_toward(velocity.x, 0.0, ground_deceleration * delta)
			if _state_time_left <= 0.0:
				_state = State.MOVE

	if _can_cut_jump and not Input.is_action_pressed(&"jump"):
		velocity.y = maxf(velocity.y, jump_velocity * short_jump_factor)
		_can_cut_jump = false
	move_and_slide()
	if is_on_floor():
		_can_cut_jump = false
	if _state == State.MOVE:
		_update_movement_animation()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)


func _handle_move(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * max_speed, ground_acceleration * delta)
		_set_facing(1 if direction > 0.0 else -1)
	else:
		velocity.x = move_toward(velocity.x, 0.0, ground_deceleration * delta)

	_coyote_left = coyote_time if is_on_floor() else maxf(_coyote_left - delta, 0.0)
	if Input.is_action_just_pressed(&"jump"):
		_jump_buffer_left = jump_buffer_time
	if _jump_buffer_left > 0.0 and (is_on_floor() or _coyote_left > 0.0):
		velocity.y = jump_velocity
		_jump_buffer_left = 0.0
		_coyote_left = 0.0
		_can_cut_jump = true
	_jump_buffer_left = maxf(_jump_buffer_left - delta, 0.0)

	if Input.is_action_just_pressed(&"attack"):
		_state = State.ATTACK
		_clear_jump_assistance()
		_attack.begin(visual)


func _set_facing(direction: int) -> void:
	_facing = direction
	visual.flip_h = direction < 0
	_attack_pivot.position.x = direction * 20.0


func _clear_jump_assistance() -> void:
	_jump_buffer_left = 0.0
	_coyote_left = 0.0


func set_checkpoint(spawn_position: Vector2) -> void:
	_checkpoint = spawn_position


func can_switch_timeline() -> bool:
	return _state == State.MOVE and is_on_floor()


func take_damage(amount: int, direction: int) -> void:
	if _state == State.DEAD or _invulnerability_left > 0.0 or amount <= 0:
		return
	health = maxi(health - amount, 0)
	_clear_jump_assistance()
	_can_cut_jump = false
	if health == 0:
		_state = State.DEAD
		_state_time_left = respawn_delay
		velocity = Vector2.ZERO
		_hurtbox.set_deferred(&"monitorable", false)
		visual.play(&"death")
	else:
		_state = State.HURT
		_state_time_left = 0.23
		_invulnerability_left = invulnerability_time
		velocity = Vector2(direction * 135.0, -95.0)
		visual.play(&"hurt")
	health_changed.emit(health, max_health)


func _respawn() -> void:
	if not respawn_scene.is_empty():
		var error := _world.travel(respawn_scene, respawn_entry)
		if error == OK:
			return
		push_error("无法返回检查点 %s：%s" % [respawn_scene, error_string(error)])
	global_position = _checkpoint
	velocity = Vector2.ZERO
	health = max_health
	_state = State.MOVE
	_invulnerability_left = invulnerability_time
	_hurtbox.set_deferred(&"monitorable", true)
	_set_facing(1)
	visual.play(&"idle")
	_camera.reset_smoothing()
	_camera.force_update_scroll()
	health_changed.emit(health, max_health)
	respawned.emit()


func _update_movement_animation() -> void:
	var animation: StringName = &"idle"
	if not is_on_floor():
		animation = &"jump" if velocity.y < 0.0 else &"fall"
	elif absf(velocity.x) > 1.0:
		animation = &"run"
	if visual.animation != animation:
		visual.play(animation)
