extends HubConcept
## Rough version C: round white houses on a rock in the sea, at noon.

var white: ShaderMaterial = ConceptKit.plain("fff0dc")
var trim: ShaderMaterial = ConceptKit.plain("e8b98c")
var tiles: ShaderMaterial = ConceptKit.cells("f0cf9f", "e6bf8b", Vector2(1.1, 1.1), 0.4)
var mosaic: ShaderMaterial = ConceptKit.cells("2c8f92", "57b8ac", Vector2(0.5, 0.5), 0.4)
var teal: ShaderMaterial = ConceptKit.plain("1f8a8c")
var coral: ShaderMaterial = ConceptKit.plain("ee7358")
var rock: ShaderMaterial = ConceptKit.cells("c98d66", "b87c58", Vector2(1.6, 0.6))
var clay: ShaderMaterial = ConceptKit.cells("d57a4d", "c26a41", Vector2(0.5, 0.26))
var pot: ShaderMaterial = ConceptKit.plain("cf6f45")
var wood: ShaderMaterial = ConceptKit.plain("8f5a3a")
var gold: ShaderMaterial = ConceptKit.plain("f6bd3c")
var iron: ShaderMaterial = ConceptKit.plain("4c5064")
var steel: ShaderMaterial = ConceptKit.plain("cfdbe6")
var copper: ShaderMaterial = ConceptKit.plain("e58a45")
var leaf: ShaderMaterial = ConceptKit.plain("5c8f4a")
var pink: ShaderMaterial = ConceptKit.plain("f0508c")
var dark: ShaderMaterial = ConceptKit.plain("3a4a63")
var fire: ShaderMaterial = ConceptKit.glow("ffae3a")
var hot: ShaderMaterial = ConceptKit.glow("fff3a8")
var magic: ShaderMaterial = ConceptKit.glow("ff8fd0")


func build() -> void:
	light(56, -34, "fff4dc", 0.86, "a8c8f5", 0.5, "2fa9b8")
	var sea: ShaderMaterial = ConceptKit.ground("2a9fb4", "3bb2c0", Vector2(5.0, 1.6), 0.55)
	ConceptKit.box(self, Vector3(140, 1, 140), Vector3(0, -6, 0), sea)
	_island()
	_portal(ConceptKit.group(self, Vector3(0, 0.6, -7.6)))
	_home(ConceptKit.group(self, Vector3(-7.4, 0.6, -6.4)))
	_neighbour(ConceptKit.group(self, Vector3(8.2, 0.6, -6.6)))
	_smelter(ConceptKit.group(self, Vector3(-11, 0, 0.4)))
	_forge(ConceptKit.group(self, Vector3(-5.4, 0, 3.0)))
	_enchanting(ConceptKit.group(self, Vector3(5.2, 0, 3.4)))
	_storage(ConceptKit.group(self, Vector3(10.8, 0, 0.6), -14))
	_garden()


