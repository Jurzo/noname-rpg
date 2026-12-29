class_name HubArt
extends Node3D
## Concept art of the player hub (M-0006): a timber homestead in a meadow, late in
## the afternoon. A still scene, built from simple shapes. The approved colours,
## shapes and light are in `docs/features/hub/design.md`.

## The same place before anything is built: a hut, a fire and the portal.
@export var early: bool = false

var wood: ShaderMaterial = ConceptKit.plain("7a4a2b")
var dark_wood: ShaderMaterial = ConceptKit.plain("50301f")
var planks: ShaderMaterial = ConceptKit.cells("9a6238", "87532f", Vector2(1.4, 0.24))
var plaster: ShaderMaterial = ConceptKit.plain("ecd6a8")
var red_roof: ShaderMaterial = ConceptKit.cells("c4512f", "a94025", Vector2(0.45, 0.34))
var green_roof: ShaderMaterial = ConceptKit.cells("6f8f3a", "5d7b30", Vector2(0.45, 0.34))
var straw: ShaderMaterial = ConceptKit.cells("e0b04c", "cb993c", Vector2(0.2, 0.5))
var stone: ShaderMaterial = ConceptKit.cells("a59a8a", "8f8475", Vector2(0.5, 0.3))
var brick: ShaderMaterial = ConceptKit.cells("b06242", "95503a", Vector2(0.42, 0.22))
var earth: ShaderMaterial = ConceptKit.ground("cfa66a", "bd935a", Vector2(1.2, 1.2), 0.55)
var iron: ShaderMaterial = ConceptKit.plain("4a4b57")
var steel: ShaderMaterial = ConceptKit.plain("c3ccd6")
var copper: ShaderMaterial = ConceptKit.plain("e58a45")
var teal: ShaderMaterial = ConceptKit.plain("3f7f8c")
var violet_cloth: ShaderMaterial = ConceptKit.plain("6a3f8f")
var paper: ShaderMaterial = ConceptKit.plain("fff3d0")
var water: ShaderMaterial = ConceptKit.plain("5fb0d8")
var white: ShaderMaterial = ConceptKit.plain("efe4d6")
var moss: ShaderMaterial = ConceptKit.plain("6f9a3e")
var fire: ShaderMaterial = ConceptKit.glow("ffb13d")
var hot: ShaderMaterial = ConceptKit.glow("fff0a0")
var lit: ShaderMaterial = ConceptKit.glow("ffd977")
var rune: ShaderMaterial = ConceptKit.glow("7fe8ee")
var violet: ShaderMaterial = ConceptKit.glow("c98bff")

## Ground that stays free of grass and flowers: x, z and radius.
var _kept_clear: Array[Vector3] = []


func build() -> void:
	_light()
	var grass: ShaderMaterial = ConceptKit.ground("6fa03c", "82b246", Vector2(2.4, 2.4), 0.52)
	ConceptKit.box(self, Vector3(120, 1, 120), Vector3(0, -1, 0), grass)
	_campfire(Vector3(-0.5, 0, 0.1))
	if early:
		_early()
	else:
		_upgraded()
	_trees()
	_small_plants()


func _early() -> void:
	_path(Vector3(1.5, 0, -5.4), Vector3(-0.5, 0, -0.6), 0.6)
	_path(Vector3(-0.5, 0, -0.6), Vector3(-5.6, 0, -3.6), 0.6)
	_patch(Vector3(-0.5, 0, 0.1), 1.5)
	_portal(_site(Vector3(1.5, 0, -7.6), 0, 3.2))
	_hut(_site(Vector3(-6.6, 0, -6.2), 18, 3.0))
	for spot: Vector3 in [Vector3(-10.6, 0, -1.2), Vector3(4.6, 0, 2.8)] as Array[Vector3]:
		_boulders(spot)
	for spot: Vector3 in [
		Vector3(-3.2, 0, 3.4), Vector3(-7.6, 0, 1.4), Vector3(7.4, 0, -2.2)
	] as Array[Vector3]:
		_stump(spot)


