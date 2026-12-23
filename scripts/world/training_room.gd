extends Node2D

@onready var _player: Player = $Player
@onready var _guard: Guard = $Guard


func _ready() -> void:
	_player.set_checkpoint($Checkpoint.global_position)
	_player.respawned.connect(_guard.reset_at_spawn)
