extends "res://tests/test_case.gd"

const PLAYER_AT: Vector3 = Vector3(0, 0, 2)
const TICK: float = 1.0 / 60
## Seconds, from the numbers in `docs/features/combat/design.md`.
const SHORTEST_WARNING: float = 0.5

var _main: Node
var _player: Player
var _rusher: Rusher


func test_waits_until_a_player_is_near() -> void:
	await _open_room(Vector3(0, 0, -6.5))
	await run_physics(1.0)
	check_eq(_rusher.state, Rusher.State.WAIT, "state at 8.5 m")
	_player.global_position = Vector3(0, 0, 1)
	await run_physics(0.1)
	check_eq(_rusher.state, Rusher.State.CHASE, "state at 7.5 m")
	_close_room()


func test_does_not_notice_through_a_wall() -> void:
	await _open_room(Vector3(0, 0, 7), Vector3(0, 0.75, 4.5))
	var crate: Node = _main.get_node("TestRoom/Crate")
	await run_physics(1.0)
	check_eq(_rusher.state, Rusher.State.WAIT, "state behind the crate")
	crate.free()
	await run_physics(0.1)
	check_eq(_rusher.state, Rusher.State.CHASE, "state without the crate")
	_close_room()


func test_runs_around_obstacles_and_attacks() -> void:
	# On the other side of the platform and the ramp, which are 8 m wide together.
	await _open_room(Vector3(-4, 0, -7))
	_player.global_position = Vector3(-4, 0, -1.5)
	_rusher.state = Rusher.State.CHASE
	var hit_at: Array[float] = [0.0]
	var time: Array[float] = [0.0]
	await run_physics(6.0, func() -> void:
		time[0] += TICK
		if hit_at[0] == 0.0 and _player.hurtbox.health.current < 100:
			hit_at[0] = time[0]
	)
	check(hit_at[0] > 0.0, "got to the player, and is at %s" % _rusher.global_position)
	_close_room()


func test_climbs_the_ramp() -> void:
	await _open_room(Vector3(3, 0, -4))
	_player.global_position = Vector3(-5, 1, -4)
	_rusher.state = Rusher.State.CHASE
	await run_physics(4.0)
	check(_player.hurtbox.health.current < 100, "hit a player on the platform")
	_close_room()


func test_starts_no_attack_out_of_reach() -> void:
	await _open_room(Vector3(0, 0, -4))
	var farthest: Array[float] = [0.0]
	await run_physics(3.0, func() -> void:
		if _rusher.actions.phase == PlayerActions.Phase.WIND_UP:
			farthest[0] = maxf(farthest[0], _distance())
	)
	check(farthest[0] > 0.0, "attacked")
	check(farthest[0] <= _rusher.attack.reach + 0.4, "started at %s m" % farthest[0])
	_close_room()


func test_every_attack_warns_first() -> void:
	await _open_room(Vector3(0, 0, -4))
	_player.hurtbox.health = Health.new(1000)
	var area: Node3D = _rusher.get_node("Area")
	var warned: Array[float] = [0.0]
	var warnings: Array[float] = []
	var before: Array[int] = [1000]
	await run_physics(8.0, func() -> void:
		if _rusher.actions.phase == PlayerActions.Phase.WIND_UP and area.visible:
			warned[0] += TICK
		if _player.hurtbox.health.current < before[0]:
			check_eq(before[0] - _player.hurtbox.health.current, 15, "damage")
			before[0] = _player.hurtbox.health.current
			warnings.append(warned[0])
			warned[0] = 0.0
	)
	check(warnings.size() >= 3, "attacked again and again, %d times" % warnings.size())
	for warning: float in warnings:
		check(warning >= SHORTEST_WARNING - 0.001, "warned for %s s" % warning)
	_close_room()


func test_walking_away_from_the_warning_is_enough() -> void:
	await _open_room(Vector3(0, 0, -4))
	await _wait_for(PlayerActions.Phase.WIND_UP)
	_player.move_direction = Vector3.BACK
	await run_physics(0.8)
	check_eq(_player.hurtbox.health.current, 100, "health")
	_close_room()