func _island() -> void:
	# x, z and radius of the round terraces the rock is made of.
	var parts: Array[Vector3] = [
		Vector3(0, 0, 9.4), Vector3(-7.6, -1.4, 7.2), Vector3(7.8, -1.2, 7.2), Vector3(0, -5.4, 8.0)
	]
	for i: int in parts.size():
		var at: Vector3 = Vector3(parts[i].x, 0, parts[i].y)
		var radius: float = parts[i].z
		ConceptKit.tube(self, radius + 1.0, radius, 5.0, at - Vector3(0, 5, 0), rock, Vector3.ZERO, 22)
		ConceptKit.disc(self, radius - 0.05, at, 0.01 + i * 0.002, tiles)
		var foam: ShaderMaterial = ConceptKit.plain("d8f5ee")
		ConceptKit.disc(self, radius + 1.7, at - Vector3(0, 5, 0), 0.02 + i * 0.002, foam)
	# An upper terrace for the houses and the portal.
	for x: float in [-7.4, 0.0, 8.2]:
		var radius: float = 4.6 if x != 0.0 else 4.2
		ConceptKit.tube(self, radius, radius, 0.6, Vector3(x, 0, -7.2), trim, Vector3.ZERO, 26)
		ConceptKit.disc(self, radius - 0.2, Vector3(x, 0.6, -7.2), 0.01, tiles)
	for i: int in 2:
		var depth: float = 0.7 * (2 - i)
		ConceptKit.box(self, Vector3(3.0, 0.2 * (i + 1), depth), Vector3(0, 0, -3.2 + depth / 2.0), white)
	# A mosaic where the paths meet, around a pool.
	ConceptKit.disc(self, 2.7, Vector3(0, 0, 0.9), 0.03, mosaic)
	ConceptKit.tube(self, 1.3, 1.3, 0.45, Vector3(0, 0, 0.9), white)
	ConceptKit.tube(self, 1.05, 1.05, 0.05, Vector3(0, 0.42, 0.9), ConceptKit.plain("62cfe0"))
	ConceptKit.tube(self, 0.22, 0.16, 0.9, Vector3(0, 0.4, 0.9), white)
	ConceptKit.tube(self, 0.2, 0.5, 0.2, Vector3(0, 1.3, 0.9), white)


func _portal(at: Node3D) -> void:
	# A moon gate: a full circle in a round white wall.
	ConceptKit.tube(at, 2.6, 2.6, 0.2, Vector3.ZERO, white, Vector3.ZERO, 26)
	var middle: Vector3 = Vector3(0, 2.5, 0)
	ConceptKit.ring(at, 2.15, 0.7, middle, white, Vector3(90, 0, 0))
	ConceptKit.ring(at, 1.78, 0.26, middle + Vector3(0, 0, 0.14), gold, Vector3(90, 0, 0))
	var swirl: ShaderMaterial = ConceptKit.portal("2a2a78", "4a63d0", "ffe9a0")
	ConceptKit.tube(at, 1.8, 1.8, 0.1, middle, swirl, Vector3(90, 0, 0), 30)
	ConceptKit.ball(at, Vector3.ONE * 0.7, Vector3(0, 4.9, 0), gold)
	for side: float in [-1.0, 1.0]:
		ConceptKit.tube(at, 0.3, 0.3, 1.5, Vector3(side * 2.9, 0, 0.5), white)
		ConceptKit.dome(at, 0.36, 0.36, Vector3(side * 2.9, 1.5, 0.5), gold)


## A round house with a dome on top.
func _round(at: Node3D, radius: float, height: float, spot: Vector3, look: Material) -> void:
	ConceptKit.tube(at, radius, radius, height, spot, white, Vector3.ZERO, 28)
	ConceptKit.tube(
		at, radius + 0.14, radius + 0.14, 0.22, spot + Vector3(0, height - 0.1, 0), trim,
		Vector3.ZERO, 28
	)
	ConceptKit.dome(at, radius, radius * 0.95, spot + Vector3(0, height + 0.1, 0), look)
	ConceptKit.ball(
		at, Vector3.ONE * radius * 0.22, spot + Vector3(0, height + radius * 0.95, 0), gold
	)


## A rounded opening on a round wall, at an angle from the front.
func _opening(
	at: Node3D, center: Vector3, radius: float, angle: float, size: Vector2, look: Material
) -> void:
	var made: Node3D = ConceptKit.group(at, center, angle)
	for i: int in 2:
		var width: float = size.x + 0.3 * (1 - i)
		var depth: float = 0.3 + 0.1 * i
		var part: Material = trim if i == 0 else look
		var spot: Vector3 = Vector3(0, 0, radius - 0.08)
		ConceptKit.box(made, Vector3(width, size.y, depth), spot, part)
		ConceptKit.tube(
			made, width / 2.0, width / 2.0, depth, spot + Vector3(0, size.y, -depth / 2.0), part,
			Vector3(90, 0, 0)
		)


