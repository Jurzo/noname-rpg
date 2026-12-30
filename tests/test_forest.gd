extends "res://tests/test_case.gd"
## The forest that the game starts in, and its three fights.

const FIGHTS: Array[String] = ["First", "Second", "Third"]
## Metres around the start without enemies, as in `docs/features/portals/design.md`.
const SAFE: float = 20.0
## Metres between two fights, so that one doesn't join the other.
const FIGHTS_APART: float = 12.0
## Metres from the player at which a rusher waits behind others.
const BEHIND: float = 2.5

var _main: Node
var _player: Player


func test_the_game_starts_in_the_forest() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	_main = (load(path) as PackedScene).instantiate()
	check(_main.has_node("Forest"), "the forest is there")
	_main.free()


func test_fights_grow_harder_with_the_distance() -> void:
	_open()
	var start: Vector3 = _player.position
	var before: Dictionary[String, float] = {"metres": SAFE, "health": 0.0, "enemies": 0.0, "shooters": 0.0}
	for fight: String in FIGHTS:
		var now: Dictionary[String, float] = {"metres": INF, "health": 0.0, "enemies": 0.0, "shooters": 0.0}
		for enemy: Enemy in _enemies(fight):
			now["metres"] = minf(now["metres"], enemy.position.distance_to(start))
			now["health"] += enemy.hurtbox.health.maximum
			now["enemies"] += 1.0
			now["shooters"] += 1.0 if enemy is Shooter else 0.0
		for what: String in now:
			var enough: bool = now[what] >= before[what] if what == "shooters" else now[what] > before[what]
			check(enough, "%s fight, %s: %s after %s" % [fight, what, now[what], before[what]])
		check(now["shooters"] >= 1.0 and now["shooters"] < now["enemies"], "%s fight is mixed" % fight)
		before = now
	for i: int in FIGHTS.size():
		for other: int in i:
			for enemy: Enemy in _enemies(FIGHTS[i]):
				for far: Enemy in _enemies(FIGHTS[other]):
					var apart: float = enemy.position.distance_to(far.position)
					check(apart > FIGHTS_APART, "%s and %s are %s m apart" % [enemy.name, far.name, apart])
	_main.free()


func test_everything_that_looks_solid_is() -> void:
	_open()
	await run_physics(0.1)
	var space: PhysicsDirectSpaceState3D = _player.get_world_3d().direct_space_state
	var tried: int = 0
	for mesh: MeshInstance3D in _main.get_node("Forest/Layout").find_children("*", "MeshInstance3D", true, false):
		var box: AABB = mesh.global_transform * mesh.get_aabb()
		var there: Vector3 = box.get_center()
		var outside: bool = maxf(absf(there.x), absf(there.z)) > ForestLayout.HALF
		var low: bool = box.end.y <= ForestKit.LOW or box.position.y >= ForestKit.HIGH
		if outside or low or mesh.is_in_group(ForestKit.SOFT):
			continue
		tried += 1
		var local: AABB = mesh.get_aabb()
		# In the middle and near both ends, because roots reach far out.
		for share: float in [0.1, 0.5, 0.9]:
			var at: Vector3 = local.get_center()
			at.y = local.position.y + local.size.y * share
			at = mesh.global_transform * at
			if at.y >= ForestKit.HIGH:
				continue
			var point: PhysicsPointQueryParameters3D = PhysicsPointQueryParameters3D.new()
			point.position = Vector3(at.x, 0.2, at.z)
			point.collision_mask = Melee.WORLD_LAYER
			check(not space.intersect_point(point).is_empty(), "something solid at %s" % at)
	check(tried > 300, "looked at many shapes, not %d" % tried)
	_main.free()


