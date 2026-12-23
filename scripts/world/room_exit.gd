extends Area2D

@export_file("*.tscn") var destination: String
@export var destination_entry: StringName

@onready var _world := WorldSession.from(self)


func _physics_process(_delta: float) -> void:
	if not Input.is_action_just_pressed(&"interact"):
		return
	for body in get_overlapping_bodies():
		var player := body as Player
		if player != null and player.health > 0:
			var error := _world.travel(destination, destination_entry, player.health)
			if error != OK:
				push_error("无法进入房间 %s：%s" % [destination, error_string(error)])
			return