func _upgraded() -> void:
	var middle: Vector3 = Vector3(0.6, 0, -0.8)
	var doors: Array[Vector3] = [
		Vector3(1.5, 0, -6), Vector3(-5.6, 0, -3.4), Vector3(8.4, 0, -2.6), Vector3(-3.9, 0, 3.7),
		Vector3(-9.6, 0, 2.2), Vector3(3.7, 0, 3.8), Vector3(8.0, 0, 3.4), Vector3(0.6, 0, 14)
	]
	_patch(middle, 2.6)
	for i: int in doors.size():
		_path(middle, doors[i], 0.95)
	for i: int in [0, 3, 4, 5, 6] as Array[int]:
		_patch(doors[i], 2.4)
	_portal(_site(Vector3(1.5, 0, -7.6), 0, 3.3))
	_home(_site(Vector3(-7, 0, -7), 18, 4.2))
	_neighbour(_site(Vector3(10, 0, -6.6), -22, 3.4))
	_smelter(_site(Vector3(-9.6, 0, 0.1), 8, 2.6))
	_forge(_site(Vector3(-4.0, 0, 2.6), 10, 3.4))
	_enchanting(_site(Vector3(3.7, 0, 3.5), 0, 2.4))
	_storage(_site(Vector3(8.3, 0, 2.2), -14, 3.4))
	_garden()
	for spot: Vector3 in [
		Vector3(-1.6, 0, -4.6), Vector3(5.2, 0, -3.6), Vector3(-1.0, 0, 7.2)
	] as Array[Vector3]:
		_lantern(spot)


func _light() -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-44, -36, 0)
	sun.light_color = Color("ffd9a0")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	add_child(sun)
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("5f8f3c")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("9fb4e0")
	environment.ambient_light_energy = 0.42
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	add_child(world)


## Where something stands. Plants keep away from it.
func _site(at: Vector3, yaw: float, radius: float) -> Node3D:
	_kept_clear.append(Vector3(at.x, at.z, radius))
	return ConceptKit.group(self, at, yaw)


## Trodden ground.
func _patch(at: Vector3, radius: float) -> void:
	ConceptKit.disc(self, radius, at, 0.02, earth)
	_kept_clear.append(Vector3(at.x, at.z, radius))


## A trodden path: overlapping patches of slightly different size.
func _path(from: Vector3, to: Vector3, radius: float) -> void:
	var count: int = ceili(from.distance_to(to) / 0.6)
	for i: int in count + 1:
		_patch(from.lerp(to, float(i) / count), radius * (1.0 + 0.16 * sin(i * 2.3)))


func _portal(at: Node3D) -> void:
	# Early on the ring stands straight on the ground, without a stair.
	var height: float = 0.0 if early else 0.45
	if early:
		ConceptKit.tube(at, 2.5, 2.4, 0.08, Vector3.ZERO, stone, Vector3.ZERO, 9)
	else:
		ConceptKit.tube(at, 3.0, 2.9, 0.25, Vector3.ZERO, stone, Vector3.ZERO, 12)
		ConceptKit.tube(at, 2.2, 2.1, 0.25, Vector3(0, 0.25, 0), stone, Vector3.ZERO, 12)
		for x: float in [-2.5, 2.5]:
			ConceptKit.tube(at, 0.42, 0.3, 1.5, Vector3(x, 0.2, 0.7), stone, Vector3.ZERO, 6)
			ConceptKit.crystal(at, 0.8, Vector3(x, 1.75, 0.7), rune)
	var middle: Vector3 = Vector3(0, 2.0 + height, 0)
	for i: int in 13:
		var angle: float = i * 360.0 / 13.0
		var out: Vector3 = Vector3(sin(deg_to_rad(angle)), -cos(deg_to_rad(angle)), 0)
		var size: Vector3 = Vector3(0.86, 0.62 + 0.14 * (i % 3), 0.7 + 0.1 * (i % 2))
		var turned: Vector3 = Vector3(0, 0, angle + 180)
		ConceptKit.box(at, size, middle + out * 1.85, stone, turned)
		if not early and i % 2 == 1:
			var mark: Vector3 = middle + out * 2.02 + Vector3(0, 0, size.z / 2.0)
			ConceptKit.box(at, Vector3(0.14, 0.34, 0.06), mark, rune, turned)
		elif i in [4, 5, 9]:
			var top: Vector3 = middle + out * (1.85 + size.y - 0.12)
			ConceptKit.ball(at, Vector3(0.8, 0.35, 0.8), top, moss)
	var swirl: ShaderMaterial = ConceptKit.portal("1c5fa8", "35b6d8", "d8fff4")
	ConceptKit.tube(at, 1.9, 1.9, 0.1, middle, swirl, Vector3(90, 0, 0), 28)
	ConceptKit.lamp(at, Vector3(0, 2, 1.6), "5fd8ff", 0.8, 4.5)


