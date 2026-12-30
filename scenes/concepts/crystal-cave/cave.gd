extends HubConcept
## Concept art of the crystal cave world (M-0008): the inside of a giant geode. The
## way leads from the portal through a crystal chamber and a dark passage to the
## boss. The player walks as in the game, keys 1 to 4 go to those places, and Z
## switches between near, as in the game, and far.

const WALL: float = 2.8
## Where the view and the player go: the entrance, the chamber, the dark passage and
## the boss. x and z of the view, then x and z of the player.
const PLACES: Array[Vector4] = [
	Vector4(-28, 5, -27, 6.4), Vector4(0, -1, 2.4, 1.6), Vector4(26, 5, 24.6, 6.6),
	Vector4(45, -5.5, 41, 1.6)
]

## Circles of open floor: x, z and radius.
var floor_plan: Array[Vector3] = [
	Vector3(-28, 6, 6.6), Vector3(-30.5, 2, 5.4), Vector3(-24, 9.5, 4.2), Vector3(-19, 12.6, 3.0),
	Vector3(-15, 11.6, 2.8), Vector3(-12, 8.5, 2.8), Vector3(-9, -3.5, 4.6), Vector3(-3, -2, 4.4),
	Vector3(3.5, -1.5, 6.4), Vector3(9.5, 0, 4.8), Vector3(-7, 4.4, 3.6), Vector3(-1, 4.0, 4.4),
	Vector3(6, 4.4, 4.6), Vector3(12, 2.6, 3.4), Vector3(16, 3.4, 3.0), Vector3(20, 5, 2.9),
	Vector3(24, 6.4, 3.4), Vector3(28, 6, 3.2), Vector3(32, 3.6, 3.0), Vector3(36, 1.6, 3.4),
	Vector3(45, -3, 10.6)
]
var noise: FastNoiseLite = FastNoiseLite.new()
var random: RandomNumberGenerator = RandomNumberGenerator.new()
var _arrived_at: Vector3 = Vector3.INF
var violet: ShaderMaterial = CaveKit.gem("6a2fd0", "a456ff", "e3b0ff")
var pink: ShaderMaterial = CaveKit.gem("b02fa8", "f062d8", "ffc9f2")
var ice: ShaderMaterial = CaveKit.gem("3fa8c8", "8df0ff", "ffffff")
var stone: ShaderMaterial = ConceptKit.plain("8d7fae")


func build() -> void:
	noise.seed = 3
	noise.frequency = 0.16
	random.seed = 4
	light(56, -34, "c8b6f4", 0.55, "8674c0", 0.42, "0b0815")
	CaveKit.terrain(self, Rect2(-46, -24, 114, 50), 0.9, _shape, 0.32, CaveKit.rock({
		"ground": Color("72639a"), "ground_other": Color("7f70a8"),
		"wall": Color("5b4692"), "wall_other": Color("4a3880"),
		"rim": Color("33285c"), "cap": Color("120d20"), "cap_from": WALL - 0.15
	}))
	_entrance()
	_chamber()
	_passage()
	_lair()
	_edge_crystals()
	ConceptKit.lamp(player, Vector3(0, 2.6, 0), "fff0d8", 0.9, 5.0)


func _ready() -> void:
	super()
	player.set_physics_process(true)
	go_to(0)


func _unhandled_input(event: InputEvent) -> void:
	# `PlayerInput` turns the camera here.
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		var key: Key = (event as InputEventKey).physical_keycode
		if key == KEY_Z:
			view.zoom_out = 1 - view.zoom_out
		elif key >= KEY_1 and key < KEY_1 + PLACES.size():
			go_to(key - KEY_1)


## The view follows the player, except right after `go_to`, which frames a place.
func _physics_process(_delta: float) -> void:
	if player.position.distance_to(_arrived_at) > 0.5:
		focus.position = player.position


func go_to(place: int) -> void:
	var at: Vector4 = PLACES[place]
	focus.position = Vector3(at.x, 0, at.y)
	player.position = Vector3(at.z, 0.1, at.w)
	_arrived_at = player.position
	focus.reset_physics_interpolation()
	player.reset_physics_interpolation()
	rig.snap_to_target()


