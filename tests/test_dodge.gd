extends "res://tests/test_case.gd"

const TICK: float = 1.0 / 60

var _sword: WeaponData = load("res://scenes/combat/starting_sword.tres")
var _main: Node
var _player: Player


func test_length_and_untouchable_part() -> void:
	var actions: PlayerActions = PlayerActions.new()
	actions.press_dodge()
	var dodging: int = 0
	var untouchable: int = 0
	for _tick: int in 60:
		actions.tick(TICK)
		dodging += int(actions.phase == PlayerActions.Phase.DODGE)
		untouchable += int(actions.is_untouchable())
	check_eq(dodging, roundi(0.4 / TICK), "ticks of dodging")
	check_eq(untouchable, roundi(0.25 / TICK), "ticks of being untouchable")


func test_a_swing_passes_through_the_first_part_only() -> void:
	# A light attack can hit from 0.1 to 0.2 s after its press.
	check_eq(await _health_after_swing(INF), 90, "health without a dodge")
	check_eq(await _health_after_swing(0.05), 100, "health when it lands early in the dodge")
	check_eq(await _health_after_swing(-0.2), 90, "health when it lands late in the dodge")


func test_waits_for_the_hit_of_an_attack_to_end() -> void:
	for attack: AttackData in [_sword.light, _sword.heavy]:
		for pressed_at: float in [0.05, attack.wind_up + 0.05]:
			var ticks: int = _ticks_until_dodge(attack, pressed_at)
			check_near(
				ticks * TICK, attack.wind_up + attack.hit, TICK * 1.5,
				"seconds until the dodge, pressed at %s" % pressed_at
			)


func test_cuts_the_recovery_short() -> void:
	var pressed_at: float = _sword.heavy.wind_up + _sword.heavy.hit + 0.1
	var ticks: int = _ticks_until_dodge(_sword.heavy, pressed_at)
	check_near(ticks * TICK, pressed_at, TICK * 1.5, "seconds until the dodge")


func test_the_attack_still_lands_before_the_dodge() -> void:
	await _open_room()
	var dummy: TrainingDummy = _main.get_node("TestRoom/Dummy1")
	dummy.global_position = _player.global_position + Vector3.FORWARD * 1.5
	await run_physics(0.05)
	_player.attack_heavy()
	await run_physics(0.1)
	_player.dodge()
	await run_physics(0.8)
	check_eq(dummy.hurtbox.health.current, 5, "health of the dummy")
	check(_player.global_position.z > 3.0, "the player got away")
	_main.free()


func test_goes_where_the_character_walks() -> void:
	await _open_room()
	for direction: Vector3 in [Vector3.RIGHT, Vector3(-1, 0, -1).normalized()]:
		_player.global_position = Vector3(0, 0, 2)
		_player.move_direction = direction
		_player.dodge()
		await run_physics(0.05)
		_player.move_direction = Vector3.ZERO
		await run_physics(0.6)
		var moved: Vector3 = _player.global_position - Vector3(0, 0, 2)
		check_direction(moved.normalized(), direction, "direction")
		check_near(moved.length(), 3.6, 0.05, "distance until it stands still")
	_main.free()


func test_goes_backwards_from_standing() -> void:
	await _open_room()
	_player.face(Vector3.LEFT)
	_player.dodge()
	await run_physics(0.5)
	check(_player.global_position.x > 3.0, "away from where it faces")
	_main.free()


func test_does_not_go_through_walls() -> void:
	await _open_room()
	_player.global_position = Vector3(8, 0, 2)
	_player.move_direction = Vector3.RIGHT
	_player.dodge()
	await run_physics(0.6)
	check_near(_player.global_position.x, 9.6, 0.05, "stopped at the east wall")
	_main.free()


## Another character swings at the player, who dodges on the spot `dodge_at`
## seconds after that press, or before it when negative.
func _health_after_swing(dodge_at: float) -> int:
	await _open_room()
	var attacker: Player = (load("res://scenes/player/player.tscn") as PackedScene).instantiate()
	attacker.position = _player.position + Vector3.BACK * 1.2
	_main.add_child(attacker)
	_player.dodge_speed = 0.0
	await run_physics(0.05)
	if dodge_at < 0.0:
		_player.dodge()
		await run_physics(-dodge_at)
	attacker.attack_light()
	if dodge_at > 0.0 and is_finite(dodge_at):
		await run_physics(dodge_at)
		_player.dodge()
	await run_physics(0.6)
	var health: int = _player.hurtbox.health.current
	_main.free()
	return health


func _ticks_until_dodge(attack: AttackData, pressed_at: float) -> int:
	var actions: PlayerActions = PlayerActions.new()
	actions.press_attack(attack)
	for tick: int in 120:
		if tick == roundi(pressed_at / TICK):
			actions.press_dodge()
		actions.tick(TICK)
		if actions.phase == PlayerActions.Phase.DODGE:
			return tick
	return -1


func _open_room() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	# These tests steer the character themselves.
	_main.get_node("PlayerInput").free()
	_player = _main.get_node("Player")
	tree().root.add_child(_main)
	await run_physics(0.1)