## A timber frame with filled walls. The ridge of the roof runs along X.
func _house(at: Node3D, size: Vector3, height: float, roof: Material, walls: Material) -> void:
	ConceptKit.box(at, Vector3(size.x + 0.2, 0.5, size.z + 0.2), Vector3.ZERO, stone)
	ConceptKit.box(at, size, Vector3.ZERO, walls)
	ConceptKit.roof(at, size.x, size.z, height, Vector3(0, size.y, 0), roof, walls, 0.5)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var corner: Vector3 = Vector3(x * size.x, 0, z * size.z) / 2.0
			ConceptKit.box(at, Vector3(0.28, size.y, 0.28), corner, wood)
	for side: float in [-1.0, 1.0]:
		var front: Vector3 = Vector3(0, size.y - 0.25, side * size.z / 2.0)
		ConceptKit.box(at, Vector3(size.x, 0.25, 0.24), front, wood)
		var end: Vector3 = Vector3(side * size.x / 2.0, size.y - 0.1, 0)
		ConceptKit.box(at, Vector3(0.24, 0.25, size.z), end, wood)
		ConceptKit.box(at, Vector3(0.24, height, 0.24), end, wood)


func _window(at: Node3D, spot: Vector3, shutters: Material, yaw: float = 0.0) -> void:
	var made: Node3D = ConceptKit.group(at, spot, yaw)
	ConceptKit.box(made, Vector3(1.0, 1.0, 0.12), Vector3.ZERO, wood)
	ConceptKit.box(made, Vector3(0.74, 0.74, 0.2), Vector3(0, 0.13, 0), lit)
	ConceptKit.box(made, Vector3(0.1, 0.74, 0.26), Vector3(0, 0.13, 0), wood)
	for side: float in [-1.0, 1.0]:
		ConceptKit.box(made, Vector3(0.34, 0.96, 0.2), Vector3(side * 0.68, 0.02, 0), shutters)


func _door(at: Node3D, spot: Vector3, look: Material) -> void:
	ConceptKit.box(at, Vector3(1.4, 2.1, 0.2), spot, wood)
	ConceptKit.box(at, Vector3(1.05, 1.9, 0.3), spot, look)
	ConceptKit.box(at, Vector3(0.12, 0.12, 0.4), spot + Vector3(0.34, 0.95, 0), copper)
	ConceptKit.box(at, Vector3(1.6, 0.2, 0.8), spot + Vector3(0, 0, 0.4), stone)


func _hut(at: Node3D) -> void:
	_house(at, Vector3(3.6, 2.0, 3.0), 1.7, straw, planks)
	_door(at, Vector3(-0.6, 0, 1.5), dark_wood)
	ConceptKit.box(at, Vector3(0.7, 0.7, 0.2), Vector3(1.0, 0.8, 1.5), lit)
	ConceptKit.chest(at, Vector3(2.7, 0, 1.5), -8, wood, iron)
	_chopping_block(at, Vector3(-2.9, 0, 1.6))


