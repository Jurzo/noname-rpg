extends "res://tests/test_case.gd"
## Characters always get away from solid things, whatever their shape. With Godot's
## older physics engine, shapes with many corners now and then held one for good, and
## more often far from the middle of the world (M-0010).

const TRUNKS: int = 9
const CORNERS: int = 24
## Where the first one stands. The others are in a row beside it.
const FIRST_TRUNK: Vector3 = Vector3(200, 0, 150)
const APART: float = 12.0
## Players pass through each other, so many can try at once.
const PLAYERS_PER_TRUNK: int = 12
const PUSHES: int = 12
## Directions in which each player then tries to get away.
const WAYS_OUT: int = 6
## Metres that count as getting away. Players have time for more than twice as much.
const AWAY: float = 0.3

var _random: RandomNumberGenerator = RandomNumberGenerator.new()
var _world: Node3D
## Every player, with the place of its trunk.
var _players: Dictionary[Player, Vector3] = {}


func test_the_game_runs_on_jolt() -> void:
	check_eq(ProjectSettings.get_setting("physics/3d/physics_engine"), "Jolt Physics", "engine")


## Every physics tick waits for the threads that took part. With the 32 of a big
## computer, a slow one now and then held up the picture for up to 74 ms.
func test_physics_waits_for_few_threads() -> void:
	check_eq(ProjectSettings.get_setting("threading/worker_pool/max_threads"), 8, "threads")


func test_the_player_gets_away_from_shapes_with_many_corners() -> void:
	_random.seed = 1
	_open_world()
	await run_physics(0.1)
	var stuck: Dictionary[Player, Vector3] = {}
	for _push: int in PUSHES:
		for player: Player in _players:
			var there: Vector3 = player.position.direction_to(_players[player])
			player.move_direction = there.rotated(Vector3.UP, _random.randf_range(-1.2, 1.2))
		await run_physics(0.5)
		for player: Player in await _held():
			stuck[player] = player.position
	check(stuck.is_empty(), "%d players got stuck, at %s" % [stuck.size(), stuck.values()])
	_world.free()


## The players that don't get away in any direction.
func _held() -> Array[Player]:
	var held: Array[Player] = _players.keys()
	var first: float = _random.randf() * TAU
	for way: int in WAYS_OUT:
		var start: Dictionary[Player, Vector3] = {}
		for player: Player in held:
			start[player] = player.position
			player.move_direction = Vector3.FORWARD.rotated(Vector3.UP, first + TAU * way / WAYS_OUT)
		await run_physics(0.2)
		for player: Player in start:
			if player.position.distance_to(start[player]) > AWAY:
				player.move_direction = Vector3.ZERO
				held.erase(player)
	return held


func _open_world() -> void:
	_world = Node3D.new()
	var ground: BoxShape3D = BoxShape3D.new()
	ground.size = Vector3(1000, 1, 1000)
	_add_solid(ground, Vector3(0, -0.5, 0))
	var scene: PackedScene = load("res://scenes/player/player.tscn")
	for i: int in TRUNKS:
		var at: Vector3 = FIRST_TRUNK + Vector3.RIGHT * APART * i
		_add_solid(_trunk(at, _random.randf_range(0.5, 1.5)), Vector3.ZERO)
		for _player: int in PLAYERS_PER_TRUNK:
			var player: Player = scene.instantiate()
			player.position = at + Vector3.FORWARD.rotated(Vector3.UP, _random.randf() * TAU) * 3.0
			_world.add_child(player)
			_players[player] = at
	tree().root.add_child(_world)


## Its corners are in world space, as when shapes are made from a finished scene.
func _trunk(at: Vector3, radius: float) -> ConvexPolygonShape3D:
	var points: PackedVector3Array = []
	var turn: float = _random.randf()
	for corner: int in CORNERS:
		var side: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * corner / CORNERS)
		points.append(at + side * radius)
		points.append(at + side * radius + Vector3.UP * 4.0)
	var shape: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
	shape.points = points
	return shape


func _add_solid(shape: Shape3D, at: Vector3) -> void:
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	var body: StaticBody3D = StaticBody3D.new()
	body.position = at
	body.add_child(collision)
	_world.add_child(body)
