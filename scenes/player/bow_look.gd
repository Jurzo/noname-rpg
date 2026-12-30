extends Node3D
## The bow in the character's hand. It turns to the front and bends while it is
## drawn, and the arrow brightens when the draw is full.

const Phase := PlayerActions.Phase
## Degrees to the left of straight ahead at rest, and how far the bow is laid over,
## so that its shape shows from the high camera.
const REST_YAW: float = 60.0
const LAY_OVER: float = 65.0
## Share of the draw time in which it comes to the front.
const RAISE: float = 0.2
## Metres that a full draw pulls the string, and the tips with it.
const PULL: float = 0.42
const TIP_PULL: float = 0.14
## The upper half from the grip to the tip. The other half is its mirror image.
const ELBOW: Vector3 = Vector3(0, 0.36, 0.06)
const TIP: Vector3 = Vector3(0, 0.62, 0.26)
## Metres from the string to the middle of the arrow on it.
const ARROW_AHEAD: float = 0.45
## Seconds that the arrow lights up when the draw becomes full, and how bright it
## stays after that.
const READY_FLASH: float = 0.12
const READY_GLOW: float = 0.45

@export var player: Player

var _full_for: float = 0.0

@onready var _grip: Node3D = $Grip
@onready var _inner: Array[MeshInstance3D] = [$Grip/UpperInner, $Grip/LowerInner]
@onready var _outer: Array[MeshInstance3D] = [$Grip/UpperOuter, $Grip/LowerOuter]
@onready var _string: Array[MeshInstance3D] = [$Grip/UpperString, $Grip/LowerString]
@onready var _arrow: MeshInstance3D = $Grip/Arrow


func _ready() -> void:
	_grip.rotation_degrees.z = LAY_OVER


# In physics ticks, so that the engine smooths it between them like the body.
func _physics_process(delta: float) -> void:
	visible = player.weapon.kind == WeaponData.Kind.RANGED
	if not visible:
		return
	var amount: float = player.actions.progress()
	var raised: float = 0.0
	var drawn: float = 0.0
	match player.actions.phase:
		Phase.DRAW:
			raised = smoothstep(0.0, RAISE, amount)
			drawn = ease(amount, 0.6)
		Phase.RECOVERY:
			raised = 1.0 - smoothstep(0.5, 1.0, amount)
	rotation_degrees.y = lerpf(REST_YAW, 0.0, raised)
	_bend(drawn)
	_show_arrow(drawn, delta)


func _bend(drawn: float) -> void:
	var nock: Vector3 = Vector3(0, 0, TIP.z + PULL * drawn)
	for half: int in 2:
		var mirror: Vector3 = Vector3(1, 1 - 2 * half, 1)
		var tip: Vector3 = (TIP + Vector3(0, -0.5, 1) * TIP_PULL * drawn) * mirror
		_span(_inner[half], Vector3.ZERO, ELBOW * mirror)
		_span(_outer[half], ELBOW * mirror, tip)
		_span(_string[half], tip, nock)


func _show_arrow(drawn: float, delta: float) -> void:
	_arrow.visible = player.actions.phase == Phase.DRAW
	_arrow.position.z = TIP.z + PULL * drawn - ARROW_AHEAD
	_full_for = _full_for + delta if _arrow.visible and drawn >= 1.0 else 0.0
	var glow: float = 0.0
	if _full_for > 0.0:
		glow = 1.0 if _full_for <= READY_FLASH else READY_GLOW
	_arrow.set_instance_shader_parameter(&"flash", glow)


## Stretches a part, which is one metre long, from one point to another.
func _span(part: MeshInstance3D, from: Vector3, to: Vector3) -> void:
	part.position = (from + to) / 2.0
	part.basis = Basis.looking_at(to - from, Vector3.RIGHT).scaled_local(
		Vector3(1, 1, from.distance_to(to))
	)
