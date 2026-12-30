extends RefCounted
## Base for test files. Each method named `test_*` runs on a fresh instance.

## How much faster than real time `run_physics` goes. The step stays the same.
const PHYSICS_SPEEDUP: int = 100

var failures: Array[String] = []


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_eq(actual: Variant, expected: Variant, message: String) -> void:
	check(actual == expected, "%s: expected %s, got %s" % [message, expected, actual])


func check_near(actual: float, expected: float, tolerance: float, message: String) -> void:
	check(
		absf(actual - expected) <= tolerance,
		"%s: expected %s within %s, got %s" % [message, expected, tolerance, actual]
	)


func check_direction(actual: Vector3, expected: Vector3, message: String) -> void:
	check(
		actual.distance_to(expected) < 0.01, "%s: expected %s, got %s" % [message, expected, actual]
	)


func tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


## The main scene without its fight, for tests that rushers would disturb. Not in
## the tree yet.
func room_without_rushers() -> Node:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.get_node("Fight").free()
	return main


## Sends input as a device would. Without the flush it would wait for the next
## drawn frame, which is many physics ticks away in `run_physics`.
func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()


## Lets `seconds` of game time pass, calling `each_tick` after every physics tick.
func run_physics(seconds: float, each_tick: Callable = Callable()) -> void:
	var ticks: int = Engine.physics_ticks_per_second
	var max_steps: int = Engine.max_physics_steps_per_frame
	Engine.physics_ticks_per_second = ticks * PHYSICS_SPEEDUP
	Engine.max_physics_steps_per_frame = max_steps * PHYSICS_SPEEDUP
	Engine.time_scale = PHYSICS_SPEEDUP
	for _tick: int in ceili(seconds * ticks):
		await tree().physics_frame
		if each_tick.is_valid():
			each_tick.call()
	Engine.time_scale = 1.0
	Engine.max_physics_steps_per_frame = max_steps
	Engine.physics_ticks_per_second = ticks


## Finishes any turn and catch-up of the camera at once. `run_physics` can't be
## used to wait for them, because the camera moves in drawn frames and few of
## those happen while physics runs fast.
func settle_camera(rig: CameraRig) -> void:
	rig._process(10.0)
