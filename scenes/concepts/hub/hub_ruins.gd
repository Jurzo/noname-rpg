extends HubConcept
## Rough version B: a camp in the ruins of a great stone hall, at night.

var slate: ShaderMaterial = ConceptKit.cells("71728a", "63647c", Vector2(0.8, 0.45))
var pale: ShaderMaterial = ConceptKit.cells("8d95ad", "7b839d", Vector2(0.7, 0.42))
var paving: ShaderMaterial = ConceptKit.cells("63626f", "585765", Vector2(1.4, 1.4), 0.4)
var step_stone: ShaderMaterial = ConceptKit.plain("7580a0")
var moss: ShaderMaterial = ConceptKit.plain("3f6b5c")
var dark_roof: ShaderMaterial = ConceptKit.cells("3f3a63", "4b4475", Vector2(0.4, 0.4))
var wood: ShaderMaterial = ConceptKit.plain("6b4a45")
var planks: ShaderMaterial = ConceptKit.cells("7d574c", "6b4943", Vector2(1.4, 0.24))
var iron: ShaderMaterial = ConceptKit.plain("3b3c50")
var steel: ShaderMaterial = ConceptKit.plain("c9d4ea")
var copper: ShaderMaterial = ConceptKit.plain("d98a55")
var fire: ShaderMaterial = ConceptKit.glow("ff9838")
var hot: ShaderMaterial = ConceptKit.glow("ffe58a")
var green: ShaderMaterial = ConceptKit.glow("63f0b4")
var violet: ShaderMaterial = ConceptKit.portal("4b1f8f", "9a45e0", "ffc4ff")


func build() -> void:
	light(48, -34, "b4c2ff", 0.66, "9490c4", 0.4, "1a1d35")
	var ground: ShaderMaterial = ConceptKit.ground("35534f", "3d6156", Vector2(2.6, 2.6), 0.52)
	ConceptKit.box(self, Vector3(120, 1, 120), Vector3(0, -1, 0), ground)
	ConceptKit.box(self, Vector3(26, 0.12, 16), Vector3(0, 0, 0.5), paving)
	# The back of the hall lies higher, behind a wide stair.
	ConceptKit.box(self, Vector3(27, 1.2, 7), Vector3(0, 0, -8.5), slate)
	ConceptKit.box(self, Vector3(26.8, 0.06, 6.8), Vector3(0, 1.2, -8.5), paving)
	for i: int in 4:
		ConceptKit.box(self, Vector3(6, 0.3 * (4 - i), 0.5), Vector3(0, 0, -4.75 + i * 0.5), step_stone)
	_portal(ConceptKit.group(self, Vector3(0, 1.2, -8.8)))
	_home(ConceptKit.group(self, Vector3(-8.6, 1.2, -8.4)))
	_neighbour(ConceptKit.group(self, Vector3(8.8, 1.2, -8.2), -14))
	_smelter(ConceptKit.group(self, Vector3(-11, 0.1, -1.4)))
	_forge(ConceptKit.group(self, Vector3(-5.8, 0.1, 2.4)))
	_enchanting(ConceptKit.group(self, Vector3(5.4, 0.1, 3.0)))
	_storage(ConceptKit.group(self, Vector3(11, 0.1, -0.6), -10))
	_ruins()


## Two pillars and a pointed arch between them.
func _arch(at: Node3D, width: float, height: float, thick: float, look: Material) -> void:
	for side: float in [-1.0, 1.0]:
		ConceptKit.box(at, Vector3(thick, height, thick), Vector3(side * width / 2.0, 0, 0), look)
		ConceptKit.box(
			at, Vector3(thick + 0.3, 0.35, thick + 0.3), Vector3(side * width / 2.0, 0, 0), step_stone
		)
		ConceptKit.box(
			at, Vector3(thick + 0.24, 0.24, thick + 0.24), Vector3(side * width / 2.0, height, 0),
			step_stone
		)
		var from: Vector3 = Vector3(side * width / 2.0, height + 0.1, 0)
		ConceptKit.box(
			at, Vector3(thick * 0.9, width * 0.75, thick * 0.9), from, look, Vector3(0, 0, side * 45)
		)


