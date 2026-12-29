extends ForestConcept
## Rough version B: white birches with wide red crowns, in clear autumn light.

var bark: ShaderMaterial = ConceptKit.cells("f6f0ea", "4a3b48", Vector2(0.5, 0.2), 0.14)
var black_bark: ShaderMaterial = ConceptKit.cells("3a2a40", "2c2034", Vector2(0.5, 0.2), 0.3)
var ruin: ShaderMaterial = ConceptKit.cells("efe2e6", "d9c8d2", Vector2(0.9, 0.45), 0.4)
var dark_ruin: ShaderMaterial = ConceptKit.cells("a893b0", "927e9e", Vector2(0.9, 0.45), 0.4)


func build() -> void:
	light(56, -32, "fff0e6", 0.95, "b9a0f0", 0.5, "c98a98")
	floor_of("e0a9a0", "d4938f", "7a4468", "6b3a5e")
	var trodden: ShaderMaterial = ConceptKit.ground("f7ead6", "ecd9c4", Vector2(1.2, 1.2), 0.55)
	portal(Vector3(-11, 0, -5), 10, ruin)
	path([
		Vector3(-11, 0, -2.5), Vector3(-7.5, 0, 0.6), Vector3(-2, 0, 0), Vector3(3, 0, 2),
		Vector3(8, 0, 0.6), Vector3(11.4, 0, -2.4)
	], 1.05, trodden)
	stone_to_gather(Vector3(-4.4, 0, 6.4))
	copper_to_gather(Vector3(0.2, 0, 7.0))
	_golden(Vector3(-8.6, 0, 6.0))
	_golden(Vector3(-4.0, 0, -5.4))
	_arch()
	enemy(Vector3(6.4, 0, 3.6), -40, 1.0, "f3ead0", "e0203a")
	enemy(Vector3(9.6, 0, 3.4), -25, 1.0, "f3ead0", "e0203a")
	enemy(Vector3(11.4, 0, -1.6), -20, 1.5, "f3ead0", "e0203a")
	show_off(Vector3(-7, 0, 1), 2.2)
	for at: Vector3 in spots(Rect2(-26, -26, 28, 44), 4.7, 5, 5.0):
		_birch(at, random.randf_range(0.9, 1.15), false)
	for at: Vector3 in spots(Rect2(3.5, -26, 26, 44), 3.5, 12, 6.0):
		_birch(at, random.randf_range(1.0, 1.3), true)
	_leaves()


## Two or three flat crowns on a thin trunk. Wild ones are black and thorny.
func _birch(at: Vector3, size: float, wild: bool) -> void:
	var made: Node3D = ConceptKit.group(self, at, random.randf() * 360.0)
	made.scale = Vector3.ONE * size
	var dark: ShaderMaterial = ConceptKit.plain("8a1f4a" if wild else "d93a50")
	var pale: ShaderMaterial = ConceptKit.plain("a62a50" if wild else "f2606a")
	var lean: Vector3 = Vector3(9, 0, 7) if wild else Vector3(2, 0, 3)
	ConceptKit.tube(made, 0.26, 0.16, 4.4, Vector3.ZERO, black_bark if wild else bark, lean, 7)
	ConceptKit.ball(made, Vector3(3.6, 0.9, 3.2), Vector3(0.3, 2.6, 0), dark)
	ConceptKit.ball(made, Vector3(2.8, 0.9, 2.6), Vector3(-0.5, 3.4, 0.4), dark)
	ConceptKit.ball(made, Vector3(2.0, 0.8, 1.9), Vector3(0.1, 4.2, 0), pale)
	if wild:
		for i: int in 5:
			var turned: Vector3 = Vector3(0, i * 72, 68)
			ConceptKit.tube(made, 0.13, 0.0, 1.5, Vector3(0, 0.1, 0), black_bark, turned, 5)


## A tree to gather: a round golden crown, the only yellow one.
func _golden(at: Vector3) -> void:
	show_off(at, 1.8)
	clear(at, 2.2)
	ConceptKit.tube(self, 0.36, 0.28, 2.2, at, bark, Vector3.ZERO, 7)
	ConceptKit.ball(self, Vector3(2.4, 1.5, 2.3), at + Vector3(0, 1.5, 0), ConceptKit.plain("ffc63a"))
	ConceptKit.ball(self, Vector3(1.6, 1.1, 1.6), at + Vector3(0.1, 2.5, 0), ConceptKit.plain("ffdc62"))


## A place of interest: a broken white gate, overgrown with thorns.
func _arch() -> void:
	var at: Node3D = ConceptKit.group(self, Vector3(12.4, 0, -5.2), -16)
	show_off(at.position, 3.0)
	clear(at.position, 4.6)
	ConceptKit.box(at, Vector3(7.4, 0.3, 3.4), Vector3.ZERO, dark_ruin)
	ConceptKit.box(at, Vector3(5.6, 0.3, 2.4), Vector3(0, 0.3, 0), dark_ruin)
	for x: float in [-2.1, 2.1]:
		ConceptKit.box(at, Vector3(1.0, 4.0 if x < 0 else 2.7, 1.0), Vector3(x, 0.6, 0), dark_ruin)
	ConceptKit.box(at, Vector3(3.4, 0.8, 1.2), Vector3(-1.2, 4.6, 0), dark_ruin)
	ConceptKit.box(at, Vector3(1.6, 0.8, 1.1), Vector3(2.9, 0.0, 2.0), dark_ruin, Vector3(0, 34, 12))
	ConceptKit.crystal(at, 1.3, Vector3(0, 1.3, 0), ConceptKit.glow("ff5a8a"))
	ConceptKit.lamp(at, Vector3(0, 1.8, 0.8), "ff4a7a", 1.0, 4.4)
	for i: int in 9:
		var turned: Vector3 = Vector3(0, i * 47, 48 + 8 * (i % 3))
		var spot: Vector3 = Vector3(-3.4 + i * 0.85, 0, 1.6 if i % 2 == 0 else -1.6)
		ConceptKit.tube(at, 0.16, 0.0, 1.9, spot, black_bark, turned, 5)


func _leaves() -> void:
	random.seed = 3
	var red: ShaderMaterial = ConceptKit.plain("d93a50")
	var gold: ShaderMaterial = ConceptKit.plain("f2935a")
	for i: int in 260:
		var at: Vector3 = Vector3(random.randf_range(-20, 4), 0, random.randf_range(-14, 14))
		ConceptKit.disc(self, random.randf_range(0.08, 0.2), at, 0.035, red if i % 3 else gold)