## Shots stop at what they seem to hit, and not in the air above it.
func test_nothing_solid_is_higher_than_it_looks() -> void:
	_open()
	await run_physics(0.1)
	var space: PhysicsDirectSpaceState3D = _player.get_world_3d().direct_space_state
	# The white stones, whose blocks are 1.0, 0.65 and 0.5 m high.
	var stones: Vector3 = Vector3(-6.5, 0, 0.5)
	for block: Array in [[Vector3(0, 0, 0), 1.0], [Vector3(0.95, 0, 0.25), 0.65]]:
		var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			stones + block[0] + Vector3.UP * 3.0, stones + block[0], Melee.WORLD_LAYER
		)
		var hit: Dictionary = space.intersect_ray(ray)
		check_near((hit["position"] as Vector3).y, block[1], 0.05, "height of a stone")
	_main.free()


func test_nobody_leaves_the_forest() -> void:
	_open()
	_clear_fights()
	await _wait_for_map()
	# Walls that can't be seen go on above the hedge.
	var space: PhysicsDirectSpaceState3D = _player.get_world_3d().direct_space_state
	for i: int in 40:
		var at: Vector3 = Vector3(1.5 * i - 29.25, 3.5, -ForestLayout.HALF + 2.0)
		for side: int in 4:
			var from: Vector3 = at.rotated(Vector3.UP, side * PI / 2)
			var to: Vector3 = (at + Vector3.FORWARD * 3.0).rotated(Vector3.UP, side * PI / 2)
			check(Melee.wall_between(space, from, to), "closed beyond %s" % from)
	for i: int in 24:
		var out: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 24)
		# Just inside the hedge.
		_player.position = _walkable(out * (ForestLayout.HALF - 3.0) / maxf(absf(out.x), absf(out.z)))
		_player.velocity = Vector3.ZERO
		var from: Vector3 = _player.position
		check(maxf(absf(from.x), absf(from.z)) > ForestLayout.HALF - 5.0, "starts near the edge, at %s" % from)
		_player.move_direction = out
		await run_physics(1.5)
		var at: Vector3 = _player.position
		check(maxf(absf(at.x), absf(at.z)) < ForestLayout.HALF, "stopped at the edge, not at %s" % at)
	_main.free()


func test_the_path_leads_to_every_fight() -> void:
	_open()
	_clear_fights()
	await _wait_for_map()
	var map: RID = _player.get_world_3d().navigation_map
	for clearing: Vector3 in ForestLayout.CLEARINGS:
		var way: PackedVector3Array = NavigationServer3D.map_get_path(
			map, _player.position, clearing, true
		)
		for goal: Vector3 in way:
			for _tick: int in 600:
				if _flat_distance(_player.position, goal) < 0.3:
					break
				_player.move_direction = PlayerMotion.direction_to_point(_player.position, goal)
				await run_physics(1.0 / 60)
			_player.move_direction = Vector3.ZERO
		var left: float = _flat_distance(_player.position, clearing)
		check(left < 1.5, "%s m from the clearing at %s" % [left, clearing])
	_main.free()


## Every enemy gets from its place to a player anywhere in the forest, and attacks. In a
## tight corner, not all rushers fit around the player, so waiting right behind counts.
func test_enemies_find_their_way_and_do_not_get_stuck() -> void:
	for place: Vector3 in [
		ForestLayout.START, Vector3(-18, 0, -14), Vector3(-6, 0, 22), Vector3(22, 0, 24),
		Vector3(25, 0, -20), Vector3(3, 0, -25), Vector3(11, 0, 0), Vector3(23, 0, 17)
	]:
		for fight: String in FIGHTS:
			_open()
			await _wait_for_map()
			for other: String in FIGHTS:
				if other != fight:
					_main.get_node("Fight/" + other).free()
			_player.position = _walkable(place)
			_player.hurtbox.health = Health.new(100000)
			var waiting: Dictionary[Enemy, bool] = {}
			var farthest: float = 0.0
			for enemy: Enemy in _enemies(fight):
				enemy.wake()
				waiting[enemy] = true
				farthest = maxf(farthest, enemy.position.distance_to(_player.position))
			# Half as long again as a straight way at 3.5 m/s, and time to get around.
			var time: float = farthest / 3.5 * 1.5 + 6.0
			await run_physics(time, func() -> void:
				for enemy: Enemy in waiting.keys():
					var close: bool = _flat_distance(enemy.position, _player.position) < BEHIND
					if enemy.state == Enemy.State.ATTACK or enemy is Rusher and close:
						waiting.erase(enemy)
			)
			for enemy: Enemy in waiting:
				check(false, "%s fight: %s is stuck at %s, player at %s" % [fight, enemy.name, enemy.position, _player.position])
			_main.free()


