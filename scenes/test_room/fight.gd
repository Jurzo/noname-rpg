extends Node
## Three rushers to fight. The room starts over with a key, or when no player
## stands any more.

## Seconds to see what happened before the room starts over.
const PAUSE: float = 1.5


func _ready() -> void:
	for player: Player in get_tree().get_nodes_in_group(&"players"):
		player.defeated.connect(_on_player_defeated)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart_room"):
		_restart()


func _on_player_defeated() -> void:
	for player: Player in get_tree().get_nodes_in_group(&"players"):
		if not player.is_defeated():
			return
	var pause: Tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	pause.tween_callback(_restart).set_delay(PAUSE)


func _restart() -> void:
	get_tree().reload_current_scene()
