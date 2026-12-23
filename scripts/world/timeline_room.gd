extends Node2D

const SHIFT_FRAME_TIME := 0.065
const FEEDBACK_TIME := 1.6

@onready var _player: Player = $Player
@onready var _timeline_a: Node2D = $TimelineA
@onready var _timeline_b: Node2D = $TimelineB
@onready var _anchors: Node2D = $Anchors
@onready var _effect: Sprite2D = $TimelineOverlay/Shift
@onready var _status: Label = $TimelineOverlay/Hud/Status
@onready var _feedback: Label = $TimelineOverlay/Hud/Feedback
@onready var _world := WorldSession.from(self)

var _shift_elapsed: float = -1.0
var _feedback_left: float


func _ready() -> void:
	_apply_timeline(_world.timeline)
	_refresh_status()
	_world.item_collected.connect(_on_item_collected)


func _physics_process(delta: float) -> void:
	_update_feedback(delta)
	if Input.is_action_just_pressed(&"timeline_switch") and _shift_elapsed < 0.0:
		_try_switch()


func _try_switch() -> void:
	if not _world.switch_unlocked:
		_show_feedback("到地下遗迹取得时晶碎片")
		return
	if not _is_at_anchor():
		_show_feedback("在时晶锚点按 Q 切换")
		return
	if not _player.can_switch_timeline():
		_show_feedback("站稳后再切换")
		return
	var target := WorldSession.Timeline.A if _world.timeline == WorldSession.Timeline.B else WorldSession.Timeline.B
	var target_layer := _timeline_a if target == WorldSession.Timeline.A else _timeline_b
	if _is_blocked(target_layer):
		_show_feedback("目标轨迹被阻塞，挪开后再试")
		return

	_apply_timeline(target)
	_world.change_timeline(target)
	_refresh_status()
	_feedback.hide()
	_shift_elapsed = 0.0
	_effect.position = _player.position + Vector2(0, -16)
	_effect.frame = 0
	_effect.show()


func _is_at_anchor() -> bool:
	for child in _anchors.get_children():
		var anchor := child as Area2D
		if anchor != null and anchor.overlaps_body(_player):
			return true
	return false


func _is_blocked(target_layer: Node2D) -> bool:
	var body := _player.body_collision
	# Shape2D 可直接检测未启用的目标层，避免为预检短暂启用碰撞。
	for child in target_layer.get_node("Solids").find_children("*", "CollisionShape2D", true, false):
		var collider := child as CollisionShape2D
		if not collider.disabled and body.shape.collide(body.global_transform, collider.shape, collider.global_transform):
			return true
	return false


func _apply_timeline(timeline: WorldSession.Timeline) -> void:
	var leaving := _timeline_b if timeline == WorldSession.Timeline.A else _timeline_a
	var entering := _timeline_a if timeline == WorldSession.Timeline.A else _timeline_b
	leaving.process_mode = Node.PROCESS_MODE_DISABLED
	leaving.hide()
	entering.process_mode = Node.PROCESS_MODE_INHERIT
	entering.show()


func _refresh_status() -> void:
	var state := "A 完整" if _world.timeline == WorldSession.Timeline.A else "B 断裂"
	var action := "Q 在锚点切换" if _world.switch_unlocked else "现实切换未解锁"
	_status.text = "%s  ·  %s" % [state, action]


func _on_item_collected(item_id: StringName) -> void:
	if item_id == WorldSession.SWITCH_SHARD:
		_refresh_status()
		_show_feedback("已取得时晶碎片，靠近锚点按 Q")


func _show_feedback(message: String) -> void:
	_feedback.text = message
	_feedback.show()
	_feedback_left = FEEDBACK_TIME


func _update_feedback(delta: float) -> void:
	if _feedback_left > 0.0:
		_feedback_left -= delta
		if _feedback_left <= 0.0:
			_feedback.hide()
	if _shift_elapsed >= 0.0:
		_shift_elapsed += delta
		var frame_index := floori(_shift_elapsed / SHIFT_FRAME_TIME)
		if frame_index >= _effect.hframes:
			_shift_elapsed = -1.0
			_effect.hide()
		else:
			_effect.frame = frame_index
