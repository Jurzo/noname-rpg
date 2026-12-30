extends "res://tests/test_case.gd"
## The boss of the forest (M-0019).

const Phase := PlayerActions.Phase
const TICK: float = 1.0 / 60
const SHORTEST_WARNING: float = 0.7
## Where it stands in these tests, and where the player does at first: in front of it.
const HOME: Vector3 = Vector3(0, 0, 0)
const NEAR: Vector3 = Vector3(0, 0, 2.6)
const FAR: Vector3 = Vector3(0, 0, 9)
const FULL: int = 800
const SWORD: int = 0
const BOW: int = 1
const STAFF: int = 2

var _world: Node3D
var _player: Player
var _boss: Colossus


# P1

func test_its_health_and_its_attacks() -> void:
	await _open(FAR)
	check_eq(_boss.hurtbox.health.maximum, FULL, "health")
	check_eq([_boss.attack, _boss.sweep, _boss.throw, _boss.volley, _boss.kneel].filter(
		func(attack: AttackData) -> bool: return attack.damage > 0
	).size(), 5, "attacks that hurt")
	_close()


## Every loss of health comes at least that long after the ground turned red under the
## player, and it stayed red until then.
func test_every_attack_warns_first() -> void:
	for place: Vector3 in [NEAR, Vector3(2.6, 0, 0), FAR]:
		await _open(place)
		_player.hurtbox.health = Health.new(100000)
		if place == FAR:
			_boss.speed = 0.0
		_boss.wake()
		var red: Array[float] = [0.0]
		var before: Array[int] = [100000]
		var hits: Dictionary[int, float] = {}
		await run_physics(16.0, func() -> void:
			_player.global_position = place
			var now: int = _player.hurtbox.health.current
			if now < before[0]:
				hits[before[0] - now] = minf(hits.get(before[0] - now, INF), red[0])
				before[0] = now
			red[0] = red[0] + TICK if _is_warned() else 0.0
		)
		check(not hits.is_empty(), "hit a player at %s" % place)
		for damage: int in hits:
			check(hits[damage] >= SHORTEST_WARNING, "%d damage after %s s" % [damage, hits[damage]])
		if place == FAR:
			check_eq(hits.keys(), [_boss.throw.damage], "damage far away")
		else:
			check(hits.has(_boss.sweep.damage), "a sweep hit at %s" % place)
			check(hits.has(_boss.attack.damage), "a slam hit at %s" % place)
		_close()


func test_walking_out_of_each_warning_is_enough() -> void:
	# The attack, where the player stands, and where it walks.
	for escape: Array in [
		["attack", NEAR, Vector3.BACK], ["sweep", NEAR, Vector3.BACK], ["throw", FAR, Vector3.RIGHT],
		["kneel", NEAR, Vector3.BACK]
	]:
		await _open(escape[1])
		_boss.wake()
		await run_physics(TICK)
		_boss._start(_boss.get(escape[0]))
		await run_physics(0.05)
		if escape[0] == "throw":
			# Its place is fixed when the stone leaves.
			await run_physics(_boss.throw.wind_up)
		else:
			await run_physics(0.2)
		_player.move_direction = escape[2]
		await run_physics(1.4)
		check_eq(_player.hurtbox.health.current, 100, "health after a %s" % escape[0])
		_close()


func test_a_sweep_hits_behind_it_and_a_slam_does_not() -> void:
	for attack: Array in [["attack", false], ["sweep", true]]:
		await _open(Vector3(0, 0, -2.6))
		_boss.turn_rate = 0.0
		_boss.wake()
		await run_physics(TICK)
		_boss._start(_boss.get(attack[0]))
		await run_physics(1.6)
		check_eq(_player.hurtbox.health.current < 100, attack[1], "%s hits behind" % attack[0])
		_close()