func _home(at: Node3D) -> void:
	_round(at, 2.6, 2.6, Vector3.ZERO, teal)
	_round(at, 1.4, 1.9, Vector3(2.9, 0, 0.9), teal)
	_round(at, 1.0, 4.4, Vector3(-2.5, 0, -0.8), coral)
	_opening(at, Vector3.ZERO, 2.6, 8, Vector2(1.1, 1.4), wood)
	_opening(at, Vector3(0, 1.0, 0), 2.6, -38, Vector2(0.55, 0.5), dark)
	_opening(at, Vector3(2.9, 0.8, 0.9), 1.4, 6, Vector2(0.55, 0.45), dark)
	_opening(at, Vector3(-2.5, 3.0, -0.8), 1.0, 5, Vector2(0.45, 0.5), dark)
	_bush(at, Vector3(-1.9, 1.6, 2.0))
	_potted(at, Vector3(1.4, 0, 3.0), true)


func _neighbour(at: Node3D) -> void:
	_round(at, 1.9, 2.1, Vector3.ZERO, coral)
	_round(at, 1.1, 1.5, Vector3(-2.2, 0, 0.7), coral)
	_opening(at, Vector3.ZERO, 1.9, 4, Vector2(1.0, 1.2), teal)
	_opening(at, Vector3(0, 0.9, 0), 1.9, 48, Vector2(0.5, 0.45), dark)
	_opening(at, Vector3(-2.2, 0.6, 0.7), 1.1, -6, Vector2(0.45, 0.4), dark)
	_potted(at, Vector3(1.5, 0, 2.3), false)
	_potted(at, Vector3(-1.1, 0, 2.4), true)
	# A shaded seat, to show that somebody lives here.
	ConceptKit.tube(at, 0.06, 0.06, 2.2, Vector3(3.0, 0, 1.4), wood)
	ConceptKit.tube(at, 1.3, 0.0, 0.7, Vector3(3.0, 1.9, 1.4), gold, Vector3.ZERO, 12)
	ConceptKit.tube(at, 0.5, 0.5, 0.5, Vector3(3.0, 0, 1.4), wood)
	var resident: Node3D = ConceptKit.person(at, Vector3(0.4, 0, 3.2), -10, "8a4fa8", "fff1cf")
	ConceptKit.dome(resident, 0.42, 0.34, Vector3(0, 1.35, 0), gold)


func _smelter(at: Node3D) -> void:
	# An egg of clay with a tall round chimney.
	ConceptKit.tube(at, 1.8, 1.8, 0.35, Vector3.ZERO, trim)
	ConceptKit.dome(at, 1.55, 2.5, Vector3(0, 0.35, 0), clay)
	ConceptKit.tube(at, 0.5, 0.42, 3.0, Vector3(-0.7, 1.6, -0.6), clay)
	ConceptKit.tube(at, 0.58, 0.58, 0.24, Vector3(-0.7, 4.5, -0.6), trim)
	ConceptKit.smoke(at, Vector3(-0.7, 4.8, -0.6), white)
	_opening(at, Vector3(0, 0.35, 0), 1.45, 0, Vector2(0.9, 0.5), fire)
	ConceptKit.box(at, Vector3(0.45, 0.45, 0.3), Vector3(0, 0.35, 1.5), hot)
	ConceptKit.box(at, Vector3(0.7, 0.3, 1.2), Vector3(0, 0, 2.3), trim)
	ConceptKit.box(at, Vector3(0.3, 0.06, 1.2), Vector3(0, 0.28, 2.3), fire)
	ConceptKit.rocks(at, Vector3(-1.9, 0, 1.6), rock, copper)
	ConceptKit.ingots(at, Vector3(1.6, 0, 2.0), copper)
	ConceptKit.lamp(at, Vector3(0, 1.0, 2.6), "ff9a3d", 0.6, 3.2)