func _home(at: Node3D) -> void:
	_house(at, Vector3(6.4, 2.7, 4.6), 2.7, red_roof, plaster)
	_door(at, Vector3(0.3, 0, 2.3), dark_wood)
	_window(at, Vector3(-1.9, 0.95, 2.3), teal)
	_window(at, Vector3(2.2, 0.95, 2.3), teal)
	_window(at, Vector3(3.2, 0.95, 0), teal, 90)
	# A gabled porch over the door.
	var porch: Node3D = ConceptKit.group(at, Vector3(0.3, 0, 3.0), 90)
	ConceptKit.roof(porch, 1.6, 2.2, 0.9, Vector3(0, 2.3, 0), red_roof, plaster, 0.25)
	for x: float in [-0.95, 0.95]:
		ConceptKit.box(at, Vector3(0.2, 2.3, 0.2), Vector3(0.3 + x, 0, 3.7), wood)
	ConceptKit.box(at, Vector3(0.9, 3.4, 0.9), Vector3(-2.1, 2.7, -0.9), stone)
	ConceptKit.box(at, Vector3(1.1, 0.2, 1.1), Vector3(-2.1, 6.0, -0.9), stone)
	ConceptKit.smoke(at, Vector3(-2.1, 6.3, -0.9), white)
	_flowers(at, Vector3(2.2, 0, 2.75), "f4d03f")
	_flowers(at, Vector3(-1.9, 0, 2.75), "f4d03f")
	# Ivy climbs the corner nearest the forge.
	for i: int in 6:
		var spot: Vector3 = Vector3(-3.25 + 0.12 * sin(i * 2.0), i * 0.4, 1.9 - 0.18 * (i % 3))
		ConceptKit.ball(at, Vector3(0.6, 0.6, 0.8), spot, moss)
	_chopping_block(at, Vector3(4.4, 0, 2.2))


func _chopping_block(at: Node3D, spot: Vector3) -> void:
	ConceptKit.tube(at, 0.4, 0.38, 0.5, spot, wood, Vector3.ZERO, 10)
	ConceptKit.tube(at, 0.05, 0.05, 0.9, spot + Vector3(0, 0.5, 0), dark_wood, Vector3(0, 0, -38), 6)
	ConceptKit.box(at, Vector3(0.34, 0.26, 0.1), spot + Vector3(0.05, 0.46, 0), steel)
	for i: int in 5:
		var log_at: Vector3 = spot + Vector3(-0.35 + (i % 3) * 0.35, 0.16, -1.2)
		if i > 2:
			log_at += Vector3(0.17, 0.3, 0)
		ConceptKit.tube(at, 0.17, 0.17, 0.9, log_at, planks, Vector3(90, 0, 0), 8)


func _neighbour(at: Node3D) -> void:
	_house(at, Vector3(4.2, 2.3, 3.6), 2.1, green_roof, plaster)
	_door(at, Vector3(-0.8, 0, 1.8), teal)
	_window(at, Vector3(1.1, 0.8, 1.8), ConceptKit.plain("c4512f"))
	_window(at, Vector3(-2.1, 0.8, 0), ConceptKit.plain("c4512f"), -90)
	ConceptKit.box(at, Vector3(0.7, 2.6, 0.7), Vector3(1.2, 2.4, -0.7), brick)
	ConceptKit.box(at, Vector3(0.9, 0.2, 0.9), Vector3(1.2, 4.9, -0.7), stone)
	_flowers(at, Vector3(1.1, 0, 2.2), "e8638c")
	# Washing on a line, to show that somebody lives here.
	for x: float in [2.8, 5.6]:
		ConceptKit.box(at, Vector3(0.14, 1.9, 0.14), Vector3(x, 0, 0.8), wood)
	ConceptKit.box(at, Vector3(2.8, 0.06, 0.06), Vector3(4.2, 1.75, 0.8), dark_wood)
	var cloths: Array[String] = ["f3efe2", "d8574a", "4c87b8"]
	for i: int in cloths.size():
		var spot: Vector3 = Vector3(3.4 + i * 0.8, 0.85, 0.8)
		ConceptKit.box(at, Vector3(0.62, 0.9, 0.08), spot, ConceptKit.plain(cloths[i]))
	var resident: Node3D = ConceptKit.person(at, Vector3(-1.4, 0, 3.2), 10, "d86a4a", "fff1cf")
	ConceptKit.tube(resident, 0.62, 0.62, 0.08, Vector3(0, 1.45, 0), straw)
	ConceptKit.tube(resident, 0.34, 0.24, 0.3, Vector3(0, 1.5, 0), straw)


