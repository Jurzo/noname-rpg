extends HubConcept
## Concept art of the forest world (M-0007): giant old trees that shut out the sky,
## with pools of sunlight. The entrance is on the left, and it gets wilder to the
## right. The approved colours, shapes and light are in
## `docs/features/portals/design.md`.
##
## The player walks as in the game, to try how things in the way fade. Z switches
## between near, as in the game, and far.

const GROUND: Shader = preload("res://scenes/concepts/forest/forest_ground.gdshader")
const SUN_PITCH: float = 62.0
const SUN_YAW: float = -30.0
## Metres above the ground of the unseen leaves that throw the shadows.
const LEAVES: float = 18.0
## Metres that the camera is moved back. The picture stays the same size.
const CAMERA_BACK: float = 34.0
## Metres. Lower things can be stepped over.
const LOW: float = 0.25
## Metres. The player walks under higher things.
const HIGH: float = 1.8
## Metres, for the walls along the sides of a root.
const THIN: float = 0.28
## Plants that the player walks through.
const SOFT: StringName = &"soft"
## X from which plants are the wild kind.
const WILD_FROM: float = 4.0

var bark: ShaderMaterial = ConceptKit.cells("6e4a44", "5c3d3a", Vector2(0.45, 1.6), 0.4)
var dark_bark: ShaderMaterial = ConceptKit.cells("4a4a5a", "3e3f50", Vector2(0.45, 1.6), 0.4)
var cut: ShaderMaterial = ConceptKit.plain("e8c08a")
var stone: ShaderMaterial = ConceptKit.cells("a8a898", "959688", Vector2(0.5, 0.3))
var moss: ShaderMaterial = ConceptKit.plain("5aa86a")
var fern: ShaderMaterial = ConceptKit.plain("5cc08a")
var dark_fern: ShaderMaterial = ConceptKit.plain("3f8a8a")
var trodden: ShaderMaterial = ConceptKit.ground("6fae62", "62a05a", Vector2(1.2, 1.2), 0.55)
var water: ShaderMaterial = ConceptKit.ground("1f4668", "2f6a8a", Vector2(1.8, 0.7), 0.62)
var black: ShaderMaterial = ConceptKit.plain("141a28")
var rune: ShaderMaterial = ConceptKit.glow("7fe8ee")
var danger: ShaderMaterial = ConceptKit.glow("ff5a9a")
var eyes: ShaderMaterial = ConceptKit.glow("ffd24a")
var ore_rock: ShaderMaterial = ConceptKit.plain("5b5866")
var copper: ShaderMaterial = ConceptKit.plain("ff8b3a")
var rust: ShaderMaterial = ConceptKit.plain("4fd0b0")
var pale_stone: ShaderMaterial = ConceptKit.plain("e6e4de")
var young: ShaderMaterial = ConceptKit.plain("d8e850")
var young_top: ShaderMaterial = ConceptKit.plain("ecf47a")

var random: RandomNumberGenerator = RandomNumberGenerator.new()
## Ground that scattered plants stay out of: x, z and radius.
var _kept_clear: Array[Vector3] = []
## Places that no patch of shade falls on: x, z and radius.
var _sunny: Array[Vector3] = []


func _ready() -> void:
	super()
	player.set_physics_process(true)
	# From its usual distance, the camera would cut through the tops of the trunks.
	rig.camera.position += rig.camera.basis.z * CAMERA_BACK
	# Shadows fade out near the end of what the camera sees.
	rig.camera.far += CAMERA_BACK
	view.camera.far = rig.camera.far


func _unhandled_input(event: InputEvent) -> void:
	# `PlayerInput` turns the camera here.
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		if (event as InputEventKey).physical_keycode == KEY_Z:
			view.zoom_out = 1 - view.zoom_out


func _physics_process(_delta: float) -> void:
	focus.position = player.position