## The height of the rock, and the metres from the edge of the floor.
func _shape(x: float, z: float) -> Vector2:
	var out: float = CaveKit.outside(floor_plan, x, z) + noise.get_noise_2d(x, z) * 1.6
	var bump: float = noise.get_noise_2d(x * 3.0, z * 3.0)
	if out < 0.0:
		return Vector2(bump * 0.14, out)
	var ragged: float = maxf(0.0, bump) * 0.5 * (1.0 - smoothstep(1.2, 2.4, out))
	return Vector2(minf(WALL, out * 3.4) + ragged, out)


## A place on the wall at the height of the player's hands, found by going from a spot
## on the floor. 0 degrees goes right and 90 goes away from the camera. Y points out
## of the wall and somewhat up.
func _wall_from(x: float, z: float, degrees: float) -> Transform3D:
	var way: Vector2 = Vector2.from_angle(deg_to_rad(-degrees))
	var at: Vector2 = Vector2(x, z)
	while _shape(at.x, at.y).x < 1.0:
		at += way * 0.05
	var into: Vector3 = Vector3(
		_shape(at.x + 0.6, at.y).y - _shape(at.x - 0.6, at.y).y, 0,
		_shape(at.x, at.y + 0.6).y - _shape(at.x, at.y - 0.6).y
	).normalized()
	var out: Vector3 = (Vector3.UP * 0.6 - into).normalized()
	var side: Vector3 = Vector3.UP.cross(out).normalized()
	return Transform3D(Basis(side, out, side.cross(out)), Vector3(at.x, 1.0, at.y))


## Quiet and cool: the portal, small crystals, and no enemies.
func _entrance() -> void:
	CaveKit.portal(self, Vector3(-30.4, 0, 0.6), 14, stone)
	for spot: Vector3 in [
		Vector3(-34.6, 1.5, 3.0), Vector3(-25.6, 1.7, 0.6), Vector3(-22.0, 1.2, 6.2)
	] as Array[Vector3]:
		_wall_cluster(spot, violet, "8f78ff")
	CaveKit.iron(self, _wall_from(-24.5, 4.5, 60))
	CaveKit.crystal(self, _wall_from(-20, 10, 60), ice, "9df4ff")


## The heart of the geode: crystals taller than houses, and most of the ore.
func _chamber() -> void:
	_cluster(6.4, Vector3(4.6, 0, -6.6), violet, 8, 46)
	_cluster(4.4, Vector3(-8.6, 0, -6.4), violet, 7, 44)
	_cluster(3.6, Vector3(0.6, 0, -6.2), pink, 6)
	_cluster(3.4, Vector3(9.6, 0, -4.4), pink, 6)
	ConceptKit.lamp(self, Vector3(4.6, 3.4, -3.2), "c070ff", 1.7, 9.0)
	ConceptKit.lamp(self, Vector3(-8.4, 2.6, -4.0), "a860ff", 1.3, 6.5)
	for spot: Vector3 in [
		Vector3(-13.6, 1.4, -2.6), Vector3(-10.6, 1.2, 4.6), Vector3(14.2, 1.4, 0.2)
	] as Array[Vector3]:
		_wall_cluster(spot, violet, "a860ff")
	_pillar(Vector3(-4.8, 0, 1.4))
	_pillar(Vector3(12.4, 0, -1.6))
	CaveKit.iron(self, _wall_from(-2.8, -3, 90))
	CaveKit.iron(self, _wall_from(17.6, 4, 90))
	CaveKit.crystal(self, _wall_from(-11.6, -4, 90), ice, "9df4ff")
	CaveKit.crystal(self, _wall_from(7.4, -3, 90), ice, "9df4ff")
	CaveKit.enemy(self, Vector3(6.4, 0, 1.4), -80)
	CaveKit.enemy(self, Vector3(8.2, 0, 3.6), -60)


## The darkest part: no crystal shines here, and an enemy waits.
func _passage() -> void:
	_pillar(Vector3(22.4, 0, 3.6))
	CaveKit.iron(self, _wall_from(27, 6, 90))
	CaveKit.enemy(self, Vector3(28.6, 0, 6.2), -50)