func _smelter(at: Node3D) -> void:
	ConceptKit.tube(at, 1.7, 1.75, 0.4, Vector3.ZERO, stone)
	ConceptKit.tube(at, 1.5, 0.85, 2.3, Vector3(0, 0.4, 0), brick)
	ConceptKit.tube(at, 0.7, 0.55, 1.8, Vector3(0, 2.7, 0), brick)
	ConceptKit.tube(at, 0.72, 0.72, 0.22, Vector3(0, 4.4, 0), stone)
	ConceptKit.tube(at, 1.32, 1.28, 0.16, Vector3(0, 1.5, 0), iron)
	ConceptKit.box(at, Vector3(1.3, 1.2, 0.7), Vector3(0, 0.4, 1.2), stone)
	ConceptKit.box(at, Vector3(0.85, 0.8, 0.2), Vector3(0, 0.5, 1.5), fire)
	ConceptKit.box(at, Vector3(0.45, 0.4, 0.24), Vector3(0, 0.5, 1.5), hot)
	# Molten metal runs out into a mould.
	ConceptKit.box(at, Vector3(0.7, 0.3, 1.2), Vector3(0, 0, 2.3), stone)
	ConceptKit.box(at, Vector3(0.3, 0.06, 1.2), Vector3(0, 0.28, 2.3), fire)
	ConceptKit.smoke(at, Vector3(0, 4.7, 0), white)
	ConceptKit.rocks(at, Vector3(-1.5, 0, 1.7), stone, copper)
	ConceptKit.ingots(at, Vector3(1.5, 0, 1.9), copper)
	ConceptKit.lamp(at, Vector3(0, 1.0, 2.6), "ff9a3d", 1.0, 3.6)


func _forge(at: Node3D) -> void:
	for x: float in [-2.0, 2.0]:
		ConceptKit.box(at, Vector3(0.26, 2.9, 0.26), Vector3(x, 0, -1.5), wood)
		ConceptKit.box(at, Vector3(0.26, 2.9, 0.26), Vector3(x, 0, 0.3), wood)
	ConceptKit.roof(at, 4.4, 2.2, 1.0, Vector3(0, 2.7, -0.6), straw, planks, 0.35)
	ConceptKit.box(at, Vector3(4.0, 1.5, 0.16), Vector3(0, 0, -1.6), planks)
	# The hearth sticks out in front of the roof, so that it is seen from above.
	ConceptKit.box(at, Vector3(1.7, 0.95, 1.4), Vector3(-0.9, 0, 0.9), stone)
	ConceptKit.box(at, Vector3(1.2, 0.12, 0.95), Vector3(-0.9, 0.92, 0.9), fire)
	ConceptKit.box(at, Vector3(0.6, 0.2, 0.45), Vector3(-0.9, 0.92, 0.9), hot)
	ConceptKit.anvil(at, Vector3(1.1, 0, 1.6), 12, iron, wood)
	ConceptKit.barrel(at, Vector3(2.4, 0, 1.0), wood, iron)
	ConceptKit.tube(at, 0.3, 0.3, 0.04, Vector3(2.4, 1.0, 1.0), water)
	# Swords lean on a rack.
	ConceptKit.box(at, Vector3(1.5, 0.8, 0.14), Vector3(-2.9, 0, 0.9), wood)
	for x: float in [-3.4, -2.9, -2.4]:
		ConceptKit.sword(at, Vector3(x, 0.1, 1.3), Vector3(-16, 0, 0), steel, copper)
	ConceptKit.lamp(at, Vector3(-0.9, 1.9, 1.4), "ff9a3d", 1.0, 3.4)


