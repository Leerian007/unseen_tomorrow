extends Area2D

@export_file("*.tscn") var destination: String


func _physics_process(_delta: float) -> void:
	if not Input.is_action_just_pressed(&"interact"):
		return
	for body in get_overlapping_bodies():
		var player := body as Player
		if player != null and player.health > 0:
			var error := get_tree().change_scene_to_file(destination)
			if error != OK:
				push_error("无法进入房间 %s：%s" % [destination, error_string(error)])
			return
