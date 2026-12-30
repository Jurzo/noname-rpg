extends "res://tests/test_case.gd"

var _main: Node
var _player: Player


func test_a_rusher_disappears_at_zero_health() -> void:
	await _open_room()
	var rusher: Rusher = _main.get_node("Fight/Rusher1")
	rusher.global_position = Vector3(0, 0, 0.6)
	var hit: AttackData = _hit_for(29)
	rusher.hurtbox.take(hit, Vector3.FORWARD)
	await run_physics(0.5)
	check(is_instance_valid(rusher), "still there with 1 health")
	rusher.hurtbox.take(hit, Vector3.FORWARD)
	var health: int = _player.hurtbox.health.current
	await run_physics(0.5)
	check(not is_instance_valid(rusher), "gone at zero")
	check_eq(_player.hurtbox.health.current, health, "health of the player")
	_close_room()


func test_a_defeated_player_does_nothing() -> void:
	await _open_room()
	_main.get_node("Fight").free()
	var defeats: Array[int] = [0]
	_player.defeated.connect(func() -> void: defeats[0] += 1)
	_player.hurtbox.take(_hit_for(99), Vector3.BACK)
	check_eq(defeats[0], 0, "defeats with 1 health")
	_player.hurtbox.take(_hit_for(99), Vector3.BACK)
	_player.hurtbox.take(_hit_for(99), Vector3.BACK)
	check_eq(defeats[0], 1, "defeats at zero")
	var at: Vector3 = _player.global_position
	var yaw: float = _player.rotation.y
	_player.move_direction = Vector3.RIGHT
	_player.face(Vector3.RIGHT)
	for press: Callable in [_player.attack_light, _player.attack_heavy, _player.dodge]:
		press.call()
		await run_physics(0.1)
		check_eq(_player.actions.phase, PlayerActions.Phase.FREE, "phase after %s" % press.get_method())
	await run_physics(0.5)
	check(_player.global_position.distance_to(at) < 0.01, "stays where it fell")
	check_eq(_player.rotation.y, yaw, "facing")
	check((_player.get_node("Look") as Node3D).basis.y.y < 0.1, "lies on the ground")
	_close_room()


func test_defeat_restarts_the_room() -> void:
	await _open_room()
	_player.global_position = Vector3(3, 0, 3)
	(_main.get_node("Fight/Rusher2") as Rusher).free()
	_player.hurtbox.take(_hit_for(100), Vector3.BACK)
	await run_physics(1.0)
	check_eq(tree().current_scene, _main, "scene while the defeat shows")
	# Drawn frames are rare while physics runs fast.
	_main.get_node("Hud").call(&"_process", 0.0)
	check((_main.get_node("Hud/Defeated") as Label).visible, "the defeat is written on the screen")
	await run_physics(1.0)
	await _check_restarted()
	_close_room()


func test_waits_for_the_last_player() -> void:
	await _open_room()
	_main.get_node("Fight").free()
	var second: Player = (load("res://scenes/player/player.tscn") as PackedScene).instantiate()
	second.position = Vector3(3, 0, 3)
	_main.add_child(second)
	var fight: Node = Node.new()
	fight.set_script(load("res://scenes/enemies/fight.gd"))
	_main.add_child(fight)
	second.hurtbox.take(_hit_for(100), Vector3.BACK)
	await run_physics(2.0)
	check_eq(tree().current_scene, _main, "scene while one still stands")
	_player.hurtbox.take(_hit_for(100), Vector3.BACK)
	await run_physics(2.0)
	await _check_restarted()
	_close_room()


func test_the_key_and_the_button_restart_the_room() -> void:
	for device: String in ["key", "button"]:
		await _open_room()
		for rusher: int in range(1, 4):
			_main.get_node("Fight/Rusher%d" % rusher).free()
		_player.hurtbox.take(_hit_for(40), Vector3.BACK)
		for pressed: bool in [true, false]:
			send(_press(device, pressed))
		await run_physics(0.2)
		await _check_restarted()
		_close_room()


func _press(device: String, pressed: bool) -> InputEvent:
	if device == "key":
		var key: InputEventKey = InputEventKey.new()
		key.physical_keycode = KEY_R
		key.pressed = pressed
		return key
	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_BACK
	button.pressed = pressed
	return button


func _hit_for(damage: int) -> AttackData:
	var attack: AttackData = AttackData.new()
	attack.damage = damage
	return attack


func _check_restarted() -> void:
	# The new room opens between drawn frames.
	for _frame: int in 10:
		if tree().current_scene == null or tree().current_scene == _main:
			await tree().process_frame
	check(tree().current_scene != null and tree().current_scene != _main, "a new room")
	_main = tree().current_scene
	_player = _main.get_node("Player")
	check_eq(_player.hurtbox.health.current, 100, "health in the new room")
	check(_player.global_position.distance_to(Vector3(0, 0, 2)) < 0.1, "back at the start")
	for rusher: int in range(1, 4):
		check(_main.has_node("Fight/Rusher%d" % rusher), "rusher %d is back" % rusher)


## The room as the game opens it, so that it can start over.
func _open_room() -> void:
	_main = (load("res://scenes/test_room/room_fight.tscn") as PackedScene).instantiate()
	_player = _main.get_node("Player")
	tree().root.add_child(_main)
	tree().current_scene = _main
	await run_physics(0.1)


func _close_room() -> void:
	_main.free()
