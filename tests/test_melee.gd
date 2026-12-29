extends "res://tests/test_case.gd"

const PLAYER_AT: Vector3 = Vector3(0, 0, 2)

var _main: Node
var _player: Player
var _dummies: Array[TrainingDummy] = []


func test_damage_after_armour() -> void:
	check_eq(Health.after_armour(25, 0), 25, "no armour")
	check_eq(Health.after_armour(25, 100), 13, "12.5 is rounded once, at the end")
	check_eq(Health.after_armour(10, 50), 7, "some armour")


func test_light_and_heavy_damage() -> void:
	await _open_room([Vector3(0, 0, -1.5)])
	_player.attack_light()
	await run_physics(0.6)
	check_eq(_health(0), 20, "health after one light attack")
	_player.attack_heavy()
	await run_physics(0.4)
	check_eq(_health(0), 20, "health while a heavy attack winds up")
	await run_physics(0.3)
	check_eq(_health(0), 0, "health after a heavy attack")
	_close_room()


func test_a_heavy_attack_takes_25() -> void:
	await _open_room([Vector3(0, 0, -1.5)])
	_player.attack_heavy()
	await run_physics(1.2)
	check_eq(_health(0), 5, "health after one heavy attack")
	_close_room()


func test_one_swing_hits_each_target_in_reach_once() -> void:
	await _open_room([Vector3(-1.2, 0, -1.2), Vector3(0, 0, -1.7), Vector3(1.2, 0, -1.2)])
	var hits: Array[int] = [0, 0, 0]
	for i: int in 3:
		_dummies[i].hurtbox.was_hit.connect(
			func(_attack: AttackData, _direction: Vector3) -> void: hits[i] += 1
		)
	_player.attack_light()
	await run_physics(0.6)
	check_eq(hits, [1, 1, 1] as Array[int], "hits after one swing")
	_player.attack_light()
	await run_physics(0.6)
	check_eq(hits, [2, 2, 2] as Array[int], "hits after two swings")
	_close_room()


func test_misses_what_is_far_or_behind() -> void:
	# The reach is to the side of the target, which is 0.4 m thick.
	await _open_room([Vector3(0, 0, -2.3), Vector3(0, 0, 1.2), Vector3(1.5, 0, 0.5)])
	_player.attack_light()
	await run_physics(0.6)
	for i: int in 3:
		check_eq(_health(i), 30, "health of dummy %d" % i)
	_close_room()


func test_does_not_hit_through_a_wall() -> void:
	# With a thin crate in between, and then without it.
	await _open_room([Vector3(0, 0, -1.7)])
	var crate: Node3D = _main.get_node("TestRoom/Crate")
	crate.global_transform = Transform3D(Basis.from_scale(Vector3.ONE), PLAYER_AT + Vector3(0, 0.75, -0.85))
	crate.scale = Vector3(1, 1, 0.1)
	await run_physics(0.05)
	_player.attack_light()
	await run_physics(0.6)
	check_eq(_health(0), 30, "health behind the crate")
	crate.free()
	await run_physics(0.05)
	_player.attack_light()
	await run_physics(0.6)
	check_eq(_health(0), 20, "health without the crate")
	_close_room()


func test_can_not_turn_a_swing_around_itself() -> void:
	await _open_room([Vector3(0, 0, -1.5), Vector3(0, 0, 1.5)])
	_player.attack_light()
	await run_physics(0.6, func() -> void:
		if _player.actions.phase == PlayerActions.Phase.HIT:
			_player.face(Vector3.BACK)
	)
	check_eq(_health(0), 20, "health in front")
	check_eq(_health(1), 30, "health behind")
	_close_room()


func test_a_press_just_before_the_end_starts_the_next_attack() -> void:
	var sword: WeaponData = load("res://scenes/combat/starting_sword.tres")
	for early: Array in [[0.1, true], [0.3, false]]:
		var actions: PlayerActions = PlayerActions.new()
		actions.press_attack(sword.light)
		var length: float = sword.light.wind_up + sword.light.hit + sword.light.recovery
		var press_at: int = roundi((length - early[0]) * 60)
		for tick: int in roundi(length * 60) + 3:
			if tick == press_at:
				actions.press_attack(sword.light)
			actions.tick(1.0 / 60)
		check_eq(
			actions.phase != PlayerActions.Phase.FREE, early[1], "attacks again, pressed %s s early" % early[0]
		)


func test_a_dummy_falls_after_three_light_hits_and_gets_up() -> void:
	await _open_room([Vector3(0, 0, -1.5)])
	var look: Node3D = _dummies[0].get_node("Look")
	for _attack: int in 3:
		check(look.global_basis.y.y > 0.7, "stands")
		_player.attack_light()
		await run_physics(0.5)
	check_eq(_health(0), 0, "health after three")
	await run_physics(0.5)
	check(look.global_basis.y.y < 0.3, "lies down")
	check(look.global_basis.y.z < -0.9, "away from the player")
	await run_physics(2.0)
	check_eq(_health(0), 30, "health after getting up")
	check(look.global_basis.y.y > 0.95, "stands again")
	_close_room()


func test_a_dummy_blocks_the_way() -> void:
	await _open_room([Vector3(0, 0, -2)])
	_player.move_direction = Vector3.FORWARD
	await run_physics(1.0)
	check_near(_player.global_position.z, PLAYER_AT.z - 1.2, 0.05, "stopped at the dummy")
	_close_room()


## Places dummies relative to the player, who faces -Z, and moves the rest away.
func _open_room(places: Array[Vector3]) -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	# These tests steer the character themselves.
	_main.get_node("PlayerInput").free()
	_player = _main.get_node("Player")
	_dummies.clear()
	for node: Node in _main.get_node("TestRoom").get_children():
		if node is TrainingDummy:
			var dummy: TrainingDummy = node
			if _dummies.size() < places.size():
				dummy.position = PLAYER_AT + places[_dummies.size()]
				_dummies.append(dummy)
			else:
				dummy.position = Vector3(-8, 0, 8)
	tree().root.add_child(_main)
	await run_physics(0.1)


func _health(dummy: int) -> int:
	return _dummies[dummy].hurtbox.health.current


func _close_room() -> void:
	_main.free()
