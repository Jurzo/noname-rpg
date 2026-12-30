extends "res://tests/test_case.gd"

const TICK: float = 1.0 / 60
const PLAYER_AT: Vector3 = Vector3(0, 0, 9)
## Metres from the middle of a character to its side.
const RADIUS: float = 0.4
const STAFF: int = 2

var _staff: WeaponData = load("res://scenes/combat/starting_staff.tres")
var _main: Node
var _player: Player
var _dummies: Array[TrainingDummy] = []


func test_a_bolt_costs_10_focus_and_does_5_damage_at_once() -> void:
	await _open_room([Vector3(0, 0, -5), Vector3(0, 0, -7)])
	_player.attack_light()
	await run_physics(TICK)
	check_near(_focus(), 90.0, 0.2, "focus")
	await run_physics(1.0)
	check_eq(_health(0), 25, "health of the first in its way")
	check_eq(_health(1), 30, "health of the one behind")
	_close_room()


func test_a_blast_costs_30_focus_and_does_10_damage_once() -> void:
	await _open_room([Vector3(0, 0, -6)])
	var hits: Array[int] = [0]
	_dummies[0].hurtbox.was_hit.connect(
		func(_attack: AttackData, _direction: Vector3) -> void: hits[0] += 1
	)
	_player.attack_heavy()
	await run_physics(TICK)
	check_near(_focus(), 70.0, 0.2, "focus")
	await run_physics(1.5)
	check_eq(_health(0), 20, "health")
	check_eq(hits[0], 1, "hits")
	check_eq(_blasts().size(), 0, "blasts left")
	_close_room()


func test_a_blast_hits_everyone_within_2_5_m() -> void:
	# The two farthest have their near side just inside and just outside.
	var inside: float = 2.5 + RADIUS - 0.1
	var outside: float = 2.5 + RADIUS + 0.1
	var aim: Vector3 = Vector3(0, 0, -6)
	await _open_room([
		aim, aim + Vector3(1.5, 0, 0), aim + Vector3(0, 0, -inside), aim + Vector3(-outside, 0, 0)
	])
	_player.aim_point = PLAYER_AT + aim
	_player.attack_heavy()
	await run_physics(1.0)
	check_eq([_health(0), _health(1), _health(2), _health(3)], [20, 20, 20, 30], "health")
	check_eq(_player.hurtbox.health.current, 100, "health of the caster")
	_close_room()


func test_a_bolt_poisons_for_2_damage_a_second_during_4_s() -> void:
	await _open_room([Vector3(0, 0, -4)])
	_dummies[0].hurtbox.take(_staff.light, Vector3.FORWARD)
	# Seconds later, health left.
	for look: Array in [[0.9, 25], [0.2, 23], [1.0, 21], [1.0, 19], [1.0, 17], [2.0, 17]]:
		await run_physics(look[0])
		check_eq(_health(0), look[1], "health, %s s after the last look" % look[0])
	_close_room()


func test_poison_starts_over_but_does_not_add_up() -> void:
	var effects: Effects = Effects.new()
	var losses: Array[int] = [0]
	var wait: Callable = func(seconds: float) -> void:
		for _i: int in roundi(seconds / TICK):
			losses[0] += int(effects.tick(TICK))
	effects.add(_staff.light, Vector3.FORWARD)
	# Hits that come faster than the poison don't hold it off.
	for _hit: int in 4:
		wait.call(0.5)
		effects.add(_staff.light, Vector3.FORWARD)
	check_eq(losses[0], 2, "losses in the first 2 s")
	check_eq(effects.poison.damage, 2, "damage of one loss after five hits")
	wait.call(10.0)
	check_eq(losses[0], 6, "losses in all")
	check(not effects.is_poisoned(), "it ends")


func test_poison_defeats() -> void:
	await _open_room([])
	var rusher: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
	rusher.position = PLAYER_AT + Vector3(0, 0, -8)
	_main.add_child(rusher)
	await run_physics(0.05)
	rusher.hurtbox.health.current = 6
	rusher.hurtbox.take(_staff.light, Vector3.FORWARD)
	check(not rusher.is_defeated(), "stands after the hit")
	await run_physics(1.1)
	check(rusher.is_defeated(), "falls to the poison")
	check(not rusher.hurtbox.effects.is_poisoned(), "nothing is left on it")
	await run_physics(0.5)
	check(not is_instance_valid(rusher), "vanishes")
	_close_room()


