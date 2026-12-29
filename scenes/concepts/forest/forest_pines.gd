extends ForestConcept
## Rough version A: a cold pine forest by a stream, on a pale, misty morning.

var trunk: ShaderMaterial = ConceptKit.plain("6a5a5c")
var dead: ShaderMaterial = ConceptKit.plain("8b8794")
var stone: ShaderMaterial = ConceptKit.cells("8c98a6", "7a8796", Vector2(0.5, 0.3))
var dark_stone: ShaderMaterial = ConceptKit.cells("4b5a70", "3f4d63", Vector2(0.5, 0.3))


func build() -> void:
	light(48, -36, "f2f6ff", 0.85, "8fb4e6", 0.55, "7fb0ac")
	floor_of("9cc9b4", "8bbba9", "4a7580", "406874")
	var trodden: ShaderMaterial = ConceptKit.ground("dcd9c6", "cbc9b8", Vector2(1.2, 1.2), 0.55)
	portal(Vector3(-11.5, 0, -4.5), 14, stone)
	path([
		Vector3(-11, 0, -2), Vector3(-7, 0, 1), Vector3(-1, 0, 1.6), Vector3(4, 0, 0.6),
		Vector3(9, 0, -1.6), Vector3(12, 0, -3.4)
	], 1.0, trodden)
	_stream()
	stone_to_gather(Vector3(-5.2, 0, 6.2))
	copper_to_gather(Vector3(-1.2, 0, 6.6))
	_young(Vector3(-8.4, 0, 6.0))
	_young(Vector3(-5.6, 0, -4.4))
	_den()
	enemy(Vector3(8.2, 0, 1.4), -40, 1.0, "d8483c", "fff0a0")
	enemy(Vector3(11.4, 0, 1.8), -20, 1.0, "d8483c", "fff0a0")
	enemy(Vector3(10.4, 0, -2.0), -30, 1.5, "a8303a", "fff0a0")
	show_off(Vector3(-7, 0, 1), 2.6)
	for at: Vector3 in spots(Rect2(-26, -24, 28, 42), 4.4, 4, 4.5):
		_pine(at, random.randf_range(0.85, 1.15), false)
	for at: Vector3 in spots(Rect2(5, -24, 24, 42), 2.9, 9, 5.0):
		if random.randf() < 0.22:
			_dead_tree(at)
		else:
			_pine(at, random.randf_range(1.05, 1.5), true)


## A pine that nobody can gather: dark, cool and pointed.
func _pine(at: Vector3, size: float, wild: bool) -> void:
	var made: Node3D = ConceptKit.group(self, at, random.randf() * 90.0)
	made.scale = Vector3(size * (0.85 if wild else 1.0), size, size * (0.85 if wild else 1.0))
	var needles: ShaderMaterial = ConceptKit.plain("234b5e" if wild else "2f7a78")
	var tip: ShaderMaterial = ConceptKit.plain("2d5a6c" if wild else "4a9a90")
	ConceptKit.tube(made, 0.3, 0.24, 1.2, Vector3.ZERO, trunk, Vector3.ZERO, 7)
	for i: int in 4:
		var wide: float = 1.55 - i * 0.33
		var look: Material = tip if i == 3 else needles
		ConceptKit.tube(made, wide, wide * 0.15, 1.75, Vector3(0, 0.8 + i * 0.95, 0), look, Vector3.ZERO, 8)


## A tree to gather: small, pale green, with a light trunk.
func _young(at: Vector3) -> void:
	show_off(at, 1.6)
	clear(at, 2.0)
	var needles: ShaderMaterial = ConceptKit.plain("d3e27a")
	ConceptKit.tube(self, 0.3, 0.24, 1.3, at, ConceptKit.plain("e3b27a"), Vector3.ZERO, 7)
	for i: int in 3:
		var wide: float = 1.15 - i * 0.28
		var spot: Vector3 = at + Vector3(0, 1.0 + i * 0.75, 0)
		ConceptKit.tube(self, wide, wide * 0.15, 1.3, spot, needles, Vector3.ZERO, 8)


func _dead_tree(at: Vector3) -> void:
	ConceptKit.tube(self, 0.34, 0.05, 5.2, at, dead, Vector3(random.randf_range(-8, 8), 0, 6), 6)
	for i: int in 5:
		var turned: Vector3 = Vector3(0, i * 75, 62)
		var spot: Vector3 = at + Vector3(0, 1.4 + i * 0.6, 0)
		ConceptKit.tube(self, 0.1, 0.02, 1.4 - i * 0.15, spot, dead, turned, 5)


func _stream() -> void:
	var water: ShaderMaterial = ConceptKit.ground("4f9fc4", "8fd0e0", Vector2(1.6, 0.7), 0.62)
	var bed: Array[Vector3] = [
		Vector3(0.5, 0, -26), Vector3(3.4, 0, -13), Vector3(1.6, 0, -6), Vector3(3.6, 0, 1),
		Vector3(2.2, 0, 7), Vector3(5, 0, 14), Vector3(4, 0, 26)
	]
	for i: int in bed.size() - 1:
		var length: float = bed[i].distance_to(bed[i + 1])
		for step: int in ceili(length / 0.5):
			var at: Vector3 = bed[i].lerp(bed[i + 1], step * 0.5 / length)
			ConceptKit.disc(self, 1.15 + 0.2 * sin(at.z * 1.7), at, 0.03, water)
			clear(at, 1.9)
	# A log to cross on.
	for z: float in [0.35, 0.95, 1.55]:
		ConceptKit.tube(self, 0.3, 0.3, 4.4, Vector3(5.6, 0.18, z), trunk, Vector3(0, 6, 90), 8)
	for at: Vector3 in [Vector3(0.8, 0, -3), Vector3(4.9, 0, 4), Vector3(0.6, 0, 9.4)] as Array[Vector3]:
		ConceptKit.tube(self, 0.7, 0.35, 0.6, at, dark_stone, Vector3.ZERO, 6)


## A place of interest: tall leaning stones around a cold fire.
func _den() -> void:
	var middle: Vector3 = Vector3(12.6, 0, -4.6)
	show_off(middle, 2.6)
	clear(middle, 4.4)
	ConceptKit.disc(self, 3.4, middle, 0.025, ConceptKit.plain("2c4356"))
	for i: int in 7:
		var angle: float = deg_to_rad(150 + i * 40)
		var out: Vector3 = Vector3(cos(angle), 0, sin(angle))
		var lean: Vector3 = Vector3(-out.z * 14, 0, out.x * 14)
		ConceptKit.tube(self, 0.75, 0.18, 2.8 + 0.7 * (i % 3), middle + out * 3.3, dark_stone, lean, 5)
	ConceptKit.tube(self, 0.5, 0.0, 1.1, middle, ConceptKit.glow("8ff0ff"), Vector3.ZERO, 6)
	ConceptKit.lamp(self, middle + Vector3(0, 1.4, 0), "6fd8ff", 1.0, 4.6)