extends "res://tests/test_case.gd"

const TICK: float = 1.0 / 60
const PLAYER_AT: Vector3 = Vector3(0, 0, 9)
## Metres from the middle of a character to its side.
const RADIUS: float = 0.4
const BOW: int = 1

var _data: ShotData = (load("res://scenes/combat/starting_bow.tres") as WeaponData).light
var _main: Node
var _player: Player
var _dummies: Array[TrainingDummy] = []


func test_damage_and_flight_grow_with_the_draw() -> void:
	# Seconds held, share of the draw, damage, metres.
	for hold: Array in [[0.0, 0.0, 8, 9.0], [0.475, 0.5, 14, 13.5], [0.8, 1.0, 20, 18.0], [3.0, 1.0, 20, 18.0]]:
		var drawn: float = _drawn_after(hold[0])
		check_near(drawn, hold[1], 0.03, "share after %s s" % hold[0])
		check_eq(_data.damage_at(hold[1]), hold[2], "damage after %s s" % hold[0])
		check_near(_data.flight_at(hold[1]), hold[3], 0.001, "flight after %s s" % hold[0])


func test_a_draw_is_full_after_0_8_s_and_not_before() -> void:
	check_eq(_drawn_after(0.8), 1.0, "share at 0.8 s")
	check(_drawn_after(0.8 - TICK) < 1.0, "share one tick earlier")


func test_shoots_when_let_go() -> void:
	# Seconds held, health left.
	for hold: Array in [[0.02, 22], [0.85, 10]]:
		await _open_room([Vector3(0, 0, -4)])
		_player.attack_light()
		await run_physics(hold[0])
		check_eq(_health(0), 30, "health while held")
		_player.release_attack()
		await run_physics(0.5)
		check_eq(_health(0), hold[1], "health after holding for %s s" % hold[0])
		_close_room()


func test_holds_a_full_draw_until_let_go() -> void:
	await _open_room([Vector3(0, 0, -4)])
	_player.attack_light()
	await run_physics(3.0)
	check_eq(_player.actions.phase, PlayerActions.Phase.DRAW, "phase after 3 s")
	check_eq(_arrows().size(), 0, "arrows")
	_player.release_attack()
	await run_physics(0.05)
	check_eq(_arrows().size(), 1, "arrows after letting go")
	_close_room()


func test_a_full_draw_flies_farther() -> void:
	# Seconds held, metres to the side of the target, whether it hits.
	for shot: Array in [[0.02, 8.8, true], [0.02, 9.2, false], [0.85, 17.8, true], [0.85, 18.2, false]]:
		await _open_room([Vector3(0, 0, -shot[1] - RADIUS)])
		await _shoot(shot[0])
		check_eq(_health(0) < 30, shot[2], "held for %s s, hits at %s m" % [shot[0], shot[1]])
		_close_room()


func test_hits_only_the_first_in_its_way_and_once() -> void:
	# At the usual speed, and at one that crosses the room in one tick.
	for speed: float in [_data.speed, 2000.0]:
		await _open_room([Vector3(0, 0, -5), Vector3(0, 0, -7)])
		_set_speed(speed)
		var hits: Array[int] = [0]
		_dummies[0].hurtbox.was_hit.connect(
			func(_attack: AttackData, _direction: Vector3) -> void: hits[0] += 1
		)
		await _shoot(0.85)
		check_eq(hits[0], 1, "hits on the first at %s m/s" % speed)
		check_eq(_health(0), 10, "health of the first")
		check_eq(_health(1), 30, "health of the one behind")
		check_eq(_arrows().size(), 0, "arrows left")
		_close_room()


func test_does_not_fly_through_walls() -> void:
	for speed: float in [_data.speed, 2000.0]:
		await _open_room([Vector3(0, 0, -6)])
		_set_speed(speed)
		var crate: Node3D = _main.get_node("TestRoom/Crate")
		crate.global_transform = Transform3D(
			Basis.from_scale(Vector3(1, 1, 0.02)), PLAYER_AT + Vector3(0, 0.75, -3)
		)
		await run_physics(0.05)
		await _shoot(0.85)
		check_eq(_health(0), 30, "health behind the wall at %s m/s" % speed)
		check_eq(_arrows().size(), 1, "arrows stuck in the wall")
		if _arrows().size() == 1:
			check_near(_arrows()[0].global_position.z, PLAYER_AT.z - 3, 0.2, "where it got stuck")
		await run_physics(2.0)
		check_eq(_arrows().size(), 0, "arrows later")
		_close_room()


