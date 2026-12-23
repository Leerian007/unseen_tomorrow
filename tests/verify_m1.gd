extends SceneTree

const TOWN := "res://scenes/rooms/r_town.tscn"
const GUARD := preload("res://scenes/enemies/guard.tscn")

var _failures: int
var _player: Player
var _guard: Guard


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


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS  ", label)
	else:
		_failures += 1
		printerr("FAIL  ", label)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _ticks(2)
	Input.action_release(action)


func _at_height(y: float) -> bool:
	return _player.is_on_floor() and absf(_player.position.y - y) < 1.0


func _place_player(position: Vector2) -> void:
	_player.position = position
	_player.velocity = Vector2.ZERO
	await _ticks(4)


func _run() -> void:
	var attack_key := InputEventKey.new()
	attack_key.physical_keycode = KEY_J
	var attack_mouse := InputEventMouseButton.new()
	attack_mouse.button_index = MOUSE_BUTTON_LEFT
	var interact_key := InputEventKey.new()
	interact_key.physical_keycode = KEY_E
	_check(InputMap.event_is_action(attack_key, &"attack") and
		InputMap.event_is_action(attack_mouse, &"attack") and
		InputMap.event_is_action(interact_key, &"interact"), "J、鼠标左键和 E 已绑定")
	if change_scene_to_file(TOWN) != OK:
		quit(1)
		return
	await scene_changed
	_player = current_scene.get_node("Player") as Player
	await _place_player(Vector2(731, 288))
	await _tap(&"interact")
	var entered := await _until(func() -> bool:
		return current_scene != null and current_scene.name == &"R_Training", 12)
	_check(entered, "暮钟镇东侧 E 进入训练场")
	if not entered:
		quit(1)
		return
	_player = current_scene.get_node("Player") as Player
	_guard = current_scene.get_node("Guard") as Guard
	await _ticks(10)
	await _verify_movement()
	await _verify_combat()
	await _place_player(Vector2(42, 288))
	await _tap(&"interact")
	var returned := await _until(func() -> bool:
		return current_scene != null and current_scene.scene_file_path == TOWN, 12)
	_check(returned, "训练场西侧 E 返回暮钟镇")
	print("=== M1: %d 项失败 ===" % _failures)
	quit(1 if _failures > 0 else 0)


func _verify_movement() -> void:
	await _place_player(Vector2(155, 288))
	var reached_all := true
	for platform in [Vector2(213, 264), Vector2(289, 240), Vector2(365, 216)]:
		Input.action_press(&"move_right")
		Input.action_press(&"jump")
		await _until(func() -> bool: return _player.position.x >= platform.x - 8.0, 38)
		Input.action_release(&"move_right")
		var landed := await _until(func() -> bool: return _at_height(platform.y), 55)
		Input.action_release(&"jump")
		await _ticks(2)
		reached_all = reached_all and landed
	_check(reached_all, "CT-01 从地面连续跳上三阶单向平台")

	Input.action_press(&"move_right")
	var walked_off := await _until(func() -> bool: return not _player.is_on_floor(), 45)
	Input.action_release(&"move_right")
	await _ticks(1)
	Input.action_press(&"jump")
	await _ticks(2)
	_check(walked_off and _player.velocity.y < -275.0, "CT-01 离开平台后仍可在容错窗内起跳")
	Input.action_release(&"jump")
	await _until(func() -> bool: return _at_height(288), 70)

	await _place_player(Vector2(120, 288))
	await _tap(&"jump")
	var short_peak := _player.position.y
	var bounced := false
	for step in range(32):
		await physics_frame
		short_peak = minf(short_peak, _player.position.y)
		if _player.position.y > 277.0 and _player.velocity.y > 0.0:
			Input.action_press(&"jump")
			bounced = await _until(func() -> bool: return _player.velocity.y < -270.0, 10)
			Input.action_release(&"jump")
			break
	_check(short_peak > 258.0 and short_peak < 281.0, "CT-01 松键短跳比完整跳跃低")
	_check(bounced, "CT-01 落地前按键会在接触地面后起跳")
	await _until(func() -> bool: return _at_height(288), 70)

	var repeatable := true
	for repetition in range(50):
		Input.action_press(&"jump")
		await _ticks(20)
		repeatable = repeatable and _player.position.y < 245.0
		Input.action_release(&"jump")
		var landed := await _until(func() -> bool: return _at_height(288), 55)
		repeatable = repeatable and landed
		await _ticks(1)
	_check(repeatable, "CT-01 连续 50 次完整跳跃和落地")


func _verify_combat() -> void:
	var guard_start := _guard.position
	await _ticks(12)
	_check(absf(_guard.position.x - guard_start.x) > 5.0, "守卫远离玩家时巡逻")

	await _place_player(_guard.position + Vector2(-23, 0))
	var winding_up := await _until(func() -> bool: return _guard.visual.animation == &"attack", 75)
	await _ticks(13)
	_check(winding_up and _player.health == 5, "守卫察觉并进入前摇，前摇不扣血")
	Input.action_press(&"move_left")
	await _ticks(23)
	Input.action_release(&"move_left")
	_check(_player.health == 5, "前摇中后撤可以避开攻击")

	_guard.reset_at_spawn()
	_guard.set_physics_process(false)
	await _place_player(_guard.position + Vector2(-23, 0))
	Input.action_press(&"move_right")
	await _ticks(2)
	Input.action_release(&"move_right")
	await _tap(&"attack")
	_check(_guard.health == 2, "CT-02 攻击前两帧没有伤害")
	for press in range(5):
		await _tap(&"attack")
		await _ticks(1)
	_check(_guard.health == 1, "CT-02 判定区持续重叠和连按只结算一次")
	await _ticks(12)
	await _place_player(_guard.position + Vector2(23, 0))
	Input.action_press(&"move_left")
	await _ticks(2)
	Input.action_release(&"move_left")
	await _tap(&"attack")
	await _ticks(12)
	_check(_guard.health == 0 and _guard.visual.animation == &"death", "第二次有效攻击可向左击败守卫")

	_guard.reset_at_spawn()
	_guard.set_physics_process(true)
	var twin := GUARD.instantiate() as Guard
	twin.position = _guard.position
	current_scene.add_child(twin)
	await _place_player(_guard.position + Vector2(-22, 0))
	var struck := await _until(func() -> bool: return _player.health < 5, 100)
	await _ticks(5)
	_check(struck and _player.health == 4 and twin.visual.animation == &"attack",
		"CT-03 同时重叠两名守卫时无敌窗只扣一格")
	var health_fill := current_scene.get_node("HealthDisplay/Filled") as Control
	_check(is_equal_approx(health_fill.size.x, 72.0), "血量条随生命值更新")
	twin.queue_free()

	var died := await _until(func() -> bool: return _player.health == 0, 480)
	_check(died and _player.visual.animation == &"death", "守卫可击败玩家并进入死亡状态")
	if not died:
		return
	var death_position := _player.position
	Input.action_press(&"move_right")
	await _tap(&"attack")
	await _ticks(12)
	Input.action_release(&"move_right")
	_check(_player.position.is_equal_approx(death_position), "死亡延迟期间无法移动或挥击")
	var recovered := await _until(func() -> bool: return _player.health == _player.max_health, 85)
	var checkpoint := current_scene.get_node("Checkpoint") as Marker2D
	_check(recovered and _player.position.distance_to(checkpoint.position) < 1.0 and _guard.health == 2,
		"CT-04 检查点复活恢复生命、位置与守卫")
