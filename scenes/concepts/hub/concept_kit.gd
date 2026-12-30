class_name ConceptKit
## Simple shapes for static concept art. `at` is always the middle of a shape's
## underside, and angles are in degrees. Turned shapes pivot around that point.

const TOON: Shader = preload("res://scenes/pixel_look/toon.gdshader")
const CELLS: Shader = preload("res://scenes/concepts/hub/cells.gdshader")
const GLOW: Shader = preload("res://scenes/concepts/hub/glow.gdshader")
const GROUND: Shader = preload("res://scenes/concepts/hub/ground.gdshader")
const PORTAL: Shader = preload("res://scenes/concepts/hub/portal.gdshader")


static func material(shader: Shader, values: Dictionary[String, Variant]) -> ShaderMaterial:
	var made: ShaderMaterial = ShaderMaterial.new()
	made.shader = shader
	for key: String in values:
		made.set_shader_parameter(key, values[key])
	return made


static func plain(hex: String) -> ShaderMaterial:
	return material(TOON, {"color": Color(hex)})


static func glow(hex: String) -> ShaderMaterial:
	return material(GLOW, {"color": Color(hex)})


static func cells(hex: String, other: String, cell: Vector2, share: float = 0.35) -> ShaderMaterial:
	return material(
		CELLS, {"color": Color(hex), "other": Color(other), "cell": cell, "share": share}
	)


static func ground(hex: String, other: String, patch: Vector2, threshold: float) -> ShaderMaterial:
	return material(GROUND, {
		"color": Color(hex), "other": Color(other), "patch_size": patch, "threshold": threshold
	})


static func portal(deep: String, middle: String, bright: String) -> ShaderMaterial:
	return material(
		PORTAL, {"deep": Color(deep), "middle": Color(middle), "bright": Color(bright)}
	)


static func group(parent: Node3D, at: Vector3, yaw: float = 0.0) -> Node3D:
	var made: Node3D = Node3D.new()
	made.position = at
	made.rotation_degrees.y = yaw
	parent.add_child(made)
	return made


static func put(
	parent: Node3D, mesh: Mesh, look: Material, at: Vector3, turned: Vector3, lift: float
) -> MeshInstance3D:
	var made: MeshInstance3D = MeshInstance3D.new()
	made.mesh = mesh
	made.material_override = look
	made.rotation_degrees = turned
	made.position = at + made.basis * Vector3(0, lift, 0)
	parent.add_child(made)
	return made