func _forge(at: Node3D) -> void:
	# Striped cloth on four poles over the smith's place.
	for x: float in [-1.9, 1.9]:
		ConceptKit.tube(at, 0.1, 0.1, 2.9, Vector3(x, 0, -1.7), wood)
		ConceptKit.tube(at, 0.1, 0.1, 2.3, Vector3(x, 0, 0.1), wood)
	for i: int in 7:
		var stripe: Material = coral if i % 2 == 0 else white
		var spot: Vector3 = Vector3(-1.95 + i * 0.65, 2.6, -0.8)
		ConceptKit.box(at, Vector3(0.65, 0.08, 2.4), spot, stripe, Vector3(18, 0, 0))
	ConceptKit.tube(at, 1.0, 1.0, 0.9, Vector3(-0.8, 0, 1.1), white)
	ConceptKit.tube(at, 1.08, 1.08, 0.14, Vector3(-0.8, 0.8, 1.1), trim)
	ConceptKit.tube(at, 0.74, 0.7, 0.14, Vector3(-0.8, 0.88, 1.1), fire)
	ConceptKit.tube(at, 0.36, 0.3, 0.2, Vector3(-0.8, 0.92, 1.1), hot)
	ConceptKit.anvil(at, Vector3(1.2, 0, 1.6), 12, iron, wood)
	ConceptKit.tube(at, 0.4, 0.5, 0.75, Vector3(2.5, 0, 0.9), pot)
	ConceptKit.tube(at, 0.4, 0.4, 0.04, Vector3(2.5, 0.75, 0.9), ConceptKit.plain("62cfe0"))
	ConceptKit.box(at, Vector3(1.6, 0.8, 0.14), Vector3(-3.2, 0, 0.5), wood)
	for x: float in [-3.75, -3.2, -2.65]:
		ConceptKit.sword(at, Vector3(x, 0.1, 0.9), Vector3(-16, 0, 0), steel, gold)
	ConceptKit.lamp(at, Vector3(-0.8, 1.9, 1.6), "ff9a3d", 0.5, 3.0)


func _enchanting(at: Node3D) -> void:
	# A round table under turning rings.
	ConceptKit.tube(at, 2.0, 2.0, 0.16, Vector3.ZERO, white, Vector3.ZERO, 26)
	ConceptKit.disc(at, 1.75, Vector3(0, 0.16, 0), 0.01, ConceptKit.plain("5b4a9c"))
	ConceptKit.ring(at, 1.5, 0.12, Vector3(0, 0.2, 0), magic)
	ConceptKit.tube(at, 0.55, 0.3, 0.8, Vector3(0, 0.16, 0), white)
	ConceptKit.tube(at, 0.95, 0.95, 0.16, Vector3(0, 0.95, 0), ConceptKit.plain("5b4a9c"))
	ConceptKit.book(at, Vector3(0, 1.1, 0.15), wood, ConceptKit.plain("fff6dc"))
	var middle: Vector3 = Vector3(0, 2.6, -0.8)
	ConceptKit.ring(at, 0.95, 0.14, middle, gold, Vector3(70, 0, 20))
	ConceptKit.ring(at, 0.7, 0.12, middle, gold, Vector3(20, 0, -35))
	ConceptKit.ball(at, Vector3.ONE * 0.6, middle - Vector3(0, 0.3, 0), magic)
	for side: float in [-1.0, 1.0]:
		ConceptKit.tube(at, 0.1, 0.1, 2.5, Vector3(side * 1.0, 0.16, -0.9), gold)
	ConceptKit.lamp(at, Vector3(0, 2.0, 0.9), "ff7ac8", 0.45, 3.2)


