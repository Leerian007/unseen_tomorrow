extends SceneTree

const TOWN := "res://scenes/rooms/r_town.tscn"
const BRIDGE := "res://scenes/rooms/r_bridge.tscn"
const RUINS := "res://scenes/rooms/r_ruins.tscn"

var _world: WorldSession
var _player: Player
var _failures: int
var _shards: int
var _switches: int


func _initialize() -> void:
	call_deferred(&"_run")


func _ticks(count: int) -> void:
	for step in range(count):
		await physics_frame


func _until(condition: Callable, limit: int) -> bool:
	for step in range(limit):
		await physics_frame
		if condition.call():
			return true
	return false


func _check(ok: bool, label: String) -> bool:
	if ok:
		print("PASS  ", label)
	else:
		_failures += 1
		printerr("FAIL  ", label)
	return ok


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _ticks(2)
	Input.action_release(action)


func _walk_to(x: float) -> bool:
	var moving_right := x > _player.position.x
	var action := &"move_right" if moving_right else &"move_left"
	Input.action_press(action)
	var reached := await _until(func() -> bool:
		return _player.position.x >= x - 8.0 if moving_right else _player.position.x <= x + 8.0, 360)
	Input.action_release(action)
	await _ticks(10)
	return reached and absf(_player.position.x - x) <= 12.0


func _on_floor(y: float) -> bool:
	return _player.is_on_floor() and absf(_player.position.y - y) < 1.0


func _jump_to(x: float, y: float) -> bool:
	Input.action_press(&"jump")
	var reached := true
	if absf(x - _player.position.x) > 8.0:
		reached = await _walk_to(x)
	var landed := await _until(func() -> bool: return _on_floor(y), 70)
	Input.action_release(&"jump")
	await _ticks(2)
	return reached and landed


func _arrive(scene_path: String) -> bool:
	var changed := await _until(func() -> bool:
		return current_scene != null and current_scene.scene_file_path == scene_path, 110)
	if not changed:
		return false
	_player = current_scene.get_node("Player") as Player
	await _ticks(5)
	return _player != null and get_nodes_in_group(&"player").size() == 1


func _door(x: float, destination: String) -> bool:
	if not await _walk_to(x):
		return false
	await _tap(&"interact")
	return await _arrive(destination)


