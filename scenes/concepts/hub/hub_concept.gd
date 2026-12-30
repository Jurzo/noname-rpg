class_name HubConcept
extends Node3D
## Base for concept art: a still scene seen through the game's own camera. Q and E turn the camera, W A S D moves the view, and Z switches
## between near, as in the game, and far.

const VIEW_SPEED: float = 12.0

@onready var focus: Node3D = $Focus
@onready var rig: CameraRig = $CameraRig
@onready var view: PixelView = $PixelView
@onready var player: Player = $Player


func _ready() -> void:
	# There is nothing to stand on. The player is only here to be seen.
	player.set_physics_process(false)
	build()


## Each scene builds its own.
func build() -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera_turn_left"):
		rig.turn(-1)
	elif event.is_action_pressed(&"camera_turn_right"):
		rig.turn(1)
	elif event is InputEventKey and event.is_pressed() and not event.is_echo():
		if (event as InputEventKey).physical_keycode == KEY_Z:
			view.zoom_out = 1 - view.zoom_out


func _physics_process(delta: float) -> void:
	var move: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	focus.position += PlayerMotion.camera_relative(move, rig.yaw) * VIEW_SPEED * delta


func light(
	pitch: float, yaw: float, sun: String, energy: float, ambient: String, ambient_energy: float,
	sky: String
) -> void:
	ConceptKit.daylight(self, pitch, yaw, sun, energy, ambient, ambient_energy, sky)
