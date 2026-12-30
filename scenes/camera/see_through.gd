class_name SeeThrough
extends Node
## Fades whatever stands between the camera and a character, so that the character
## can always be seen. A node in the group `can_hide` fades as a whole, with all the
## meshes under it. Such things stand still, because it remembers where they are.

const GROUP: StringName = &"can_hide"
## Points on the character that must be seen: metres to the side, as the camera sees
## it, and above the floor.
const SEEN_POINTS: Array[Vector2] = [
	Vector2(0, 0.9), Vector2(-0.4, 0.9), Vector2(0.4, 0.9), Vector2(0, 0.2), Vector2(0, 1.7)
]
## Metres towards the camera in which something can be in the way.
const REACH: float = 60.0
## Lets the character's outline show behind what has faded.
const FADED_DEPTH: Material = preload("res://scenes/pixel_look/faded_depth.tres")

@export var target: Node3D
@export var camera: Camera3D
## How see-through something in the way gets: 0 is solid and 1 is invisible.
@export_range(0.0, 1.0) var faded: float = 0.65
## Seconds from solid to faded.
@export var fade_time: float = 0.2


## Everything that can hide the character, as it was when it was first seen here.
var _things: Dictionary[Node, Thing] = {}


## Something that fades as a whole.
class Thing:
	var meshes: Array[MeshInstance3D] = []
	## The box around all of it, in world space.
	var box: AABB
	var faded: float = 0.0


func _process(delta: float) -> void:
	var points: Array[Vector3] = _seen_points()
	var towards: Vector3 = camera.global_basis.z * REACH
	# A forest has hundreds of things, and nearly all of them are outside this box.
	var between: AABB = AABB(points[0], Vector3.ZERO)
	for point: Vector3 in points:
		between = between.expand(point).expand(point + towards)
	var step: float = faded * delta / maxf(fade_time, 0.001)
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var thing: Thing = _things.get(node)
		if thing == null:
			thing = _remember(node)
		var hides: bool = thing.box.intersects(between) and _any_hides(thing.meshes, points, towards)
		var goal: float = faded if hides else 0.0
		if thing.faded == goal:
			continue
		thing.faded = move_toward(thing.faded, goal, step)
		for mesh: MeshInstance3D in thing.meshes:
			mesh.transparency = thing.faded
			mesh.material_overlay = FADED_DEPTH if thing.faded > 0.0 else null


func _remember(node: Node) -> Thing:
	var thing: Thing = Thing.new()
	thing.meshes.assign(node.find_children("*", "MeshInstance3D", true, false))
	for i: int in thing.meshes.size():
		var box: AABB = thing.meshes[i].global_transform * thing.meshes[i].get_aabb()
		thing.box = box if i == 0 else thing.box.merge(box)
	_things[node] = thing
	node.tree_exiting.connect(func() -> void: _things.erase(node), CONNECT_ONE_SHOT)
	return thing


## Whether a mesh covers any of the points for the camera. Measured with the box
## around each mesh, so something can fade slightly too early but not too late.
func _any_hides(meshes: Array[MeshInstance3D], points: Array[Vector3], towards: Vector3) -> bool:
	for mesh: MeshInstance3D in meshes:
		var into: Transform3D = mesh.global_transform.affine_inverse()
		var box: AABB = mesh.get_aabb()
		for point: Vector3 in points:
			if box.intersects_segment(into * point, into * (point + towards)):
				return true
	return false


func _seen_points() -> Array[Vector3]:
	var feet: Vector3 = target.get_global_transform_interpolated().origin
	var points: Array[Vector3] = []
	for point: Vector2 in SEEN_POINTS:
		points.append(feet + camera.global_basis.x * point.x + Vector3.UP * point.y)
	return points
