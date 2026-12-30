class_name CameraRig
extends Node3D
## The high angled camera (D-0001). It follows the target it is given and turns
## around it in equal steps.

const STEPS_PER_TURN: int = 8
## Closer than this to the next step, in radians, a turn is over. Less than a pixel
## at the edge of the screen; without it, pixels would flicker long after a turn.
const TURN_DONE: float = 0.001

@export var target: Node3D
## How tightly it follows. At 10, it trails a walking character by half a metre.
@export var follow_rate: float = 10.0
## How quickly it turns to the next step. At 12, most of a turn takes 0.2 s.
@export var turn_rate: float = 12.0
## Metres that the camera is moved back. Nothing looks different, but it cuts through the
## tops of tall things from its usual distance.
@export var back: float = 0.0

## Steps turned since the start. Not wrapped, so quick presses add up instead of
## taking the short way round.
var step: int = 0
## The angle shown right now, in radians. It trails the step while turning.
var yaw: float = 0.0

var _target_before: Vector3 = Vector3.ZERO

@onready var camera: Camera3D = $Camera


func _ready() -> void:
	camera.position += camera.basis.z * back
	# Shadows fade out near the end of what the camera sees.
	camera.far += back
	if target != null:
		snap_to_target()


func _process(delta: float) -> void:
	yaw = CameraMotion.approach_angle(yaw, goal_yaw(), turn_rate, delta)
	if absf(goal_yaw() - yaw) < TURN_DONE:
		yaw = goal_yaw()
	rotation.y = yaw
	if target == null:
		return
	# The target moves in physics ticks; this is where it is drawn this frame.
	var target_now: Vector3 = target.get_global_transform_interpolated().origin
	global_position = CameraMotion.follow(
		global_position, _target_before, target_now, follow_rate, delta
	)
	_target_before = target_now


## Turns by whole steps. Positive moves the camera to its own right.
func turn(steps: int) -> void:
	step += steps


## The angle it is turning to.
func goal_yaw() -> float:
	return step * TAU / STEPS_PER_TURN


## Jumps straight to the target, for the start and for teleports.
func snap_to_target() -> void:
	_target_before = target.global_position
	global_position = _target_before
