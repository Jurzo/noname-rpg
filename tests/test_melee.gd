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


func test_reach_and_width() -> void:
	# Name, metres to the side of the target, degrees of the whole swing.
	for swing: Array in [["light", 1.8, 120.0], ["heavy", 2.2, 160.0]]:
		var reach: float = swing[1] + 0.4
		var edge: float = deg_to_rad(swing[2] / 2.0)
		var near: float = deg_to_rad(5.0)
		for place: Array in [
			[Vector3.FORWARD * (reach - 0.1), true, "just in reach"],
			[Vector3.FORWARD * (reach + 0.1), false, "just out of reach"],
			[Vector3.FORWARD.rotated(Vector3.UP, edge - near) * 1.5, true, "at the left end"],
			[Vector3.FORWARD.rotated(Vector3.UP, edge + near) * 1.5, false, "past the left end"],
			[Vector3.FORWARD.rotated(Vector3.UP, near - edge) * 1.5, true, "at the right end"],
			[Vector3.FORWARD.rotated(Vector3.UP, -near - edge) * 1.5, false, "past the right end"],
		]:
			await _open_room([place[0] as Vector3])
			_player.call("attack_%s" % swing[0])
			await run_physics(1.1)
			check_eq(_health(0) < 30, place[1], "%s attack hits %s" % [swing[0], place[2]])
			_close_room()


func test_hits_when_the_weapon_gets_there() -> void:
	await _open_room([Vector3(1.4, 0, -0.9), Vector3(-1.4, 0, -0.9)])
	_player.attack_heavy()
	var right_first: Array[bool] = [false]
	await run_physics(1.1, func() -> void:
		if _health(0) < 30 and _health(1) == 30:
			right_first[0] = true
	)
	check(right_first[0], "the right one is hit before the left one")
	check_eq(_health(1), 5, "health of the left one")
	_close_room()


func test_length_of_attacks_and_pause_when_they_land() -> void:
	var sword: WeaponData = load("res://scenes/combat/starting_sword.tres")
	for swing: Array in [[sword.light, 0.4, 0.05], [sword.heavy, 0.9, 0.1]]:
		check_eq(_ticks_of(swing[0], 0), roundi(swing[1] * 60), "ticks of a miss")
		var with_pause: int = roundi((swing[1] + swing[2]) * 60)
		check_eq(_ticks_of(swing[0], 1), with_pause, "ticks when it lands")
		check_eq(_ticks_of(swing[0], 2), with_pause, "ticks when it lands on two")


func test_attacks_slow_the_walk() -> void:
	await _open_room([])
	for swing: Array in [["light", 0.5, 0.15], ["heavy", 0.25, 0.3]]:
		_player.global_position = PLAYER_AT
		_player.move_direction = Vector3.RIGHT
		await run_physics(0.3)
		check_near(_player.velocity.length(), 5.0, 0.01, "speed before")
		_player.call("attack_%s" % swing[0])
		await run_physics(swing[2])
		check_near(_player.velocity.length(), 5.0 * swing[1], 0.01, "speed during a %s attack" % swing[0])
		await run_physics(1.0)
		check_near(_player.velocity.length(), 5.0, 0.01, "speed after")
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


func _ticks_of(attack: AttackData, targets: int) -> int:
	var actions: PlayerActions = PlayerActions.new()
	var target: Hurtbox = Hurtbox.new()
	actions.press_attack(attack)
	actions.tick(1.0 / 60)
	var ticks: int = 0
	while actions.phase != PlayerActions.Phase.FREE and ticks < 200:
		if actions.phase == PlayerActions.Phase.HIT and actions.struck.size() < targets:
			actions.land_on(target)
		actions.tick(1.0 / 60)
		ticks += 1
	target.free()
	return ticks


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