func test_throws_only_at_someone_who_stays_far_away() -> void:
	await _open(FAR)
	_boss.wake()
	_boss.speed = 0.0
	await run_physics(Colossus.FAR_TIME - 0.1)
	check_eq(_boss.actions.phase, Phase.FREE, "phase at first")
	await run_physics(0.3)
	check_eq(_boss.actions.attack, _boss.throw, "attack after a while")
	_close()


## Wherever a player in the fight stands, the boss keeps attacking, and stays in its clearing.
func test_no_place_in_the_fight_is_safe() -> void:
	for away: float in [3.5, 5.0, 7.0, 9.0, 10.0, 11.0, 12.0, 13.5]:
		var place: Vector3 = Vector3(0, 0, away).rotated(Vector3.UP, away)
		await _open(place)
		_player.hurtbox.health = Health.new(100000)
		_boss.wake()
		var before: Array[int] = [100000]
		var hits: Array[int] = [0]
		var farthest: Array[float] = [0.0]
		await run_physics(20.0, func() -> void:
			_player.global_position = place
			if _player.hurtbox.health.current < before[0]:
				hits[0] += 1
				before[0] = _player.hurtbox.health.current
			farthest[0] = maxf(farthest[0], _boss._from_home(_boss.global_position))
		)
		check(hits[0] >= 3, "hit %d times in 20 s at %s m" % [hits[0], away])
		check(farthest[0] <= Colossus.STAYS_WITHIN + 0.2, "went %s m from home" % farthest[0])
		_close()


func test_a_heavy_attack_does_not_interrupt_it() -> void:
	await _open(NEAR)
	_boss.wake()
	await _wait_for(Phase.WIND_UP)
	var heavy: AttackData = _player.weapons[SWORD].heavy
	check(heavy.interrupts, "the attack interrupts others")
	_boss.hurtbox.take(heavy, Vector3.FORWARD)
	await run_physics(0.1)
	check_eq(_boss.actions.phase, Phase.WIND_UP, "phase after it")
	_close()


# P2

func test_weak_spots_open_for_a_few_seconds_when_it_kneels_only() -> void:
	for attack: Array in [
		["attack", false], ["sweep", false], ["throw", false], ["volley", false],
		["call_helpers", false], ["kneel", true]
	]:
		await _open(NEAR)
		_boss.wake()
		await run_physics(TICK)
		_boss._start(_boss.get(attack[0]))
		var open: Array[float] = [0.0]
		var early: Array[bool] = [false]
		for _tick: int in 400:
			await run_physics(TICK)
			if _boss.weak_spots[0].is_open:
				open[0] += TICK
				early[0] = early[0] or _boss.actions.phase == Phase.WIND_UP
			if _boss.state == Enemy.State.CHASE:
				break
		check(not early[0], "closed while it warns of %s" % attack[0])
		if attack[1]:
			check(open[0] >= 3.0 and open[0] <= 6.0, "open for %s s after %s" % [open[0], attack[0]])
		else:
			check_eq(open[0], 0.0, "seconds open after %s" % attack[0])
		await run_physics(TICK)
		check(not _boss.weak_spots[0].is_open, "closed again after %s" % attack[0])
		_close()


# P3

func test_the_right_tool_does_more_and_a_poor_one_less() -> void:
	# Weapon, whether it is a heavy attack, seconds that it is held, whether the weak spots
	# are open, and the damage.
	for use: Array in [
		[SWORD, true, 0.0, false, 38], [SWORD, true, 0.0, true, 38],
		[SWORD, false, 0.0, false, 8], [SWORD, false, 0.0, true, 8],
		[BOW, false, 0.0, false, 6], [BOW, false, 0.0, true, 8],
		[BOW, false, 0.9, false, 20], [BOW, false, 0.9, true, 30],
		[STAFF, false, 0.0, false, 5], [STAFF, false, 0.0, true, 5],
		[STAFF, true, 0.0, false, 10], [STAFF, true, 0.0, true, 10],
	]:
		await _open(NEAR)
		var name: String = "%s, heavy %s, held %s s, open %s" % [
			_player.weapons[use[0]].title, use[1], use[2], use[3]
		]
		_hold_still(use[3])
		_player.switch_to(use[0])
		await run_physics(0.05)
		if use[1]:
			_player.attack_heavy()
		else:
			_player.attack_light()
		await run_physics(maxf(0.02, use[2]))
		_player.release_attack()
		# Before the poison takes any.
		await run_physics(0.8)
		check_eq(FULL - _boss.hurtbox.health.current, use[4], "damage of %s" % name)
		_close()


