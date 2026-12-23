extends Area2D

@export var item_id: StringName = WorldSession.SWITCH_SHARD

@onready var _world := WorldSession.from(self)


func _ready() -> void:
	if _world.has_item(item_id):
		_retire()


func _physics_process(_delta: float) -> void:
	if not Input.is_action_just_pressed(&"interact"):
		return
	for body in get_overlapping_bodies():
		var player := body as Player
		if player != null and player.health > 0 and _world.collect_item(item_id):
			_retire()
			return


func _retire() -> void:
	hide()
	set_physics_process(false)
	set_deferred(&"monitoring", false)
