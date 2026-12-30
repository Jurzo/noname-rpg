extends "res://tests/test_case.gd"
## Things between the camera and the character fade, and nothing else does. The
## camera looks down from 45 degrees, from the side of +Z.

var room: Node3D
var see_through: SeeThrough


func test_what_hides_the_character_fades_and_comes_back() -> void:
	_build()
	var trunk: Node3D = _pillar(Vector3(0, 0, 3))
	see_through._process(10.0)
	for mesh: MeshInstance3D in trunk.get_children():
		check_near(mesh.transparency, see_through.faded, 0.001, "every part of it fades")
	see_through.target.position.x = 5.0
	see_through._process(10.0)
	for mesh: MeshInstance3D in trunk.get_children():
		check_near(mesh.transparency, 0.0, 0.001, "solid again")
	room.free()


func test_what_is_behind_or_beside_stays_solid() -> void:
	_build()
	for at: Vector3 in [Vector3(0, 0, -3), Vector3(3, 0, 3), Vector3(-3, 0, 0)]:
		var trunk: Node3D = _pillar(at)
		see_through._process(10.0)
		check_near(_transparency(trunk), 0.0, 0.001, "at %s" % at)
	room.free()


func test_turning_the_camera_changes_what_is_in_the_way() -> void:
	_build()
	var trunk: Node3D = _pillar(Vector3(3, 0, 0))
	see_through._process(10.0)
	check_near(_transparency(trunk), 0.0, 0.001, "beside the character")
	(see_through.camera.get_parent() as Node3D).rotation.y = PI / 2
	see_through._process(10.0)
	check_near(_transparency(trunk), see_through.faded, 0.001, "in front of it after a turn")
	room.free()


func test_only_marked_things_fade() -> void:
	_build()
	var trunk: Node3D = _pillar(Vector3(0, 0, 3))
	trunk.remove_from_group(SeeThrough.GROUP)
	see_through._process(10.0)
	check_near(_transparency(trunk), 0.0, 0.001, "not marked")
	room.free()


func test_the_outline_shows_behind_what_fades() -> void:
	_build()
	var trunk: Node3D = _pillar(Vector3(0, 0, 3))
	see_through._process(see_through.fade_time / 2.0)
	for mesh: MeshInstance3D in trunk.get_children():
		check_eq(mesh.material_overlay, SeeThrough.FADED_DEPTH, "from the start of the fade")
	see_through.target.position.x = 5.0
	see_through._process(10.0)
	for mesh: MeshInstance3D in trunk.get_children():
		check_eq(mesh.material_overlay, null, "not needed once solid")
	room.free()


func test_fading_takes_time() -> void:
	_build()
	var trunk: Node3D = _pillar(Vector3(0, 0, 3))
	see_through._process(see_through.fade_time / 2.0)
	check_near(_transparency(trunk), see_through.faded / 2.0, 0.001, "halfway")
	room.free()


func _build() -> void:
	room = Node3D.new()
	var rig: CameraRig = (
		(load("res://scenes/camera/camera_rig.tscn") as PackedScene).instantiate()
	)
	room.add_child(rig)
	var target: Node3D = Node3D.new()
	room.add_child(target)
	see_through = SeeThrough.new()
	see_through.target = target
	room.add_child(see_through)
	tree().root.add_child(room)
	see_through.camera = rig.camera
	rig.set_process(false)
	see_through.set_process(false)


## Two meshes, a wide and a narrow one, so that the whole object is tested.
func _pillar(at: Vector3) -> Node3D:
	var made: Node3D = Node3D.new()
	made.position = at
	made.add_to_group(SeeThrough.GROUP)
	for part: Vector3 in [Vector3(1, 8, 1), Vector3(0.1, 0.1, 0.1)] as Array[Vector3]:
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = part
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.mesh = mesh
		instance.position.y = part.y / 2.0
		made.add_child(instance)
	room.add_child(made)
	return made


func _transparency(object: Node3D) -> float:
	return (object.get_child(0) as MeshInstance3D).transparency
