extends "res://tests/test_case.gd"

const TICK: float = 1.0 / 60
const PLAYER_AT: Vector3 = Vector3(0, 0, 4)
## Seconds, from the numbers in `docs/features/combat/design.md`.
const SHORTEST_WARNING: float = 0.5

var _main: Node
var _player: Player
var _shooter: Shooter


func test_keeps_6_to_10_m_from_a_player_who_stands() -> void:
	# From near, from in between, and from farther than it can shoot.
	for at: Vector3 in [Vector3(0, 0, 1), Vector3(-2, 0, -3), Vector3(9, 0, -9), Vector3(-9, 0, 9)]:
		await _open_room(at)
		await run_physics(3.0)
		var closest: Array[float] = [INF]
		var farthest: Array[float] = [0.0]
		await run_physics(6.0, func() -> void:
			closest[0] = minf(closest[0], _distance())
			farthest[0] = maxf(farthest[0], _distance())
		)
		check(closest[0] >= 5.9, "from %s, came as close as %s m" % [at, closest[0]])
		check(farthest[0] <= 10.0, "from %s, went as far as %s m" % [at, farthest[0]])
		check(_player.hurtbox.health.current < 1000, "from %s, it hit the player" % at)
		_close_room()


func test_backs_off_when_the_player_comes_close() -> void:
	await _open_room(Vector3(0, 0, -3))
	await run_physics(1.5)
	for _time: int in 3:
		_player.global_position = _shooter.global_position + Vector3(0, 0, 2.5)
		await run_physics(4.0)
		check(_distance() >= 5.9, "got away to %s m" % _distance())
	_close_room()


func test_a_player_can_catch_it() -> void:
	await _open_room(Vector3(0, 0, -3))
	var caught: Array[bool] = [false]
	await run_physics(8.0, func() -> void:
		_player.move_direction = PlayerMotion.direction_to_point(
			_player.global_position, _shooter.global_position
		)
		caught[0] = caught[0] or _distance() < 1.8
	)
	check(caught[0], "within reach of the sword")
	_close_room()


func test_finds_a_place_that_it_can_shoot_from() -> void:
	# The pillar is right between them at first.
	await _open_room(Vector3(5, 0, -8.5))
	_player.global_position = Vector3(5, 0, 0)
	await run_physics(0.05)
	check(Melee.wall_between(_space(), _shooter.hurtbox.global_position, _player.center()), "hidden")
	var start: Vector3 = _shooter.global_position
	await run_physics(5.0)
	check(_player.hurtbox.health.current < 1000, "hit the player from %s" % _shooter.global_position)
	check(_shooter.global_position.distance_to(start) > 1.0, "walked for it")
	_close_room()


func test_walks_around_the_player_and_not_past() -> void:
	await _open_room(Vector3(0, 0, -3))
	_shooter.target = _player
	var aside: float = _shooter._cost_of_way(PLAYER_AT + Vector3(-7, 0, 0))
	var behind: float = _shooter._cost_of_way(PLAYER_AT + Vector3(0, 0, 1))
	check(behind > aside, "a place behind the player costs %s, one aside %s" % [behind, aside])
	_close_room()


func test_a_shot_needs_room_beside_it() -> void:
	await _open_room(Vector3(0, 0, -3))
	_shooter.target = _player
	var from: Vector3 = _shooter.hurtbox.global_position
	check(_shooter._can_hit_from(from, Shooter.SHOT_SIDE), "nothing is in the way")
	var crate: Node3D = _main.get_node("TestRoom/Crate")
	# It is 1 m wide, and its side is 0.2 m from the middle of the shot.
	crate.global_transform = Transform3D(Basis.from_scale(Vector3(0.5, 2, 0.5)), Vector3(0.7, 1, 1))
	await run_physics(0.05)
	check(not _shooter._can_hit_from(from, Shooter.SHOT_SIDE), "the crate would be grazed")
	check(_shooter._can_hit_from(from, 0.0), "but not hit")
	_close_room()


