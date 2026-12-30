extends "res://tests/test_case.gd"
## Simulated fights against three rushers, with the sword and with the bow. Both
## players aim perfectly, and get away from a warning in the same way.

const TICK: float = 1.0 / 60
const RUSHERS: Array[Vector3] = [Vector3(-1.7, 0, -8), Vector3(0, 0, -8.3), Vector3(1.7, 0, -8)]
const STARTS: Array[Vector3] = [
	Vector3(0, 0, 2), Vector3(-7, 0, 7), Vector3(7, 0, 8), Vector3(0, 0, 8), Vector3(8, 0, 0),
	Vector3(-8, 0, 0), Vector3(3, 0, 5), Vector3(-3, 0, 2), Vector3(7, 0, 3), Vector3(-7, 0, 3)
]
## Seconds after which a fight counts as lost.
const LONGEST: float = 60.0
## Metres within which the one with the bow walks away, or doesn't wait for a full draw.
const TOO_CLOSE: float = 5.0
const HURRY: float = 3.0

var _main: Node
var _player: Player
var _seconds: float
## Whether the player gets away from warnings.
var _careful: bool


func test_the_bow_is_safer_and_slower_than_the_sword() -> void:
	var lost: Array[int] = [0, 0]
	var seconds: Array[float] = [0.0, 0.0]
	for careful: bool in [false, true]:
		_careful = careful
		for weapon: int in 2:
			for start: Vector3 in STARTS:
				await _fight(weapon, start)
				check(_enemies().is_empty(), "weapon %d wins from %s" % [weapon, start])
				lost[weapon] += 100 - _player.hurtbox.health.current
				seconds[weapon] += _seconds
				_main.free()
	var numbers: String = "health lost %s, seconds %s, with sword and bow" % [lost, seconds]
	check(lost[1] < lost[0], "the bow is safer: " + numbers)
	check(seconds[1] > seconds[0], "the bow is slower: " + numbers)


func _fight(weapon: int, start: Vector3) -> void:
	_main = room_without_rushers()
	_main.get_node("PlayerInput").free()
	_player = _main.get_node("Player")
	_player.position = start
	for at: Vector3 in RUSHERS:
		var rusher: Rusher = (load("res://scenes/rusher/rusher.tscn") as PackedScene).instantiate()
		rusher.position = at
		_main.add_child(rusher)
	for dummy: int in range(1, 5):
		_main.get_node("TestRoom/Dummy%d" % dummy).free()
	tree().root.add_child(_main)
	_player.switch_to(weapon)
	await run_physics(0.05)
	for rusher: Rusher in _enemies():
		rusher.wake()
	_seconds = 0.0
	while _seconds < LONGEST and not _enemies().is_empty() and not _player.is_defeated():
		await run_physics(TICK)
		_seconds += TICK
		_act(weapon)


func _act(weapon: int) -> void:
	var nearest: Rusher = null
	var warned: bool = false
	for rusher: Rusher in _enemies():
		if nearest == null or _distance(rusher) < _distance(nearest):
			nearest = rusher
		if rusher.actions.phase == PlayerActions.Phase.WIND_UP and rusher.actions.progress() > 0.5:
			warned = warned or _distance(rusher) < rusher.attack.reach + 0.6
	if nearest == null:
		return
	var to: Vector3 = PlayerMotion.direction_to_point(_player.position, nearest.position)
	_player.face(to)
	# Away from the nearest one, but along the walls instead of into them.
	var away: Vector3 = (-to - _player.position * Vector3(1, 0, 1) * 0.09).normalized()
	if warned and _careful:
		_player.move_direction = away
		_player.dodge()
	elif weapon == 0:
		_player.move_direction = to if _distance(nearest) > 1.6 else Vector3.ZERO
		if _distance(nearest) < 2.1:
			_player.attack_light()
	else:
		_player.move_direction = away if _distance(nearest) < TOO_CLOSE else Vector3.ZERO
		if _player.actions.phase == PlayerActions.Phase.FREE:
			_player.attack_light()
		elif _player.actions.progress() >= 1.0 or _distance(nearest) < HURRY:
			_player.release_attack()


func _distance(rusher: Rusher) -> float:
	return rusher.position.distance_to(_player.position)


func _enemies() -> Array[Rusher]:
	var enemies: Array[Rusher] = []
	for node: Node in _main.get_children():
		if node is Rusher and not (node as Rusher).is_defeated():
			enemies.append(node)
	return enemies
