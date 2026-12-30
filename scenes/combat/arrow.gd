class_name Arrow
extends Node3D
## Flies straight and hits the first thing in its way. After its flight it falls to
## the ground, and hurts nobody any more.

## Seconds that it stays where it got stuck.
const STUCK_TIME: float = 1.5
## Seconds that it falls at most, in case there is no ground.
const FALL_TIME: float = 2.0
## Share of its speed that is left when it starts to fall.
const FALL_SPEED: float = 0.15
## Metres that the tip goes into what it hits.
const DEPTH: float = 0.1
## Metres that it flies unseen, or its end would stick out of the shooter's back.
const HIDDEN: float = 1.0

enum State { FLYING, FALLING, STUCK }

var state: State = State.FLYING

var _attack: AttackData
var _velocity: Vector3
## Metres left to fly, and flown.
var _flight_left: float
var _flown: float = 0.0
var _of_enemy: bool
## What it can't hit: the shooter, and whoever it has passed through.
var _passes: Array[RID] = []
var _seconds: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


## Lets one fly from the middle of `own`, the shooter, along a unit direction. From
## the middle, so that nothing fits between the shooter and the arrow.
static func shoot(data: ShotData, drawn: float, own: Hurtbox, direction: Vector3, into: Node) -> void:
	var arrow: Arrow = data.projectile.instantiate()
	arrow._attack = data.duplicate()
	arrow._attack.damage = data.damage_at(drawn)
	if data.is_drawn():
		arrow._attack.weight = AttackData.Weight.HEAVY if drawn >= 1.0 else AttackData.Weight.LIGHT
	arrow._velocity = direction * data.speed
	arrow._flight_left = data.flight_at(drawn)
	arrow._of_enemy = own.is_enemy
	arrow._passes = [own.get_rid()]
	arrow.visible = false
	into.add_child(arrow)
	arrow.global_position = own.global_position
	arrow._point_ahead()
	arrow.reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	_seconds += delta
	match state:
		State.FLYING:
			_fly(delta)
		State.FALLING:
			_velocity.y -= _gravity * delta
			_point_ahead()
			var hit: Dictionary = _first_in_way(_velocity * delta, Melee.WORLD_LAYER)
			if not hit.is_empty():
				_stick(hit["position"])
			elif _seconds > FALL_TIME:
				queue_free()
			else:
				global_position += _velocity * delta
		State.STUCK:
			if _seconds > STUCK_TIME:
				queue_free()


func _fly(delta: float) -> void:
	var step: Vector3 = _velocity.normalized() * minf(_velocity.length() * delta, _flight_left)
	# Again after everything that it passes through.
	while true:
		var hit: Dictionary = _first_in_way(step, Melee.WORLD_LAYER | Melee.HURTBOX_LAYER)
		if hit.is_empty():
			break
		var target: Hurtbox = hit["collider"] as Hurtbox
		if target == null:
			_stick(hit["position"])
			return
		var along_floor: Vector3 = Vector3(_velocity.x, 0, _velocity.z).normalized()
		if not (_of_enemy and target.is_enemy) and target.take(_attack, along_floor):
			_on_target()
			return
		_passes.append(target.get_rid())
	global_position += step
	_flight_left -= step.length()
	_flown += step.length()
	visible = _flown >= HIDDEN
	if _flight_left <= 0.0:
		_on_flight_over()


## Looks along the whole step, so that nothing is skipped at any speed.
func _first_in_way(step: Vector3, layers: int) -> Dictionary:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		global_position, global_position + step, layers, _passes
	)
	ray.collide_with_areas = true
	# Someone may have walked over it since the last step.
	ray.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(ray)


func _on_target() -> void:
	queue_free()


func _on_flight_over() -> void:
	_velocity *= FALL_SPEED
	_enter(State.FALLING)


func _stick(at: Vector3) -> void:
	global_position = at + _velocity.normalized() * DEPTH
	_enter(State.STUCK)


func _enter(next: State) -> void:
	state = next
	visible = true
	_seconds = 0.0


func _point_ahead() -> void:
	var up: Vector3 = Vector3.UP if absf(_velocity.normalized().y) < 0.99 else Vector3.RIGHT
	global_basis = Basis.looking_at(_velocity, up)