func _portal(at: Node3D) -> void:
	_arch(at, 4.2, 3.2, 0.9, pale)
	ConceptKit.box(at, Vector3(4.6, 0.25, 2.0), Vector3(0, 0, 0.3), step_stone)
	# A tall oval, cut off by the frame.
	var swirl: MeshInstance3D = ConceptKit.tube(
		at, 1.62, 1.62, 0.1, Vector3(0, 2.45, 0), violet, Vector3(90, 0, 0), 30
	)
	swirl.scale = Vector3(1, 1, 1.35)
	ConceptKit.crystal(at, 1.1, Vector3(0, 5.6, 0), ConceptKit.glow("e08cff"))
	ConceptKit.lamp(at, Vector3(0, 2.0, 2.2), "b45cff", 1.5, 6.5)
	for side: float in [-1.0, 1.0]:
		_brazier(at, Vector3(side * 3.1, 0, 1.6))


func _brazier(at: Node3D, spot: Vector3) -> void:
	ConceptKit.tube(at, 0.2, 0.14, 0.9, spot, iron, Vector3.ZERO, 6)
	ConceptKit.tube(at, 0.2, 0.42, 0.3, spot + Vector3(0, 0.9, 0), iron, Vector3.ZERO, 8)
	ConceptKit.tube(at, 0.3, 0.0, 0.75, spot + Vector3(0, 1.15, 0), fire, Vector3.ZERO, 6)
	ConceptKit.lamp(at, spot + Vector3(0, 1.8, 0.3), "ff9a4a", 1.3, 4.5)


func _lantern(at: Node3D, spot: Vector3) -> void:
	ConceptKit.box(at, Vector3(0.14, 2.0, 0.14), spot, wood)
	ConceptKit.box(at, Vector3(0.7, 0.12, 0.12), spot + Vector3(0.28, 1.95, 0), wood)
	ConceptKit.box(at, Vector3(0.32, 0.4, 0.32), spot + Vector3(0.5, 1.45, 0), hot)
	ConceptKit.box(at, Vector3(0.42, 0.1, 0.42), spot + Vector3(0.5, 1.85, 0), iron)
	ConceptKit.lamp(at, spot + Vector3(0.5, 1.4, 0.3), "ffb45e", 1.1, 4.2)


func _window(at: Node3D, spot: Vector3, size: float = 0.6) -> void:
	ConceptKit.box(at, Vector3(size + 0.25, size * 1.5 + 0.2, 0.12), spot, step_stone)
	ConceptKit.box(at, Vector3(size, size * 1.4, 0.2), spot + Vector3(0, 0.12, 0), hot)
	ConceptKit.wedge(at, Vector3(size, size * 0.6, 0.2), spot + Vector3(0, 0.12 + size * 1.4, 0), hot)


func _door(at: Node3D, spot: Vector3) -> void:
	ConceptKit.box(at, Vector3(1.4, 2.0, 0.2), spot, step_stone)
	ConceptKit.box(at, Vector3(1.0, 1.9, 0.3), spot, planks)
	ConceptKit.box(at, Vector3(1.7, 0.2, 0.4), spot + Vector3(0, 2.0, 0), step_stone)


func _home(at: Node3D) -> void:
	# A square tower that still stands, with a hall built against it.
	ConceptKit.box(at, Vector3(3.2, 5.0, 3.2), Vector3(-1.6, 0, 0), slate)
	ConceptKit.box(at, Vector3(3.6, 0.3, 3.6), Vector3(-1.6, 4.8, 0), step_stone)
	ConceptKit.tube(
		at, 2.7, 0.0, 3.4, Vector3(-1.6, 5.1, 0), dark_roof, Vector3(0, 45, 0), 4
	)
	ConceptKit.box(at, Vector3(3.6, 2.5, 3.0), Vector3(1.7, 0, 0.1), slate)
	ConceptKit.roof(at, 3.6, 3.0, 2.4, Vector3(1.7, 2.5, 0.1), dark_roof, slate, 0.3)
	_door(at, Vector3(1.0, 0, 1.6))
	_window(at, Vector3(2.7, 0.9, 1.6))
	_window(at, Vector3(-2.3, 3.2, 1.6))
	_window(at, Vector3(-0.9, 3.2, 1.6))
	_window(at, Vector3(-1.6, 1.0, 1.6))
	_lantern(at, Vector3(3.6, 0, 2.6))


