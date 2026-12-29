extends HubConcept
## Rough version A: a timber homestead in a meadow, late in the afternoon.

var wood: ShaderMaterial = ConceptKit.plain("7a4a2b")
var dark_wood: ShaderMaterial = ConceptKit.plain("50301f")
var planks: ShaderMaterial = ConceptKit.cells("9a6238", "87532f", Vector2(1.4, 0.24))
var plaster: ShaderMaterial = ConceptKit.plain("ecd6a8")
var red_roof: ShaderMaterial = ConceptKit.cells("c4512f", "a94025", Vector2(0.45, 0.34))
var green_roof: ShaderMaterial = ConceptKit.cells("6f8f3a", "5d7b30", Vector2(0.45, 0.34))
var straw: ShaderMaterial = ConceptKit.cells("e0b04c", "cb993c", Vector2(0.2, 0.5))
var stone: ShaderMaterial = ConceptKit.cells("a59a8a", "8f8475", Vector2(0.5, 0.3))
var brick: ShaderMaterial = ConceptKit.cells("b06242", "95503a", Vector2(0.42, 0.22))
var path: ShaderMaterial = ConceptKit.ground("cfa66a", "bd935a", Vector2(1.2, 1.2), 0.55)
var iron: ShaderMaterial = ConceptKit.plain("4a4b57")
var steel: ShaderMaterial = ConceptKit.plain("c3ccd6")
var copper: ShaderMaterial = ConceptKit.plain("e58a45")
var fire: ShaderMaterial = ConceptKit.glow("ffb13d")
var hot: ShaderMaterial = ConceptKit.glow("fff0a0")
var window: ShaderMaterial = ConceptKit.glow("ffd977")
var smoke: ShaderMaterial = ConceptKit.plain("efe4d6")
var violet: ShaderMaterial = ConceptKit.glow("c98bff")


func build() -> void:
	light(44, -36, "ffd9a0", 1.0, "9fb4e0", 0.42, "5f8f3c")
	var grass: ShaderMaterial = ConceptKit.ground("6fa03c", "82b246", Vector2(2.4, 2.4), 0.52)
	ConceptKit.box(self, Vector3(120, 1, 120), Vector3(0, -1, 0), grass)
	_paths()
	_portal(ConceptKit.group(self, Vector3(1.5, 0, -7.6)))
	_home(ConceptKit.group(self, Vector3(-7, 0, -7), 18))
	_neighbour(ConceptKit.group(self, Vector3(10, 0, -6.2), -22))
	_smelter(ConceptKit.group(self, Vector3(-11.8, 0, 0.6), 15))
	_forge(ConceptKit.group(self, Vector3(-5.4, 0, 2.6), 12))
	_enchanting(ConceptKit.group(self, Vector3(4.8, 0, 3.4)))
	_storage(ConceptKit.group(self, Vector3(11.4, 0, 1.4), -18))
	_nature()


func _paths() -> void:
	var middle: Vector3 = Vector3(0.4, 0, -0.6)
	var ends: Array[Vector3] = [
		Vector3(1.5, 0, -6), Vector3(-5.4, 0, -3.2), Vector3(8.8, 0, -2.4), Vector3(-5.4, 0, 3.4),
		Vector3(-11, 0, 2.6), Vector3(4.8, 0, 3.6), Vector3(10.8, 0, 3.0), Vector3(0.4, 0, 14)
	]
	ConceptKit.disc(self, 2.6, middle, 0.02, path)
	for i: int in ends.size():
		ConceptKit.trail(self, middle, ends[i], 0.95, path)
	for spot: Vector3 in [ends[0], ends[3], ends[4], ends[5], ends[6]] as Array[Vector3]:
		ConceptKit.disc(self, 2.5, spot, 0.02, path)

