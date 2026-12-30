class_name CaveKit
## Shapes for the crystal cave concept art, next to the ones in ConceptKit. Areas
## are lists of circles: x, z and radius.

const ROCK: Shader = preload("res://scenes/concepts/crystal-cave/rock.gdshader")
const GEM: Shader = preload("res://scenes/concepts/crystal-cave/gem.gdshader")
## Metres across a piece of rock that fades by itself.
const PIECE: float = 2.7
## Rock farther than this from the floor can't hide anything on it.
const CAN_HIDE_TO: float = 3.8
## Stands for the floor and the far rock, which never fade.
const SOLID: Vector2i = Vector2i(9999, 9999)


static func rock(values: Dictionary[String, Variant]) -> ShaderMaterial:
	return ConceptKit.material(ROCK, values)


static func gem(dark: String, middle: String, bright: String) -> ShaderMaterial:
	return ConceptKit.material(
		GEM, {"dark": Color(dark), "middle": Color(middle), "bright": Color(bright)}
	)


## Metres to the edge of the area. Negative inside.
static func outside(area: Array[Vector3], x: float, z: float) -> float:
	var nearest: float = INF
	for circle: Vector3 in area:
		nearest = minf(nearest, Vector2(x - circle.x, z - circle.y).length() - circle.z)
	return nearest


## A block with flat sides, ending in a point that is `tip` metres high.
static func prism(
	sides: int, bottom: float, top: float, height: float, tip: float
) -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var apex: Vector3 = Vector3(0, height + tip, 0)
	for i: int in sides:
		var a: Vector3 = Vector3.RIGHT.rotated(Vector3.DOWN, TAU * i / sides)
		var b: Vector3 = Vector3.RIGHT.rotated(Vector3.DOWN, TAU * (i + 1) / sides)
		var up: Vector3 = Vector3(0, height, 0)
		for point: Vector3 in [
			b * top + up, a * top + up, a * bottom, b * top + up, a * bottom, b * bottom,
			apex, a * top + up, b * top + up
		] as Array[Vector3]:
			tool.add_vertex(point)
	tool.generate_normals()
	return tool.commit()


## Rock from a grid of points, moved aside by up to `rough` of a cell so that every
## triangle is a facet. `shape` gets x and z, and returns the height and the metres
## from the edge of the floor, which the material reads as UV.x. The rock near the
## floor is cut into pieces, so that each can fade when it hides the player.
static func terrain(
	parent: Node3D, area: Rect2, cell: float, shape: Callable, rough: float, look: Material
) -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 7
	var wide: int = ceili(area.size.x / cell)
	var rows: int = ceili(area.size.y / cell)
	var points: PackedVector3Array = PackedVector3Array()
	var edges: PackedFloat32Array = PackedFloat32Array()
	for row: int in rows + 1:
		for column: int in wide + 1:
			var x: float = area.position.x + (column + random.randf_range(-rough, rough)) * cell
			var z: float = area.position.y + (row + random.randf_range(-rough, rough)) * cell
			var made: Vector2 = shape.call(x, z)
			points.append(Vector3(x, made.x, z))
			edges.append(made.y)
	var pieces: Dictionary[Vector2i, SurfaceTool] = {}
	for row: int in rows:
		for column: int in wide:
			var at: int = row * (wide + 1) + column
			var below: int = at + wide + 1
			_add_facet(pieces, points, edges, PackedInt32Array([at, at + 1, below + 1]))
			_add_facet(pieces, points, edges, PackedInt32Array([at, below + 1, below]))
	for piece: Vector2i in pieces:
		pieces[piece].generate_normals()
		var made: Node3D = ConceptKit.group(parent, Vector3.ZERO)
		var rock_mesh: ArrayMesh = pieces[piece].commit()
		ConceptKit.put(made, rock_mesh, look, Vector3.ZERO, Vector3.ZERO, 0.0)
		body(made, rock_mesh.create_trimesh_shape())
		if piece != SOLID:
			made.add_to_group(SeeThrough.GROUP)


