extends Node3D
## Shows what the character does. Pills have no limbs, so the weapon's own
## movement shows an attack, and a lean shows a dodge. `bow_look.gd` and
## `staff_look.gd` show the other weapons.

const Phase := PlayerActions.Phase
## Where the weapon rests: degrees to the left of straight ahead, and upwards.
const REST_YAW: float = -65.0
const REST_PITCH: float = 40.0
## Degrees that a wind-up goes past the start of the arc.
const WIND_UP_EXTRA: float = 25.0
## Metres from the middle of the body to the handle.
const HAND: float = 0.45
## Degrees.
const DODGE_LEAN: float = 35.0
## How much the body brightens while attacks pass through it.
const UNTOUCHABLE_GLOW: float = 0.55
const SLASH_STRENGTH: float = 0.7
## Seconds to fall over at zero health.
const FALL_TIME: float = 0.35

@export var player: Player

## From 0, standing, to 1, on the ground.
var _fallen: float = 0.0

@onready var _weapon: Node3D = $Weapon
@onready var _blade: MeshInstance3D = $Weapon/Blade
@onready var _slash: MeshInstance3D = $Slash
@onready var _body: MeshInstance3D = $Body


# In physics ticks, so that the engine smooths it between them like the body.
func _physics_process(delta: float) -> void:
	_show_weapon(player.actions)
	_show_slash(player.actions)
	basis = _lean(player.actions)
	if player.is_defeated():
		# It lies partly in the floor, which would count as being hidden.
		for part: MeshInstance3D in find_children("*", "MeshInstance3D"):
			part.material_overlay = null
		_fallen = minf(1.0, _fallen + delta / FALL_TIME)
		basis = Basis(Vector3.RIGHT, _fallen * _fallen * PI / 2.0)
	var glow: float = UNTOUCHABLE_GLOW if player.hurtbox.untouchable else 0.0
	_body.set_instance_shader_parameter(&"flash", 1.0 if player.hurtbox.is_flashing() else glow)


func _show_weapon(actions: PlayerActions) -> void:
	_weapon.visible = player.weapon.kind == WeaponData.Kind.MELEE
	if not _weapon.visible:
		return
	var yaw: float = REST_YAW
	var pitch: float = REST_PITCH
	var reach: float = player.weapon.light.reach
	var amount: float = actions.progress()
	if actions.phase != Phase.FREE and actions.phase != Phase.DODGE:
		reach = actions.attack.reach
		var side: float = actions.attack.arc / 2.0
		match actions.phase:
			Phase.WIND_UP:
				yaw = lerpf(REST_YAW, -side - WIND_UP_EXTRA, ease(amount, 0.4))
				pitch = lerpf(REST_PITCH, 0.0, amount)
			Phase.HIT:
				yaw = lerpf(-side, side, amount)
				pitch = 0.0
			Phase.RECOVERY:
				var back: float = smoothstep(0.3, 1.0, amount)
				yaw = lerpf(side, REST_YAW, back)
				pitch = lerpf(0.0, REST_PITCH, back)
	_weapon.rotation_degrees = Vector3(pitch, yaw, 0)
	var length: float = reach - HAND
	_blade.scale.z = length
	_blade.position.z = -HAND - length / 2.0


## A bright trail over the ground that a melee attack covers.
func _show_slash(actions: PlayerActions) -> void:
	_slash.visible = false
	if player.weapon.kind != WeaponData.Kind.MELEE:
		return
	var amount: float = actions.progress()
	var end: float = 1.0
	var strength: float = 0.0
	if actions.phase == Phase.HIT:
		end = amount
		strength = SLASH_STRENGTH
	elif actions.phase == Phase.RECOVERY:
		strength = SLASH_STRENGTH * (1.0 - amount * 2.0)
	_slash.visible = strength > 0.0
	if not _slash.visible:
		return
	var side: float = deg_to_rad(actions.attack.arc / 2.0)
	_slash.scale = Vector3(actions.attack.reach, 1, actions.attack.reach)
	_slash.set_instance_shader_parameter(&"start", -side)
	_slash.set_instance_shader_parameter(&"end", lerpf(-side, side, end))
	_slash.set_instance_shader_parameter(&"strength", strength)


func _lean(actions: PlayerActions) -> Basis:
	if actions.phase != Phase.DODGE:
		return Basis.IDENTITY
	var axis: Vector3 = Vector3.UP.cross(player.dodge_direction) * player.global_basis
	return Basis(axis.normalized(), deg_to_rad(DODGE_LEAN) * sin(actions.progress() * PI))