## The boss's place: a round hall in hot pink, ringed by leaning crystals.
func _lair() -> void:
	var middle: Vector3 = Vector3(45, 0, -3)
	for i: int in 9:
		# From the left wall, around the back, to the right wall.
		var angle: float = deg_to_rad(182.0 + i * 22.0)
		var away: Vector3 = Vector3(cos(angle), 0, sin(angle))
		var size: float = 3.4 + 2.4 * sin(PI * i / 8.0) + 0.7 * (i % 2)
		var look: Material = violet if i % 3 == 1 else pink
		_cluster(size, middle + away * 10.2, look, 5, 40)
		if i % 2 == 0:
			ConceptKit.lamp(self, middle + away * 7.6 + Vector3(0, 2.6, 0), "ff5cc8", 1.2, 6.0)
	for i: int in 24:
		# A broken ring of shards in the floor marks where the fight starts. One gap
		# is where the player comes in.
		if i % 6 != 3:
			var around: Vector3 = Vector3(cos(TAU * i / 24.0), 0, sin(TAU * i / 24.0))
			CaveKit.shard(self, 0.7, 0.16, middle + around * 6.2, Vector3(0, i * 25, 24), pink)
	CaveKit.boss(self, middle + Vector3(1.2, 0, -3.0), -35, pink)


## Leaves out crystals that would come up again through the rock behind the wall.
func _cluster(
	size: float, at: Vector3, look: Material, count: int = 6, spread: float = 38.0
) -> void:
	var made: Node3D = CaveKit.cluster(self, size, at, look, count, spread)
	made.add_to_group(SeeThrough.GROUP)
	for part: Node in made.get_children().slice(1):
		if _is_buried(part as MeshInstance3D):
			part.free()


func _is_buried(shard: MeshInstance3D) -> bool:
	var tip: Vector3 = CaveKit.point_of(shard)
	return _shape(tip.x, tip.z).y > 0.9


func _wall_cluster(spot: Vector3, look: Material, shine: String) -> void:
	_cluster(spot.y * 1.7, Vector3(spot.x, 0.4, spot.z), look, 6, 52)
	ConceptKit.lamp(self, spot + Vector3(0, 1.6, 1.0), shine, 1.1, 5.0)


## A pillar that once reached the ceiling.
func _pillar(at: Vector3) -> void:
	var look: ShaderMaterial = CaveKit.rock({
		"wall": Color("6a56a4"), "wall_other": Color("574692"), "ground": Color("120d20"),
		"ground_other": Color("120d20")
	})
	var made: Node3D = ConceptKit.group(self, at)
	made.add_to_group(SeeThrough.GROUP)
	var middle: Vector3 = Vector3(0, 1.7, 0)
	var low: ArrayMesh = CaveKit.prism(7, 1.1, 0.7, 1.7, 0.0)
	var high: ArrayMesh = CaveKit.prism(7, 0.7, 1.2, 1.7, 0.0)
	CaveKit.hard(ConceptKit.put(made, low, look, Vector3.ZERO, Vector3.ZERO, 0.0))
	CaveKit.hard(ConceptKit.put(made, high, look, middle, Vector3.ZERO, 0.0))


## Small crystals along the foot of the walls, pink near the boss.
func _edge_crystals() -> void:
	var placed: int = 0
	while placed < 90:
		var at: Vector3 = Vector3(random.randf_range(-40, 58), 0, random.randf_range(-16, 18))
		var out: float = _shape(at.x, at.z).y
		var dark: bool = at.x > 17.0 and at.x < 33.0
		if out < -0.5 or out > 0.0 or dark:
			continue
		placed += 1
		var turned: Vector3 = Vector3(
			random.randf_range(-30, 30), random.randf_range(0, 60), random.randf_range(-30, 30)
		)
		var size: float = random.randf_range(0.6, 1.3)
		var look: Material = pink if at.x > 33.0 else violet
		var shard: MeshInstance3D = CaveKit.shard(self, size, size * 0.2, at, turned, look)
		if _is_buried(shard):
			shard.free()
