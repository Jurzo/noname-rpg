class_name ForestConcept
extends HubConcept
## Concept art of the forest world (M-0007), with the same keys as the hub's. The
## entrance is on the left, and it gets wilder to the right.

const WILD_GROUND: Shader = preload("res://scenes/concepts/forest/wild_ground.gdshader")

var random: RandomNumberGenerator = RandomNumberGenerator.new()
## Places that scattered things stay out of: x, z and radius.
var clearings: Array[Vector3] = []
## Things that must be seen. Nothing tall stands in front of them, for the camera
## that hasn't been turned.
var seen: Array[Vector3] = []


func floor_of(tame: String, tame_other: String, wild: String, wild_other: String) -> void:
	var look: ShaderMaterial = ConceptKit.material(WILD_GROUND, {
		"tame": Color(tame), "tame_other": Color(tame_other),
		"wild": Color(wild), "wild_other": Color(wild_other)
	})
	ConceptKit.box(self, Vector3(140, 1, 140), Vector3(0, -1, 0), look)


## A path through the given points, which scattered things keep off.
func path(points: Array[Vector3], radius: float, look: Material) -> void:
	for i: int in points.size() - 1:
		ConceptKit.trail(self, points[i], points[i + 1], radius, look)
		var length: float = points[i].distance_to(points[i + 1])
		for step: int in ceili(length):
			clear(points[i].lerp(points[i + 1], step / length), radius + 0.9)


func clear(at: Vector3, radius: float) -> void:
	clearings.append(Vector3(at.x, at.z, radius))


func show_off(at: Vector3, radius: float) -> void:
	clear(at, radius)
	seen.append(Vector3(at.x, at.z, radius))


## Free spots at least `apart` metres from each other, the same ones every time.
## `tall` things hide that many metres of ground behind them.
func spots(area: Rect2, apart: float, seed_value: int, tall: float = 0.0) -> Array[Vector3]:
	random.seed = seed_value
	var found: Array[Vector3] = []
	for i: int in 700:
		var at: Vector3 = Vector3(
			random.randf_range(area.position.x, area.end.x), 0,
			random.randf_range(area.position.y, area.end.y)
		)
		var free: bool = true
		for other: Vector3 in found:
			free = free and other.distance_to(at) >= apart
		for place: Vector3 in clearings:
			free = free and Vector2(place.x, place.y).distance_to(Vector2(at.x, at.z)) >= place.z
		for thing: Vector3 in seen:
			var behind: float = at.z - thing.y
			free = free and not (absf(at.x - thing.x) < thing.z + tall * 0.2 and behind > 0 and behind < tall)
		if free:
			found.append(at)
	return found


## The other side of the hub's portal: the same swirl in the same rough stones.
func portal(at: Vector3, yaw: float, stone: Material) -> void:
	var made: Node3D = ConceptKit.group(self, at, yaw)
	show_off(at, 3.2)
	clear(at, 4.0)
	ConceptKit.tube(made, 2.9, 2.7, 0.3, Vector3.ZERO, stone, Vector3.ZERO, 9)
	var middle: Vector3 = Vector3(0, 2.3, 0)
	for i: int in 13:
		var angle: float = deg_to_rad(i * 360.0 / 13.0)
		var spot: Vector3 = middle + Vector3(sin(angle), -cos(angle), 0) * 1.85
		var size: Vector3 = Vector3(0.86, 0.62 + 0.14 * (i % 3), 0.7 + 0.1 * (i % 2))
		ConceptKit.box(made, size, spot, stone, Vector3(0, 0, rad_to_deg(angle) + 180))
	var swirl: ShaderMaterial = ConceptKit.portal("1c5fa8", "35b6d8", "d8fff4")
	ConceptKit.tube(made, 1.9, 1.9, 0.1, middle, swirl, Vector3(90, 0, 0), 28)
	ConceptKit.lamp(made, Vector3(0, 2, 1.6), "5fd8ff", 0.8, 4.5)


## Stone to gather: pale blocks with flat tops.
func stone_to_gather(at: Vector3) -> void:
	show_off(at, 1.8)
	var pale: ShaderMaterial = ConceptKit.plain("dfe3e6")
	var sizes: Array[Vector3] = [
		Vector3(0, 1.0, 0), Vector3(0.95, 0.65, 0.25), Vector3(-0.8, 0.5, 0.45)
	]
	for i: int in sizes.size():
		var spot: Vector3 = at + Vector3(sizes[i].x, 0, sizes[i].z)
		var width: float = 0.5 + sizes[i].y * 0.3
		var turned: Vector3 = Vector3(0, i * 41, 0)
		ConceptKit.tube(self, width, width * 0.72, sizes[i].y, spot, pale, turned, 6)


## Copper to gather: a dark rock with orange lumps and some green rust.
func copper_to_gather(at: Vector3) -> void:
	show_off(at, 1.9)
	var made: Node3D = ConceptKit.group(self, at, 20)
	var rock: ShaderMaterial = ConceptKit.plain("5b5866")
	var copper: ShaderMaterial = ConceptKit.plain("ff8b3a")
	var rust: ShaderMaterial = ConceptKit.plain("4fd0b0")
	ConceptKit.tube(made, 1.15, 0.7, 1.3, Vector3.ZERO, rock, Vector3.ZERO, 7)
	ConceptKit.tube(made, 0.7, 0.4, 0.8, Vector3(1.1, 0, 0.3), rock, Vector3.ZERO, 6)
	var lumps: Array[Vector3] = [
		Vector3(0.15, 1.05, 0.2), Vector3(-0.55, 0.55, 0.65), Vector3(0.45, 0.4, 0.85),
		Vector3(1.15, 0.6, 0.35), Vector3(-0.85, 0.7, -0.1), Vector3(0.75, 0.7, -0.2)
	]
	for i: int in lumps.size():
		var size: float = 0.6 - 0.05 * (i % 3)
		ConceptKit.ball(made, Vector3.ONE * size, lumps[i], rust if i == 4 else copper)


## The three roles an enemy can have, as pills with glowing eyes.
func enemy(at: Vector3, yaw: float, size: float, hex: String, eyes: String) -> Node3D:
	show_off(at, 1.6)
	var made: Node3D = ConceptKit.person(self, at, yaw, hex, hex)
	made.scale = Vector3.ONE * size
	for x: float in [-0.15, 0.15]:
		ConceptKit.box(made, Vector3(0.16, 0.16, 0.1), Vector3(x, 1.18, 0.42), ConceptKit.glow(eyes))
	return made


## An unseen roof of leaves whose shadow lands around `at`, for a sun with these
## angles. Keeps the shadow off the things that must be seen.
func shade(size: Vector3, at: Vector3, pitch: float, yaw: float) -> void:
	for thing: Vector3 in seen:
		if Vector2(thing.x, thing.y).distance_to(Vector2(at.x, at.z)) < size.x * 0.5 + 0.8:
			return
	var sun: Basis = Basis.from_euler(Vector3(deg_to_rad(-pitch), deg_to_rad(yaw), 0))
	var up: Vector3 = sun.z * (18.0 / sun.z.y)
	var made: MeshInstance3D = ConceptKit.ball(self, size, at + up, null)
	made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
