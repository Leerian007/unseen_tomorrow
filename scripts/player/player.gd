class_name Player
extends CharacterBody2D

## 玩家控制器：左右移动、跳跃、重力、地面碰撞，以及 idle/run/jump/fall 动画切换。
## 物理参数初值来自 docs/Combat.md §3「角色参数 v0.1」。
## 物理逻辑放在 _physics_process（固定步长）；节点原点 = 脚底，方便与地面像素对齐。

@export_group("Movement")
@export var max_speed: float = 150.0           ## 最大水平速度（像素/秒）
@export var ground_acceleration: float = 1000.0  ## 起步加速度（像素/秒²）
@export var ground_deceleration: float = 1400.0  ## 松手后的减速度（像素/秒²）
@export var jump_velocity: float = -320.0      ## 起跳初速度，负号表示向上
@export var gravity: float = 900.0             ## 重力加速度（像素/秒²）
@export var max_fall_speed: float = 420.0      ## 最大下落速度（像素/秒），防止下落过快

@onready var visual: AnimatedSprite2D = $Visual

## 朝向：1 朝右，-1 朝左。动画素材默认面朝右。
var _facing: int = 1


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal_movement(delta)

	# 根据 velocity 移动并处理碰撞，同时更新 is_on_floor()
	move_and_slide()

	# 放在 move_and_slide 之后：此时 is_on_floor() 才是本帧的最终结果
	_update_animation()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)


func _handle_jump() -> void:
	# just_pressed 只在按下那一帧为 true，避免按住空格连续起跳
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity


func _handle_horizontal_movement(delta: float) -> void:
	var direction: float = Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		# move_toward 让速度逐帧逼近目标值，形成加速起步
		velocity.x = move_toward(velocity.x, direction * max_speed, ground_acceleration * delta)
		_facing = 1 if direction > 0.0 else -1
	else:
		# 没有输入时逐帧减速到 0，而不是瞬间停住
		velocity.x = move_toward(velocity.x, 0.0, ground_deceleration * delta)

	visual.flip_h = _facing < 0


func _update_animation() -> void:
	var anim_name: StringName
	if not is_on_floor():
		anim_name = &"jump" if velocity.y < 0.0 else &"fall"
	elif absf(velocity.x) > 1.0:
		anim_name = &"run"
	else:
		anim_name = &"idle"

	# 只有动画变化时才调用 play，避免每帧从头重播
	if visual.animation != anim_name:
		visual.play(anim_name)
