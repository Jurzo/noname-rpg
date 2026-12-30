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
## The part of a thing that can stop the player: metres above the ground.
const LOW: float = -0.1
const HIGH: float = 1.9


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
static func body(parent: Node3D, shape: Shape3D, at: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	var made: StaticBody3D = StaticBody3D.new()
	made.add_child(collision)
	parent.add_child(made)
	return made


## An upright cylinder around `at` that the player can't walk through.
static func solid(parent: Node3D, radius: float, at: Vector3 = Vector3.ZERO) -> void:
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = 3.0
	body(parent, shape, at + Vector3(0, 1.5, 0))


## Makes a mesh something the player can't walk through: an upright box or cylinder
## around the part at the player's height. In a shape with more corners, Godot's
## physics now and then holds the player for good.
static func hard(mesh: MeshInstance3D) -> MeshInstance3D:
	var outline: PackedVector2Array = _outline(mesh)
	if outline.size() < 4:
		return mesh
	var turned: float = 0.0
	var box: Rect2 = Rect2(0, 0, INF, INF)
	for i: int in outline.size() - 1:
		var side: float = outline[i].angle_to_point(outline[i + 1])
		var around: Rect2 = Rect2(outline[0].rotated(-side), Vector2.ZERO)
		for point: Vector2 in outline:
			around = around.expand(point.rotated(-side))
		if around.get_area() < box.get_area():
			box = around
			turned = side
	var shape: Shape3D
	if maxf(box.size.x, box.size.y) < minf(box.size.x, box.size.y) * 1.3:
		var cylinder: CylinderShape3D = CylinderShape3D.new()
		cylinder.radius = (box.size.x + box.size.y) / 4.0
		cylinder.height = 4.0
		shape = cylinder
	else:
		var block: BoxShape3D = BoxShape3D.new()
		block.size = Vector3(box.size.x, 4.0, box.size.y)
		shape = block
	var middle: Vector2 = box.get_center().rotated(turned)
	body(mesh, shape).global_transform = Transform3D(
		Basis(Vector3.DOWN, turned), Vector3(middle.x, 1.5, middle.y)
	)
	return mesh


## The part of a mesh at the player's height, seen from above. Empty if there is none.
static func _outline(mesh: MeshInstance3D) -> PackedVector2Array:
	var faces: PackedVector3Array = mesh.global_transform * mesh.mesh.get_faces()
	var seen: PackedVector2Array = PackedVector2Array()
	for i: int in faces.size():
		var a: Vector3 = faces[i]
		var b: Vector3 = faces[i + 1 if i % 3 < 2 else i - 2]
		if a.y >= LOW and a.y <= HIGH:
			seen.append(Vector2(a.x, a.z))
		for height: float in [LOW, HIGH] as Array[float]:
			if (a.y < height) != (b.y < height):
				var cut: Vector3 = a.lerp(b, (height - a.y) / (b.y - a.y))
				seen.append(Vector2(cut.x, cut.z))
	return Geometry2D.convex_hull(seen)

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


## Iron that can be gathered: lumps of rust-brown ore that grow out of a wall, with
## ochre patches and dull grey metal. `place` is on the wall, with Y out of it.
static func iron(parent: Node3D, place: Transform3D) -> void:
	var made: Node3D = _on_wall(parent, place)
	var ore: ShaderMaterial = ConceptKit.plain("c4663a")
	var ochre: ShaderMaterial = ConceptKit.plain("f0b060")
	var metal: ShaderMaterial = ConceptKit.plain("a09eae")
	# x and z along the wall, then the radius and how far it stands out.
	for lump: Vector4 in [
		Vector4(0, 0, 0.72, 0.5), Vector4(0.78, 0.2, 0.5, 0.36), Vector4(-0.72, 0.22, 0.46, 0.3),
		Vector4(0.3, -0.62, 0.42, 0.3), Vector4(-0.42, -0.5, 0.34, 0.22)
	] as Array[Vector4]:
		var mesh: ArrayMesh = prism(7, lump.z, lump.z * 0.7, lump.w, 0.12)
		var at: Vector3 = Vector3(lump.x, 0, lump.y)
		hard(ConceptKit.put(made, mesh, ore, at, Vector3(0, lump.x * 90, 0), 0.0))
	var spots: Array[Vector3] = [
		Vector3(-0.2, 0.52, 0.22), Vector3(0.28, 0.54, -0.12), Vector3(0.8, 0.4, 0.3),
		Vector3(-0.74, 0.34, 0.12), Vector3(0.34, 0.34, -0.66), Vector3(-0.1, 0.48, -0.32)
	]
	for i: int in spots.size():
		var size: Vector3 = Vector3(0.36, 0.14, 0.24) * (1.0 - 0.1 * (i % 3))
		var look: ShaderMaterial = ochre if i % 2 == 0 else metal
		ConceptKit.box(made, size, spots[i], look, Vector3(i * 11 - 25, i * 47, i * 9 - 20))


## Crystal that can be gathered: a small bunch in a colour of its own, that grows out
## of dark stones on a wall. `place` is on the wall, with Y out of it.
static func crystal(parent: Node3D, place: Transform3D, look: Material, light: String) -> void:
	var made: Node3D = _on_wall(parent, place)
	var stone: ShaderMaterial = ConceptKit.plain("3a3d4a")
	for i: int in 7:
		var angle: float = TAU * i / 7.0
		var mesh: ArrayMesh = prism(5, 0.28, 0.2, 0.18 + 0.06 * (i % 3), 0.06)
		var spot: Vector3 = Vector3(cos(angle), 0, sin(angle)) * 0.6
		ConceptKit.put(made, mesh, stone, spot, Vector3(0, i * 40, 0), 0.0)
	cluster(made, 1.55, Vector3.ZERO, look, 5, 40.0)
	ConceptKit.lamp(made, Vector3(0, 1.4, 0), light, 0.8, 3.0)


static func _on_wall(parent: Node3D, place: Transform3D) -> Node3D:
	var made: Node3D = ConceptKit.group(parent, Vector3.ZERO)
	made.transform = place
	made.add_to_group(SeeThrough.GROUP)
	return made

## The way home: the hub's ring of rough stones, in the stone of this world.
static func portal(parent: Node3D, at: Vector3, yaw: float, stone: Material) -> void:
	var made: Node3D = ConceptKit.group(parent, at, yaw)
	made.add_to_group(SeeThrough.GROUP)
	ConceptKit.tube(made, 2.8, 2.6, 0.24, Vector3.ZERO, stone, Vector3.ZERO, 10)
	# A slope at the edge of the base, so that the player can step up on it.
	body(made, prism(10, 3.2, 2.6, 0.24, 0.0).create_convex_shape())
	var ring: BoxShape3D = BoxShape3D.new()
	ring.size = Vector3(4.4, 4.3, 0.9)
	var middle: Vector3 = Vector3(0, 2.15, 0)
	body(made, ring, middle)
	for i: int in 13:
		var angle: float = TAU * i / 13.0
		var spot: Vector3 = middle + Vector3(sin(angle), -cos(angle), 0) * 1.85
		var size: Vector3 = Vector3(0.86, 0.62 + 0.14 * (i % 3), 0.7 + 0.1 * (i % 2))
		ConceptKit.box(made, size, spot, stone, Vector3(0, 0, rad_to_deg(angle) + 180))
	var swirl: ShaderMaterial = ConceptKit.portal("1c5fa8", "35b6d8", "d8fff4")
	ConceptKit.tube(made, 1.9, 1.9, 0.1, middle, swirl, Vector3(90, 0, 0), 28)
	ConceptKit.lamp(made, Vector3(0, 2, 1.8), "5fd8ff", 1.0, 5.5)


## An enemy as in the forest: a red pill with yellow eyes, turned towards `yaw`.
static func enemy(parent: Node3D, at: Vector3, yaw: float, size: float = 1.0) -> Node3D:
	var made: Node3D = ConceptKit.person(parent, at, yaw, "d23a46", "291f2e")
	made.scale = Vector3.ONE * size
	made.add_to_group(SeeThrough.GROUP)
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