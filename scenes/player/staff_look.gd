extends Node3D
## The staff in the character's hand. It tips forward to cast, and its crystal goes
## dark while there is too little focus for a bolt.

const Phase := PlayerActions.Phase
## Degrees that it leans forward at rest and while casting.
const REST_TILT: float = -12.0
const CAST_TILT: float = -62.0
## Share of the recovery after which it comes back.
const HOLD: float = 0.3

@export var player: Player
## For the crystal without focus.
@export var spent: Material

@onready var _crystal: MeshInstance3D = $Crystal


# In physics ticks, so that the engine smooths it between them like the body.
func _physics_process(_delta: float) -> void:
	visible = player.weapon.kind == WeaponData.Kind.MAGIC
	if not visible:
		return
	var amount: float = player.actions.progress()
	var raised: float = 0.0
	match player.actions.phase:
		Phase.WIND_UP:
			raised = ease(amount, 0.4)
		Phase.RECOVERY:
			raised = 1.0 - smoothstep(HOLD, 1.0, amount)
	rotation_degrees.x = lerpf(REST_TILT, CAST_TILT, raised)
	var enough: bool = player.actions.focus.current >= player.weapon.light.focus
	_crystal.material_override = null if enough else spent