func test_a_blast_slows_to_half_speed_for_3_s() -> void:
	await _open_room([])
	_player.position = Vector3(-9, 0, 9)
	var rusher: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
	rusher.position = Vector3(9, 0, 9)
	_main.add_child(rusher)
	await run_physics(0.05)
	rusher.wake()
	await run_physics(0.5)
	check_near(rusher.velocity.length(), 4.5, 0.05, "speed before")
	rusher.hurtbox.take(_staff.heavy, Vector3.FORWARD)
	await run_physics(0.3)
	check_near(rusher.velocity.length(), 2.25, 0.05, "speed when slowed")
	check((rusher.get_node("Effects/Ring") as Node3D).visible, "the ring shows")
	await run_physics(2.6)
	check_near(rusher.velocity.length(), 2.25, 0.05, "speed just before 3 s")
	await run_physics(0.4)
	check_near(rusher.velocity.length(), 4.5, 0.05, "speed after 3 s")
	check(not (rusher.get_node("Effects/Ring") as Node3D).visible, "the ring is gone")
	_close_room()


func test_the_ground_shows_a_blast_for_0_4_s() -> void:
	await _open_room([Vector3(0, 0, -6)])
	_player.attack_heavy()
	var shown: Array[float] = [0.0]
	await run_physics(1.0, func() -> void:
		if not _blasts().is_empty() and _health(0) == 30:
			shown[0] += TICK
	)
	check_near(shown[0], 0.4, 0.03, "seconds before the hit")
	_close_room()


func test_a_blast_goes_where_the_mouse_points_up_to_10_m() -> void:
	# Metres pointed at, metres where it lands.
	for aim: Array in [[4.0, 4.0], [10.0, 10.0], [15.0, 10.0]]:
		await _open_room([])
		_player.aim_point = PLAYER_AT + Vector3(0, 0, -aim[0])
		await _cast_blast()
		check_direction(_lands_at(), Vector3(0, 0, -aim[1]), "pointed %s m away" % aim[0])
		_close_room()


func test_a_blast_without_a_mouse_finds_the_nearest_enemy_ahead() -> void:
	# Places of enemies, and where it lands.
	for case: Array in [
		[[], Vector3(0, 0, -6)],
		[[Vector3(1, 0, -8), Vector3(-1, 0, -4)], Vector3(-1, 0, -4)],
		[[Vector3(4, 0, -4)], Vector3(0, 0, -6)],
		[[Vector3(0, 0, -11)], Vector3(0, 0, -6)],
	]:
		var places: Array[Vector3] = []
		places.assign(case[0])
		await _open_room(places)
		await _cast_blast()
		check_direction(_lands_at(), case[1], "with enemies at %s" % [case[0]])
		_close_room()


func test_a_blast_without_a_mouse_skips_the_defeated() -> void:
	await _open_room([Vector3(0, 0, -4), Vector3(0, 0, -8)])
	_dummies[0].hurtbox.health.lose(30)
	await _cast_blast()
	check_direction(_lands_at(), Vector3(0, 0, -8), "where it lands")
	_close_room()


func test_a_blast_lands_on_higher_ground() -> void:
	await _open_room([])
	# The platform is 1 m high.
	_player.global_position = Vector3(-5, 0, 2)
	_player.aim_point = Vector3(-5, 0, -4)
	await run_physics(0.05)
	await _cast_blast()
	check_near(_blasts()[0].global_position.y, 1.0, 0.01, "height")
	_close_room()


func test_a_spell_does_not_start_without_enough_focus() -> void:
	for spell: Array in [["attack_light", 9.0, 10.0], ["attack_heavy", 29.0, 30.0]]:
		await _open_room([])
		var refusals: Array[int] = [0]
		_player.actions.focus.refused.connect(func() -> void: refusals[0] += 1)
		_player.actions.focus.current = spell[1]
		_player.call(spell[0])
		await run_physics(TICK)
		check_eq(_player.actions.phase, PlayerActions.Phase.FREE, "phase after %s" % spell[0])
		check(_focus() >= spell[1], "a refused spell costs nothing")
		check_eq(refusals[0], 1, "refusals")
		_player.actions.focus.current = spell[2]
		_player.call(spell[0])
		await run_physics(TICK)
		check_eq(_player.actions.phase, PlayerActions.Phase.WIND_UP, "phase with just enough")
		check_eq(refusals[0], 1, "refusals with just enough")
		_close_room()


func test_shows_focus_and_why_a_spell_does_not_start() -> void:
	await _open_room([])
	var hud: Node = _main.get_node("Hud")
	var note: Label = hud.get_node("NoFocus")
	var bar: ProgressBar = hud.get_node("Bars/Focus")
	_player.actions.focus.current = 5.0
	hud.call(&"_process", 0.0)
	check_near(bar.value, 5.0, 0.1, "the bar")
	check(not note.visible, "no note before the press")
	_player.attack_light()
	await run_physics(TICK)
	hud.call(&"_process", 0.0)
	check(note.visible, "a note after the press")
	check(bar.modulate != Color.WHITE, "the bar blinks")
	hud.call(&"_process", 2.0)
	check(not note.visible, "no note later")
	_close_room()


