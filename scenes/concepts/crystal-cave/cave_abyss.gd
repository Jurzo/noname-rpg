extends HubConcept
## Rough version C: paths of six-sided basalt columns over an abyss, lit from below
## by amber crystals.

const BOTTOM: float = -11.0

var room: Array[Vector3] = [
	Vector3(-10, -4, 4.0), Vector3(-5, -2.5, 2.0), Vector3(-2, -1.2, 2.2), Vector3(2, 0.4, 4.4),
	Vector3(6, 1.6, 3.8), Vector3(9.5, -1.6, 2.0), Vector3(11.5, -5, 3.8), Vector3(-1.6, 4.4, 2.4),
	Vector3(-6, 6.4, 3.0), Vector3(-11, 9, 2.4), Vector3(-16, 11, 2.4)
]
var pillars: Array[Vector3] = [
	Vector3(-3.4, -10.4, 1.9), Vector3(3.4, -12, 2.6), Vector3(-15.4, -7.4, 1.8),
	Vector3(16.8, -7, 1.7), Vector3(14.4, 5.4, 1.4)
]
var random: RandomNumberGenerator = RandomNumberGenerator.new()
var amber: ShaderMaterial = CaveKit.gem("d2521a", "ff9a2e", "ffe48a")
var stone: ShaderMaterial = ConceptKit.plain("8d7f86")


func build() -> void:
	random.seed = 5
	light(60, -32, "d8c4d8", 0.6, "8a7890", 0.45, "150a10")
	CaveKit.columns(self, Vector2(34, 36), 0.62, BOTTOM, _height, CaveKit.rock({
		"ground": Color("786a76"), "ground_other": Color("827380"),
		"wall": Color("5a4c5c"), "wall_other": Color("524456"), "layer": 1.4,
		"cap": Color("1a1018"), "cap_from": 5.6, "deep": Color("7a2a18"), "deep_at": 7.0,
		"whole_blocks": true
	}))
	CaveKit.portal(self, Vector3(-10.4, 0, -5.0), 18, stone)
	# Giant crystals rise out of the deep.
	for spot: Vector3 in [
		Vector3(3.6, 9.0, -6.0), Vector3(-5.6, 8.0, 2.4), Vector3(12.4, 8.0, 2.6),
		Vector3(-14.8, 7.5, 2.4), Vector3(3.4, 7.0, 8.8), Vector3(-5.4, 8.0, -8.2),
		Vector3(17.6, 8.0, -1.6)
	] as Array[Vector3]:
		CaveKit.cluster(self, spot.y, Vector3(spot.x, -8, spot.z), amber, 6, 30)
		ConceptKit.lamp(self, Vector3(spot.x, -2.6, spot.z), "ff8a30", 1.8, 7.5)
	CaveKit.cluster(self, 2.6, Vector3(12.6, 0, -7.4), amber, 6)
	CaveKit.cluster(self, 1.8, Vector3(-12.6, 0, -2.4), amber, 6)
	ConceptKit.lamp(self, Vector3(12.4, 2.4, -5.4), "ffa040", 1.2, 5.5)
	CaveKit.iron(self, Vector3(-6.4, 0, 6.8), 10)
	CaveKit.iron(self, Vector3(10.2, 0, -5.4), 20)
	var ice: ShaderMaterial = CaveKit.gem("2f8fb8", "7fe8ff", "ffffff")
	CaveKit.crystal(self, Vector3(-1.8, 0, 4.6), ice, "9df4ff")
	CaveKit.crystal(self, Vector3(2.6, 0, -2.4), ice, "9df4ff")
	CaveKit.enemy(self, Vector3(5.6, 0, 1.6), -80)
	CaveKit.enemy(self, Vector3(8.4, 0, 2.6), -60)
	CaveKit.player_light(self, player.position)


func _height(x: float, z: float) -> float:
	var pillar: float = CaveKit.outside(pillars, x, z)
	if pillar < 0.0:
		return 6.0 + random.randf_range(0.0, 1.6) if pillar < -0.7 else random.randf_range(-1.0, 4.0)
	var out: float = CaveKit.outside(room, x, z)
	if out < 0.0:
		return 0.0
	if out < 0.8:
		return random.randf_range(-1.4, -0.4)
	return maxf(-8.5, -1.2 - out * 2.2) - random.randf_range(0.0, 2.2)
