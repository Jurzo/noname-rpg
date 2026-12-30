extends HubConcept
## Concept art of the player hub (M-0006) with everything built. A still scene. The
## approved colours, shapes and light are in `docs/features/hub/design.md`, and
## `hub_kit.gd` makes them. The hub before anything is built is `scenes/hub/hub.tscn`.

var kit: HubKit = HubKit.new()


func _ready() -> void:
	add_child(kit)
	super()


func build() -> void:
	kit.ground_and_light()
	kit.campfire(Vector3(-0.5, 0, 0.1))
	var middle: Vector3 = Vector3(0.6, 0, -0.8)
	var doors: Array[Vector3] = [
		Vector3(1.5, 0, -6), Vector3(-5.6, 0, -3.4), Vector3(8.4, 0, -2.6), Vector3(-3.9, 0, 3.7),
		Vector3(-9.6, 0, 2.2), Vector3(3.7, 0, 3.8), Vector3(8.0, 0, 3.4), Vector3(0.6, 0, 14)
	]
	kit.patch(middle, 2.6)
	for i: int in doors.size():
		kit.path(middle, doors[i], 0.95)
	for i: int in [0, 3, 4, 5, 6] as Array[int]:
		kit.patch(doors[i], 2.4)
	kit.portal(kit.site(Vector3(1.5, 0, -7.6), 0, 3.3), false)
	kit.home(kit.site(Vector3(-7, 0, -7), 18, 4.2))
	kit.neighbour(kit.site(Vector3(10, 0, -6.6), -22, 3.4))
	kit.smelter(kit.site(Vector3(-9.6, 0, 0.1), 8, 2.6))
	kit.forge(kit.site(Vector3(-4.0, 0, 2.6), 10, 3.4))
	kit.enchanting(kit.site(Vector3(3.7, 0, 3.5), 0, 2.4))
	kit.storage(kit.site(Vector3(8.3, 0, 2.2), -14, 3.4))
	kit.garden()
	for spot: Vector3 in [
		Vector3(-1.6, 0, -4.6), Vector3(5.2, 0, -3.6), Vector3(-1.0, 0, 7.2)
	] as Array[Vector3]:
		kit.lantern(spot)
	_trees()
	kit.small_plants(Rect2(-18, -16, 36, 30), 260)


func _trees() -> void:
	# x, z and size.
	var spots: Array[Vector3] = [
		Vector3(-15.5, -9, 1.3), Vector3(-12.5, -12, 1.2), Vector3(-2.4, -12.8, 1.25),
		Vector3(5.6, -12.4, 1.3), Vector3(14.8, -11, 1.35), Vector3(16.6, -3.4, 1.1),
		Vector3(-15.4, -2.6, 1.1), Vector3(-15.8, 6.6, 1.2), Vector3(15.8, 7.4, 1.25),
		Vector3(10.6, 9.4, 1.0), Vector3(-1, -17, 1.4), Vector3(10, -16, 1.4), Vector3(-8, -16.5, 1.4)
	]
	for i: int in spots.size():
		kit.tree(Vector3(spots[i].x, 0, spots[i].y), spots[i].z, i % 4 == 1)
