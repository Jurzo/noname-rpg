extends "res://tests/test_case.gd"

const SECONDS: int = 2


func test_follows_equally_fast_at_any_frame_rate() -> void:
	var at_30: Vector3 = _follow_walker(30)
	var at_144: Vector3 = _follow_walker(144)
	check(at_30.distance_to(at_144) < 0.001, "30 fps: %s, 144 fps: %s" % [at_30, at_144])
	check_near(5.0 * SECONDS - at_144.x, 0.5, 0.01, "how far it trails a walking character")


func test_the_camera_itself_follows_its_target() -> void:
	var at_30: Vector3 = _follow_with_rig(30)
	var at_144: Vector3 = _follow_with_rig(144)
	check(at_30.distance_to(at_144) < 0.001, "30 fps: %s, 144 fps: %s" % [at_30, at_144])
	check_near(5.0 * SECONDS - at_144.x, 0.5, 0.01, "how far it trails a walking character")


func test_turns_equally_fast_at_any_frame_rate() -> void:
	var at_30: float = _turn_with_rig(30)
	check_near(at_30, _turn_with_rig(144), 0.0001, "angle after a sixth of a second")
	check(at_30 > 0.1 and at_30 < PI / 4, "still turning, at %s" % at_30)


func test_turns_in_equal_steps_and_comes_back() -> void:
	var rig: CameraRig = _new_rig()
	var start: Vector3 = _view_direction(rig)
	var before: Vector3 = start
	for step: int in CameraRig.STEPS_PER_TURN:
		rig.turn(1)
		settle_camera(rig)
		var now: Vector3 = _view_direction(rig)
		check_near(before.signed_angle_to(now, Vector3.UP), PI / 4, 0.001, "step %d" % step)
		before = now
	check_direction(before, start, "view after a full turn")
	rig.free()


func test_quick_presses_add_up() -> void:
	var rig: CameraRig = _new_rig()
	for _press: int in 5:
		rig.turn(1)
	rig._process(0.05)
	check(rig.yaw > 0.0, "keeps turning the way it was asked")
	settle_camera(rig)
	check_near(rig.yaw, 5 * PI / 4, 0.001, "five steps")
	rig.free()


func test_a_turn_comes_to_rest() -> void:
	var rig: CameraRig = _new_rig()
	rig.turn(1)
	for _frame: int in 40:
		rig._process(1.0 / 60)
	check_eq(rig.yaw, rig.goal_yaw(), "angle two thirds of a second later")
	rig.free()


func test_keeps_its_angle_above_the_floor() -> void:
	var rig: CameraRig = _new_rig()
	var down: float = (rig.get_node("Camera") as Node3D).global_basis.z.y
	check_near(asin(down), PI / 4, 0.001, "45 degrees down")
	rig.free()


func _follow_walker(fps: int) -> Vector3:
	var camera: Vector3 = Vector3.ZERO
	var before: Vector3 = Vector3.ZERO
	var delta: float = 1.0 / fps
	for frame: int in fps * SECONDS:
		var now: Vector3 = Vector3(5.0 * delta * (frame + 1), 0, 0)
		camera = CameraMotion.follow(camera, before, now, 10.0, delta)
		before = now
	return camera


## Like `_follow_walker`, but with the camera scene and a real target.
func _follow_with_rig(fps: int) -> Vector3:
	var rig: CameraRig = _new_rig()
	var target: Node3D = Node3D.new()
	target.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	tree().root.add_child(target)
	rig.target = target
	rig.snap_to_target()
	for frame: int in fps * SECONDS:
		target.global_position = Vector3(5.0 * (frame + 1) / fps, 0, 0)
		rig._process(1.0 / fps)
	var end: Vector3 = rig.global_position
	target.free()
	rig.free()
	return end


## The angle a sixth of a second into a step, a whole number of frames for both
## 30 and 144 frames per second.
func _turn_with_rig(fps: int) -> float:
	var rig: CameraRig = _new_rig()
	rig.turn(1)
	for _frame: int in roundi(fps / 6.0):
		rig._process(1.0 / fps)
	var angle: float = rig.rotation.y
	rig.free()
	return angle


func _new_rig() -> CameraRig:
	var scene: PackedScene = load("res://scenes/camera/camera_rig.tscn")
	var rig: CameraRig = scene.instantiate()
	tree().root.add_child(rig)
	rig.set_process(false)
	return rig


func _view_direction(rig: CameraRig) -> Vector3:
	var forward: Vector3 = -(rig.get_node("Camera") as Node3D).global_basis.z
	return Vector3(forward.x, 0, forward.z).normalized()