func _enchanting(at: Node3D) -> void:
	ConceptKit.tube(at, 1.9, 1.85, 0.16, Vector3.ZERO, stone, Vector3.ZERO, 16)
	ConceptKit.ring(at, 1.45, 0.14, Vector3(0, 0.17, 0), violet)
	ConceptKit.box(at, Vector3(0.7, 0.8, 0.5), Vector3(0, 0.16, 0), dark_wood)
	ConceptKit.box(at, Vector3(1.9, 0.18, 1.1), Vector3(0, 0.95, 0), violet_cloth)
	ConceptKit.book(at, Vector3(0, 1.1, 0.05), dark_wood, paper)
	for x: float in [-0.78, 0.78]:
		ConceptKit.tube(at, 0.09, 0.09, 0.3, Vector3(x, 1.13, -0.3), paper, Vector3.ZERO, 8)
		ConceptKit.ball(at, Vector3(0.14, 0.2, 0.14), Vector3(x, 1.43, -0.3), hot)
	ConceptKit.crystal(at, 0.95, Vector3(0, 2.0, -0.1), violet)
	for i: int in 4:
		var angle: float = deg_to_rad(45 + i * 90)
		var spot: Vector3 = Vector3(cos(angle), 0, sin(angle)) * 1.75
		ConceptKit.tube(at, 0.26, 0.18, 0.9, spot, stone, Vector3.ZERO, 6)
		ConceptKit.crystal(at, 0.5, spot + Vector3(0, 0.95, 0), violet)
	ConceptKit.lamp(at, Vector3(0, 1.9, 0.9), "b070ff", 0.9, 3.4)


func _storage(at: Node3D) -> void:
	ConceptKit.box(at, Vector3(4.6, 0.16, 3.0), Vector3.ZERO, planks)
	for x: float in [-2.1, 2.1]:
		ConceptKit.box(at, Vector3(0.24, 2.7, 0.24), Vector3(x, 0, -1.3), wood)
		ConceptKit.box(at, Vector3(0.24, 2.1, 0.24), Vector3(x, 0, 0.1), wood)
	ConceptKit.box(at, Vector3(4.4, 2.1, 0.16), Vector3(0, 0, -1.4), planks)
	ConceptKit.box(at, Vector3(5.0, 0.16, 2.0), Vector3(0, 2.35, -0.6), red_roof, Vector3(22, 0, 0))
	ConceptKit.crate(at, 1.0, Vector3(-1.4, 0.16, -0.5), 0, planks, wood)
	ConceptKit.crate(at, 0.8, Vector3(-1.5, 1.16, -0.5), 14, planks, wood)
	ConceptKit.chest(at, Vector3(0.2, 0.16, 0.8), -6, wood, copper)
	ConceptKit.chest(at, Vector3(-1.5, 0.16, 0.9), 10, dark_wood, steel)
	ConceptKit.barrel(at, Vector3(1.5, 0.16, 0.2), wood, iron)
	ConceptKit.barrel(at, Vector3(1.9, 0.16, 1.0), wood, iron)
	for i: int in 2:
		var sack: Vector3 = Vector3(2.75 + 0.1 * i, 0, -0.3 + i * 0.75)
		ConceptKit.ball(at, Vector3(0.75, 0.7, 0.65), sack, ConceptKit.plain("d9c08a"))