func test_hits_someone_who_stands_against_the_shooter() -> void:
	await _open_room([Vector3(0, 0, -0.3)])
	await _shoot(0.02)
	check_eq(_health(0), 22, "health")
	_close_room()


func test_passes_through_a_dodge() -> void:
	await _open_room([Vector3(0, 0, -6)])
	var other: Player = (load("res://scenes/player/player.tscn") as PackedScene).instantiate()
	other.position = PLAYER_AT + Vector3(0, 0, -3)
	other.dodge_speed = 0.0
	_main.add_child(other)
	await run_physics(0.05)
	_player.attack_light()
	await run_physics(0.85)
	other.dodge()
	_player.release_attack()
	await run_physics(0.5)
	check_eq(other.hurtbox.health.current, 100, "health of the one who dodged")
	check_eq(_health(0), 10, "health of the one behind")
	_close_room()


func test_falls_to_the_ground_after_its_flight() -> void:
	await _open_room([])
	await _shoot(0.02)
	check_eq(_arrows().size(), 1, "arrows")
	if _arrows().size() == 1:
		check_eq(_arrows()[0].state, Arrow.State.STUCK, "state")
		check_near(_arrows()[0].global_position.y, 0.0, 0.15, "height")
	_close_room()


func test_an_arrow_on_its_way_down_hurts_nobody() -> void:
	await _open_room([Vector3(0, 0, -10.5)])
	await _shoot(0.02)
	check_eq(_health(0), 30, "health")
	_close_room()


func test_a_dodge_cancels_a_draw() -> void:
	await _open_room([Vector3(0, 0, -4)])
	_player.attack_light()
	await run_physics(0.5)
	_player.dodge()
	await run_physics(0.05)
	check_eq(_player.actions.phase, PlayerActions.Phase.DODGE, "phase")
	_player.release_attack()
	await run_physics(1.0)
	check_eq(_health(0), 30, "health of the target")
	check_eq(_arrows().size(), 0, "arrows")
	check_eq(_player.actions.phase, PlayerActions.Phase.FREE, "phase after the dodge")
	_close_room()


func test_a_dodge_wins_when_the_button_is_let_go_in_the_same_tick() -> void:
	# Without stamina there is no dodge, and the arrow flies after all.
	for stamina: float in [100.0, 0.0]:
		await _open_room([])
		_player.attack_light()
		await run_physics(0.5)
		_player.actions.stamina.current = stamina
		_player.dodge()
		_player.release_attack()
		await run_physics(0.1)
		check_eq(_arrows().size(), 0 if stamina > 0.0 else 1, "arrows with %s stamina" % stamina)
		_close_room()


func test_a_dodge_without_stamina_keeps_the_draw() -> void:
	await _open_room([])
	_player.attack_light()
	await run_physics(0.5)
	_player.actions.stamina.current = 0.0
	_player.dodge()
	await run_physics(0.1)
	check_eq(_player.actions.phase, PlayerActions.Phase.DRAW, "phase")
	_close_room()


func test_a_press_that_is_held_waits_for_its_turn() -> void:
	# During a dodge, and longer before its end than an early press counts.
	for held: bool in [true, false]:
		await _open_room([])
		_player.dodge()
		await run_physics(0.05)
		_player.attack_light()
		if not held:
			_player.release_attack()
		await run_physics(0.5)
		var expected: PlayerActions.Phase = (
			PlayerActions.Phase.DRAW if held else PlayerActions.Phase.FREE
		)
		check_eq(_player.actions.phase, expected, "phase after the dodge, held: %s" % held)
		_close_room()


func test_walks_at_half_speed_while_drawing() -> void:
	await _open_room([])
	_player.move_direction = Vector3.LEFT
	_player.attack_light()
	await run_physics(0.5)
	check_near(_player.velocity.length(), 2.5, 0.01, "speed")
	_close_room()


func test_the_heavy_button_does_nothing() -> void:
	await _open_room([])
	_player.attack_heavy()
	await run_physics(0.1)
	check_eq(_player.actions.phase, PlayerActions.Phase.FREE, "phase")
	_close_room()


func test_bends_to_an_enemy_only_with_help_and_near_the_aim() -> void:
	# Degrees beside the aim, degrees of help, whether it hits at 8 m.
	for shot: Array in [[7.0, 8.0, true], [-7.0, 8.0, true], [9.0, 8.0, false], [7.0, 0.0, false], [0.0, 0.0, true]]:
		await _open_room([Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(shot[0])) * 8.0])
		_player.aim_help = shot[1]
		await _shoot(0.85)
		check_eq(_health(0) < 30, shot[2], "%s degrees off with %s of help hits" % [shot[0], shot[1]])
		_close_room()


