extends "res://tests/test_case.gd"

const SECONDS: int = 2


func test_follows_equally_fast_at_any_frame_rate() -> void:
	var at_30: Vector3 = _follow_walker(30)
	var at_144: Vector3 = _follow_walker(144)
	check(at_30.distance_to(at_144) < 0.001, "30 fps: %s, 144 fps: %s" % [at_30, at_144])
	check_near(5.0 * SECONDS - at_144.x, 0.5, 0.01, "how far it trails a walking character")


func test_turns_equally_fast_at_any_frame_rate() -> void:
	check_near(_turn_angle(30), _turn_angle(144), 0.0001, "angle after half a second")


func test_turns_in_equal_steps_and_comes_back() -> void:
	var rig: CameraRig = _new_rig()
	var start: Vector3 = _view_direction(rig)
	var before: Vector3 = start
	for step: int in CameraRig.STEPS_PER_TURN:
		rig.turn(1)
		_settle(rig)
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
	_settle(rig)
	check_near(rig.yaw, 5 * PI / 4, 0.001, "five steps")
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


## The angle after half a second of turning towards 1 radian.
func _turn_angle(fps: int) -> float:
	var angle: float = 0.0
	for _frame: int in fps / 2.0:
		angle = CameraMotion.approach_angle(angle, 1.0, 2.0, 1.0 / fps)
	return angle


func _new_rig() -> CameraRig:
	var scene: PackedScene = load("res://scenes/camera/camera_rig.tscn")
	var rig: CameraRig = scene.instantiate()
	tree().root.add_child(rig)
	rig.set_process(false)
	return rig


func _settle(rig: CameraRig) -> void:
	for _frame: int in 120:
		rig._process(1.0 / 60.0)


func _view_direction(rig: CameraRig) -> Vector3:
	var forward: Vector3 = -(rig.get_node("Camera") as Node3D).global_basis.z
	return Vector3(forward.x, 0, forward.z).normalized()
