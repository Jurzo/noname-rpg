extends EnemyLook
## The shooter leans back to warn, while an ember grows over its hand. The ground on the
## way of the shot turns red, up to the first thing that would stop it.

const Phase := PlayerActions.Phase
## Degrees. Positive is backwards.
const WARN_LEAN: float = 14.0
const SHOT_LEAN: float = -18.0
const STRENGTH: float = 0.6
## Metres from the middle of the lane to its side.
const LANE_SIDE: float = 0.3

@onready var _lane: MeshInstance3D = $"../Lane"
@onready var _ember: Node3D = $Ember


func _lean() -> float:
	var amount: float = enemy.actions.progress()
	match enemy.actions.phase:
		Phase.WIND_UP:
			return WARN_LEAN * ease(amount, 0.4)
		Phase.RECOVERY:
			return SHOT_LEAN * (1.0 - amount)
	return 0.0


func _show_warning() -> void:
	var warns: bool = enemy.actions.phase == Phase.WIND_UP
	var amount: float = enemy.actions.progress() if warns else 0.0
	_ember.visible = warns
	_ember.scale = Vector3.ONE * lerpf(0.3, 1.0, amount)
	_lane.visible = warns
	if not warns:
		return
	var length: float = _length()
	_lane.scale = Vector3(LANE_SIDE, 1, length)
	_lane.set_instance_shader_parameter(&"filled", amount)
	_lane.set_instance_shader_parameter(&"strength", STRENGTH)


## Metres that the shot would fly now.
func _length() -> float:
	var from: Vector3 = enemy.hurtbox.global_position
	var flight: float = (enemy.attack as ShotData).flight
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		from, from + enemy.facing() * flight, Melee.WORLD_LAYER
	)
	var hit: Dictionary = enemy.get_world_3d().direct_space_state.intersect_ray(ray)
	return flight if hit.is_empty() else from.distance_to(hit["position"])