func test_the_red_lane_ends_where_the_shot_does() -> void:
	await _open_room(Vector3(0, 0, -3))
	var crate: Node3D = _main.get_node("TestRoom/Crate")
	crate.global_transform = Transform3D(Basis.from_scale(Vector3(1.5, 2, 0.1)), PLAYER_AT + Vector3(0, 1, 2))
	await _wait_for_warning()
	# Time to turn to the player.
	await run_physics(0.6)
	var look: EnemyLook = _shooter.get_node("Look")
	look._physics_process(0.0)
	var length: float = (_shooter.get_node("Lane") as Node3D).scale.z
	check_near(length, 5.9 - _shooter.global_position.z, 0.1, "metres to the crate")
	_close_room()


func test_two_do_not_share_a_place() -> void:
	await _open_room(Vector3(0.5, 0, -8))
	var other: Shooter = _spawn(Vector3(-0.5, 0, -8))
	await run_physics(0.05)
	other.wake()
	await run_physics(5.0)
	var apart: float = other.global_position.distance_to(_shooter.global_position)
	check(apart > 1.5, "%s m apart" % apart)
	_close_room()


func test_every_shot_warns_first_and_comes_every_2_s() -> void:
	await _open_room(Vector3(0, 0, -3))
	var lane: Node3D = _shooter.get_node("Lane")
	var time: Array[float] = [0.0]
	var warned: Array[float] = [0.0]
	var warnings: Array[float] = []
	var shots_at: Array[float] = []
	await run_physics(9.0, func() -> void:
		time[0] += TICK
		if _shooter.actions.phase == PlayerActions.Phase.WIND_UP and lane.visible:
			warned[0] += TICK
		elif _shots().size() > shots_at.size() - _gone(shots_at, time[0]) and warned[0] > 0.0:
			warnings.append(warned[0])
			shots_at.append(time[0])
			warned[0] = 0.0
	)
	check(warnings.size() >= 4, "shot %d times" % warnings.size())
	for warning: float in warnings:
		check(warning >= SHORTEST_WARNING, "warned for %s s" % warning)
	for i: int in range(1, shots_at.size()):
		check_near(shots_at[i] - shots_at[i - 1], 2.0, 0.05, "seconds between shots")
	_close_room()


func test_a_shot_does_10_damage() -> void:
	await _open_room(Vector3(0, 0, -3))
	await _wait_for_shot()
	await run_physics(1.2)
	check_eq(_player.hurtbox.health.current, 990, "health")
	_close_room()


func test_a_step_aside_or_a_dodge_is_enough() -> void:
	for dodges: bool in [false, true]:
		await _open_room(Vector3(0, 0, -3))
		await _wait_for_shot()
		_player.move_direction = Vector3.RIGHT
		if dodges:
			_player.dodge()
		await run_physics(0.4)
		_player.move_direction = Vector3.ZERO
		await run_physics(0.8)
		check_eq(_player.hurtbox.health.current, 1000, "health, with a dodge: %s" % dodges)
		_close_room()


func test_a_tree_stops_a_shot() -> void:
	await _open_room(Vector3(0, 0, -3))
	await _wait_for_shot()
	var crate: Node3D = _main.get_node("TestRoom/Crate")
	crate.global_transform = Transform3D(Basis.from_scale(Vector3(1, 2, 0.1)), PLAYER_AT + Vector3(0, 1, -2))
	await run_physics(1.2)
	check_eq(_player.hurtbox.health.current, 1000, "health behind the crate")
	_close_room()


func test_hits_a_player_on_higher_ground() -> void:
	await _open_room(Vector3(-5, 0, 3))
	_player.global_position = Vector3(-5, 1, -4)
	await run_physics(3.0)
	check(_player.hurtbox.health.current < 1000, "hit on the platform")
	_close_room()


func test_a_heavy_attack_interrupts() -> void:
	# Name, whether the attack goes on.
	for swing: Array in [["heavy", false], ["light", true]]:
		await _open_room(Vector3(0, 0, -3))
		_shooter.hurtbox.health = Health.new(1000)
		await _wait_for_warning()
		_player.global_position = _shooter.global_position + Vector3(0, 0, 1.2)
		_player.weapon = _player.weapon.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
		_player.weapon.heavy.wind_up = 0.1
		_player.call("attack_%s" % swing[0])
		await run_physics(0.3)
		check(_shooter.hurtbox.health.current < 1000, "the %s attack hit" % swing[0])
		check_eq(_shooter.actions.phase == PlayerActions.Phase.WIND_UP, swing[1], "still warns")
		check_eq(_shooter.stagger() > 0.0, not swing[1], "is helpless")
		await run_physics(0.5)
		check_eq(_player.hurtbox.health.current < 1000, swing[1], "the player was hit")
		await run_physics(4.0)
		check(_player.hurtbox.health.current < 1000, "shoots again later")
		_close_room()