func build() -> void:
	light(SUN_PITCH, SUN_YAW, "ffe6b0", 1.1, "9c98d8", 0.72, "2a2a40")
	var floor_look: ShaderMaterial = ConceptKit.material(GROUND, {
		"tame": Color("a5794f"), "tame_other": Color("966c48"),
		"wild": Color("4a4668"), "wild_other": Color("423f5f"), "border": WILD_FROM - 1.0
	})
	ConceptKit.box(self, Vector3(160, 1, 160), Vector3(0, -1, 0), floor_look)
	var walkable: CollisionShape3D = CollisionShape3D.new()
	walkable.shape = WorldBoundaryShape3D.new()
	_body(self, walkable)

	_trail([
		Vector3(-14.5, 0, -2.4), Vector3(-10.5, 0, 0.6), Vector3(-4, 0, 1.2), Vector3(1, 0, 0),
		Vector3(6, 0, 1.6), Vector3(11, 0, 0.8), Vector3(15, 0, -1.6)
	], 1.0)
	_trail([Vector3(-4, 0, 1.2), Vector3(-3, 0, 5.6)], 0.7)
	_portal(_site(Vector3(-15, 0, -5), 12, 3.6))
	_gathering_place()
	_hollow(_site(Vector3(16, 0, -6.4), 0, 5.2))
	_pond(Vector3(8, 0, -5.2))
	_fallen(_site(Vector3(13, 0, 9.4), 0, 3.4))
	_enemy(Vector3(9.8, 0, 4.4), -35, 1.0)
	_enemy(Vector3(13.6, 0, 3.6), -35, 1.0)
	_enemy(Vector3(13.2, 0, -1.0), -20, 1.5)
	_sunny.append(Vector3(-10.5, 0.6, 3.0))
	_giants()
	_plants()
	_leaves_on_the_ground()
	_shade()
	_make_solid()


## Where something stands. Plants keep away from it.
func _site(at: Vector3, yaw: float, radius: float) -> Node3D:
	_kept_clear.append(Vector3(at.x, at.z, radius))
	return ConceptKit.group(self, at, yaw)


## Keeps plants from standing in front of something small.
func _show_off(at: Vector3) -> void:
	_kept_clear.append(Vector3(at.x, at.z, 1.8))
	_kept_clear.append(Vector3(at.x, at.z + 1.8, 1.8))


## Makes an object one that fades when it hides the player.
func _can_hide(object: Node3D) -> void:
	object.add_to_group(SeeThrough.GROUP)


func _body(parent: Node3D, shape: CollisionShape3D) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.add_child(shape)
	parent.add_child(body)


## Stops the player at everything that is as high as its body, except soft plants.
## Each shape gets upright walls around its outline seen from above, so that the
## player can't climb a sloping root.
func _make_solid() -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var place: Transform3D = global_transform.affine_inverse() * mesh.global_transform
		var box: AABB = place * mesh.get_aabb()
		var passable: bool = mesh.is_in_group(SOFT) or player.is_ancestor_of(mesh)
		if passable or box.end.y <= LOW or box.position.y >= HIGH:
			continue
		var seen_from_above: PackedVector2Array = []
		for corner: Vector3 in mesh.mesh.get_faces():
			var at: Vector3 = place * corner
			seen_from_above.append(Vector2(at.x, at.z))
		_wall_in(Geometry2D.convex_hull(seen_from_above))


