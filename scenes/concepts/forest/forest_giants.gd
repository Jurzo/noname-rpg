extends ForestConcept
## Rough version C: giant old trees that shut out the sky, with pools of sunlight.

const SUN_PITCH: float = 62.0
const SUN_YAW: float = -30.0

var bark: ShaderMaterial = ConceptKit.cells("6e4a44", "5c3d3a", Vector2(0.45, 1.6), 0.4)
var dark_bark: ShaderMaterial = ConceptKit.cells("4a4a5a", "3e3f50", Vector2(0.45, 1.6), 0.4)
var moss: ShaderMaterial = ConceptKit.plain("4fae7a")
var cut: ShaderMaterial = ConceptKit.plain("e8c08a")
var stone: ShaderMaterial = ConceptKit.cells("a8a898", "959688", Vector2(0.5, 0.3))
var fern: ShaderMaterial = ConceptKit.plain("5cc08a")
var dark_fern: ShaderMaterial = ConceptKit.plain("3f8a8a")


func build() -> void:
	light(SUN_PITCH, SUN_YAW, "ffe6b0", 1.1, "8a90e0", 0.6, "2a2a40")
	floor_of("a5794f", "966c48", "4a4668", "423f5f")
	var trodden: ShaderMaterial = ConceptKit.ground("6fae62", "62a05a", Vector2(1.2, 1.2), 0.55)
	portal(Vector3(-11.4, 0, -3.6), 12, stone)
	path([
		Vector3(-11, 0, -1.4), Vector3(-7, 0, 1.4), Vector3(-1.5, 0, 0.4), Vector3(3.5, 0, 1.8),
		Vector3(8, 0, 0.8), Vector3(11, 0, -1.6)
	], 1.0, trodden)
	stone_to_gather(Vector3(-5.6, 0, 6.6))
	copper_to_gather(Vector3(-1.4, 0, 6.4))
	_sapling(Vector3(-9.4, 0, 6.4))
	_sapling(Vector3(0.8, 0, -3.8))
	_giant(Vector3(-5.2, 0, -8.4), 2.0, bark)
	_giant(Vector3(-17.4, 0, 2.4), 1.7, bark)
	_giant(Vector3(4.4, 0, -10.6), 2.2, dark_bark)
	_giant(Vector3(17.4, 0, 3.4), 2.0, dark_bark)
	_hollow(Vector3(12, 0, -6))
	_fallen()
	_pond()
	enemy(Vector3(6.6, 0, 3.2), -40, 1.0, "d8407c", "fff0a0")
	enemy(Vector3(9.6, 0, 2.4), -25, 1.0, "d8407c", "fff0a0")
	enemy(Vector3(11.2, 0, -1.4), -20, 1.5, "a82c68", "fff0a0")
	show_off(Vector3(-7, 0, 1), 2.0)
	for at: Vector3 in spots(Rect2(-22, -16, 24, 32), 2.7, 6, 2.6):
		if random.randf() < 0.4:
			_mushroom(at, random.randf_range(0.7, 1.3), "f0a040", "ffc870")
		else:
			_fern(at, fern)
	for at: Vector3 in spots(Rect2(2, -16, 20, 32), 2.4, 8, 3.0):
		if random.randf() < 0.35:
			_mushroom(at, random.randf_range(1.0, 1.9), "7a4fa8", "9a6cc8")
		else:
			_fern(at, dark_fern)
	# The roof of leaves, open over the entrance and nearly closed over the wild.
	random.seed = 21
	for i: int in 46:
		var x: float = random.randf_range(-24, 26)
		var size: float = random.randf_range(2.5, 4.5) + maxf(0.0, x * 0.1)
		shade(Vector3(size, 0.6, size * 0.8), Vector3(x, 0, random.randf_range(-20, 20)), SUN_PITCH, SUN_YAW)


## A trunk as wide as a house, cut off above the picture, on spread roots.
func _giant(at: Vector3, wide: float, look: Material) -> void:
	clear(at, wide * 2.4)
	ConceptKit.tube(self, wide * 1.25, wide * 0.95, 2.2, at, look, Vector3.ZERO, 11)
	ConceptKit.tube(self, wide * 0.95, wide * 0.8, 13.0, at + Vector3(0, 2.2, 0), look, Vector3.ZERO, 11)
	for i: int in 7:
		var turned: Vector3 = Vector3(0, i * 51.4 + 12, 113)
		var spot: Vector3 = at + Vector3(0, wide * 0.95, 0)
		ConceptKit.tube(self, wide * 0.5, 0.14, wide * 2.5, spot, look, turned, 7)
	for i: int in 3:
		var angle: float = deg_to_rad(40 + i * 45)
		var spot: Vector3 = at + Vector3(cos(angle), 0, sin(angle)) * wide * 0.95
		ConceptKit.ball(self, Vector3(1.5, 0.35, 1.3), spot + Vector3(0, 2.4 + i * 1.1, 0), moss)


