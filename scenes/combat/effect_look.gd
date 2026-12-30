extends Node3D
## Shows the effects on someone: bubbles for poison, and a ring around the body for a
## slow. Place it on the ground. Neither covers the ground, where warnings show.

@export var hurtbox: Hurtbox

@onready var _bubbles: CPUParticles3D = $Bubbles
@onready var _ring: MeshInstance3D = $Ring


func _physics_process(_delta: float) -> void:
	_bubbles.emitting = hurtbox.effects.is_poisoned()
	_ring.visible = hurtbox.effects.is_slowed()