func _portal(at: Node3D) -> void:
	ConceptKit.tube(at, 3.0, 2.9, 0.25, Vector3.ZERO, stone, Vector3.ZERO, 12)
	ConceptKit.tube(at, 2.2, 2.1, 0.25, Vector3(0, 0.25, 0), stone, Vector3.ZERO, 12)
	var middle: Vector3 = Vector3(0, 2.45, 0)
	for i: int in 13:
		var angle: float = deg_to_rad(i * 360.0 / 13.0)
		var spot: Vector3 = middle + Vector3(sin(angle), -cos(angle), 0) * 1.85
		var size: Vector3 = Vector3(0.86, 0.62 + 0.14 * (i % 3), 0.7 + 0.1 * (i % 2))
		ConceptKit.box(at, size, spot, stone, Vector3(0, 0, rad_to_deg(angle) + 180))
	var swirl: ShaderMaterial = ConceptKit.portal("1c5fa8", "35b6d8", "d8fff4")
	ConceptKit.tube(at, 1.9, 1.9, 0.1, middle, swirl, Vector3(90, 0, 0), 28)
	for x: float in [-2.5, 2.5]:
		ConceptKit.tube(at, 0.42, 0.3, 1.5, Vector3(x, 0.2, 0.7), stone, Vector3.ZERO, 6)
		ConceptKit.crystal(at, 0.8, Vector3(x, 1.75, 0.7), ConceptKit.glow("7fe8ee"))
	ConceptKit.lamp(at, Vector3(0, 2, 1.6), "5fd8ff", 0.8, 4.5)


func _house(at: Node3D, size: Vector3, roof: Material, height: float) -> void:
	ConceptKit.box(at, Vector3(size.x + 0.2, 0.5, size.z + 0.2), Vector3.ZERO, stone)
	ConceptKit.box(at, size, Vector3.ZERO, plaster)
	ConceptKit.roof(at, size.x, size.z, height, Vector3(0, size.y, 0), roof, plaster, 0.5)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var corner: Vector3 = Vector3(x * size.x, 0, z * size.z) / 2.0
			ConceptKit.box(at, Vector3(0.28, size.y, 0.28), corner, wood)
	for z: float in [-1.0, 1.0]:
		var beam: Vector3 = Vector3(0, size.y - 0.25, z * size.z / 2.0)
		ConceptKit.box(at, Vector3(size.x, 0.25, 0.24), beam, wood)
	for x: float in [-1.0, 1.0]:
		var beam: Vector3 = Vector3(x * size.x / 2.0, size.y - 0.1, 0)
		ConceptKit.box(at, Vector3(0.24, 0.25, size.z), beam, wood)
		ConceptKit.box(at, Vector3(0.24, height, 0.24), beam, wood)


func _window(at: Node3D, spot: Vector3, yaw: float = 0.0) -> void:
	var made: Node3D = ConceptKit.group(at, spot, yaw)
	ConceptKit.box(made, Vector3(1.0, 1.0, 0.12), Vector3.ZERO, wood)
	ConceptKit.box(made, Vector3(0.74, 0.74, 0.2), Vector3(0, 0.13, 0), window)
	ConceptKit.box(made, Vector3(0.1, 0.74, 0.26), Vector3(0, 0.13, 0), wood)


func _door(at: Node3D, spot: Vector3, look: Material) -> void:
	ConceptKit.box(at, Vector3(1.4, 2.1, 0.2), spot, wood)
	ConceptKit.box(at, Vector3(1.05, 1.9, 0.3), spot, look)
	ConceptKit.box(at, Vector3(1.6, 0.2, 0.8), spot + Vector3(0, 0, 0.4), stone)


func _home(at: Node3D) -> void:
	_house(at, Vector3(6.4, 2.7, 4.6), red_roof, 2.7)
	_door(at, Vector3(0.3, 0, 2.3), dark_wood)
	_window(at, Vector3(-1.9, 0.95, 2.3))
	_window(at, Vector3(2.2, 0.95, 2.3))
	_window(at, Vector3(3.2, 0.95, 0), 90)
	# A gabled porch over the door.
	var porch: Node3D = ConceptKit.group(at, Vector3(0.3, 0, 3.0), 90)
	ConceptKit.roof(porch, 1.6, 2.2, 0.9, Vector3(0, 2.3, 0), red_roof, plaster, 0.25)
	for x: float in [-0.95, 0.95]:
		ConceptKit.box(at, Vector3(0.2, 2.3, 0.2), Vector3(0.3 + x, 0, 3.7), wood)
	ConceptKit.box(at, Vector3(0.9, 3.4, 0.9), Vector3(-2.1, 2.7, -0.9), stone)
	ConceptKit.smoke(at, Vector3(-2.1, 6.3, -0.9), smoke)
	ConceptKit.barrel(at, Vector3(-3.0, 0, 2.9), wood, iron)
	_flowers(at, Vector3(2.2, 0, 2.75), "f4d03f")