## A place of interest: a dead giant, broken off and hollow, with a lit mouth.
func _hollow(at: Vector3) -> void:
	clear(at, 5.4)
	ConceptKit.tube(self, 3.0, 2.3, 3.6, at, dark_bark, Vector3.ZERO, 11)
	for i: int in 9:
		var angle: float = TAU * i / 9.0
		var spot: Vector3 = at + Vector3(cos(angle), 0, sin(angle)) * 1.95 + Vector3(0, 3.4, 0)
		ConceptKit.tube(self, 0.75, 0.0, 1.2 + 0.7 * (i % 3), spot, dark_bark, Vector3.ZERO, 5)
	ConceptKit.disc(self, 1.8, at + Vector3(0, 3.6, 0), 0.02, ConceptKit.plain("141a28"))
	for i: int in 8:
		var turned: Vector3 = Vector3(0, i * 45 + 22, 112)
		ConceptKit.tube(self, 0.95, 0.14, 5.0, at + Vector3(0, 1.8, 0), dark_bark, turned, 7)
	ConceptKit.ball(self, Vector3(2.2, 2.8, 1.4), at + Vector3(-0.3, 0.1, 2.5), ConceptKit.plain("141a28"))
	for x: float in [-0.75, 0.15]:
		ConceptKit.ball(self, Vector3(0.4, 0.3, 0.2), at + Vector3(x, 1.7, 3.15), ConceptKit.glow("ff5a9a"))
	ConceptKit.lamp(self, at + Vector3(-0.3, 1.6, 4.2), "ff5a9a", 1.0, 4.2)


## A tree to gather: young, straight and bright, standing in the sun.
func _sapling(at: Vector3) -> void:
	show_off(at, 1.6)
	clear(at, 2.0)
	ConceptKit.tube(self, 0.3, 0.22, 2.0, at, cut, Vector3.ZERO, 7)
	ConceptKit.ball(self, Vector3(2.0, 1.7, 2.0), at + Vector3(0, 1.4, 0), ConceptKit.plain("d8e850"))
	ConceptKit.ball(self, Vector3(1.3, 1.1, 1.3), at + Vector3(0.3, 2.5, 0.1), ConceptKit.plain("ecf47a"))


func _mushroom(at: Vector3, size: float, hex: String, spots_hex: String) -> void:
	ConceptKit.tube(self, 0.24 * size, 0.17 * size, 1.1 * size, at, cut, Vector3.ZERO, 8)
	ConceptKit.dome(self, 0.85 * size, 0.6 * size, at + Vector3(0, size, 0), ConceptKit.plain(hex))
	for i: int in 3:
		var angle: float = i * 2.1 + at.x
		var spot: Vector3 = Vector3(cos(angle) * 0.42, 1.36, sin(angle) * 0.42) * size
		ConceptKit.ball(self, Vector3(0.3, 0.16, 0.3) * size, at + spot, ConceptKit.plain(spots_hex))


func _fern(at: Vector3, look: Material) -> void:
	for i: int in 6:
		ConceptKit.tube(self, 0.2, 0.0, 1.0, at, look, Vector3(0, i * 60 + at.x * 20, 52), 4)


## A fallen giant along the front, to step over from one half into the other.
func _fallen() -> void:
	var from: Vector3 = Vector3(9.5, 1.1, 8.6)
	ConceptKit.tube(self, 1.2, 1.0, 6.5, from, dark_bark, Vector3(0, 10, 90), 11)
	ConceptKit.tube(self, 0.95, 0.95, 0.06, from + Vector3(-6.4, 0, 1.1), cut, Vector3(0, 10, 90), 11)
	clear(from + Vector3(-1.5, 0, 0), 2.4)
	clear(from + Vector3(-5, 0, 0.8), 2.4)
	for i: int in 3:
		var spot: Vector3 = from + Vector3(-1.2 - i * 2.0, 0.85, 0.2 + i * 0.35)
		ConceptKit.ball(self, Vector3(1.7, 0.4, 1.4), spot, moss)


func _pond() -> void:
	var water: ShaderMaterial = ConceptKit.ground("1f4668", "2f6a8a", Vector2(1.8, 0.7), 0.62)
	var parts: Array[Vector3] = [Vector3(5.2, -4.6, 1.9), Vector3(6.6, -5.4, 1.6), Vector3(4.2, -5.8, 1.5)]
	for part: Vector3 in parts:
		var at: Vector3 = Vector3(part.x, 0, part.y)
		ConceptKit.disc(self, part.z, at, 0.03, water)
		clear(at, part.z + 0.4)