## Fills an outline with upright shapes: a cylinder if it is about as long as it is
## wide, or else a box. A root gets narrower, so it takes a thin box along each side
## and one in the middle. In one shape with more corners, Godot's older
## physics, which the game used before M-0010, now and then held the player for good.
func _wall_in(outline: PackedVector2Array) -> void:
	var along: Vector2 = Vector2.RIGHT
	var box: Rect2 = _bounds(outline, along)
	for i: int in outline.size() - 1:
		var side: Vector2 = outline[i].direction_to(outline[i + 1])
		var around: Rect2 = _bounds(outline, side)
		if around.get_area() < box.get_area():
			box = around
			along = side
	if box.size.y > box.size.x:
		along = _across(along)
		box = _bounds(outline, along)
	var middle: Vector2 = along * box.get_center().x + _across(along) * box.get_center().y
	if box.size.x < box.size.y * 1.3:
		var cylinder: CylinderShape3D = CylinderShape3D.new()
		cylinder.height = 4.0
		cylinder.radius = (box.size.x + box.size.y) / 4.0
		_upright(cylinder, middle, along)
		return
	var start: PackedVector2Array = _end(outline, along, box.position.x)
	var end: PackedVector2Array = _end(outline, along, box.end.x)
	var narrow: float = minf(start[0].distance_to(start[1]), end[0].distance_to(end[1]))
	if narrow > box.size.y * 0.75 or box.size.y < 0.6:
		_upright(_box(box.size.x, box.size.y), middle, along)
		return
	for share: float in [0.0, 0.5, 1.0]:
		var from: Vector2 = start[0].lerp(start[1], share)
		var side: Vector2 = end[0].lerp(end[1], share) - from
		var inwards: Vector2 = _across(side.normalized()) * THIN * (0.5 - share)
		_upright(_box(side.length(), THIN), from + side / 2.0 + inwards, side.normalized())

func _across(along: Vector2) -> Vector2:
	return Vector2(-along.y, along.x)


## The bounds of points, measured along a direction and across it.
func _bounds(points: PackedVector2Array, along: Vector2) -> Rect2:
	var across: Vector2 = _across(along)
	var found: Rect2 = Rect2(points[0].dot(along), points[0].dot(across), 0, 0)
	for point: Vector2 in points:
		found = found.expand(Vector2(point.dot(along), point.dot(across)))
	return found


## The two corners at one end of an outline, the lowest across `along` first.
func _end(outline: PackedVector2Array, along: Vector2, at: float) -> PackedVector2Array:
	var across: Vector2 = _across(along)
	var found: PackedVector2Array = []
	for corner: Vector2 in outline:
		if absf(corner.dot(along) - at) > 0.5:
			continue
		if found.is_empty():
			found = [corner, corner]
		if corner.dot(across) < found[0].dot(across):
			found[0] = corner
		if corner.dot(across) > found[1].dot(across):
			found[1] = corner
	return found

func _box(length: float, width: float) -> BoxShape3D:
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(length, 4.0, width)
	return box


func _upright(kind: Shape3D, at: Vector2, along: Vector2) -> void:
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.shape = kind
	shape.position = Vector3(at.x, 2.0, at.y)
	shape.rotation.y = -along.angle()
	_body(self, shape)

## A mossy path: overlapping patches of slightly different size.
func _trail(points: Array[Vector3], radius: float) -> void:
	for i: int in points.size() - 1:
		var count: int = ceili(points[i].distance_to(points[i + 1]) / 0.6)
		for step: int in count + 1:
			var at: Vector3 = points[i].lerp(points[i + 1], float(step) / count)
			ConceptKit.disc(self, radius * (1.0 + 0.16 * sin(step * 2.3)), at, 0.02, trodden)
			_kept_clear.append(Vector3(at.x, at.z, radius + 0.7))