func _ray_hits(from: Vector2, to: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(from, to, 1)
	return not _player.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _area_at(position: Vector2, layer_mask: int) -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = position
	query.collision_mask = layer_mask
	query.collide_with_areas = true
	query.collide_with_bodies = false
	return not _player.get_world_2d().direct_space_state.intersect_point(query).is_empty()


func _feedback() -> String:
	return (current_scene.get_node("TimelineOverlay/Hud/Feedback") as Label).text


func _run() -> void:
	_world = WorldSession.from(root)
	_world.item_collected.connect(func(_item: StringName) -> void: _shards += 1)
	_world.timeline_changed.connect(func(_state: WorldSession.Timeline) -> void: _switches += 1)
	var switch_key := InputEventKey.new()
	switch_key.physical_keycode = KEY_Q
	_check(InputMap.event_is_action(switch_key, &"timeline_switch"), "Q 已绑定现实切换")
	if change_scene_to_file(TOWN) != OK or not await _arrive(TOWN):
		quit(1)
		return
	if await _verify_first_route():
		await _verify_return_options()
	print("=== M2: %d 项失败 ===" % _failures)
	quit(1 if _failures > 0 else 0)


func _verify_first_route() -> bool:
	if not _check(await _door(676, BRIDGE), "暮钟镇东门到森林，并保留唯一玩家"):
		return false
	_check(_world.timeline == WorldSession.Timeline.B and _on_floor(224) and _player.position.x < 60.0,
		"首次进入断桥从 B 轨迹西岸安全入口开始")
	_check(not _ray_hits(Vector2(416, 209), Vector2(416, 240)) and
		_area_at(Vector2(783, 333), 128), "B 轨迹断桥无空中碰撞，遗迹下路入口已启用")

	await _walk_to(280)
	await _tap(&"timeline_switch")
	_check(_world.timeline == WorldSession.Timeline.B and _feedback().contains("取得时晶"),
		"未解锁时在锚点按 Q 不切换")
	var reached_gap := await _walk_to(407)
	var reached_lower_path := await _until(func() -> bool: return _on_floor(352), 60)
	if not _check(reached_gap and reached_lower_path, "LD-06 从断桥边缘走落安全下路，无需精准跳跃"):
		return false
	var carried_health := _player.health
	if not _check(await _door(783, RUINS), "LD-01 从下路进入遗迹"):
		return false
	_check(_player.health == carried_health and _player.position.x < 103.0 and _on_floor(336),
		"换房保留生命并使用约定的遗迹入口")

	await _walk_to(220)
	await _tap(&"interact")
	_check(_world.switch_unlocked and _shards == 1 and not current_scene.get_node("Shared/SwitchShard").visible,
		"E 拾取共享时晶碎片并解锁切换")
	await _walk_to(380)
	var initial_position := _player.position
	var initial_health := _player.health
	await _tap(&"timeline_switch")
	_check(_world.timeline == WorldSession.Timeline.B and _feedback().contains("阻塞") and
		_player.position.distance_to(initial_position) < 0.1 and _player.health == initial_health and _switches == 0,
		"LD-02 / CT-05 目标墙体占位时拒绝切换，无位移、扣血或状态提交")

	await _walk_to(334)
	await _tap(&"timeline_switch")
	await _ticks(1)
	await _tap(&"timeline_switch")
	_check(_world.timeline == WorldSession.Timeline.A and _switches == 1 and
		not _ray_hits(Vector2(459, 315), Vector2(542, 315)),
		"安全切换到 A 后屏障碰撞关闭，连按不重复切换")
	if not _check(await _jump_to(430, 336), "完整轨迹低障碍可正常越过"):
		return false
	if not _check(await _door(769, BRIDGE) and _on_floor(224), "遗迹捷径返回断桥东岸上层"):
		return false
	var guard := current_scene.get_node("TimelineB/Guard") as Guard
	var guard_position := guard.position
	await _ticks(18)
	_check(not guard.can_process() and guard.position.is_equal_approx(guard_position) and
		not _area_at(guard_position + Vector2(0, -14), 16) and not _area_at(Vector2(783, 333), 128),
		"CT-05 A 轨迹中 B 的守卫 AI、受击区和遗迹入口均停用")

	if not _check(await _walk_to(416) and _on_floor(224) and
		_ray_hits(Vector2(416, 209), Vector2(416, 240)), "A 的完整桥实际支撑玩家跨过断裂区"):
		return false
	await _tap(&"timeline_switch")
	_check(_world.timeline == WorldSession.Timeline.A and _feedback().contains("锚点"), "离开锚点不能切换")
	return _check(await _door(44, TOWN) and _player.position.x > 615.0, "跨完整桥回暮钟镇东侧")


func _verify_return_options() -> void:
	if not _check(await _door(676, BRIDGE), "可从暮钟镇再次进入断桥"):
		return
	await _walk_to(280)
	await _tap(&"timeline_switch")
	_check(_world.timeline == WorldSession.Timeline.B, "西岸锚点可切回 B")
	await _walk_to(418)
	if not _check(await _door(783, RUINS), "切回 B 后遗迹下路重新启用"):
		return
	var shard := current_scene.get_node("Shared/SwitchShard") as Area2D
	_check(not shard.visible and not _world.collect_item(WorldSession.SWITCH_SHARD) and _shards == 1,
		"重新进入遗迹保留解锁，不重复拾取同一碎片")
	if not _check(await _door(44, BRIDGE) and _on_floor(352), "B 轨迹也可从遗迹原路返回断桥下层"):
		return
	var climbed := await _jump_to(739, 320) and await _jump_to(668, 288) and await _jump_to(612, 256)
	climbed = climbed and await _jump_to(612, 224)
	_check(climbed, "LD-02 返回下路后可沿阶梯登上东岸")
	await _walk_to(556)
	await _tap(&"timeline_switch")
	_check(_world.timeline == WorldSession.Timeline.A, "从下路返回也能切换出完整桥")
	_player.take_damage(_player.max_health, -1)
	var respawned := await _arrive(TOWN)
	_check(respawned and _player.health == _player.max_health and _player.position.x < 210.0 and
		_world.switch_unlocked and _world.timeline == WorldSession.Timeline.A,
		"从森林死亡回 CP_TOWN，保留当前进程的能力和轨迹")
