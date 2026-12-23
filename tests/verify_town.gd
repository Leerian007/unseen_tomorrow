extends SceneTree

## 暮钟镇跑动回归测试（无头模式运行，不需要打开游戏窗口）
## 运行：
##   Godot_v4.8-stable_win64_console.exe --headless --path "项目目录" --script res://tests/verify_town.gd
## 退出码 0 = 全部通过，1 = 有失败项。

var _failures: int = 0
var _player: CharacterBody2D
var _visual: AnimatedSprite2D
var _camera: Camera2D


func _initialize() -> void:
	call_deferred("_run")


func _tick(frames: int) -> void:
	for i in range(frames):
		await physics_frame


func _check(ok: bool, label: String, detail: String = "") -> void:
	if ok:
		print("PASS  ", label)
	else:
		_failures += 1
		printerr("FAIL  ", label, "  ", detail)


func _snapshot(label: String) -> void:
	print("  [%s] pos=(%.1f, %.1f) vel=(%.1f, %.1f) floor=%s anim=%s flip_h=%s cam=(%.1f, %.1f)" % [
		label,
		_player.global_position.x, _player.global_position.y,
		_player.velocity.x, _player.velocity.y,
		str(_player.is_on_floor()),
		String(_visual.animation),
		str(_visual.flip_h),
		_camera.get_screen_center_position().x,
		_camera.get_screen_center_position().y,
	])


func _run() -> void:
	var packed: PackedScene = load("res://scenes/rooms/r_town.tscn") as PackedScene
	var town: Node2D = packed.instantiate() as Node2D
	root.add_child(town)

	_player = town.get_node("Player") as CharacterBody2D
	_visual = _player.get_node("Visual") as AnimatedSprite2D
	_camera = _player.get_node("Camera2D") as Camera2D

	await _tick(30)
	_snapshot("出生")
	_check(_player.is_on_floor() and absf(_player.global_position.y - 288.0) < 2.0,
		"出生贴地于地表 y=288", "y=%.1f floor=%s" % [_player.global_position.y, str(_player.is_on_floor())])
	_check(_visual.animation == &"idle", "静止时播放 idle", String(_visual.animation))

	# 右移 2 秒：应加速到 150 px/s 并播放 run
	Input.action_press("move_right")
	await _tick(120)
	_snapshot("右移 2s")
	_check(absf(_player.velocity.x - 150.0) < 1.0 and _player.global_position.x > 450.0,
		"右移加速到 150px/s", "vx=%.1f x=%.1f" % [_player.velocity.x, _player.global_position.x])
	_check(_visual.animation == &"run" and not _visual.flip_h, "右移播放 run 且朝右")
	_check(_camera.get_screen_center_position().x <= 448.1 and _camera.get_screen_center_position().y == 180.0,
		"相机受边界钳制", "cam=%s" % str(_camera.get_screen_center_position()))

	# 继续右移到边界墙，不能掉出地图
	await _tick(150)
	Input.action_release("move_right")
	await _tick(20)
	_snapshot("撞右边界")
	_check(_player.global_position.x > 750.0 and _player.global_position.x < 768.0 and _player.is_on_floor(),
		"右边界墙挡住角色不掉落", "x=%.1f" % _player.global_position.x)

	# 左移：应转身并跑到左边界
	Input.action_press("move_left")
	await _tick(120)
	_snapshot("左移 2s")
	_check(_visual.animation == &"run" and _visual.flip_h, "左移播放 run 且朝左")
	await _tick(300)
	Input.action_release("move_left")
	await _tick(20)
	_snapshot("撞左边界")
	_check(_player.global_position.x > 0.0 and _player.global_position.x < 20.0 and _player.is_on_floor(),
		"左边界墙挡住角色不掉落", "x=%.1f" % _player.global_position.x)

	# 跳跃：jump -> 顶点 -> fall -> 落地 idle
	Input.action_press("jump")
	await _tick(2)
	Input.action_release("jump")
	_snapshot("起跳")
	_check(_player.velocity.y <= -300.0 and _visual.animation == &"jump",
		"起跳初速度 -320 且播放 jump", "vy=%.1f anim=%s" % [_player.velocity.y, String(_visual.animation)])
	await _tick(26)
	_snapshot("下落")
	_check(_visual.animation == &"fall", "下落播放 fall", String(_visual.animation))
	await _tick(40)
	_snapshot("落地")
	_check(_player.is_on_floor() and absf(_player.global_position.y - 288.0) < 2.0 and _visual.animation == &"idle",
		"落地回到 y=288 且播放 idle", "y=%.1f anim=%s" % [_player.global_position.y, String(_visual.animation)])

	print("\n=== 结果：%d 项失败 ===" % _failures)
	quit(1 if _failures > 0 else 0)