## The other side of the hub's portal: the same ring, overgrown.
func _portal(at: Node3D) -> void:
	_can_hide(at)
	_sunny.append(Vector3(at.position.x, at.position.z + 1.5, 3.6))
	ConceptKit.tube(at, 2.9, 2.7, 0.3, Vector3.ZERO, stone, Vector3.ZERO, 9)
	var middle: Vector3 = Vector3(0, 2.3, 0)
	for i: int in 13:
		var angle: float = i * 360.0 / 13.0
		var out: Vector3 = Vector3(sin(deg_to_rad(angle)), -cos(deg_to_rad(angle)), 0)
		var size: Vector3 = Vector3(0.86, 0.62 + 0.14 * (i % 3), 0.7 + 0.1 * (i % 2))
		var turned: Vector3 = Vector3(0, 0, angle + 180)
		ConceptKit.box(at, size, middle + out * 1.85, stone, turned)
		if i in [3, 6, 9]:
			var mark: Vector3 = middle + out * 2.02 + Vector3(0, 0, size.z / 2.0)
			ConceptKit.box(at, Vector3(0.14, 0.34, 0.06), mark, rune, turned)
		elif i in [4, 5, 7, 10]:
			var top: Vector3 = middle + out * (1.85 + size.y - 0.12)
			ConceptKit.ball(at, Vector3(0.9, 0.4, 0.9), top, moss)
	var swirl: ShaderMaterial = ConceptKit.portal("1c5fa8", "35b6d8", "d8fff4")
	ConceptKit.tube(at, 1.9, 1.9, 0.1, middle, swirl, Vector3(90, 0, 0), 28)
	ConceptKit.lamp(at, Vector3(0, 2, 1.6), "5fd8ff", 0.8, 4.5)
	# Flowers grow only here, where it is safe.
	var petals: Array[ShaderMaterial] = [ConceptKit.plain("fff3d6"), ConceptKit.plain("ffb3a0")]
	random.seed = 5
	for i: int in 26:
		var angle: float = random.randf_range(0.0, PI)
		var out: float = random.randf_range(3.1, 5.0)
		var spot: Vector3 = Vector3(cos(angle) * out, 0, sin(angle) * out)
		ConceptKit.ball(at, Vector3(0.26, 0.2, 0.26), spot, petals[0 if i % 3 else 1])


## Trees, stone and copper to gather, in one sunny clearing.
func _gathering_place() -> void:
	_sunny.append(Vector3(-3.4, 6.2, 5.4))
	_young_tree(_site(Vector3(-7.4, 0, 6.6), 64, 1.9))
	_young_tree(_site(Vector3(-5.6, 0, 9.0), 136, 1.9))
	_young_tree(_site(Vector3(-9.0, 0, -3.2), 0, 1.9))
	_pale_rocks(_site(Vector3(-3.0, 0, 8.4), 0, 1.8))
	_copper_rock(_site(Vector3(-0.4, 0, 5.8), 20, 1.9))
	# One tree was cut already, to show what these are for.
	var stump: Node3D = _site(Vector3(-5.2, 0, 4.6), 0, 1.2)
	ConceptKit.tube(stump, 0.42, 0.32, 0.45, Vector3.ZERO, bark, Vector3.ZERO, 8)
	ConceptKit.tube(stump, 0.3, 0.3, 0.05, Vector3(0, 0.45, 0), cut, Vector3.ZERO, 8)


func _young_tree(at: Node3D) -> void:
	_can_hide(at)
	ConceptKit.tube(at, 0.3, 0.22, 2.0, Vector3.ZERO, cut, Vector3.ZERO, 7)
	ConceptKit.ball(at, Vector3(2.1, 1.7, 2.0), Vector3(0, 1.4, 0), young)
	ConceptKit.ball(at, Vector3(1.4, 1.1, 1.3), Vector3(0.3, 2.5, 0.1), young_top)


func _pale_rocks(at: Node3D) -> void:
	_show_off(at.position)
	var blocks: Array[Vector3] = [
		Vector3(0, 1.0, 0), Vector3(0.95, 0.65, 0.25), Vector3(-0.8, 0.5, 0.45)
	]
	for i: int in blocks.size():
		var tall: float = blocks[i].y
		var spot: Vector3 = Vector3(blocks[i].x, 0, blocks[i].z)
		var turned: Vector3 = Vector3(0, i * 41, 0)
		var width: float = 0.5 + tall * 0.3
		ConceptKit.tube(at, width, width * 0.72, tall, spot, pale_stone, turned, 6)