## Its heart is open to the front, from near and far, and the body covers it from behind.
func test_shots_from_the_front_get_to_the_open_heart() -> void:
	for away: float in [2.6, 5.0, 9.0, 13.0]:
		for degrees: int in [0, 25, -25, 40, -40, 180]:
			await _open(Vector3(0, 0, away).rotated(Vector3.UP, deg_to_rad(degrees)))
			_hold_still(true)
			_player.switch_to(BOW)
			await run_physics(0.05)
			_player.attack_light()
			await run_physics(0.85)
			_player.release_attack()
			await run_physics(0.6)
			check_eq(
				FULL - _boss.hurtbox.health.current, 20 if degrees == 180 else 30,
				"damage from %s m, %d degrees" % [away, degrees]
			)
			_close()


func test_it_heals_while_it_kneels_unless_it_is_poisoned() -> void:
	for poisoned: bool in [false, true]:
		await _open(FAR)
		_boss.wake()
		_boss.hurtbox.health.lose(200)
		_boss._start(_boss.kneel)
		await run_physics(_boss.kneel.wind_up - 0.1)
		check_eq(_boss.hurtbox.health.current, FULL - 200, "health before it kneels")
		if poisoned:
			_boss.hurtbox.take(_player.weapons[STAFF].light, Vector3.FORWARD)
		var before: int = _boss.hurtbox.health.current
		await run_physics(3.1)
		var gained: int = _boss.hurtbox.health.current - before
		if poisoned:
			check(gained < 0, "gained %d with poison" % gained)
		else:
			check_near(gained, Colossus.HEALS * 3.0, 2.0, "gained without poison")
		_close()


func test_the_ground_around_it_burns_at_first_and_then_not() -> void:
	await _open(NEAR)
	_player.hurtbox.health = Health.new(1000)
	_boss.wake()
	_boss._start(_boss.kneel)
	await run_physics(_boss.kneel.wind_up - 0.1)
	check_eq(_player.hurtbox.health.current, 1000, "health during the warning")
	await run_physics(_boss.kneel.hit + 0.1)
	var after: int = _player.hurtbox.health.current
	check(after <= 1000 - 4 * _boss.kneel.damage, "health after the fire: %d" % after)
	await run_physics(_boss.kneel.recovery - 0.1)
	check_eq(_player.hurtbox.health.current, after, "health while its heart is still open")
	check(_boss.weak_spots[0].is_open, "still open")
	_close()


# P4

func test_below_half_health_it_calls_two_helpers_once() -> void:
	await _open(NEAR)
	_player.hurtbox.health = Health.new(100000)
	_boss.wake()
	# Not long enough to kneel and heal.
	_boss.hurtbox.health.lose(roundi(FULL / 2.0))
	await run_physics(3.0)
	check_eq(_helpers().size(), 0, "helpers at half of its health")
	_boss.hurtbox.health.lose(1)
	await run_physics(8.0)
	check_eq(_helpers().size(), 2, "helpers below half of its health")
	for helper: Enemy in _helpers():
		check(helper.state != Enemy.State.WAIT, "a helper joins the fight")
		helper.free()
	await run_physics(15.0)
	check_eq(_helpers().size(), 0, "helpers after those are gone")
	_close()


