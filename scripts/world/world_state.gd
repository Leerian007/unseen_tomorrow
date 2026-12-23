class_name WorldSession
extends Node

signal item_collected(item_id: StringName)
signal timeline_changed(current: Timeline)

enum Timeline { A, B }

const SWITCH_SHARD: StringName = &"SHARD_RUINS"

class Arrival:
	var scene_path: String
	var entry: StringName
	var health: int

var timeline: Timeline = Timeline.B
var switch_unlocked: bool:
	get:
		return has_item(SWITCH_SHARD)

var _collected_items: Dictionary[StringName, bool] = {}
var _arrival: Arrival


static func from(node: Node) -> WorldSession:
	return node.get_node("/root/WorldState") as WorldSession


func has_item(item_id: StringName) -> bool:
	return _collected_items.has(item_id)


func collect_item(item_id: StringName) -> bool:
	if item_id == &"" or has_item(item_id):
		return false
	_collected_items[item_id] = true
	item_collected.emit(item_id)
	return true


func change_timeline(next: Timeline) -> void:
	if timeline != next:
		timeline = next
		timeline_changed.emit(timeline)


func travel(scene_path: String, entry: StringName, health: int = -1) -> Error:
	if _arrival != null:
		return ERR_BUSY
	_arrival = Arrival.new()
	_arrival.scene_path = scene_path
	_arrival.entry = entry
	_arrival.health = health
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		_arrival = null
	return error


func take_arrival(scene_path: String) -> Arrival:
	if _arrival == null or _arrival.scene_path != scene_path:
		return null
	var arrival := _arrival
	_arrival = null
	return arrival
