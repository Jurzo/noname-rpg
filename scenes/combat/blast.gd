class_name Blast
extends Node3D
## Shows on the ground where it will hit, then hits everyone there once. It stays
## flat on the ground, so that it never hides what an enemy does.

## Seconds that it can still be seen after the hit. The sparks need all of them.
const FADE: float = 0.45
## Seconds in which the wave runs to the rim.
const WAVE: float = 0.25
## Ticks can add up to a hair less than the times they should reach.
const ROUNDING: float = 0.0001

var _attack: BlastData
var _own: Hurtbox
var _landed: bool = false
var _seconds: float = 0.0

@onready var _area: MeshInstance3D = $Area
@onready var _sparks: CPUParticles3D = $Sparks
@onready var _light: OmniLight3D = $Light
@onready var _brightness: float = _light.light_energy


## `at` is a point on the ground, and `own` the caster's hurtbox.
static func cast(data: BlastData, own: Hurtbox, at: Vector3, into: Node) -> void:
	var blast: Blast = data.scene.instantiate()
	blast._attack = data
	blast._own = own
	into.add_child(blast)
	blast.global_position = at
	blast._show()
	blast.reset_physics_interpolation()


func _ready() -> void:
	_area.scale = Vector3(_attack.reach, 1, _attack.reach)
	_show()


func _physics_process(delta: float) -> void:
	_seconds += delta
	if not _landed and _seconds >= _attack.delay - ROUNDING:
		_landed = true
		_seconds = 0.0
		_sparks.emitting = true
		_strike()
	elif _landed and _seconds >= FADE:
		queue_free()
	_show()


func _strike() -> void:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var from: Vector3 = global_position + Vector3.UP * BlastAim.SPREADS_AT
	var all_around: AttackData = _attack.duplicate()
	all_around.arc = 360.0
	for target: Hurtbox in Melee.targets(space, from, Vector3.FORWARD, all_around, 1.0, _own):
		if target.is_enemy != _own.is_enemy:
			target.take(_attack, PlayerMotion.direction_to_point(from, target.global_position))


func _show() -> void:
	var wave: float = minf(1.0, _seconds / WAVE) if _landed else 0.0
	_area.set_instance_shader_parameter(&"warning", 1.0 if _landed else _seconds / _attack.delay)
	_area.set_instance_shader_parameter(&"wave", wave)
	_area.visible = wave < 1.0
	_light.light_energy = _brightness * (1.0 - wave if _landed else 0.0)
