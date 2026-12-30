class_name Bolt
extends Arrow
## A magic bolt. It flies like an arrow, but bursts where its flight ends.

@onready var _look: Node3D = $Look
@onready var _sparks: CPUParticles3D = $Sparks


func _on_target() -> void:
	_burst()


func _on_flight_over() -> void:
	_burst()


func _stick(_at: Vector3) -> void:
	_burst()


func _burst() -> void:
	_enter(State.STUCK)
	_look.visible = false
	_sparks.emitting = true