func test_turns_after_the_target_while_it_warns() -> void:
	await _open_room(Vector3(0, 0, -4))
	await _wait_for(PlayerActions.Phase.WIND_UP)
	# Out of the width of an attack that would keep its direction.
	_player.global_position = _rusher.global_position + _rusher.facing().rotated(Vector3.UP, 1.4) * 1.2
	await _wait_for(PlayerActions.Phase.RECOVERY)
	check(_player.hurtbox.health.current < 100, "the player was hit")
	_close_room()


func test_starts_no_attack_through_a_wall() -> void:
	# The crate is thin, and the rusher is just behind it.
	await _open_room(Vector3(0, 0, 9))
	(_main.get_node("TestRoom/Crate") as Node3D).global_transform = Transform3D(
		Basis.from_scale(Vector3(1, 1, 0.1)), Vector3(0, 0.75, 2.7)
	)
	await run_physics(0.05)
	_rusher.global_position = Vector3(0, 0, 3.4)
	_rusher.velocity = Vector3.ZERO
	_rusher.speed = 0.0
	await run_physics(0.05)
	_rusher.state = Rusher.State.CHASE
	await run_physics(1.0)
	check(_distance() - 0.4 <= _rusher.attack.reach * Rusher.ATTACK_WITHIN, "near enough to attack")
	check_eq(_rusher.actions.phase, PlayerActions.Phase.FREE, "phase behind the crate")
	(_main.get_node("TestRoom/Crate") as Node3D).free()
	await run_physics(0.2)
	check_eq(_rusher.actions.phase, PlayerActions.Phase.WIND_UP, "phase without the crate")
	_close_room()


func test_wakes_others_nearby() -> void:
	await _open_room(Vector3(0, 0, -5))
	var others: Array[Rusher] = []
	for at: Vector3 in [Vector3(0, 0, -9), Vector3(6, 0, -9)]:
		var other: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
		other.position = at
		_main.add_child(other)
		others.append(other)
	_rusher.state = Rusher.State.WAIT
	await run_physics(0.05)
	check_eq(others[0].state, Rusher.State.CHASE, "state of one 4 m away, 11 m from the player")
	check_eq(others[1].state, Rusher.State.WAIT, "state of one 7 m away")
	_close_room()


func test_a_heavy_attack_interrupts() -> void:
	# Name, whether the attack goes on, health left.
	for swing: Array in [["heavy", false, 5], ["light", true, 20]]:
		await _open_room(Vector3(0, 0, -4))
		_player.weapon = _player.weapon.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
		# So that it lands early in the warning, and one swing is all there is.
		_player.weapon.heavy.wind_up = 0.1
		await _wait_for(PlayerActions.Phase.WIND_UP)
		_player.call("attack_%s" % swing[0])
		await run_physics(0.3)
		check_eq(_rusher.hurtbox.health.current, swing[2], "health after a %s attack" % swing[0])
		check_eq(_rusher.actions.phase == PlayerActions.Phase.WIND_UP, swing[1], "still attacks")
		await run_physics(0.5)
		check_eq(_player.hurtbox.health.current < 100, swing[1], "the player was hit")
		await run_physics(2.0)
		check(_player.hurtbox.health.current < 100, "attacks again later")
		_close_room()


func test_targets_the_nearest_of_two_players() -> void:
	await _open_room(Vector3(0, 0, -5))
	var second: Player = (load("res://scenes/player/player.tscn") as PackedScene).instantiate()
	second.position = Vector3(3, 0, -6)
	_main.add_child(second)
	await run_physics(3.0)
	check_eq(_rusher.target, second, "target")
	check_eq(_player.hurtbox.health.current, 100, "health of the far player")
	check(second.hurtbox.health.current < 100, "the near player was hit")
	second.hurtbox.health.lose(100)
	await run_physics(4.0)
	check_eq(_rusher.target, _player, "target after the first one's defeat")
	check(_player.hurtbox.health.current < 100, "the other player was hit")
	_close_room()


func test_nearest_without_anyone_left() -> void:
	var nobody: Array[Player] = []
	check_eq(Rusher.nearest(Vector3.ZERO, nobody), null, "of an empty list")
	await _open_room(Vector3(0, 0, -4))
	_player.hurtbox.health.lose(100)
	await run_physics(0.5)
	check_eq(_rusher.state, Rusher.State.WAIT, "state when every player is defeated")
	_close_room()


