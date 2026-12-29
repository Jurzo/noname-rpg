extends HubConcept
## Rough version A: the inside of a giant geode. Sharp violet crystals burst out of
## dark walls, and the rock above is cut away like in a cross-section.

const WALL: float = 2.8

var room: Array[Vector3] = [
	Vector3(-9, -3.5, 4.6), Vector3(-3, -2, 4.4), Vector3(3.5, -1.5, 6.4), Vector3(9.5, 0, 4.8),
	Vector3(-7, 4.4, 3.6), Vector3(-1, 4.0, 4.4), Vector3(6, 4.4, 4.6), Vector3(12, 2.6, 3.4),
	Vector3(16, 3, 2.8), Vector3(20, 5, 2.6), Vector3(-12, 8.5, 2.8), Vector3(-15, 12, 2.8)
]
var noise: FastNoiseLite = FastNoiseLite.new()
var violet: ShaderMaterial = CaveKit.gem("6a2fd0", "a456ff", "e3b0ff")
var pink: ShaderMaterial = CaveKit.gem("b02fa8", "f062d8", "ffc9f2")
var stone: ShaderMaterial = ConceptKit.plain("7d6fa6")


func build() -> void:
	noise.seed = 3
	noise.frequency = 0.16
	light(56, -34, "b9a8ff", 0.55, "7f70c8", 0.42, "0b0815")
	CaveKit.terrain(self, Vector2(30, 24), 0.9, _height, 0.32, CaveKit.rock({
		"ground": Color("6a6098"), "ground_other": Color("776da6"),
		"wall": Color("5b4692"), "wall_other": Color("4a3880"),
		"cap": Color("120d20"), "cap_from": WALL - 0.15
	}))
	CaveKit.portal(self, Vector3(-9, 0, -4.6), 18, stone)
	# The heart of the geode.
	CaveKit.cluster(self, 6.4, Vector3(4.6, 0, -6.6), violet, 8, 46)
	CaveKit.cluster(self, 3.6, Vector3(0.6, 0, -6.2), pink, 6)
	CaveKit.cluster(self, 3.4, Vector3(9.6, 0, -4.4), pink, 6)
	ConceptKit.lamp(self, Vector3(4.6, 3.4, -3.2), "c070ff", 1.7, 9.0)
	for spot: Vector3 in [
		Vector3(-13.6, 1.4, -2.6), Vector3(-4.6, 1.6, -6.6), Vector3(14.2, 1.4, 0.2),
		Vector3(-10.6, 1.2, 4.6), Vector3(6.6, 1.0, 8.6), Vector3(18.4, 1.4, 2.0)
	] as Array[Vector3]:
		CaveKit.cluster(self, spot.y * 1.7, Vector3(spot.x, 0.6, spot.z), violet, 6, 52)
		ConceptKit.lamp(self, spot + Vector3(0, 1.6, 1.0), "a860ff", 1.1, 5.0)
	# Pillars that once reached the ceiling.
	for spot: Vector3 in [Vector3(-4.8, 0, 1.4), Vector3(12.4, 0, -1.6)] as Array[Vector3]:
		var pillar: ShaderMaterial = CaveKit.rock({
			"wall": Color("6a56a4"), "wall_other": Color("574692"), "ground": Color("120d20"),
			"ground_other": Color("120d20")
		})
		ConceptKit.put(self, CaveKit.prism(7, 1.1, 0.7, 1.7, 0.0), pillar, spot, Vector3.ZERO, 0.0)
		ConceptKit.put(
			self, CaveKit.prism(7, 0.7, 1.2, 1.7, 0.0), pillar, spot + Vector3(0, 1.7, 0),
			Vector3.ZERO, 0.0
		)
	CaveKit.iron(self, Vector3(-7.2, 0, 4.6), 10)
	CaveKit.iron(self, Vector3(11.2, 0, 2.2), -30)
	var ice: ShaderMaterial = CaveKit.gem("3fa8c8", "8df0ff", "ffffff")
	CaveKit.crystal(self, Vector3(-1.4, 0, 5.0), ice, "9df4ff")
	CaveKit.crystal(self, Vector3(7.6, 0, -0.6), ice, "9df4ff")
	CaveKit.enemy(self, Vector3(6.4, 0, 1.4), -80)
	CaveKit.enemy(self, Vector3(8.2, 0, 3.6), -60)
	CaveKit.player_light(self, player.position)


func _height(x: float, z: float) -> float:
	var out: float = CaveKit.outside(room, x, z) + noise.get_noise_2d(x, z) * 1.6
	var bump: float = noise.get_noise_2d(x * 3.0, z * 3.0)
	if out < 0.0:
		return bump * 0.14
	return minf(WALL, out * 3.4) + maxf(0.0, bump) * 0.5