func test_below_a_quarter_it_calls_a_rusher_and_a_shooter_when_the_first_are_gone() -> void:
	await _open(NEAR)
	_player.hurtbox.health = Health.new(100000)
	_boss.wake()
	_boss.hurtbox.health.lose(roundi(FULL * 0.8))
	await run_physics(5.0)
	var first: Array[Enemy] = _helpers()
	check_eq(first.size(), 2, "the first helpers, and no more while they fight")
	check(first.all(func(one: Enemy) -> bool: return one is Rusher), "the first are rushers")
	for helper: Enemy in first:
		helper.free()
	await run_physics(4.0)
	var second: Array[Enemy] = _helpers()
	check_eq(second.size(), 2, "the second helpers")
	check_eq(second.filter(func(one: Enemy) -> bool: return one is Shooter).size(), 1, "shooters")
	for helper: Enemy in second:
		helper.free()
	await run_physics(10.0)
	check_eq(_helpers().size(), 0, "helpers after those")
	_close()


func test_helpers_leave_when_it_is_defeated() -> void:
	await _open(NEAR)
	_player.hurtbox.health = Health.new(100000)
	_boss.wake()
	_boss.hurtbox.health.lose(roundi(FULL / 2.0) + 1)
	await run_physics(6.0)
	check_eq(_helpers().size(), 2, "helpers during the fight")
	_boss.hurtbox.health.lose(_boss.hurtbox.health.current - 1)
	_boss.hurtbox.take(_player.weapons[SWORD].heavy, Vector3.FORWARD)
	await run_physics(1.0)
	check(_boss.is_defeated(), "defeated")
	check_eq(_helpers().size(), 0, "helpers after its defeat")
	_close()


func test_strikes_in_a_row_before_it_kneels_and_more_below_half_health() -> void:
	for half: Array in [[0, Colossus.STRIKES], [roundi(FULL * 0.7), Colossus.MORE_STRIKES]]:
		for place: Vector3 in [NEAR, FAR]:
			await _open(place)
			_player.hurtbox.health = Health.new(100000)
			_boss._calls = Colossus.CALLS_BELOW.size()
			_boss.hurtbox.health.lose(half[0])
			_boss.wake()
			var used: Array[AttackData] = []
			_boss.actions.attack_started.connect(
				func() -> void: used.append(_boss.actions.attack)
			)
			await run_physics(20.0, func() -> void: _player.global_position = place)
			check_eq(used.find(_boss.kneel), half[1], "attacks before it kneels, player at %s" % place)
			_close()


func test_only_throws_small_stones_while_helpers_fight() -> void:
	await _open(NEAR)
	_player.hurtbox.health = Health.new(100000)
	_boss.wake()
	_boss.hurtbox.health.lose(roundi(FULL * 0.7))
	await _wait_for(Phase.RECOVERY)
	check_eq(_boss.actions.attack, _boss.call_helpers, "first attack")
	var used: Array[AttackData] = []
	_boss.actions.attack_started.connect(func() -> void: used.append(_boss.actions.attack))
	var most: Array[int] = [0]
	var closest: Array[float] = [INF]
	var warned: Dictionary[int, float] = {}
	await run_physics(10.0, func() -> void:
		var stones: Array[Node] = _world.get_children().filter(
			func(node: Node) -> bool: return node is Boulder
		)
		most[0] = maxi(most[0], stones.size())
		for stone: Boulder in stones:
			if not stone._landed:
				var id: int = stone.get_instance_id()
				warned[id] = warned.get(id, 0.0) + TICK
			for other: Boulder in stones:
				if other != stone:
					closest[0] = minf(closest[0], _flat(stone, other))
	)
	check(used.size() >= 3, "%d volleys" % used.size())
	check(used.all(func(one: AttackData) -> bool: return one == _boss.volley), "only volleys")
	check_eq(most[0], 3, "stones at once")
	check(closest[0] >= 2.0, "%s m between two stones" % closest[0])
	# The last ones may still fly.
	var times: Array[float] = warned.values().slice(0, 6)
	check(times.min() >= SHORTEST_WARNING, "stones land after %s s" % [times])
	for helper: Enemy in _helpers():
		helper.free()
	used.clear()
	await run_physics(5.0)
	check(_boss.attack in used or _boss.sweep in used, "strikes again when they are gone")
	_close()