## The ways into these corners are so narrow that a shooter can fill them.
func test_a_shooter_does_not_close_a_narrow_way() -> void:
	for place: Vector3 in [
		Vector3(26.23, 0, 23.73), Vector3(27, 0, 27), Vector3(25.23, 0, 23.73), Vector3(24, 0, 20.75)
	]:
		_open()
		await _wait_for_map()
		_main.get_node("Fight/First").free()
		_main.get_node("Fight/Second").free()
		_player.position = _walkable(place)
		_player.hurtbox.health = Health.new(100000)
		for enemy: Enemy in _enemies("Third"):
			enemy.wake()
		await run_physics(20.0)
		var idle: Array[Enemy] = _enemies("Third")
		await run_physics(5.0, func() -> void:
			for enemy: Enemy in idle.duplicate():
				var close: bool = _flat_distance(enemy.position, _player.position) < BEHIND
				if enemy.state == Enemy.State.ATTACK or enemy is Rusher and close:
					idle.erase(enemy)
		)
		for enemy: Enemy in idle:
			check(false, "player at %s, %s does nothing at %s" % [_player.position, enemy.name, enemy.position])
		_main.free()


## Giants reach above the usual place of the camera.
func test_the_camera_stands_above_the_trees() -> void:
	_open()
	var usual: CameraRig = (load("res://scenes/camera/camera_rig.tscn") as PackedScene).instantiate()
	tree().root.add_child(usual)
	var rig: CameraRig = _main.get_node("CameraRig")
	check_near(rig.camera.position.distance_to(usual.camera.position), 34.0, 0.01, "metres back")
	check_near(rig.camera.far - usual.camera.far, 34.0, 0.01, "metres that it sees farther")
	usual.free()
	_main.free()


func _enemies(fight: String) -> Array[Enemy]:
	var enemies: Array[Enemy] = []
	enemies.assign(_main.get_node("Fight/" + fight).get_children().filter(
		func(node: Node) -> bool: return node is Enemy
	))
	return enemies


func _clear_fights() -> void:
	for fight: String in FIGHTS:
		_main.get_node("Fight/" + fight).free()


## The map of where enemies can walk is ready a few ticks after the forest opens.
func _wait_for_map() -> void:
	var map: RID = _player.get_world_3d().navigation_map
	for _tick: int in 600:
		if NavigationServer3D.map_get_iteration_id(map) > 0:
			# It may still be empty then, and gives the middle of the world for everything.
			var ground: Vector3 = NavigationServer3D.map_get_closest_point(map, ForestLayout.START)
			if _flat_distance(ground, ForestLayout.START) < 1.0:
				return
		await run_physics(1.0 / 60)
	check(false, "no map of where enemies can walk")


## The nearest ground to a place that a character can stand on.
func _walkable(at: Vector3) -> Vector3:
	var map: RID = _player.get_world_3d().navigation_map
	return NavigationServer3D.map_get_closest_point(map, at) * Vector3(1, 0, 1)


func _flat_distance(from: Vector3, to: Vector3) -> float:
	return Vector2(from.x - to.x, from.z - to.z).length()


func _open() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.get_node("PlayerInput").free()
	_player = _main.get_node("Player")
	tree().root.add_child(_main)