func _storage(at: Node3D) -> void:
	# A vault, open at the front.
	var vault: MeshInstance3D = ConceptKit.tube(
		at, 1.7, 1.7, 2.4, Vector3(0, 0.7, -2.0), white, Vector3(90, 0, 0), 28
	)
	vault.scale = Vector3(1, 1, 0.95)
	ConceptKit.box(at, Vector3(3.4, 0.9, 2.4), Vector3(0, 0, -0.8), white)
	ConceptKit.tube(at, 1.4, 1.4, 0.1, Vector3(0, 0.7, 0.36), dark, Vector3(90, 0, 0), 28)
	ConceptKit.box(at, Vector3(2.8, 0.8, 0.1), Vector3(0, 0, 0.42), dark)
	ConceptKit.crate(at, 0.9, Vector3(-0.8, 0, 0.9), 6, clay, wood)
	ConceptKit.crate(at, 0.7, Vector3(-0.8, 0.9, 0.9), -10, clay, wood)
	ConceptKit.chest(at, Vector3(0.7, 0, 1.4), -8, wood, gold)
	ConceptKit.chest(at, Vector3(-0.7, 0, 2.2), 8, wood, steel)
	for i: int in 3:
		var spot: Vector3 = Vector3(2.2 + 0.2 * i, 0, 0.2 + i * 0.8)
		ConceptKit.tube(at, 0.2, 0.42, 0.6, spot, pot)
		ConceptKit.tube(at, 0.42, 0.16, 0.45, spot + Vector3(0, 0.6, 0), pot)
		ConceptKit.tube(at, 0.22, 0.22, 0.12, spot + Vector3(0, 1.05, 0), trim)


func _bush(at: Node3D, spot: Vector3) -> void:
	# Flowers that hang down a wall.
	for i: int in 6:
		var place: Vector3 = spot + Vector3(sin(i * 2.1) * 0.25, -i * 0.28, cos(i * 1.3) * 0.12)
		ConceptKit.ball(at, Vector3.ONE * (0.75 - i * 0.05), place, pink if i % 3 != 1 else leaf)


func _potted(at: Node3D, spot: Vector3, flowers: bool) -> void:
	ConceptKit.tube(at, 0.28, 0.4, 0.55, spot, pot)
	ConceptKit.ball(at, Vector3.ONE * 0.85, spot + Vector3(0, 0.4, 0), leaf)
	if flowers:
		for i: int in 3:
			var place: Vector3 = spot + Vector3(-0.25 + i * 0.25, 0.85 + 0.1 * (i % 2), 0.2)
			ConceptKit.ball(at, Vector3.ONE * 0.3, place, pink)


func _garden() -> void:
	for side: float in [-1.0, 1.0]:
		_potted(self, Vector3(side * 1.9, 0, 8.4), true)
	for spot: Vector3 in [
		Vector3(-3.3, 0.6, -10.2), Vector3(3.3, 0.6, -10.2), Vector3(-13.2, 0, -3.6),
		Vector3(13.6, 0, -3.2)
	] as Array[Vector3]:
		# Cypresses.
		ConceptKit.tube(self, 0.16, 0.16, 0.6, spot, wood)
		ConceptKit.ball(self, Vector3(1.2, 4.2, 1.2), spot + Vector3(0, 0.4, 0), leaf)
	# A low round wall along the front edge.
	for i: int in 13:
		var angle: float = deg_to_rad(20 + i * 10)
		if i in [6, 7, 8]:
			continue
		var spot: Vector3 = Vector3(cos(angle), 0, sin(angle)) * 9.0
		ConceptKit.box(self, Vector3(1.62, 0.6, 0.4), spot, white, Vector3(0, 90 - rad_to_deg(angle), 0))
	# Rocks and a small boat in the water.
	for spot: Vector3 in [
		Vector3(-13, -5, 9.5), Vector3(-15, -5, 7.5), Vector3(14.6, -5, 8.4)
	] as Array[Vector3]:
		ConceptKit.disc(self, 2.0, spot, 0.03, ConceptKit.plain("d8f5ee"))
		ConceptKit.tube(self, 1.4, 0.7, 1.7, spot, rock, Vector3(0, spot.x * 20, 0), 7)