# P5

func test_starts_when_a_player_comes_close() -> void:
	await _open(FAR)
	await run_physics(1.0)
	check(not _boss.is_fighting(), "waits at 9 m")
	_player.global_position = Vector3(0, 0, 7.5)
	await run_physics(0.1)
	check(_boss.is_fighting(), "fights at 7.5 m")
	_close()


func test_returns_to_full_health_when_the_player_leaves_or_dies() -> void:
	for dies: bool in [false, true]:
		await _open(NEAR)
		_player.hurtbox.health = Health.new(100000)
		_boss.wake()
		_boss.hurtbox.health.lose(roundi(FULL * 0.6))
		await run_physics(5.0)
		check_eq(_helpers().size(), 2, "helpers")
		check(_boss.hurtbox.health.current < FULL * 0.6, "still hurt during the fight")
		_player.global_position = Vector3(5, 0, 5)
		await run_physics(1.0)
		_boss._strikes_done = 2
		(_boss.hurtbox as ArmouredHurtbox).take_on_weak_spot(
			_player.weapons[STAFF].light, Vector3.FORWARD
		)
		check(_boss.hurtbox.effects.is_poisoned(), "poisoned during the fight")
		if dies:
			_player.hurtbox.health.lose(100000)
		else:
			_player.global_position = Vector3(0, 0, Colossus.LEFT_BEYOND + 1.0)
		await run_physics(0.1)
		var how: String = "after it died" if dies else "after it left"
		check(not _boss.is_fighting(), "no fight " + how)
		check_eq(_boss.hurtbox.health.current, FULL, "health " + how)
		check(not _boss.hurtbox.effects.is_poisoned(), "no poison " + how)
		await run_physics(6.0)
		check_eq(_helpers().size(), 0, "helpers " + how)
		check(_boss.global_position.distance_to(HOME) < 0.5, "is home " + how)
		check_eq(_boss.hurtbox.health.current, FULL, "health later, " + how)
		check_eq(_boss._strikes_done, 0, "attacks in a row " + how)
		if not dies:
			_player.global_position = NEAR
			await run_physics(0.2)
			_boss.hurtbox.health.lose(roundi(FULL * 0.6))
			await run_physics(5.0)
			check_eq(_helpers().size(), 2, "helpers in the next fight")
		_close()


func test_shots_from_outside_the_fight_do_not_wear_it_down() -> void:
	await _open(Vector3(0, 0, Colossus.LEFT_BEYOND + 1.0))
	for _shot: int in 3:
		_boss.hurtbox.take(_player.weapons[SWORD].heavy, Vector3.FORWARD)
		await run_physics(0.2)
	check_eq(_boss.hurtbox.health.current, FULL, "health")
	_close()


func test_stays_gone_until_the_forest_starts_over() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var forest: Node = scene.instantiate()
	forest.get_node("PlayerInput").free()
	var player: Player = forest.get_node("Player")
	tree().root.add_child(forest)
	var boss: Colossus = forest.get_node("Fight/Boss/Colossus")
	player.global_position = boss.global_position + Vector3(0, 0, 5)
	await run_physics(0.2)
	check(boss.is_fighting(), "the fight is on")
	boss.hurtbox.health.lose(FULL - 1)
	boss.hurtbox.take(player.weapons[SWORD].heavy, Vector3.FORWARD)
	await run_physics(3.0)
	check_eq(tree().get_nodes_in_group(&"bosses").size(), 0, "bosses after its defeat")
	player.global_position = ForestLayout.START
	await run_physics(1.0)
	player.global_position = ForestLayout.BOSS_CLEARING
	await run_physics(1.0)
	check_eq(tree().get_nodes_in_group(&"bosses").size(), 0, "bosses when the player is back")
	forest.free()
	forest = scene.instantiate()
	tree().root.add_child(forest)
	check_eq(tree().get_nodes_in_group(&"bosses").size(), 1, "bosses in a new forest")
	forest.free()


