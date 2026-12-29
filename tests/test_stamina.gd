extends "res://tests/test_case.gd"
## What attacks and dodges cost, without a scene. Numbers are the ones in
## `docs/features/combat/design.md`.

const TICK: float = 1.0 / 60

var _sword: WeaponData = load("res://scenes/combat/starting_sword.tres")
var _actions: PlayerActions = PlayerActions.new()
var _dodges: int = 0
var _refusals: int = 0


func test_costs() -> void:
	_actions.press_attack(_sword.light)
	_actions.tick(TICK)
	check_eq(_actions.stamina.current, 100.0, "after a light attack")
	_wait(1.0)
	_actions.press_attack(_sword.heavy)
	_actions.tick(TICK)
	check_eq(_actions.stamina.current, 70.0, "after a heavy attack")
	_wait(2.0)
	_actions.press_dodge()
	_actions.tick(TICK)
	check_eq(_actions.stamina.current, 75.0, "after a dodge")


func test_refills_over_time_up_to_the_maximum() -> void:
	_actions.stamina.spend(60.0)
	_wait(1.0)
	check_near(_actions.stamina.current, 70.0, 0.01, "a second later")
	_wait(5.0)
	check_eq(_actions.stamina.current, 100.0, "long after")


func test_four_dodges_in_a_row_then_a_pause() -> void:
	_count_dodges()
	for _tick: int in roundi(1.7 / TICK):
		_actions.press_dodge()
		_actions.tick(TICK)
	check_eq(_dodges, 4, "dodges while pressing all the time")
	check(_refusals > 0, "says that there isn't enough")
	_wait(1.0)
	_actions.press_dodge()
	_actions.tick(TICK)
	check_eq(_dodges, 5, "dodges after a pause")


func test_without_stamina_only_light_attacks_start() -> void:
	_actions.stamina.current = 20.0
	_actions.press_attack(_sword.heavy)
	_actions.tick(TICK)
	check_eq(_actions.phase, PlayerActions.Phase.FREE, "phase after asking for a heavy attack")
	check(_actions.stamina.current >= 20.0, "a refused attack costs nothing")
	_actions.press_attack(_sword.light)
	_actions.tick(TICK)
	check_eq(_actions.attack, _sword.light, "the attack under way")


func test_does_not_refill_during_what_it_was_spent_on() -> void:
	_actions.press_attack(_sword.heavy)
	_wait(0.5)
	check_eq(_actions.stamina.current, 70.0, "during a heavy attack")
	_wait(3.0)
	_actions.stamina.current = 50.0
	_actions.press_attack(_sword.light)
	_wait(0.3)
	check(_actions.stamina.current > 55.0, "refills during a light attack")


func _count_dodges() -> void:
	_actions.dodge_started.connect(func() -> void: _dodges += 1)
	_actions.stamina.refused.connect(func() -> void: _refusals += 1)


func _wait(seconds: float) -> void:
	for _tick: int in roundi(seconds / TICK):
		_actions.tick(TICK)