func _flowers(at: Node3D, spot: Vector3, hex: String) -> void:
	ConceptKit.box(at, Vector3(1.5, 0.35, 0.45), spot, wood)
	for i: int in 5:
		var place: Vector3 = spot + Vector3(-0.56 + i * 0.28, 0.3 + 0.08 * (i % 2), 0)
		ConceptKit.ball(at, Vector3.ONE * 0.32, place, ConceptKit.plain(hex))


func _campfire(at: Vector3) -> void:
	var made: Node3D = _site(at, 0, 1.6)
	for i: int in 8:
		var angle: float = TAU * i / 8.0
		var spot: Vector3 = Vector3(cos(angle), 0, sin(angle)) * 0.62
		ConceptKit.tube(made, 0.22, 0.15, 0.28, spot, stone, Vector3.ZERO, 6)
	ConceptKit.tube(made, 0.36, 0.0, 0.95, Vector3(0, 0.05, 0), fire, Vector3.ZERO, 6)
	ConceptKit.tube(made, 0.2, 0.0, 0.55, Vector3(0, 0.05, 0.22), hot, Vector3.ZERO, 6)
	ConceptKit.tube(made, 0.24, 0.24, 1.6, Vector3(-0.5, 0.22, 1.5), wood, Vector3(0, 12, -90), 8)


func _lantern(spot: Vector3) -> void:
	var at: Node3D = _site(spot, 0, 0.5)
	ConceptKit.box(at, Vector3(0.16, 1.9, 0.16), Vector3.ZERO, wood)
	ConceptKit.box(at, Vector3(0.7, 0.12, 0.12), Vector3(0.24, 1.85, 0), wood)
	ConceptKit.box(at, Vector3(0.3, 0.36, 0.3), Vector3(0.45, 1.4, 0), hot)
	ConceptKit.box(at, Vector3(0.42, 0.1, 0.42), Vector3(0.45, 1.75, 0), iron)


func _garden() -> void:
	var soil: ShaderMaterial = ConceptKit.plain("6e4630")
	_kept_clear.append(Vector3(-8, 8.4, 3.6))
	for row: int in 3:
		var z: float = 7.4 + row * 1.15
		var crop: ShaderMaterial = ConceptKit.plain(["8fc04a", "e07a35", "5fa347"][row])
		ConceptKit.box(self, Vector3(5.0, 0.2, 0.7), Vector3(-8.2, 0, z), soil)
		for i: int in 6:
			var spot: Vector3 = Vector3(-10.3 + i * 0.85, 0.15, z)
			ConceptKit.ball(self, Vector3(0.55, 0.45, 0.5), spot, crop)
	ConceptKit.fence(self, Vector3(-12, 0, 6.2), Vector3(-12, 0, 11), wood)
	ConceptKit.fence(self, Vector3(-12, 0, 11), Vector3(-1.2, 0, 11), wood)
	ConceptKit.fence(self, Vector3(2.4, 0, 11), Vector3(14, 0, 11), wood)
	for x: float in [-1.2, 2.4]:
		ConceptKit.box(self, Vector3(0.36, 1.5, 0.36), Vector3(x, 0, 11), wood)
		ConceptKit.crystal(self, 0.5, Vector3(x, 1.5, 11), lit)


func _boulders(spot: Vector3) -> void:
	var at: Node3D = _site(spot, spot.x * 20, 1.4)
	ConceptKit.tube(at, 0.95, 0.55, 1.0, Vector3.ZERO, stone, Vector3.ZERO, 6)
	ConceptKit.tube(at, 0.6, 0.3, 0.6, Vector3(1.1, 0, 0.4), stone, Vector3.ZERO, 5)
	ConceptKit.ball(at, Vector3(0.9, 0.35, 0.8), Vector3(0, 0.85, 0), moss)