func _copper_rock(at: Node3D) -> void:
	_show_off(at.position)
	ConceptKit.tube(at, 1.15, 0.7, 1.3, Vector3.ZERO, ore_rock, Vector3.ZERO, 7)
	ConceptKit.tube(at, 0.7, 0.4, 0.8, Vector3(1.1, 0, 0.3), ore_rock, Vector3.ZERO, 6)
	var lumps: Array[Vector3] = [
		Vector3(0.15, 1.05, 0.2), Vector3(-0.55, 0.55, 0.65), Vector3(0.45, 0.4, 0.85),
		Vector3(1.15, 0.6, 0.35), Vector3(-0.85, 0.7, -0.1), Vector3(0.75, 0.7, -0.2),
		Vector3(-0.1, 0.1, 1.0)
	]
	for i: int in lumps.size():
		var size: float = 0.6 - 0.05 * (i % 3)
		ConceptKit.ball(at, Vector3.ONE * size, lumps[i], rust if i in [4, 6] else copper)


## A pill in the rusher's colours, with glowing eyes.
func _enemy(at: Vector3, yaw: float, size: float) -> void:
	_show_off(at)
	_sunny.append(Vector3(at.x, at.z, 1.0))
	var made: Node3D = ConceptKit.person(self, at, yaw, "d23a46", "291f2e")
	made.scale = Vector3.ONE * size
	for x: float in [-0.14, 0.14]:
		ConceptKit.box(made, Vector3(0.15, 0.12, 0.06), Vector3(x, 1.19, 0.44), eyes)


func _giants() -> void:
	for at: Vector3 in [
		Vector3(-8.0, 2.0, -8.8), Vector3(-23, 1.8, 1.0), Vector3(-19.5, 1.7, 11.6),
		Vector3(-22, 2.2, -15), Vector3(1.4, 1.8, -13.4)
	] as Array[Vector3]:
		_giant(at, bark)
	for at: Vector3 in [
		Vector3(3.6, 1.6, 9.6), Vector3(9.4, 2.2, -12.6), Vector3(21.6, 2.0, 3.6),
		Vector3(24, 2.4, -11)
	] as Array[Vector3]:
		_giant(at, dark_bark)


## A trunk as wide as a house, on spread roots. It goes up out of the picture. The
## place is x and z, and y is the trunk's radius.
func _giant(place: Vector3, look: Material) -> void:
	var wide: float = place.y
	var made: Node3D = _site(Vector3(place.x, 0, place.z), place.x * 7, wide * 2.3)
	_can_hide(made)
	ConceptKit.tube(made, wide * 1.25, wide * 0.95, 2.2, Vector3.ZERO, look, Vector3.ZERO, 11)
	var upper: Vector3 = Vector3(0, 2.2, 0)
	var high: MeshInstance3D = ConceptKit.tube(
		made, wide * 0.95, wide * 0.75, 44.0, upper, look, Vector3.ZERO, 11
	)
	# Its long shadow would lie across the whole clearing.
	high.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i: int in 7:
		var turned: Vector3 = Vector3(0, i * 51.4, 113)
		var spot: Vector3 = Vector3(0, wide * 0.95, 0)
		ConceptKit.tube(made, wide * 0.5, 0.14, wide * 2.5, spot, look, turned, 7)
	# Shelves of moss go all the way around, so that every side has some.
	for i: int in 9:
		var angle: float = i * 2.4
		var out: Vector3 = Vector3(cos(angle), 0, sin(angle)) * wide * 0.95
		ConceptKit.ball(made, Vector3(1.5, 0.35, 1.5), out + Vector3(0, 2.0 + i * 0.75, 0), moss)