func test_does_not_hurt_other_enemies() -> void:
	await _open_room(Vector3(0, 0, 0.6))
	var dummy: TrainingDummy = _main.get_node("TestRoom/Dummy1")
	var other: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
	other.position = Vector3(0.9, 0, 0.8)
	_main.add_child(other)
	dummy.global_position = Vector3(-0.9, 0, 0.8)
	await run_physics(3.0)
	check(_player.hurtbox.health.current < 100, "the player was hit")
	check_eq(dummy.hurtbox.health.current, 30, "health of the dummy")
	check_eq(other.hurtbox.health.current, 30, "health of the other rusher")
	check_eq(_rusher.hurtbox.health.current, 30, "health of the rusher")
	_close_room()


func test_does_not_queue_for_good_behind_others() -> void:
	# Places in the room where the last one used to stay behind the first two.
	for at: Vector3 in [Vector3(-8, 0, -3), Vector3(1, 0, -1), Vector3(4, 0, 8)]:
		await _open_room(Vector3(-1.7, 0, -8))
		for beside: Vector3 in [Vector3(0, 0, -8.3), Vector3(1.7, 0, -8)]:
			var other: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
			other.position = beside
			_main.add_child(other)
		var dummies: Array[Vector3] = [
			Vector3(2.6, 0, -1.6), Vector3(3.8, 0, -1.4), Vector3(3.3, 0, -2.6), Vector3(-7, 0, 1)
		]
		for dummy: int in 4:
			(_main.get_node("TestRoom/Dummy%d" % (dummy + 1)) as Node3D).global_position = dummies[dummy]
		_player.global_position = at
		_player.hurtbox.health = Health.new(1000)
		var attackers: Dictionary[Node, bool] = {}
		for node: Node in tree().get_nodes_in_group(&"enemies"):
			(node as Rusher).state = Rusher.State.CHASE
		await run_physics(8.0, func() -> void:
			for node: Node in tree().get_nodes_in_group(&"enemies"):
				if (node as Rusher).state == Rusher.State.ATTACK:
					attackers[node] = true
		)
		check_eq(attackers.size(), 3, "rushers that got to attack at %s" % at)
		_close_room()


func test_three_get_to_the_player_together() -> void:
	await _open_room(Vector3(-1.7, 0, -8))
	for at: Vector3 in [Vector3(0, 0, -8.3), Vector3(1.7, 0, -8)]:
		var other: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
		other.position = at
		_main.add_child(other)
	_player.global_position = Vector3(0, 0, -0.6)
	_player.hurtbox.health = Health.new(1000)
	var attackers: Dictionary[Node, bool] = {}
	await run_physics(5.0, func() -> void:
		for node: Node in _main.get_children():
			if node is Rusher and (node as Rusher).state == Rusher.State.ATTACK:
				attackers[node] = true
	)
	check_eq(attackers.size(), 3, "rushers that got to attack")
	_close_room()


func _distance() -> float:
	return _rusher.global_position.distance_to(_player.global_position)


func _wait_for(phase: PlayerActions.Phase) -> void:
	for _tick: int in 300:
		if _rusher.actions.phase == phase:
			return
		await run_physics(TICK)
	check(false, "never got to phase %s" % phase)


## The room with one rusher, and the dummies out of the way.
func _open_room(rusher_at: Vector3, crate_at: Vector3 = Vector3(5, 0.75, 4.5)) -> void:
	_main = room_without_rushers()
	_main.get_node("PlayerInput").free()
	for dummy: int in range(1, 5):
		(_main.get_node("TestRoom/Dummy%d" % dummy) as Node3D).position = Vector3(8, 0, 6 + dummy * 0.8)
	(_main.get_node("TestRoom/Crate") as Node3D).position = crate_at
	_player = _main.get_node("Player")
	_player.position = PLAYER_AT
	_rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
	_rusher.position = rusher_at
	_main.add_child(_rusher)
	tree().root.add_child(_main)
	await run_physics(0.05)


func _close_room() -> void:
	_main.free()