## Something the player can't walk through.
static func body(parent: Node3D, shape: Shape3D, at: Vector3 = Vector3.ZERO) -> void:
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	var made: StaticBody3D = StaticBody3D.new()
	made.add_child(collision)
	parent.add_child(made)


## An upright cylinder around `at` that the player can't walk through.
static func solid(parent: Node3D, radius: float, at: Vector3 = Vector3.ZERO) -> void:
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = 3.0
	body(parent, shape, at + Vector3(0, 1.5, 0))


## Makes a mesh something the player can't walk through, in its own shape.
static func hard(mesh: MeshInstance3D) -> MeshInstance3D:
	body(mesh, mesh.mesh.create_convex_shape())
	return mesh


static func _add_facet(
	pieces: Dictionary[Vector2i, SurfaceTool], points: PackedVector3Array,
	edges: PackedFloat32Array, corners: PackedInt32Array
) -> void:
	var out: float = maxf(edges[corners[0]], maxf(edges[corners[1]], edges[corners[2]]))
	var piece: Vector2i = SOLID
	if out > 0.0 and out < CAN_HIDE_TO:
		var place: Vector3 = (points[corners[0]] / PIECE).floor()
		piece = Vector2i(int(place.x), int(place.z))
	if not pieces.has(piece):
		pieces[piece] = SurfaceTool.new()
		pieces[piece].begin(Mesh.PRIMITIVE_TRIANGLES)
		pieces[piece].set_smooth_group(-1)
	for i: int in corners:
		pieces[piece].set_uv(Vector2(edges[i], 0))
		pieces[piece].add_vertex(points[i])


## One long crystal with a point. `size` is its length.
static func shard(
	parent: Node3D, size: float, width: float, at: Vector3, turned: Vector3, look: Material
) -> MeshInstance3D:
	var mesh: ArrayMesh = prism(6, width * 0.8, width, size - width * 1.5, width * 1.5)
	return hard(ConceptKit.put(parent, mesh, look, at, turned, 0.0))


## Where the point of a shard is in the world.
static func point_of(of: MeshInstance3D) -> Vector3:
	return of.global_transform * Vector3(0, of.mesh.get_aabb().end.y, 0)


## Crystals that spread out from one spot, the longest in the middle.
static func cluster(
	parent: Node3D, size: float, at: Vector3, look: Material, count: int = 6, spread: float = 38.0
) -> Node3D:
	var made: Node3D = ConceptKit.group(parent, at, fposmod(at.x * 53.0 + at.z * 31.0, 60.0))
	shard(made, size, size * 0.16, Vector3.ZERO, Vector3(4, 0, -5), look)
	for i: int in count:
		var angle: float = TAU * i / count
		var length: float = size * (0.45 + 0.13 * (i * 2 % 3))
		var lean: float = spread * (0.75 + 0.15 * (i % 3))
		shard(
			made, length, length * 0.17, Vector3(cos(angle), 0, sin(angle)) * size * 0.14,
			Vector3(sin(angle) * lean, 0, -cos(angle) * lean), look
		)
	return made


## Iron that can be gathered: a dark boulder with bright metal and rust on it.
static func iron(parent: Node3D, at: Vector3, yaw: float) -> void:
	var made: Node3D = ConceptKit.group(parent, at, yaw)
	var stone: ShaderMaterial = ConceptKit.plain("3a3d4a")
	var metal: ShaderMaterial = ConceptKit.plain("f0f4ff")
	var rust: ShaderMaterial = ConceptKit.plain("c8562e")
	var big: ArrayMesh = prism(7, 1.05, 0.75, 0.75, 0.25)
	var small: ArrayMesh = prism(6, 0.6, 0.4, 0.5, 0.2)
	hard(ConceptKit.put(made, big, stone, Vector3.ZERO, Vector3.ZERO, 0.0))
	hard(ConceptKit.put(made, small, stone, Vector3(1.0, 0, 0.35), Vector3.ZERO, 0.0))
	var spots: Array[Vector3] = [
		Vector3(-0.45, 0.6, 0.6), Vector3(0.2, 0.35, 0.85), Vector3(0.1, 0.8, 0.15),
		Vector3(-0.75, 0.3, 0.35), Vector3(1.05, 0.45, 0.6), Vector3(0.5, 0.7, 0.35)
	]
	for i: int in spots.size():
		var turned: Vector3 = Vector3(20 + i * 31, i * 47, i * 23)
		ConceptKit.box(made, Vector3.ONE * (0.34 - 0.03 * (i % 3)), spots[i], metal, turned)
		ConceptKit.box(
			made, Vector3(0.3, 0.2, 0.3), spots[i] + Vector3(0.2, -0.16, -0.04), rust, turned
		)