func _neighbour(at: Node3D) -> void:
	# A small house of new planks between two old pillars.
	ConceptKit.box(at, Vector3(3.4, 2.3, 3.0), Vector3.ZERO, planks)
	ConceptKit.roof(at, 3.4, 3.0, 2.8, Vector3(0, 2.3, 0), dark_roof, planks, 0.4)
	_door(at, Vector3(-0.7, 0, 1.5))
	_window(at, Vector3(0.9, 0.8, 1.5))
	ConceptKit.box(at, Vector3(0.6, 3.6, 0.6), Vector3(1.0, 2.2, -0.6), slate)
	for side: float in [-1.0, 1.0]:
		_pillar(at, Vector3(side * 2.6, 0, -0.6), 4.4 if side < 0.0 else 2.6)
	for i: int in 3:
		var pot: Vector3 = Vector3(0.4 + i * 0.5, 0, 2.0)
		ConceptKit.tube(at, 0.16, 0.22, 0.3, pot, copper, Vector3.ZERO, 8)
		ConceptKit.ball(at, Vector3.ONE * 0.4, pot + Vector3(0, 0.25, 0), moss)
	var resident: Node3D = ConceptKit.person(at, Vector3(-1.9, 0, 2.7), 20, "e07a4a", "fff1cf")
	ConceptKit.tube(resident, 0.4, 0.0, 0.8, Vector3(0, 1.4, 0), ConceptKit.plain("a8433f"))
	_lantern(at, Vector3(2.2, 0, 2.3))


func _pillar(at: Node3D, spot: Vector3, height: float) -> void:
	ConceptKit.box(at, Vector3(1.0, 0.4, 1.0), spot, step_stone)
	ConceptKit.tube(at, 0.42, 0.36, height, spot, pale, Vector3.ZERO, 8)
	if height > 4.0:
		ConceptKit.box(at, Vector3(0.95, 0.35, 0.95), spot + Vector3(0, height, 0), step_stone)
	else:
		ConceptKit.tube(at, 0.36, 0.1, 0.35, spot + Vector3(0, height, 0), pale, Vector3(0, 0, 14), 8)


func _smelter(at: Node3D) -> void:
	# A tall, narrow furnace with buttresses.
	ConceptKit.box(at, Vector3(2.4, 2.2, 2.4), Vector3.ZERO, slate)
	ConceptKit.tube(at, 1.7, 0.8, 1.2, Vector3(0, 2.2, 0), slate, Vector3(0, 45, 0), 4)
	ConceptKit.box(at, Vector3(1.0, 2.0, 1.0), Vector3(0, 3.2, 0), pale)
	ConceptKit.box(at, Vector3(1.3, 0.25, 1.3), Vector3(0, 5.1, 0), step_stone)
	ConceptKit.box(at, Vector3(0.7, 0.08, 0.7), Vector3(0, 5.32, 0), fire)
	for side: float in [-1.0, 1.0]:
		ConceptKit.box(at, Vector3(0.5, 2.6, 0.6), Vector3(side * 1.3, 0, 1.0), pale)
		ConceptKit.wedge(at, Vector3(0.5, 0.5, 0.6), Vector3(side * 1.3, 2.6, 1.0), step_stone)
	ConceptKit.box(at, Vector3(1.0, 1.0, 0.2), Vector3(0, 0.3, 1.15), fire)
	ConceptKit.wedge(at, Vector3(1.0, 0.6, 0.2), Vector3(0, 1.3, 1.15), fire)
	ConceptKit.box(at, Vector3(0.5, 0.6, 0.3), Vector3(0, 0.3, 1.15), hot)
	ConceptKit.box(at, Vector3(0.8, 0.3, 1.5), Vector3(0, 0, 2.0), pale)
	ConceptKit.box(at, Vector3(0.36, 0.06, 1.5), Vector3(0, 0.28, 2.0), fire)
	ConceptKit.lamp(at, Vector3(0, 1.4, 2.9), "ff8a3a", 1.5, 5.0)
	ConceptKit.rocks(at, Vector3(-1.9, 0, 2.3), slate, copper)
	ConceptKit.ingots(at, Vector3(1.7, 0, 2.4), copper)
	ConceptKit.smoke(at, Vector3(0, 5.5, 0), ConceptKit.plain("8c8fb8"))


