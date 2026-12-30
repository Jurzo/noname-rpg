class_name ForestLayout
extends ForestKit
## The fixed forest of M-0018, 60 by 60 m: a sunny start in the west, three clearings
## to fight in along the path, each farther in than the one before, and the boss's at its end. Giants stand
## beside and behind the clearings, seen from the south, because their trunks go up out of
## the picture and would hide the fight. What gives cover in a clearing is low.

## Metres from the middle to each side.
const HALF: float = 30.0
const START: Vector3 = Vector3(-24, 0, 8)
## X from which it is wild.
const WILD_FROM: float = 3.0
## Middles of the clearings, the nearest to the start first.
const CLEARINGS: Array[Vector3] = [Vector3(-3, 0, 4), Vector3(7, 0, -14), Vector3(19, 0, 10)]
## Where the boss waits, and how much room there is.
const BOSS_CLEARING: Vector3 = Vector3(20, 0, -18)
const BOSS_ROOM: float = 9.0
## Metres from the middle of a clearing that scattered plants stay out of.
const CLEARING: float = 6.5
## Metres that plants go on behind the hedge, as far as the camera sees.
const OUTSIDE: float = 14.0
## Metres along the edge from one thing in the hedge to the next.
const HEDGE_STEP: float = 5.0


func _ready() -> void:
	ground_and_light(WILD_FROM)
	trail([
		START, Vector3(-17, 0, 6), Vector3(-10, 0, 7), CLEARINGS[0], Vector3(3, 0, -3),
		Vector3(4, 0, -9), CLEARINGS[1], Vector3(12, 0, -7), Vector3(11, 0, 2),
		Vector3(14, 0, 8), CLEARINGS[2], Vector3(14, 0, 5), Vector3(14, 0, -4), BOSS_CLEARING
	], 1.0)
	_start()
	_first_clearing()
	_second_clearing()
	_third_clearing()
	_boss_clearing()
	for at: Vector3 in [
		Vector3(-17, 1.9, -4), Vector3(-9, 1.8, -10), Vector3(-26, 2.0, -17), Vector3(-13, 1.7, 19),
		Vector3(-13, 2.0, -24)
	] as Array[Vector3]:
		giant(at, bark)
	for at: Vector3 in [
		Vector3(-1, 1.7, -23), Vector3(10, 1.9, -26), Vector3(27, 1.7, -27)
	] as Array[Vector3]:
		giant(at, dark_bark)
	pond(Vector3(3, 0, 18))
	_hedge()
	var tame: Rect2 = Rect2(-HALF + 2, -HALF + 2, HALF - 2 + WILD_FROM, HALF * 2 - 4)
	tame_plants(tame, 6)
	wild_plants(Rect2(WILD_FROM, -HALF + 2, HALF - 2 - WILD_FROM, HALF * 2 - 4), 8)
	leaves_on_the_ground(tame, 400)
	shade(Rect2(-HALF, -HALF, HALF * 2, HALF * 2), 130, WILD_FROM)
	make_solid()
	_close_edge()
	_outside()


## Room for the portal, which M-0011 brings.
func _start() -> void:
	sunny.append(Vector3(START.x, START.z, 5.0))
	kept_clear.append(Vector3(START.x, START.z, 5.0))
	young_tree(site(Vector3(-20, 0, 13), 64, 1.9))
	young_tree(site(Vector3(-17, 0, 11), 136, 1.9))
	pale_rocks(site(Vector3(-18, 0, 1.5), 0, 1.8))


func _clearing(at: Vector3) -> void:
	kept_clear.append(Vector3(at.x, at.z, CLEARING))
	sunny.append(Vector3(at.x, at.z, 3.0))


func _first_clearing() -> void:
	_clearing(CLEARINGS[0])
	pale_rocks(site(Vector3(-6.5, 0, 0.5), 0, 1.8))
	copper_rock(site(Vector3(-4.0, 0, 9.0), 20, 1.9))
	_cover(Vector3(0.5, 0, 6.5), 1.3, "b8563f", "f3dfb8")


func _second_clearing() -> void:
	_clearing(CLEARINGS[1])
	fallen(site(Vector3(6.5, 0, -18.5), 0, 3.4))
	_cover(Vector3(3.0, 0, -13.0), 1.6, "7a4fa8", "c79af0")
	_cover(Vector3(10.5, 0, -11.5), 1.4, "7a4fa8", "c79af0")


func _third_clearing() -> void:
	_clearing(CLEARINGS[2])
	hollow(site(Vector3(21, 0, 0.5), 0, 5.2))
	fallen(site(Vector3(17.5, 0, 16.0), 12, 3.4))
	_cover(Vector3(15.5, 0, 6.0), 1.5, "7a4fa8", "c79af0")
	_cover(Vector3(23.0, 0, 11.0), 1.7, "7a4fa8", "c79af0")
	copper_rock(site(Vector3(17.0, 0, 11.5), 200, 1.9))


## Nothing stands in it, so that everything the boss does can be seen.
func _boss_clearing() -> void:
	kept_clear.append(Vector3(BOSS_CLEARING.x, BOSS_CLEARING.z, BOSS_ROOM))
	sunny.append(Vector3(BOSS_CLEARING.x, BOSS_CLEARING.z, BOSS_ROOM - 1.0))


## A mushroom that is large enough to hide behind.
func _cover(at: Vector3, size: float, cap: String, dots: String) -> void:
	kept_clear.append(Vector3(at.x, at.z, size + 0.5))
	mushroom(at, size, [ConceptKit.plain(cap), ConceptKit.plain(dots)])


## Logs and thorns along the edge, so that it shows where the forest ends.
func _hedge() -> void:
	var count: int = roundi(HALF * 2.0 / HEDGE_STEP)
	for side: int in 4:
		var out: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, side * PI / 2.0)
		var along: Vector3 = out.cross(Vector3.UP)
		for i: int in count:
			var at: Vector3 = out * HALF + along * (HEDGE_STEP * (i + 0.5) - HALF)
			if i % 3 == 1:
				for x: float in [-1.8, -0.6, 0.6, 1.8]:
					thorns(at + along * x)
			else:
				fallen(site(at, side * 90.0 + (4.0 if i % 2 == 0 else -4.0), 2.6))


## More forest behind the hedge, for the eye only.
func _outside() -> void:
	var deep: float = OUTSIDE
	var far: float = HALF + 2.0
	tame_plants(Rect2(-far - deep, -far, deep, far * 2.0), 11)
	wild_plants(Rect2(far, -far, deep, far * 2.0), 12)
	for z: float in [-far - deep, far]:
		tame_plants(Rect2(-far - deep, z, far + deep + WILD_FROM, deep), 13)
		wild_plants(Rect2(WILD_FROM, z, far + deep - WILD_FROM, deep), 14)


## Nobody gets past the hedge, or through a gap in it.
func _close_edge() -> void:
	for side: int in 4:
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = Vector3(HALF * 2.0 + 2.0, TALLEST, 1.0)
		var wall: CollisionShape3D = CollisionShape3D.new()
		wall.shape = shape
		wall.rotation.y = side * PI / 2.0
		wall.position = Vector3.FORWARD.rotated(Vector3.UP, wall.rotation.y) * HALF
		wall.position.y = TALLEST / 2.0
		_body(self, wall)