## Crystal that can be gathered: a small bunch in a colour of its own, standing
## alone on a ring of dark stone.
static func crystal(parent: Node3D, at: Vector3, look: Material, light: String) -> void:
	var stone: ShaderMaterial = ConceptKit.plain("3a3d4a")
	for i: int in 7:
		var angle: float = TAU * i / 7.0
		var spot: Vector3 = at + Vector3(cos(angle), 0, sin(angle)) * 0.72
		ConceptKit.put(
			parent, prism(5, 0.3, 0.2, 0.18 + 0.08 * (i % 3), 0.06), stone, spot,
			Vector3(0, i * 40, 0), 0.0
		)
	cluster(parent, 1.35, at, look, 5, 34.0)
	solid(parent, 0.95, at)
	ConceptKit.lamp(parent, at + Vector3(0, 1.5, 0.3), light, 0.8, 3.0)


## The way home: the hub's ring of rough stones, in the stone of this world.
static func portal(parent: Node3D, at: Vector3, yaw: float, stone: Material) -> void:
	var made: Node3D = ConceptKit.group(parent, at, yaw)
	ConceptKit.tube(made, 2.8, 2.6, 0.24, Vector3.ZERO, stone, Vector3.ZERO, 10)
	# A slope at the edge of the base, so that the player can step up on it.
	body(made, prism(10, 3.2, 2.6, 0.24, 0.0).create_convex_shape())
	var middle: Vector3 = Vector3(0, 2.15, 0)
	for i: int in 13:
		var angle: float = TAU * i / 13.0
		var spot: Vector3 = middle + Vector3(sin(angle), -cos(angle), 0) * 1.85
		var size: Vector3 = Vector3(0.86, 0.62 + 0.14 * (i % 3), 0.7 + 0.1 * (i % 2))
		var turned: Vector3 = Vector3(0, 0, rad_to_deg(angle) + 180)
		hard(ConceptKit.box(made, size, spot, stone, turned))
	var swirl: ShaderMaterial = ConceptKit.portal("1c5fa8", "35b6d8", "d8fff4")
	ConceptKit.tube(made, 1.9, 1.9, 0.1, middle, swirl, Vector3(90, 0, 0), 28)
	ConceptKit.lamp(made, Vector3(0, 2, 1.8), "5fd8ff", 1.0, 5.5)


## An enemy as in the forest: a red pill with yellow eyes, turned towards `yaw`.
static func enemy(parent: Node3D, at: Vector3, yaw: float, size: float = 1.0) -> Node3D:
	var made: Node3D = ConceptKit.person(parent, at, yaw, "d23a46", "291f2e")
	made.scale = Vector3.ONE * size
	var eyes: ShaderMaterial = ConceptKit.glow("ffd24a")
	for x: float in [-0.14, 0.14] as Array[float]:
		ConceptKit.box(made, Vector3(0.15, 0.12, 0.06), Vector3(x, 1.19, 0.44), eyes)
	solid(parent, 0.4 * size, at)
	return made


## The boss: an enemy more than twice as tall, with crystals growing on its back.
static func boss(parent: Node3D, at: Vector3, yaw: float, look: Material) -> void:
	var made: Node3D = enemy(parent, at, yaw, 2.7)
	for i: int in 5:
		var side: float = (i - 2) * 0.16
		shard(
			made, 0.95 - absf(side) * 1.2, 0.13, Vector3(side, 1.0 - absf(side) * 0.6, -0.22),
			Vector3(-38, 0, -side * 170.0), look
		)