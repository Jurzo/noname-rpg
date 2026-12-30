class_name PlaceKit
extends Node3D
## What the hub and the worlds are built with alike: room for things, and making solid
## what looks solid. A layout says what stands where, and calls `make_solid` at the end.

## Metres. Lower things can be stepped over.
const LOW: float = 0.25
## Metres. Characters walk under higher things.
const HIGH: float = 1.8
## Metres, for the walls along the sides of a root.
const THIN: float = 0.28
## Metres above which nothing needs to be solid.
const TALLEST: float = 4.0
## Parts along a root, each as high as the root is there.
const ROOT_PARTS: int = 3
## Plants that characters walk through.
const SOFT: StringName = &"soft"

## Ground that scattered plants stay out of: x, z and radius.
var kept_clear: Array[Vector3] = []


## Where something stands. Plants keep away from it.
func site(at: Vector3, yaw: float, radius: float) -> Node3D:
	kept_clear.append(Vector3(at.x, at.z, radius))
	return ConceptKit.group(self, at, yaw)


## Makes an object one that fades when it hides the player.
func _can_hide(object: Node3D) -> void:
	object.add_to_group(SeeThrough.GROUP)


func _body(parent: Node3D, shape: CollisionShape3D) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.add_child(shape)
	parent.add_child(body)


## Stops characters and shots at everything that is as high as its body, except soft
## plants. Each shape gets upright walls around its outline seen from above, so that
## nobody can climb a sloping root, and is as high as it looks.
func make_solid() -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var place: Transform3D = global_transform.affine_inverse() * mesh.global_transform
		var box: AABB = place * mesh.get_aabb()
		if mesh.is_in_group(SOFT) or box.end.y <= LOW or box.position.y >= HIGH:
			continue
		var corners: PackedVector3Array = []
		for corner: Vector3 in mesh.mesh.get_faces():
			corners.append(place * corner)
		_wall_in(corners)


## Fills the outline of a shape with upright ones: a cylinder if it is about as long as
## it is wide, or else a box. A root gets narrower and lower, so it takes a thin wall along
## each side and one in the middle. In one shape with more corners, Godot's older
## physics, which the game used before M-0010, now and then held the player for good.
func _wall_in(corners: PackedVector3Array) -> void:
	var seen_from_above: PackedVector2Array = []
	for corner: Vector3 in corners:
		seen_from_above.append(Vector2(corner.x, corner.z))
	var outline: PackedVector2Array = Geometry2D.convex_hull(seen_from_above)
	var along: Vector2 = Vector2.RIGHT
	var box: Rect2 = _bounds(outline, along)
	for i: int in outline.size() - 1:
		var side: Vector2 = outline[i].direction_to(outline[i + 1])
		var around: Rect2 = _bounds(outline, side)
		if around.get_area() < box.get_area():
			box = around
			along = side
	if box.size.y > box.size.x:
		along = _across(along)
		box = _bounds(outline, along)
	var middle: Vector2 = along * box.get_center().x + _across(along) * box.get_center().y
	var top: float = _top(corners, Vector2.ZERO, 0.0)
	if box.size.x < box.size.y * 1.3:
		var cylinder: CylinderShape3D = CylinderShape3D.new()
		cylinder.height = top
		cylinder.radius = (box.size.x + box.size.y) / 4.0
		_upright(cylinder, top, middle, along)
		return
	var start: PackedVector2Array = _end(outline, along, box.position.x)
	var end: PackedVector2Array = _end(outline, along, box.end.x)
	var narrow: float = minf(start[0].distance_to(start[1]), end[0].distance_to(end[1]))
	if narrow > box.size.y * 0.75 or box.size.y < 0.6:
		_upright(_box(box.size.x, top, box.size.y), top, middle, along)
		return
	var start_top: float = _top(corners, along, box.position.x)
	var end_top: float = _top(corners, along, box.end.x)
	for share: float in [0.0, 0.5, 1.0]:
		var from: Vector2 = start[0].lerp(start[1], share)
		var side: Vector2 = end[0].lerp(end[1], share) - from
		var inwards: Vector2 = _across(side.normalized()) * THIN * (0.5 - share)
		for part: int in ROOT_PARTS:
			var from_top: float = lerpf(start_top, end_top, float(part) / ROOT_PARTS)
			var to_top: float = lerpf(start_top, end_top, float(part + 1) / ROOT_PARTS)
			var tall: float = maxf(from_top, to_top)
			var at: Vector2 = from + side * (part + 0.5) / ROOT_PARTS + inwards
			_upright(_box(side.length() / ROOT_PARTS, tall, THIN), tall, at, side.normalized())


func _across(along: Vector2) -> Vector2:
	return Vector2(-along.y, along.x)


## The highest point of a shape, up to TALLEST, near one end of it. Without a direction,
## of all of it.
func _top(corners: PackedVector3Array, along: Vector2, at: float) -> float:
	var top: float = 0.0
	for corner: Vector3 in corners:
		if absf(Vector2(corner.x, corner.z).dot(along) - at) <= 0.5:
			top = maxf(top, corner.y)
	return minf(top, TALLEST)


## The bounds of points, measured along a direction and across it.
func _bounds(points: PackedVector2Array, along: Vector2) -> Rect2:
	var across: Vector2 = _across(along)
	var found: Rect2 = Rect2(points[0].dot(along), points[0].dot(across), 0, 0)
	for point: Vector2 in points:
		found = found.expand(Vector2(point.dot(along), point.dot(across)))
	return found


## The two corners at one end of an outline, the lowest across `along` first.
func _end(outline: PackedVector2Array, along: Vector2, at: float) -> PackedVector2Array:
	var across: Vector2 = _across(along)
	var found: PackedVector2Array = []
	for corner: Vector2 in outline:
		if absf(corner.dot(along) - at) > 0.5:
			continue
		if found.is_empty():
			found = [corner, corner]
		if corner.dot(across) < found[0].dot(across):
			found[0] = corner
		if corner.dot(across) > found[1].dot(across):
			found[1] = corner
	return found


func _box(length: float, height: float, width: float) -> BoxShape3D:
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(length, height, width)
	return box


func _upright(kind: Shape3D, height: float, at: Vector2, along: Vector2) -> void:
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.shape = kind
	shape.position = Vector3(at.x, height / 2.0, at.y)
	shape.rotation.y = -along.angle()
	_body(self, shape)


## Lets nobody out of an area, however high they are. The wall can't be seen, so something
## that can has to stand there.
func close_edge(area: Rect2) -> void:
	for side: int in 4:
		var out: Vector2 = Vector2.UP.rotated(-side * PI / 2.0)
		var shape: BoxShape3D = BoxShape3D.new()
		var length: float = area.size.x if side % 2 == 0 else area.size.y
		shape.size = Vector3(length + 2.0, TALLEST, 1.0)
		var wall: CollisionShape3D = CollisionShape3D.new()
		wall.shape = shape
		wall.rotation.y = side * PI / 2.0
		var at: Vector2 = area.get_center() + out * area.size / 2.0
		wall.position = Vector3(at.x, TALLEST / 2.0, at.y)
		_body(self, wall)