## A place of interest: a dead giant, broken off and hollow, with eyes in the dark.
func _hollow(at: Node3D) -> void:
	_can_hide(at)
	ConceptKit.tube(at, 3.0, 2.3, 3.6, Vector3.ZERO, dark_bark, Vector3.ZERO, 11)
	for i: int in 9:
		var angle: float = TAU * i / 9.0
		var spot: Vector3 = Vector3(cos(angle) * 1.95, 3.4, sin(angle) * 1.95)
		ConceptKit.tube(at, 0.75, 0.0, 1.2 + 0.7 * (i % 3), spot, dark_bark, Vector3.ZERO, 5)
	ConceptKit.disc(at, 1.8, Vector3(0, 3.6, 0), 0.02, black)
	for i: int in 8:
		var turned: Vector3 = Vector3(0, i * 45 + 22, 112)
		ConceptKit.tube(at, 0.95, 0.14, 5.0, Vector3(0, 1.8, 0), dark_bark, turned, 7)
	ConceptKit.ball(at, Vector3(2.8, 3.1, 1.1), Vector3(-0.3, 0.0, 2.45), black)
	for x: float in [-0.85, 0.25]:
		ConceptKit.ball(at, Vector3(0.45, 0.32, 0.2), Vector3(x, 1.8, 2.95), danger)
	for x: float in [-1.4, -0.8, 0.2, 0.8]:
		ConceptKit.tube(at, 0.22, 0.0, 0.8, Vector3(x, 0, 3.4), cut, Vector3.ZERO, 5)
	ConceptKit.lamp(at, Vector3(-0.3, 1.6, 4.2), "ff5a9a", 1.0, 4.4)


func _pond(at: Vector3) -> void:
	for part: Vector3 in [
		Vector3(0, 1.9, 0), Vector3(1.4, 1.6, -0.8), Vector3(-1.0, 1.5, -1.2)
	] as Array[Vector3]:
		var spot: Vector3 = at + Vector3(part.x, 0, part.z)
		ConceptKit.disc(self, part.y, spot, 0.03, water)
		_kept_clear.append(Vector3(spot.x, spot.z, part.y + 0.4))


## A giant that fell long ago.
func _fallen(at: Node3D) -> void:
	_can_hide(at)
	_kept_clear.append(Vector3(at.position.x - 3.0, at.position.z + 0.5, 2.6))
	ConceptKit.tube(at, 1.2, 1.0, 6.5, Vector3(3, 1.1, 0), dark_bark, Vector3(0, 10, 90), 11)
	ConceptKit.tube(at, 0.9, 0.9, 0.06, Vector3(-3.4, 1.1, 1.13), cut, Vector3(0, 10, 90), 11)
	for i: int in 3:
		var spot: Vector3 = Vector3(1.8 - i * 2.0, 1.95, 0.2 + i * 0.35)
		ConceptKit.ball(at, Vector3(1.7, 0.4, 1.4), spot, moss)


## Free places for plants, the same ones every time.
func _spots(area: Rect2, apart: float, seed_value: int) -> Array[Vector3]:
	random.seed = seed_value
	var found: Array[Vector3] = []
	for i: int in 900:
		var at: Vector3 = Vector3(
			random.randf_range(area.position.x, area.end.x), 0,
			random.randf_range(area.position.y, area.end.y)
		)
		var free: bool = true
		for other: Vector3 in found:
			free = free and other.distance_to(at) >= apart
		for place: Vector3 in _kept_clear:
			free = free and Vector2(place.x, place.y).distance_to(Vector2(at.x, at.z)) >= place.z
		if free:
			found.append(at)
	return found


func _plants() -> void:
	var red: Array[ShaderMaterial] = [ConceptKit.plain("b8563f"), ConceptKit.plain("f3dfb8")]
	var violet: Array[ShaderMaterial] = [ConceptKit.plain("7a4fa8"), ConceptKit.plain("c79af0")]
	for at: Vector3 in _spots(Rect2(-28, -20, 27 + WILD_FROM, 40), 2.8, 6):
		if random.randf() < 0.36:
			_mushroom(at, random.randf_range(0.7, 1.2), red)
		else:
			_fern(at, fern)
	for at: Vector3 in _spots(Rect2(WILD_FROM, -20, 26, 40), 2.4, 8):
		var kind: float = random.randf()
		if kind < 0.33:
			_mushroom(at, random.randf_range(1.0, 1.9), violet)
		elif kind < 0.5:
			_thorns(at)
		else:
			_fern(at, dark_fern)


