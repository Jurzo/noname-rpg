extends HubConcept
## Concept art of the forest world (M-0007): giant old trees that shut out the sky,
## with pools of sunlight. The entrance is on the left, and it gets wilder to the
## right. The approved colours, shapes and light are in
## `docs/features/portals/design.md`, and `forest_kit.gd` makes them.
##
## The player walks as in the game, to try how things in the way fade. Z switches
## between near, as in the game, and far.

## X from which plants are the wild kind.
const WILD_FROM: float = 4.0

var kit: ForestKit = ForestKit.new()


func _ready() -> void:
	add_child(kit)
	super()
	player.set_physics_process(true)


func _unhandled_input(event: InputEvent) -> void:
	# `PlayerInput` turns the camera here.
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		if (event as InputEventKey).physical_keycode == KEY_Z:
			view.zoom_out = 1 - view.zoom_out


func _physics_process(_delta: float) -> void:
	focus.position = player.position


func build() -> void:
	kit.ground_and_light(WILD_FROM)
	kit.trail([
		Vector3(-14.5, 0, -2.4), Vector3(-10.5, 0, 0.6), Vector3(-4, 0, 1.2), Vector3(1, 0, 0),
		Vector3(6, 0, 1.6), Vector3(11, 0, 0.8), Vector3(15, 0, -1.6)
	], 1.0)
	kit.trail([Vector3(-4, 0, 1.2), Vector3(-3, 0, 5.6)], 0.7)
	kit.portal(kit.site(Vector3(-15, 0, -5), 12, 3.6))
	_gathering_place()
	kit.hollow(kit.site(Vector3(16, 0, -6.4), 0, 5.2))
	kit.pond(Vector3(8, 0, -5.2))
	kit.fallen(kit.site(Vector3(13, 0, 9.4), 0, 3.4))
	_enemy(Vector3(9.8, 0, 4.4), -35, 1.0)
	_enemy(Vector3(13.6, 0, 3.6), -35, 1.0)
	_enemy(Vector3(13.2, 0, -1.0), -20, 1.5)
	kit.sunny.append(Vector3(-10.5, 0.6, 3.0))
	_giants()
	kit.tame_plants(Rect2(-28, -20, 27 + WILD_FROM, 40), 6)
	kit.wild_plants(Rect2(WILD_FROM, -20, 26, 40), 8)
	kit.leaves_on_the_ground(Rect2(-28, -20, 31, 40), 300)
	kit.shade(Rect2(-30, -22, 60, 44), 90, WILD_FROM)
	kit.make_solid()


## A pill in the rusher's colours, with glowing eyes.
func _enemy(at: Vector3, yaw: float, size: float) -> void:
	kit.show_off(at)
	kit.sunny.append(Vector3(at.x, at.z, 1.0))
	var made: Node3D = ConceptKit.person(kit, at, yaw, "d23a46", "291f2e")
	made.scale = Vector3.ONE * size
	for x: float in [-0.14, 0.14]:
		ConceptKit.box(made, Vector3(0.15, 0.12, 0.06), Vector3(x, 1.19, 0.44), kit.eyes)


## Trees, stone and copper to gather, in one sunny clearing.
func _gathering_place() -> void:
	kit.sunny.append(Vector3(-3.4, 6.2, 5.4))
	kit.young_tree(kit.site(Vector3(-7.4, 0, 6.6), 64, 1.9))
	kit.young_tree(kit.site(Vector3(-5.6, 0, 9.0), 136, 1.9))
	kit.young_tree(kit.site(Vector3(-9.0, 0, -3.2), 0, 1.9))
	kit.pale_rocks(kit.site(Vector3(-3.0, 0, 8.4), 0, 1.8))
	kit.copper_rock(kit.site(Vector3(-0.4, 0, 5.8), 20, 1.9))
	# One tree was cut already, to show what these are for.
	var stump: Node3D = kit.site(Vector3(-5.2, 0, 4.6), 0, 1.2)
	ConceptKit.tube(stump, 0.42, 0.32, 0.45, Vector3.ZERO, kit.bark, Vector3.ZERO, 8)
	ConceptKit.tube(stump, 0.3, 0.3, 0.05, Vector3(0, 0.45, 0), kit.cut, Vector3.ZERO, 8)


func _giants() -> void:
	for at: Vector3 in [
		Vector3(-8.0, 2.0, -8.8), Vector3(-23, 1.8, 1.0), Vector3(-19.5, 1.7, 11.6),
		Vector3(-22, 2.2, -15), Vector3(1.4, 1.8, -13.4)
	] as Array[Vector3]:
		kit.giant(at, kit.bark)
	for at: Vector3 in [
		Vector3(3.6, 1.6, 9.6), Vector3(9.4, 2.2, -12.6), Vector3(21.6, 2.0, 3.6),
		Vector3(24, 2.4, -11)
	] as Array[Vector3]:
		kit.giant(at, kit.dark_bark)
