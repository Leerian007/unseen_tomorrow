class_name AttackHitbox
extends Area2D

@export var first_active_frame: int = 2
@export var last_active_frame: int = 3
@export var damage: int = 1

@onready var _shape: CollisionShape2D = $CollisionShape2D

var _hit_targets: Dictionary[int, bool] = {}
var _frame: int
var _frame_time_left: float


func begin(visual: AnimatedSprite2D) -> void:
	_hit_targets.clear()
	_frame = 0
	_frame_time_left = _frame_duration(visual)
	visual.pause()
	visual.animation = &"attack"
	visual.set_frame_and_progress(0, 0.0)


## 动画和有效窗共用物理时钟。整套攻击播完时返回 true。
func advance(visual: AnimatedSprite2D, delta: float, facing: int) -> bool:
	if _frame >= first_active_frame and _frame <= last_active_frame:
		_strike(facing)
	_frame_time_left -= delta
	var frame_count := visual.sprite_frames.get_frame_count(&"attack")
	while _frame_time_left <= 0.000001:
		_frame += 1
		if _frame >= frame_count:
			return true
		_frame_time_left += _frame_duration(visual)
		visual.set_frame_and_progress(_frame, 0.0)
	return false


func _frame_duration(visual: AnimatedSprite2D) -> float:
	var frames := visual.sprite_frames
	return frames.get_frame_duration(&"attack", _frame) / frames.get_animation_speed(&"attack")


func _strike(facing: int) -> void:
	# 只在有效帧查询，已重叠的受击区也能被检测到。
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = _shape.shape
	query.transform = _shape.global_transform
	query.collision_mask = collision_mask
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for hit in get_world_2d().direct_space_state.intersect_shape(query):
		var hurtbox := hit["collider"] as Area2D
		if not is_instance_valid(hurtbox):
			continue
		var target := hurtbox.get_parent()
		var target_id := target.get_instance_id()
		if target.has_method(&"take_damage") and not _hit_targets.has(target_id):
			_hit_targets[target_id] = true
			target.take_damage(damage, facing)