func test_help_never_bends_past_an_enemy_it_would_hit() -> void:
	# Degrees and metres of a near one in the line of the shot, and of a far one that
	# is fewer degrees beside it.
	for places: Array in [[6.0, 3.0, -5.0, 9.0], [-6.0, 3.0, 5.0, 9.0], [7.5, 2.5, -3.0, 12.0]]:
		await _open_room([
			Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(places[0])) * places[1],
			Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(places[2])) * places[3],
		])
		_player.aim_help = 8.0
		await _shoot(0.85)
		check_eq(_health(0), 10, "health of the near one with %s" % [places])
		check_eq(_health(1), 30, "health of the far one with %s" % [places])
		_close_room()


func test_does_not_bend_to_what_is_behind_a_wall() -> void:
	await _open_room([Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(6.0)) * 8.0])
	_player.aim_help = 8.0
	var crate: Node3D = _main.get_node("TestRoom/Crate")
	crate.global_transform = Transform3D(
		Basis.from_scale(Vector3(0.3, 1, 0.1)), _dummies[0].global_position + Vector3(0.1, 0.75, 1.5)
	)
	await run_physics(0.05)
	check_direction(_shot_direction(), Vector3.FORWARD, "direction")
	crate.free()
	await run_physics(0.05)
	check(_shot_direction().x < -0.05, "bends without the wall")
	_close_room()


func test_tilts_to_enemies_above_and_below() -> void:
	# The platform is 1 m high.
	for places: Array in [
		[Vector3(-5, 1, -4), Vector3(-5, 0, 1)],
		[Vector3(-5, 0, 1), Vector3(-5, 1, -3)],
	]:
		await _open_room([places[1] - PLAYER_AT])
		_player.global_position = places[0]
		_player.face(places[1] - places[0])
		await run_physics(0.05)
		await _shoot(0.02)
		check_eq(_health(0), 22, "health of one at %s, shot from %s" % [places[1], places[0]])
		_close_room()


## Hold time to share of the draw, by the rules alone.
func _drawn_after(held: float) -> float:
	var actions: PlayerActions = PlayerActions.new()
	var drawn: Array[float] = [-1.0]
	actions.shot.connect(func(share: float) -> void: drawn[0] = share)
	actions.press_attack(_data)
	actions.tick(TICK)
	for tick: int in 300:
		if tick == roundi(held / TICK) - 1 or held == 0.0:
			actions.release_attack()
		actions.tick(TICK)
	return drawn[0]


func _shot_direction() -> Vector3:
	var space: PhysicsDirectSpaceState3D = _player.get_world_3d().direct_space_state
	return ShotAim.direction(space, _player.hurtbox, _player.facing(), 18.0, _player.aim_help)


## Holds for so long, lets go, and waits until the arrow has landed.
func _shoot(held: float) -> void:
	_player.attack_light()
	await run_physics(held)
	_player.release_attack()
	await run_physics(1.2)


func _set_speed(speed: float) -> void:
	var fast: ShotData = _data.duplicate()
	fast.speed = speed
	_player.weapon = _player.weapon.duplicate()
	_player.weapon.light = fast


func _arrows() -> Array[Arrow]:
	var arrows: Array[Arrow] = []
	for node: Node in _main.get_children():
		if node is Arrow and not node.is_queued_for_deletion():
			arrows.append(node)
	return arrows


func _health(dummy: int) -> int:
	return _dummies[dummy].hurtbox.health.current


## The bow in hand, facing -Z along the room, with dummies placed relative to the
## player and nothing else in the way.
func _open_room(places: Array[Vector3]) -> void:
	_main = room_without_rushers()
	_main.get_node("PlayerInput").free()
	_player = _main.get_node("Player")
	_player.position = PLAYER_AT
	_dummies.clear()
	for dummy: int in 4:
		var node: TrainingDummy = _main.get_node("TestRoom/Dummy%d" % (dummy + 1))
		node.position = Vector3(9, 0, -9 + dummy)
		if dummy < places.size():
			node.position = PLAYER_AT + places[dummy]
			_dummies.append(node)
	tree().root.add_child(_main)
	_player.switch_to(BOW)
	await run_physics(0.05)


func _close_room() -> void:
	_main.free()