func _stump(spot: Vector3) -> void:
	var at: Node3D = _site(spot, 0, 0.6)
	ConceptKit.tube(at, 0.48, 0.36, 0.5, Vector3.ZERO, dark_wood, Vector3.ZERO, 9)
	ConceptKit.tube(at, 0.3, 0.3, 0.02, Vector3(0, 0.5, 0), ConceptKit.plain("d9a66a"))


func _tree(spot: Vector3, size: float, golden: bool) -> void:
	var at: Node3D = _site(spot, spot.x * 50, 0.8)
	at.scale = Vector3.ONE * size
	var leaves: ShaderMaterial = ConceptKit.plain("e0a23a" if golden else "4f8a35")
	var light_leaves: ShaderMaterial = ConceptKit.plain("f0bd4c" if golden else "67a33d")
	ConceptKit.tube(at, 0.36, 0.24, 1.8, Vector3.ZERO, dark_wood, Vector3.ZERO, 8)
	ConceptKit.ball(at, Vector3(2.6, 2.2, 2.6), Vector3(0, 1.4, 0), leaves)
	ConceptKit.ball(at, Vector3(1.9, 1.7, 1.9), Vector3(0.9, 1.5, 0.4), leaves)
	ConceptKit.ball(at, Vector3(2.0, 1.8, 2.0), Vector3(-0.5, 2.3, -0.2), light_leaves)


func _trees() -> void:
	# x, z and size.
	var spots: Array[Vector3] = [
		Vector3(-15.5, -9, 1.3), Vector3(-12.5, -12, 1.2), Vector3(-2.4, -12.8, 1.25),
		Vector3(5.6, -12.4, 1.3), Vector3(14.8, -11, 1.35), Vector3(16.6, -3.4, 1.1),
		Vector3(-15.4, -2.6, 1.1), Vector3(-15.8, 6.6, 1.2), Vector3(15.8, 7.4, 1.25),
		Vector3(10.6, 9.4, 1.0), Vector3(-1, -17, 1.4), Vector3(10, -16, 1.4), Vector3(-8, -16.5, 1.4)
	]
	if early:
		spots.append_array([
			Vector3(9.4, -6.2, 1.2), Vector3(-11.6, 3.4, 1.0), Vector3(12.4, 1.6, 1.15),
			Vector3(-7.4, 8.6, 1.1), Vector3(5.6, 7.8, 0.95)
		] as Array[Vector3])
	for i: int in spots.size():
		_tree(Vector3(spots[i].x, 0, spots[i].y), spots[i].z, i % 4 == 1)


func _small_plants() -> void:
	var blade: ShaderMaterial = ConceptKit.plain("a3cf57")
	var petals: Array[ShaderMaterial] = [
		ConceptKit.plain("fff6e0"), ConceptKit.plain("f4d03f"), ConceptKit.plain("e8638c")
	]
	# Always the same places, so that pictures can be compared.
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 6
	for i: int in 260:
		var spot: Vector3 = Vector3(random.randf_range(-18, 18), 0, random.randf_range(-16, 14))
		if not _is_free(spot):
			continue
		if i % 4 == 0:
			for flower: int in 3:
				var beside: Vector3 = Vector3(flower * 0.32 - 0.3, 0.06, 0.22 * (flower % 2))
				ConceptKit.ball(self, Vector3.ONE * 0.2, spot + beside, petals[i % 3])
		else:
			for leaf: int in 3:
				# Flat on the ground, because outlines would turn thin blades black.
				var beside: Vector3 = Vector3(leaf * 0.16 - 0.16, 0.02, 0.1 * (leaf % 2))
				var turned: Vector3 = Vector3(0, (1 - leaf) * 22, 0)
				ConceptKit.box(self, Vector3(0.08, 0.001, 0.42), spot + beside, blade, turned)


func _is_free(spot: Vector3) -> bool:
	for clear: Vector3 in _kept_clear:
		if Vector2(spot.x, spot.z).distance_to(Vector2(clear.x, clear.y)) < clear.z + 0.3:
			return false
	return true