func _forge(at: Node3D) -> void:
	# Under a cloth between two old pillars.
	_pillar(at, Vector3(-2.2, 0, -1.4), 3.4)
	_pillar(at, Vector3(2.2, 0, -1.4), 3.4)
	var cloth: ShaderMaterial = ConceptKit.cells("a8433f", "93383a", Vector2(0.5, 4.0))
	ConceptKit.box(at, Vector3(4.6, 0.1, 1.9), Vector3(0, 2.85, -0.7), cloth, Vector3(20, 0, 0))
	for side: float in [-1.0, 1.0]:
		ConceptKit.box(at, Vector3(0.14, 2.4, 0.14), Vector3(side * 2.1, 0, 0.1), wood)
	ConceptKit.tube(at, 1.0, 0.95, 0.9, Vector3(-0.8, 0, 0.9), pale, Vector3.ZERO, 8)
	ConceptKit.tube(at, 0.75, 0.7, 0.14, Vector3(-0.8, 0.86, 0.9), fire, Vector3.ZERO, 8)
	ConceptKit.tube(at, 0.35, 0.2, 0.3, Vector3(-0.8, 0.95, 0.9), hot, Vector3.ZERO, 6)
	ConceptKit.lamp(at, Vector3(-0.8, 1.9, 1.5), "ff8a3a", 1.5, 5.0)
	ConceptKit.anvil(at, Vector3(1.2, 0, 1.5), 12, steel, wood)
	ConceptKit.barrel(at, Vector3(2.5, 0, 1.0), wood, iron)
	ConceptKit.tube(at, 0.3, 0.3, 0.04, Vector3(2.5, 1.0, 1.0), ConceptKit.plain("6fa8e0"))
	ConceptKit.box(at, Vector3(1.6, 0.8, 0.14), Vector3(-3.2, 0, 0.5), wood)
	for x: float in [-3.75, -3.2, -2.65]:
		ConceptKit.sword(at, Vector3(x, 0.1, 0.9), Vector3(-16, 0, 0), steel, copper)


func _enchanting(at: Node3D) -> void:
	# An altar in front of a broken window arch.
	var frame: Node3D = ConceptKit.group(at, Vector3(0, 0, -1.6))
	_arch(frame, 3.0, 2.0, 0.5, pale)
	ConceptKit.tube(at, 2.0, 2.0, 0.14, Vector3.ZERO, step_stone, Vector3.ZERO, 8)
	ConceptKit.ring(at, 1.55, 0.14, Vector3(0, 0.16, 0), green)
	ConceptKit.box(at, Vector3(1.7, 0.85, 0.9), Vector3(0, 0.14, 0), pale)
	ConceptKit.box(at, Vector3(2.0, 0.16, 1.1), Vector3(0, 0.99, 0), step_stone)
	ConceptKit.book(at, Vector3(0, 1.13, 0.05), iron, ConceptKit.plain("fff3d0"))
	ConceptKit.crystal(at, 1.1, Vector3(0, 2.2, -0.9), green)
	for side: float in [-1.0, 1.0]:
		ConceptKit.crystal(at, 0.6, Vector3(side * 1.1, 1.9, -0.6), green, Vector3(0, 0, side * -14))
		ConceptKit.tube(at, 0.1, 0.1, 0.35, Vector3(side * 0.8, 1.15, 0.2), ConceptKit.plain("fff3d0"))
	ConceptKit.lamp(at, Vector3(0, 2.0, 0.9), "4dffb8", 1.3, 4.8)


func _storage(at: Node3D) -> void:
	# A corner of the old wall, with goods stacked under a lantern.
	ConceptKit.box(at, Vector3(4.6, 2.4, 0.6), Vector3(0, 0, -1.6), slate)
	ConceptKit.box(at, Vector3(1.6, 1.0, 0.6), Vector3(1.5, 2.4, -1.6), slate)
	ConceptKit.box(at, Vector3(0.6, 1.7, 2.4), Vector3(2.3, 0, -0.3), slate)
	ConceptKit.crate(at, 1.0, Vector3(-1.6, 0, -0.7), 0, planks, wood)
	ConceptKit.crate(at, 0.8, Vector3(-0.6, 0, -0.8), 10, planks, wood)
	ConceptKit.crate(at, 0.7, Vector3(-1.5, 1.0, -0.7), 20, planks, wood)
	ConceptKit.chest(at, Vector3(-1.0, 0, 0.9), 8, wood, copper)
	ConceptKit.chest(at, Vector3(0.8, 0, 0.7), -8, wood, steel)
	ConceptKit.barrel(at, Vector3(0.6, 0, -0.7), wood, iron)
	ConceptKit.barrel(at, Vector3(1.5, 0, -0.7), wood, iron)
	_lantern(at, Vector3(-2.6, 0, 0.6))