static func box(
	parent: Node3D, size: Vector3, at: Vector3, look: Material, turned: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	return put(parent, mesh, look, at, turned, size.y / 2.0)


## A cylinder, or a cone when `top` is 0. Few `sides` make it angular.
static func tube(
	parent: Node3D, bottom: float, top: float, height: float, at: Vector3, look: Material,
	turned: Vector3 = Vector3.ZERO, sides: int = 20
) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return put(parent, mesh, look, at, turned, height / 2.0)


## A ball or egg, `size` across. It rests on `at`.
static func ball(parent: Node3D, size: Vector3, at: Vector3, look: Material) -> MeshInstance3D:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 8
	var made: MeshInstance3D = put(parent, mesh, look, at, Vector3.ZERO, size.y / 2.0)
	made.scale = size
	return made


## A gable: a triangle across X, as deep as `size.z`.
static func wedge(
	parent: Node3D, size: Vector3, at: Vector3, look: Material, turned: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh: PrismMesh = PrismMesh.new()
	mesh.size = size
	return put(parent, mesh, look, at, turned, size.y / 2.0)


## A ring around its own Y axis. `at` is its middle.
static func ring(
	parent: Node3D, radius: float, thickness: float, at: Vector3, look: Material,
	turned: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh: TorusMesh = TorusMesh.new()
	mesh.inner_radius = radius - thickness / 2.0
	mesh.outer_radius = radius + thickness / 2.0
	mesh.rings = 32
	mesh.ring_segments = 8
	return put(parent, mesh, look, at, turned, 0.0)


## A light that reaches `reach` metres and falls off in clear rings.
static func lamp(
	parent: Node3D, at: Vector3, hex: String, energy: float, reach: float
) -> void:
	var made: OmniLight3D = OmniLight3D.new()
	made.position = at
	made.light_color = Color(hex)
	made.light_energy = energy
	made.omni_range = reach
	made.omni_attenuation = 0.35
	parent.add_child(made)


## Light from above and light in the shade, for a whole scene. Angles in degrees.
static func daylight(
	parent: Node3D, pitch: float, yaw: float, sun: String, energy: float, ambient: String,
	ambient_energy: float, sky: String
) -> void:
	var made: DirectionalLight3D = DirectionalLight3D.new()
	made.rotation_degrees = Vector3(-pitch, yaw, 0)
	made.light_color = Color(sun)
	made.light_energy = energy
	made.shadow_enabled = true
	made.directional_shadow_max_distance = 80.0
	parent.add_child(made)
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(sky)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(ambient)
	environment.ambient_light_energy = ambient_energy
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	parent.add_child(world)


## Two roof slopes with their ridge along X, on walls of the given size.
static func roof(
	parent: Node3D, width: float, depth: float, height: float, at: Vector3, look: Material,
	gable: Material, overhang: float = 0.4
) -> void:
	wedge(parent, Vector3(depth, height, width), at, gable, Vector3(0, 90, 0))
	var angle: float = atan2(height, depth / 2.0)
	var length: float = Vector2(height, depth / 2.0).length() + overhang
	for front: float in [1.0, -1.0]:
		var middle: Vector3 = Vector3(0, -sin(angle), cos(angle) * front) * length / 2.0
		box(
			parent, Vector3(width + overhang * 2.0, 0.16, length),
			at + Vector3(0, height, 0) + middle, look, Vector3(rad_to_deg(angle) * front, 0, 0)
		)
	# A cap hides the gap where the slopes meet.
	var cap: Vector3 = Vector3(width + overhang * 2.0 + 0.1, 0.24, 0.42)
	box(parent, cap, at + Vector3(0, height + 0.04, 0), look)


## A resident, drawn as a pill with a visor. Faces +Z, towards the camera.
static func person(parent: Node3D, at: Vector3, yaw: float, hex: String, visor: String) -> Node3D:
	var made: Node3D = group(parent, at, yaw)
	var mesh: CapsuleMesh = CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.6
	put(made, mesh, plain(hex), Vector3.ZERO, Vector3.ZERO, 0.8)
	box(made, Vector3(0.52, 0.2, 0.3), Vector3(0, 1.15, 0.28), plain(visor))
	return made


static func anvil(parent: Node3D, at: Vector3, yaw: float, metal: Material, wood: Material) -> void:
	var made: Node3D = group(parent, at, yaw)
	tube(made, 0.38, 0.34, 0.5, Vector3.ZERO, wood)
	box(made, Vector3(0.36, 0.25, 0.3), Vector3(0, 0.5, 0), metal)
	box(made, Vector3(0.85, 0.24, 0.42), Vector3(0, 0.75, 0), metal)
	tube(made, 0.18, 0.0, 0.5, Vector3(0.42, 0.87, 0), metal, Vector3(0, 0, -90))


static func barrel(parent: Node3D, at: Vector3, wood: Material, band: Material) -> void:
	tube(parent, 0.36, 0.42, 0.5, at, wood)
	tube(parent, 0.42, 0.36, 0.5, at + Vector3(0, 0.5, 0), wood)
	tube(parent, 0.44, 0.44, 0.1, at + Vector3(0, 0.45, 0), band)


static func crate(
	parent: Node3D, size: float, at: Vector3, yaw: float, wood: Material, trim: Material
) -> void:
	var made: Node3D = group(parent, at, yaw)
	box(made, Vector3.ONE * size, Vector3.ZERO, wood)
	for side: float in [-1.0, 1.0]:
		var x: float = side * (size / 2.0 - 0.06)
		box(made, Vector3(0.12, size + 0.06, size + 0.06), Vector3(x, 0, 0), trim)


static func chest(parent: Node3D, at: Vector3, yaw: float, wood: Material, metal: Material) -> void:
	var made: Node3D = group(parent, at, yaw)
	box(made, Vector3(1.3, 0.55, 0.8), Vector3.ZERO, wood)
	tube(made, 0.4, 0.4, 1.3, Vector3(0.65, 0.55, 0), wood, Vector3(0, 0, 90))
	for x: float in [-0.45, 0.45]:
		tube(made, 0.44, 0.44, 0.14, Vector3(x + 0.07, 0.55, 0), metal, Vector3(0, 0, 90))
		box(made, Vector3(0.14, 0.55, 0.88), Vector3(x, 0, 0), metal)
	box(made, Vector3(0.24, 0.3, 0.12), Vector3(0, 0.4, 0.42), metal)


## Bars of metal in a pile.
static func ingots(parent: Node3D, at: Vector3, metal: Material) -> void:
	for layer: int in 3:
		for i: int in 3 - layer:
			var x: float = (i - (2 - layer) / 2.0) * 0.3
			box(parent, Vector3(0.22, 0.18, 0.7), at + Vector3(x, layer * 0.18, 0), metal)


## A heap of stones, some of them ore.
static func rocks(parent: Node3D, at: Vector3, stone: Material, ore: Material) -> void:
	var spots: Array[Vector3] = [
		Vector3(0, 0, 0), Vector3(0.55, 0, 0.2), Vector3(-0.5, 0, 0.25), Vector3(0.1, 0, 0.6),
		Vector3(0.1, 0.4, 0.2)
	]
	for i: int in spots.size():
		var look: Material = ore if i % 2 == 1 else stone
		tube(parent, 0.4 - i * 0.02, 0.22, 0.5, at + spots[i], look, Vector3(0, i * 37, 0), 5)


## `at` is the grip, and the blade points up before it is turned.
static func sword(
	parent: Node3D, at: Vector3, turned: Vector3, metal: Material, grip: Material
) -> void:
	var made: Node3D = group(parent, at)
	made.rotation_degrees = turned
	box(made, Vector3(0.14, 1.0, 0.06), Vector3(0, 0.35, 0), metal)
	box(made, Vector3(0.45, 0.1, 0.12), Vector3(0, 0.28, 0), grip)
	box(made, Vector3(0.1, 0.3, 0.1), Vector3.ZERO, grip)


## An open book, read from the front.
static func book(parent: Node3D, at: Vector3, cover: Material, page: Material) -> void:
	for side: float in [-1.0, 1.0]:
		var tilt: Vector3 = Vector3(0, 0, side * 14)
		box(parent, Vector3(0.5, 0.06, 0.66), at + Vector3(side * 0.24, 0.05, 0), cover, tilt)
		box(parent, Vector3(0.42, 0.08, 0.56), at + Vector3(side * 0.23, 0.1, 0), page, tilt)


## A crystal with a point at both ends. `at` is the lower one.
static func crystal(parent: Node3D, size: float, at: Vector3, look: Material) -> void:
	tube(parent, 0.0, size * 0.28, size * 0.4, at, look, Vector3.ZERO, 6)
	var upper: Vector3 = at + Vector3(0, size * 0.4, 0)
	tube(parent, size * 0.28, 0.0, size * 0.6, upper, look, Vector3.ZERO, 6)


static func smoke(parent: Node3D, at: Vector3, look: Material) -> void:
	for i: int in 4:
		var size: float = 0.45 + i * 0.22
		var puff: Vector3 = at + Vector3(0.1 + i * i * 0.13, i * 0.6, -i * 0.1)
		var made: MeshInstance3D = ball(parent, Vector3.ONE * size, puff, look)
		made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func fence(parent: Node3D, from: Vector3, to: Vector3, wood: Material) -> void:
	var length: float = from.distance_to(to)
	var count: int = maxi(1, roundi(length / 1.5))
	var made: Node3D = group(parent, from, rad_to_deg(atan2(from.z - to.z, to.x - from.x)))
	for i: int in count + 1:
		box(made, Vector3(0.18, 1.0, 0.18), Vector3(length * i / count, 0, 0), wood)
	for y: float in [0.35, 0.7]:
		box(made, Vector3(length, 0.13, 0.08), Vector3(length / 2.0, y, 0), wood)


## A flat patch on the ground, thin enough not to get an outline.
static func disc(
	parent: Node3D, radius: float, at: Vector3, height: float, look: Material
) -> void:
	tube(parent, radius, radius, 0.001, at + Vector3(0, height, 0), look, Vector3.ZERO, 16)