func _neighbour(at: Node3D) -> void:
	_house(at, Vector3(4.2, 2.3, 3.6), green_roof, 2.1)
	_door(at, Vector3(-0.8, 0, 1.8), ConceptKit.plain("3f7f8c"))
	_window(at, Vector3(1.0, 0.8, 1.8))
	_window(at, Vector3(-2.1, 0.8, 0), -90)
	ConceptKit.box(at, Vector3(0.7, 2.6, 0.7), Vector3(1.2, 2.4, -0.7), brick)
	_flowers(at, Vector3(1.0, 0, 2.2), "e8638c")
	# Washing on a line, to show that somebody lives here.
	for x: float in [2.8, 5.6]:
		ConceptKit.box(at, Vector3(0.14, 1.9, 0.14), Vector3(x, 0, 0.8), wood)
	ConceptKit.box(at, Vector3(2.8, 0.06, 0.06), Vector3(4.2, 1.75, 0.8), dark_wood)
	var cloths: Array[String] = ["f3efe2", "d8574a", "4c87b8"]
	for i: int in cloths.size():
		var spot: Vector3 = Vector3(3.4 + i * 0.8, 0.85, 0.8)
		ConceptKit.box(at, Vector3(0.62, 0.9, 0.08), spot, ConceptKit.plain(cloths[i]))
	var resident: Node3D = ConceptKit.person(at, Vector3(-0.6, 0, 3.4), 10, "d86a4a", "fff1cf")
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
	# Molten metal runs out into moulds.
	ConceptKit.box(at, Vector3(0.7, 0.3, 1.2), Vector3(0, 0, 2.3), stone)
	ConceptKit.box(at, Vector3(0.3, 0.06, 1.2), Vector3(0, 0.28, 2.3), fire)
	ConceptKit.smoke(at, Vector3(0, 4.7, 0), smoke)
	ConceptKit.rocks(at, Vector3(-2.0, 0, 1.4), stone, copper)
	ConceptKit.ingots(at, Vector3(1.7, 0, 1.9), copper)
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
	ConceptKit.tube(at, 0.3, 0.3, 0.04, Vector3(2.4, 1.0, 1.0), ConceptKit.plain("5fb0d8"))
	# Weapons lean on a rack at the side.
	ConceptKit.box(at, Vector3(1.7, 0.8, 0.14), Vector3(-3.2, 0, 0.6), wood)
	for x: float in [-3.75, -3.2, -2.65]:
		ConceptKit.sword(at, Vector3(x, 0.1, 1.0), Vector3(-16, 0, 0), steel, dark_wood)
	ConceptKit.lamp(at, Vector3(-0.9, 1.9, 1.4), "ff9a3d", 1.0, 3.4)


func _enchanting(at: Node3D) -> void:
	ConceptKit.tube(at, 1.9, 1.85, 0.16, Vector3.ZERO, stone, Vector3.ZERO, 16)
	ConceptKit.ring(at, 1.45, 0.14, Vector3(0, 0.17, 0), violet)
	ConceptKit.box(at, Vector3(0.7, 0.8, 0.5), Vector3(0, 0.16, 0), dark_wood)
	ConceptKit.box(at, Vector3(1.9, 0.18, 1.1), Vector3(0, 0.95, 0), ConceptKit.plain("6a3f8f"))
	ConceptKit.book(at, Vector3(0, 1.1, 0.05), dark_wood, ConceptKit.plain("fff3d0"))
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
	ConceptKit.barrel(at, Vector3(2.0, 0.16, 0.9), wood, iron)
	for i: int in 3:
		var sack: Vector3 = Vector3(2.9 + 0.15 * i, 0, -0.6 + i * 0.7)
		ConceptKit.ball(at, Vector3(0.75, 0.7, 0.65), sack, ConceptKit.plain("d9c08a"))


