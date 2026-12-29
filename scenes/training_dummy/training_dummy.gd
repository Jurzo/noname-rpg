class_name TrainingDummy
extends StaticBody3D
## Something to hit. It wobbles when struck, falls over at zero health and stands
## up again, unhurt, a moment later.

## Seconds on the ground.
const DOWN_TIME: float = 2.0
## Radians per second that one point of damage tips it.
const TIP_PER_DAMAGE: float = 0.5
## How strongly it returns upright, and how soon it stops wobbling.
const SPRING: float = 160.0
const DAMPING: float = 11.0

## Radians that it leans towards x and z.
var _lean: Vector2 = Vector2.ZERO
var _lean_speed: Vector2 = Vector2.ZERO
## Where it comes to rest: upright, or flat on the ground.
var _lean_goal: Vector2 = Vector2.ZERO
var _down_left: float = 0.0

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var _look: Node3D = $Look
@onready var _body: MeshInstance3D = $Look/Body


func _ready() -> void:
	hurtbox.was_hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	if _down_left > 0.0:
		_down_left -= delta
		if _down_left <= 0.0:
			_lean_goal = Vector2.ZERO
			hurtbox.health.refill()
	_lean_speed += ((_lean_goal - _lean) * SPRING - _lean_speed * DAMPING) * delta
	_lean = (_lean + _lean_speed * delta).limit_length(PI / 2.0)
	var axis: Vector3 = Vector3(_lean.y, 0, -_lean.x) * global_basis
	_look.basis = Basis.IDENTITY if axis.is_zero_approx() else Basis(axis.normalized(), _lean.length())
	_body.set_instance_shader_parameter(&"flash", 1.0 if hurtbox.is_flashing() else 0.0)


func _on_hit(attack: AttackData, direction: Vector3) -> void:
	var away: Vector2 = Vector2(direction.x, direction.z)
	_lean_speed += away * attack.damage * TIP_PER_DAMAGE
	if hurtbox.health.is_empty():
		_lean_goal = away * PI / 2.0
		_down_left = DOWN_TIME
