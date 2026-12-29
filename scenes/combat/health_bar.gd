extends ProgressBar
## Health above something in the world. Hidden while it is unhurt.

@export var hurtbox: Hurtbox
## Metres above the hurtbox.
@export var height: float = 1.3


func _process(_delta: float) -> void:
	visible = hurtbox.health.current < hurtbox.health.maximum
	var camera: Camera3D = get_viewport().get_camera_3d()
	if not visible or camera == null:
		return
	max_value = hurtbox.health.maximum
	value = hurtbox.health.current
	var above: Vector3 = hurtbox.global_position + Vector3.UP * height
	position = (camera.unproject_position(above) - size / 2.0).round()
