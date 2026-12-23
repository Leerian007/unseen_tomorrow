extends CanvasLayer

@onready var _filled: Control = $Filled


func _ready() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	player.health_changed.connect(_update)
	_update(player.health, player.max_health)


func _update(current: int, maximum: int) -> void:
	# 菱形以 16 px 为间隔，保留底图的外框。
	_filled.size.x = 8.0 + 80.0 * float(current) / float(maximum)