func _tree(spot: Vector3, size: float) -> void:
	var at: Node3D = ConceptKit.group(self, spot, spot.x * 40)
	at.scale = Vector3.ONE * size
	var needles: ShaderMaterial = ConceptKit.plain("2f5a5a")
	ConceptKit.tube(at, 0.3, 0.24, 1.2, Vector3.ZERO, wood, Vector3.ZERO, 7)
	for i: int in 4:
		var radius: float = 1.6 - i * 0.34
		ConceptKit.tube(at, radius, 0.12, 1.7, Vector3(0, 0.9 + i * 0.95, 0), needles, Vector3.ZERO, 7)


func _ruins() -> void:
	# The outer wall, broken at uneven heights.
	var heights: Array[float] = [3.6, 2.8, 4.4, 1.6, 0.9, 3.0, 3.8, 1.4, 2.2, 3.4]
	for i: int in heights.size():
		var x: float = -12.2 + i * 2.7
		if absf(x) > 3.6:
			ConceptKit.box(self, Vector3(2.7, 1.2 + heights[i], 0.8), Vector3(x, 0, -11.8), slate)
	for i: int in 4:
		for side: float in [-1.0, 1.0]:
			var height: float = 1.4 + fposmod(i * 1.7 + side, 2.4)
			ConceptKit.box(self, Vector3(0.8, height, 2.6), Vector3(side * 13.6, 0, -3.4 + i * 3), slate)
	# Two rows of pillars lead to the stair.
	_pillar(self, Vector3(-3.6, 0.1, -2.2), 4.6)
	_pillar(self, Vector3(3.6, 0.1, -2.2), 4.6)
	_pillar(self, Vector3(-2.6, 0.1, 7.2), 1.3)
	_pillar(self, Vector3(2.8, 0.1, 7.2), 2.1)
	ConceptKit.tube(self, 0.36, 0.42, 3.4, Vector3(-9.6, 0.5, 6.6), pale, Vector3(0, 24, -90), 8)
	# A campfire in the middle, with a log to sit on.
	for i: int in 8:
		var angle: float = TAU * i / 8.0
		var spot: Vector3 = Vector3(-0.4 + cos(angle) * 0.62, 0.1, 0.6 + sin(angle) * 0.62)
		ConceptKit.tube(self, 0.22, 0.15, 0.28, spot, pale, Vector3.ZERO, 6)
	ConceptKit.tube(self, 0.36, 0.0, 0.95, Vector3(-0.4, 0.1, 0.6), fire, Vector3.ZERO, 6)
	ConceptKit.lamp(self, Vector3(-0.4, 1.5, 0.9), "ff9a4a", 1.4, 5.5)
	ConceptKit.tube(self, 0.24, 0.24, 1.7, Vector3(-1.2, 0.34, 2.4), wood, Vector3(0, 0, -90), 8)
	for spot: Vector3 in [
		Vector3(-12.4, 0.1, 4.6), Vector3(-2, 0.1, 4.8), Vector3(9.2, 0.1, 6.6),
		Vector3(12.2, 0.1, 4.2), Vector3(-6.4, 0.1, 7.6), Vector3(3.6, 1.2, -10.4)
	] as Array[Vector3]:
		ConceptKit.ball(self, Vector3(1.5, 0.5, 1.1), spot - Vector3(0, 0.1, 0), moss)
		ConceptKit.ball(self, Vector3(0.8, 0.5, 0.8), spot + Vector3(0.6, -0.1, 0.4), moss)
	for spot: Vector3 in [
		Vector3(-16, 1.1, -13), Vector3(-10.5, 1.2, -15), Vector3(-4.4, 1.3, -14.6),
		Vector3(3.4, 1.2, -15), Vector3(9, 1.3, -14.4), Vector3(15.8, 1.2, -12.6),
		Vector3(-16.6, 1.0, -6), Vector3(16.8, 1.1, -5), Vector3(-16.2, 1.2, 2),
		Vector3(16.4, 1.0, 2.6), Vector3(-15, 1.0, 9), Vector3(14.6, 1.2, 10), Vector3(7.6, 0.9, 11)
	] as Array[Vector3]:
		_tree(Vector3(spot.x, 0, spot.z), spot.y)