func _flowers(at: Node3D, spot: Vector3, hex: String) -> void:
	ConceptKit.box(at, Vector3(1.5, 0.35, 0.45), spot, wood)
	for i: int in 5:
		var place: Vector3 = spot + Vector3(-0.56 + i * 0.28, 0.3 + 0.08 * (i % 2), 0)
		ConceptKit.ball(at, Vector3.ONE * 0.32, place, ConceptKit.plain(hex))


func _tree(spot: Vector3, size: float, warm: bool) -> void:
	var at: Node3D = ConceptKit.group(self, spot, spot.x * 50)
	at.scale = Vector3.ONE * size
	var leaves: ShaderMaterial = ConceptKit.plain("e0a23a" if warm else "4f8a35")
	var light_leaves: ShaderMaterial = ConceptKit.plain("f0bd4c" if warm else "67a33d")
	ConceptKit.tube(at, 0.36, 0.24, 1.8, Vector3.ZERO, dark_wood, Vector3.ZERO, 8)
	ConceptKit.ball(at, Vector3(2.6, 2.2, 2.6), Vector3(0, 1.4, 0), leaves)
	ConceptKit.ball(at, Vector3(1.9, 1.7, 1.9), Vector3(0.9, 1.5, 0.4), leaves)
	ConceptKit.ball(at, Vector3(2.0, 1.8, 2.0), Vector3(-0.5, 2.3, -0.2), light_leaves)


func _nature() -> void:
	var trees: Array[Vector3] = [
		Vector3(-15.5, -9, 1.3), Vector3(-12.5, -12, 1.2), Vector3(-2.4, -12.8, 1.25),
		Vector3(5.6, -12.4, 1.3), Vector3(14.8, -11, 1.35), Vector3(16.4, -3.4, 1.1),
		Vector3(-16.2, -3.2, 1.1), Vector3(-15.8, 6.6, 1.2), Vector3(15.8, 7.4, 1.25),
		Vector3(9.6, 10.6, 1.0), Vector3(-1, -17, 1.4), Vector3(10, -16, 1.4), Vector3(-8, -16.5, 1.4)
	]
	for i: int in trees.size():
		_tree(Vector3(trees[i].x, 0, trees[i].y), trees[i].z, i % 4 == 1)
	# A vegetable patch, front left.
	var soil: ShaderMaterial = ConceptKit.plain("6e4630")
	for row: int in 3:
		var z: float = 7.2 + row * 1.15
		ConceptKit.box(self, Vector3(5.0, 0.2, 0.7), Vector3(-8.2, 0, z), soil)
		for i: int in 6:
			var hex: String = ["8fc04a", "e07a35", "5fa347"][row]
			var spot: Vector3 = Vector3(-10.3 + i * 0.85, 0.15, z)
			ConceptKit.ball(self, Vector3(0.55, 0.45, 0.5), spot, ConceptKit.plain(hex))
	ConceptKit.fence(self, Vector3(-12, 0, 6.2), Vector3(-12, 0, 11), wood)
	ConceptKit.fence(self, Vector3(-12, 0, 11), Vector3(-1.4, 0, 11), wood)
	ConceptKit.fence(self, Vector3(2.4, 0, 11), Vector3(14, 0, 11), wood)
	# A campfire where the paths meet.
	for i: int in 8:
		var angle: float = TAU * i / 8.0
		var spot: Vector3 = Vector3(-0.8 + cos(angle) * 0.62, 0, 0.2 + sin(angle) * 0.62)
		ConceptKit.tube(self, 0.22, 0.15, 0.28, spot, stone, Vector3.ZERO, 6)
	ConceptKit.tube(self, 0.36, 0.0, 0.95, Vector3(-0.8, 0.05, 0.2), fire, Vector3.ZERO, 6)
	ConceptKit.tube(self, 0.2, 0.0, 0.55, Vector3(-0.8, 0.05, 0.42), hot, Vector3.ZERO, 6)
	ConceptKit.tube(self, 0.24, 0.24, 1.6, Vector3(-1.5, 0.22, 2.1), wood, Vector3(0, 15, -90), 8)