func test_its_health_shows_only_during_the_fight() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.get_node("PlayerInput").free()
	tree().root.add_child(main)
	var hud: Node = main.get_node("Hud")
	var bar: ProgressBar = hud.get_node("Boss")
	var boss: Colossus = main.get_node("Fight/Boss/Colossus")
	hud._process(TICK)
	check(not bar.visible, "hidden before the fight")
	boss.wake()
	boss.hurtbox.health.lose(roundi(FULL / 4.0))
	hud._process(TICK)
	check(bar.visible, "shown during the fight")
	check_eq(bar.value / bar.max_value, 0.75, "share of its health")
	main.free()


func test_the_boss_is_farther_than_every_other_fight() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var start: Vector3 = (main.get_node("Player") as Node3D).position
	var boss: Vector3 = (main.get_node("Fight/Boss/Colossus") as Node3D).position
	for fight: String in ["First", "Second", "Third"]:
		for enemy: Node in main.get_node("Fight/" + fight).get_children():
			var at: Vector3 = (enemy as Node3D).position
			check(at.distance_to(start) < boss.distance_to(start), "%s is nearer" % enemy.name)
			check(at.distance_to(boss) > Colossus.STARTS_WITHIN + 2.0, "%s is not in its way" % enemy.name)
	main.free()


## Whether the ground under the player is in a warning now.
func _is_warned() -> bool:
	for node: Node in _world.get_children():
		if node is Boulder and _flat(node, _player) <= (node as Boulder)._attack.reach + 0.4:
			var circle: MeshInstance3D = (node as Boulder)._area
			var strength: Variant = circle.get_instance_shader_parameter(&"strength")
			return circle.is_visible_in_tree() and strength != null and strength > 0.0
	var area: Node3D = _boss.get_node("Area")
	return area.visible and _boss.actions.phase in [Phase.WIND_UP, Phase.HIT]


func _flat(one: Node3D, other: Node3D) -> float:
	var offset: Vector3 = one.global_position - other.global_position
	return Vector2(offset.x, offset.z).length()


func _helpers() -> Array[Enemy]:
	var found: Array[Enemy] = []
	for node: Node in _world.get_children():
		if node is Enemy and node != _boss and not node.is_queued_for_deletion():
			found.append(node)
	return found


## Stops its fight, with its weak spots open or closed.
func _hold_still(open: bool) -> void:
	_boss.set_physics_process(false)
	_boss._open_weak_spots(open)


func _wait_for(phase: PlayerActions.Phase) -> void:
	for _tick: int in 600:
		if _boss.actions.phase == phase:
			return
		await run_physics(TICK)
	check(false, "never got to phase %s" % phase)


## A flat floor with the boss, which faces the player at `NEAR`.
func _open(player_at: Vector3) -> void:
	_world = Node3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(80, 1, 80)
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	var ground: StaticBody3D = StaticBody3D.new()
	ground.position.y = -0.5
	ground.add_child(collision)
	_world.add_child(ground)
	_player = (load("res://scenes/player/player.tscn") as PackedScene).instantiate()
	_player.position = player_at
	_player.rotation.y = PlayerMotion.facing_yaw(player_at.direction_to(HOME))
	_world.add_child(_player)
	_boss = (load("res://scenes/colossus/colossus.tscn") as PackedScene).instantiate()
	_boss.position = HOME
	_boss.rotation.y = PI
	_world.add_child(_boss)
	tree().root.add_child(_world)
	await run_physics(TICK)


func _close() -> void:
	_world.free()