func test_does_not_hurt_other_enemies() -> void:
	await _open_room(Vector3(0, 0, -3))
	var rusher: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
	rusher.position = Vector3(0, 0, 0)
	rusher.speed = 0.0
	_main.add_child(rusher)
	await run_physics(3.0)
	check_eq(rusher.hurtbox.health.current, 30, "health of the rusher in between")
	check(_player.hurtbox.health.current < 1000, "the shot went on to the player")
	_close_room()


func test_one_that_is_held_up_passes_it_and_then_not_any_more() -> void:
	await _open_room(Vector3(0, 0, -3))
	var rusher: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
	rusher.position = Vector3(0, 0, -4)
	_main.add_child(rusher)
	rusher._pass_who_gives_way(Vector3.BACK, 0.0)
	check(rusher.get_collision_exceptions().is_empty(), "not held up yet")
	rusher._pass_who_gives_way(Vector3.BACK, Enemy.HELD_UP_TIME)
	check(_shooter in rusher.get_collision_exceptions(), "walks through the shooter")
	rusher.global_position = Vector3(0, 0, -6)
	rusher._pass_who_gives_way(Vector3.BACK, 0.0)
	check(rusher.get_collision_exceptions().is_empty(), "solid for each other again")
	check(_shooter.get_collision_exceptions().is_empty(), "the shooter too")
	_close_room()


func test_a_slow_makes_it_walk_at_half_speed() -> void:
	await _open_room(Vector3(8, 0, -9))
	_player.global_position = Vector3(-8, 0, 9)
	await run_physics(0.6)
	check_near(_shooter.velocity.length(), 3.5, 0.05, "speed")
	_shooter.hurtbox.take((load("res://scenes/combat/starting_staff.tres") as WeaponData).heavy, Vector3.FORWARD)
	await run_physics(0.3)
	check_near(_shooter.velocity.length(), 1.75, 0.05, "speed when slowed")
	_close_room()


func test_stops_when_no_player_stands() -> void:
	await _open_room(Vector3(0, 0, -3))
	_player.hurtbox.health.lose(1000)
	await run_physics(3.0)
	check_eq(_shooter.state, Enemy.State.WAIT, "state")
	_close_room()


## How many of the shots so far have hit or ended by now.
func _gone(shots_at: Array[float], now: float) -> int:
	return shots_at.filter(func(at: float) -> bool: return now - at > 1.9).size()


func _shots() -> Array[Bolt]:
	var shots: Array[Bolt] = []
	for node: Node in _main.get_children():
		if node is Bolt and not node.is_queued_for_deletion():
			shots.append(node)
	return shots


func _wait_for_warning() -> void:
	for _tick: int in 300:
		if _shooter.actions.phase == PlayerActions.Phase.WIND_UP:
			return
		await run_physics(TICK)
	check(false, "never warned")


func _wait_for_shot() -> void:
	for _tick: int in 300:
		if not _shots().is_empty():
			return
		await run_physics(TICK)
	check(false, "never shot")


func _distance() -> float:
	return _shooter.global_position.distance_to(_player.global_position)


func _space() -> PhysicsDirectSpaceState3D:
	return _player.get_world_3d().direct_space_state


func _spawn(at: Vector3) -> Shooter:
	var shooter: Shooter = (load("res://scenes/shooter/shooter.tscn") as PackedScene).instantiate()
	shooter.position = at
	_main.add_child(shooter)
	return shooter


## The room with one shooter that is awake, and the dummies out of the way.
func _open_room(shooter_at: Vector3) -> void:
	_main = room_without_rushers()
	_main.get_node("PlayerInput").free()
	for dummy: int in range(1, 5):
		_main.get_node("TestRoom/Dummy%d" % dummy).free()
	_player = _main.get_node("Player")
	_player.position = PLAYER_AT
	_shooter = _spawn(shooter_at)
	tree().root.add_child(_main)
	_player.hurtbox.health = Health.new(1000)
	await run_physics(0.05)
	_shooter.wake()


func _close_room() -> void:
	_main.free()