func test_focus_refills_by_5_per_second_up_to_100() -> void:
	var actions: PlayerActions = PlayerActions.new()
	actions.focus.current = 50.0
	_tick(actions, 4.0)
	check_near(actions.focus.current, 70.0, 0.01, "after 4 s")
	_tick(actions, 20.0)
	check_eq(actions.focus.current, 100.0, "long after")
	# Stamina waits during what it was spent on, and focus doesn't.
	actions.press_attack(_staff.heavy)
	_tick(actions, 0.4)
	check_near(actions.focus.current, 72.0, 0.1, "during a spell")


func test_a_bolt_does_not_go_through_walls() -> void:
	await _open_room([Vector3(0, 0, -6)])
	_put_wall(Vector3(0, 0.75, -3))
	await run_physics(0.05)
	_player.attack_light()
	await run_physics(1.0)
	check_eq(_health(0), 30, "health behind the wall")
	_close_room()


func test_a_blast_stops_before_a_wall_on_its_way() -> void:
	await _open_room([Vector3(0, 0, -6)])
	_put_wall(Vector3(0, 0.75, -3))
	_player.aim_point = PLAYER_AT + Vector3(0, 0, -6)
	await run_physics(0.05)
	await _cast_blast()
	check_near(_lands_at().z, -2.7, 0.15, "where it lands")
	check_near(_lands_at().y, 0.0, 0.01, "on the floor")
	await run_physics(1.0)
	check_eq(_health(0), 30, "health behind the wall")
	_close_room()


func test_a_blast_does_not_hit_through_walls() -> void:
	# The wall stands beside the point, between it and the second one.
	await _open_room([Vector3(-1, 0, -6), Vector3(2, 0, -6)])
	var wall: Node3D = _put_wall(Vector3(1, 0.75, -6))
	wall.rotate_y(PI / 2.0)
	_player.aim_point = PLAYER_AT + Vector3(0, 0, -6)
	await run_physics(0.05)
	_player.attack_heavy()
	await run_physics(1.0)
	check_eq(_health(0), 20, "health on this side")
	check_eq(_health(1), 30, "health behind the wall")
	_close_room()


func test_a_dodge_can_follow_a_spell_at_once() -> void:
	await _open_room([Vector3(0, 0, -6)])
	_player.attack_heavy()
	await run_physics(0.05)
	_player.dodge()
	await run_physics(0.2)
	check_eq(_player.actions.phase, PlayerActions.Phase.DODGE, "phase")
	await run_physics(0.6)
	check_eq(_health(0), 20, "the blast hits all the same")
	_close_room()


func test_shows_the_staff_and_its_crystal() -> void:
	await _open_room([])
	check((_player.get_node("Look/Staff") as Node3D).visible, "the staff shows")
	check(not (_player.get_node("Look/Bow") as Node3D).visible, "the bow doesn't")
	check(not (_player.get_node("Look/Weapon") as Node3D).visible, "the sword doesn't")
	var crystal: MeshInstance3D = _player.get_node("Look/Staff/Crystal")
	check(crystal.material_override == null, "the crystal shines")
	_player.actions.focus.current = 5.0
	await run_physics(TICK * 2)
	check(crystal.material_override != null, "the crystal is dark without focus")
	_close_room()


func _tick(actions: PlayerActions, seconds: float) -> void:
	for _i: int in roundi(seconds / TICK):
		actions.tick(TICK)


func _focus() -> float:
	return _player.actions.focus.current


func _health(dummy: int) -> int:
	return _dummies[dummy].hurtbox.health.current


## Until the ground shows it.
func _cast_blast() -> void:
	_player.attack_heavy()
	await run_physics(0.25)
	check_eq(_blasts().size(), 1, "blasts")


## Relative to where the player started.
func _lands_at() -> Vector3:
	return _blasts()[0].global_position - PLAYER_AT if not _blasts().is_empty() else Vector3.INF


func _blasts() -> Array[Blast]:
	var blasts: Array[Blast] = []
	for node: Node in _main.get_children():
		if node is Blast and not node.is_queued_for_deletion():
			blasts.append(node)
	return blasts


## A wall 4 cm thick and 2 m wide, at a place relative to the player.
func _put_wall(at: Vector3) -> Node3D:
	var crate: Node3D = _main.get_node("TestRoom/Crate")
	crate.global_transform = Transform3D(Basis.from_scale(Vector3(1, 1, 0.02)), PLAYER_AT + at)
	return crate


## The staff in hand, facing -Z along the room, with dummies placed relative to the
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
	_player.switch_to(STAFF)
	await run_physics(0.05)


func _close_room() -> void:
	_main.free()
