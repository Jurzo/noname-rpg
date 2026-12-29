extends HubConcept
## Rough version B: a flooded cave of pale, rounded dripstone. The water glows, and
## daylight falls through a hole in the ceiling.

const WALL: float = 2.7

var room: Array[Vector3] = [
	Vector3(-9.5, -3.5, 4.8), Vector3(-2, -2.5, 6.0), Vector3(6, -2, 6.4), Vector3(12, 1.5, 4.4),
	Vector3(-7, 4, 4.4), Vector3(1.5, 4, 4.6), Vector3(18, 4, 3.0), Vector3(-15, 7, 3.0),
	Vector3(-20, 9, 3.0)
]
var pools: Array[Vector3] = [
	Vector3(7.6, -4.4, 3.4), Vector3(4.4, -5.0, 2.4), Vector3(10.8, -2.4, 2.2),
	Vector3(-4.0, 5.2, 1.9), Vector3(-6.0, 5.8, 1.7), Vector3(-4.4, -5.4, 1.5)
]
var noise: FastNoiseLite = FastNoiseLite.new()
var mint: ShaderMaterial = CaveKit.gem("1c9c94", "4fe6c4", "d4fff0")
var dripstone: ShaderMaterial = ConceptKit.plain("c3cdb8")
var stone: ShaderMaterial = ConceptKit.plain("a9b7a8")


func build() -> void:
	noise.seed = 11
	noise.frequency = 0.12
	light(58, -30, "b4dcd8", 0.42, "5a93a8", 0.36, "06161c")
	CaveKit.terrain(self, Vector2(30, 24), 0.3, _height, 0.0, CaveKit.rock({
		"ground": Color("8fa596"), "ground_other": Color("9db3a2"),
		"wall": Color("738f8c"), "wall_other": Color("64807f"),
		"cap": Color("0a2229"), "cap_from": WALL - 0.12, "patch_size": 3.0, "layer": 0.9,
		"deep": Color("2fa89c"), "deep_at": 0.8
	}))
	var glowing: ShaderMaterial = CaveKit.water("0f7f8a", "22b8ac", "8ff5da")
	ConceptKit.box(self, Vector3(60, 0.02, 48), Vector3(0, -0.2, 0), glowing)
	for pool: Vector3 in pools:
		ConceptKit.lamp(self, Vector3(pool.x, 1.2, pool.y), "3fe8d0", 1.1, pool.z + 3.0)
	CaveKit.portal(self, Vector3(-9.5, 0, -4.4), 16, stone)
	# Crystals stand in the water like reeds.
	CaveKit.cluster(self, 4.6, Vector3(8.4, -0.6, -5.6), mint, 9, 24)
	CaveKit.cluster(self, 2.8, Vector3(5.0, -0.6, -5.6), mint, 7, 24)
	CaveKit.cluster(self, 2.2, Vector3(11.4, -0.6, -2.8), mint, 6, 24)
	CaveKit.cluster(self, 1.8, Vector3(-5.8, -0.6, 5.9), mint, 6, 24)
	CaveKit.cluster(self, 1.8, Vector3(-4.4, -0.6, -5.8), mint, 6, 24)
	for spot: Vector3 in [
		Vector3(0.4, 2.6, -7.0), Vector3(1.8, 1.7, -7.2), Vector3(-13.4, 2.4, -1.4),
		Vector3(14.6, 2.6, -0.6), Vector3(13.6, 1.4, -1.4), Vector3(-1.2, 1.2, 1.2),
		Vector3(6.4, 1.5, 5.8), Vector3(5.2, 2.4, 6.4), Vector3(-10.8, 1.6, 5.0)
	] as Array[Vector3]:
		_stalagmite(Vector3(spot.x, 0, spot.z), spot.y)
	_daylight(Vector3(-1.6, 0, -2.6))
	CaveKit.iron(self, Vector3(-9.4, 0, 2.6), 10)
	CaveKit.iron(self, Vector3(12.4, 0, 2.2), -30)
	var rose: ShaderMaterial = CaveKit.gem("c23a78", "ff7fb0", "ffe0ec")
	CaveKit.crystal(self, Vector3(3.4, 0, 6.0), rose, "ff9cc4")
	CaveKit.crystal(self, Vector3(3.0, 0, -2.6), rose, "ff9cc4")
	CaveKit.enemy(self, Vector3(6.2, 0, 1.6), -80)
	CaveKit.enemy(self, Vector3(9.6, 0, 3.2), -60)
	CaveKit.player_light(self, player.position)


func _height(x: float, z: float) -> float:
	var out: float = CaveKit.outside(room, x, z) + noise.get_noise_2d(x, z) * 1.4
	var step: float = maxf(0.0, out) / 0.9
	var wall: float = 0.9 * (floorf(step) + smoothstep(0.0, 0.6, step - floorf(step)))
	# Each pool lies behind a low rim of its own.
	var pool: float = CaveKit.outside(pools, x, z) + noise.get_noise_2d(x * 3.0, z * 3.0) * 0.5
	var rim: float = 0.2 * exp(-pow((pool - 0.25) / 0.2, 2.0))
	return minf(WALL, wall) + rim - 0.8 * smoothstep(0.0, -0.7, pool)


## Dripped stone: rounded rings that get narrower.
func _stalagmite(at: Vector3, height: float) -> void:
	var rings: int = ceili(height / 0.45)
	for i: int in rings:
		var width: float = (0.5 + height * 0.3) * (1.0 - float(i) / rings) + 0.22
		ConceptKit.ball(self, Vector3(width, 0.85, width), at + Vector3(0, i * 0.45 - 0.15, 0), dripstone)


## A shaft of light, and the green that lives in it.
func _daylight(at: Vector3) -> void:
	var beam: StandardMaterial3D = StandardMaterial3D.new()
	beam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.albedo_color = Color(1.0, 0.96, 0.75, 0.13)
	for width: float in [2.6, 1.7]:
		var shaft: MeshInstance3D = ConceptKit.tube(
			self, width, width * 0.7, 16, at, beam, Vector3(0, 0, -12), 24
		)
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ConceptKit.disc(self, 2.6, at, 0.04, ConceptKit.ground("7fae5a", "96c266", Vector2(1, 1), 0.5))
	ConceptKit.lamp(self, at + Vector3(0, 4, 0), "fff2c0", 1.5, 6.0)
	var leaf: ShaderMaterial = ConceptKit.plain("9fe066")
	for i: int in 9:
		var angle: float = i * 2.4
		var spot: Vector3 = at + Vector3(cos(angle), 0, sin(angle)) * (0.5 + 0.2 * i)
		for side: int in 4:
			var lean: Vector3 = Vector3(48, side * 90 + i * 20, 0)
			ConceptKit.put(self, CaveKit.prism(4, 0.1, 0.2, 0.35, 0.45), leaf, spot, lean, 0.0)