## `looks` are for the cap and its dots.
func _mushroom(at: Vector3, size: float, looks: Array[ShaderMaterial]) -> void:
	var made: Node3D = ConceptKit.group(self, at, at.x * 60)
	_can_hide(made)
	made.scale = Vector3.ONE * size
	ConceptKit.tube(made, 0.24, 0.17, 1.1, Vector3.ZERO, cut, Vector3.ZERO, 8)
	var cap: SphereMesh = SphereMesh.new()
	cap.is_hemisphere = true
	cap.radius = 0.85
	cap.height = 0.6
	cap.radial_segments = 24
	cap.rings = 10
	ConceptKit.put(made, cap, looks[0], Vector3(0, 1, 0), Vector3.ZERO, 0.3)
	for i: int in 4:
		var out: Vector3 = Vector3(cos(i * 1.6), 0, sin(i * 1.6)) * 0.42
		ConceptKit.ball(made, Vector3(0.3, 0.16, 0.3), out + Vector3(0, 1.45, 0), looks[1])


func _fern(at: Vector3, look: Material) -> void:
	for i: int in 6:
		var turned: Vector3 = Vector3(0, i * 60 + at.x * 20, 52)
		ConceptKit.tube(self, 0.2, 0.0, 1.0, at, look, turned, 4).add_to_group(SOFT)


## Bare thorns. They grow only where it is wild.
func _thorns(at: Vector3) -> void:
	var made: Node3D = ConceptKit.group(self, at, at.z * 50)
	_can_hide(made)
	for i: int in 5:
		var turned: Vector3 = Vector3(0, i * 72, 18 + 11 * (i % 3))
		ConceptKit.tube(made, 0.2, 0.0, 1.5 + 0.5 * (i % 2), Vector3.ZERO, dark_bark, turned, 5)


func _leaves_on_the_ground() -> void:
	var looks: Array[ShaderMaterial] = [
		ConceptKit.plain("c98d52"), ConceptKit.plain("d6a45c"), ConceptKit.plain("7f5a3f")
	]
	random.seed = 3
	for i: int in 300:
		var at: Vector3 = Vector3(random.randf_range(-28, 3), 0, random.randf_range(-20, 20))
		ConceptKit.disc(self, random.randf_range(0.1, 0.2), at, 0.035, looks[i % 3])


## A roof of leaves that isn't seen but throws its shadow. It is open over the
## entrance and nearly closed over the wild.
func _shade() -> void:
	random.seed = 21
	var sun: Basis = Basis.from_euler(Vector3(deg_to_rad(-SUN_PITCH), deg_to_rad(SUN_YAW), 0))
	var up: Vector3 = sun.z * (LEAVES / sun.z.y)
	for i: int in 90:
		# Where the shadow lands.
		var at: Vector3 = Vector3(random.randf_range(-30, 30), 0, random.randf_range(-22, 22))
		var size: float = random.randf_range(2.5, 4.5) + maxf(0.0, at.x * 0.09)
		var wanted: bool = at.x > WILD_FROM or i % 2 == 0
		for place: Vector3 in _sunny:
			var gap: float = Vector2(place.x, place.y).distance_to(Vector2(at.x, at.z))
			wanted = wanted and gap > place.z + size / 2.0
		if wanted:
			var leaves: Vector3 = Vector3(size, 0.6, size * 0.8)
			var made: MeshInstance3D = ConceptKit.ball(self, leaves, at + up, null)
			made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
