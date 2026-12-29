extends "res://tests/test_case.gd"

const WITH_BOTH: Array[StringName] = [
	&"move_left", &"move_right", &"move_up", &"move_down", &"camera_turn_left", &"camera_turn_right"
]
## With a mouse, the cursor's place is the aim, so these have no key.
const CONTROLLER_ONLY: Array[StringName] = [&"aim_left", &"aim_right", &"aim_up", &"aim_down"]


func test_every_action_has_its_bindings() -> void:
	for action: StringName in WITH_BOTH:
		check(_has_key(action), "%s has a key" % action)
	for action: StringName in WITH_BOTH + CONTROLLER_ONLY:
		check(_has_controller(action), "%s has a controller binding" % action)


func test_no_action_is_missing_from_this_test() -> void:
	for action: StringName in _game_actions():
		check(action in WITH_BOTH or action in CONTROLLER_ONLY, "%s is listed here" % action)


func test_no_binding_is_shared() -> void:
	var actions: Array[StringName] = _game_actions()
	for first: int in actions.size():
		for second: int in range(first + 1, actions.size()):
			for event: InputEvent in InputMap.action_get_events(actions[first]):
				check(
					not InputMap.action_has_event(actions[second], event),
					"%s and %s share %s" % [actions[first], actions[second], event.as_text()]
				)


func test_keys_go_by_place_on_the_keyboard() -> void:
	for action: StringName in WITH_BOTH:
		for event: InputEvent in InputMap.action_get_events(action):
			if event is InputEventKey:
				var key: InputEventKey = event
				check(key.physical_keycode != 0 and key.keycode == 0, "%s on any layout" % action)


func test_keys_and_buttons_turn_the_camera() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var rig: CameraRig = main.get_node("CameraRig")
	tree().root.add_child(main)
	await run_physics(0.1)

	_key(KEY_E, true)
	_key(KEY_E, false)
	await run_physics(0.2)
	check_eq(rig.step, 1, "E turns one step")
	_key(KEY_Q, true)
	_key(KEY_Q, false)
	_button(JOY_BUTTON_LEFT_SHOULDER)
	await run_physics(0.2)
	check_eq(rig.step, -1, "Q and the left shoulder button turn back")
	_button(JOY_BUTTON_RIGHT_SHOULDER)
	check_eq(rig.step, 0, "the right shoulder button turns one step")
	main.free()


func test_moving_follows_the_screen() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var player: Player = main.get_node("Player")
	var rig: CameraRig = main.get_node("CameraRig")
	tree().root.add_child(main)
	await run_physics(0.1)
	var on_screen: Dictionary[Key, Vector2] = {
		KEY_W: Vector2.UP, KEY_A: Vector2.LEFT, KEY_S: Vector2.DOWN, KEY_D: Vector2.RIGHT
	}
	# Not turned, one step and three steps.
	for turn: int in [0, 1, 2]:
		rig.turn(turn)
		settle_camera(rig)
		for key: Key in on_screen:
			var wanted: Vector2 = on_screen[key]
			_key(key, true)
			await run_physics(0.2)
			_check_walks(player, rig, wanted, OS.get_keycode_string(key))
			_key(key, false)
			_stick(wanted)
			await run_physics(0.2)
			_check_walks(player, rig, wanted, "left stick %s" % wanted)
			_stick(Vector2.ZERO)
	main.free()


## Compares with the camera's own axes, not with the maths the game uses.
func _check_walks(player: Player, rig: CameraRig, wanted: Vector2, what: String) -> void:
	var right: Vector3 = rig.camera.global_basis.x
	var up: Vector3 = Vector3.UP.cross(right)
	var expected: Vector3 = (right * wanted.x - up * wanted.y) * player.speed
	check_direction(player.velocity, expected, "%s at camera step %d" % [what, rig.step])


func _stick(to: Vector2) -> void:
	for axis: JoyAxis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
		event.axis = axis
		event.axis_value = to.x if axis == JOY_AXIS_LEFT_X else to.y
		send(event)


func _game_actions() -> Array[StringName]:
	return InputMap.get_actions().filter(
		func(action: StringName) -> bool: return not action.begins_with("ui_")
	)


func _has_key(action: StringName) -> bool:
	return InputMap.action_get_events(action).any(
		func(event: InputEvent) -> bool: return event is InputEventKey
	)


func _has_controller(action: StringName) -> bool:
	return InputMap.action_get_events(action).any(
		func(event: InputEvent) -> bool:
			return event is InputEventJoypadButton or event is InputEventJoypadMotion
	)


func _key(code: Key, pressed: bool) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	send(event)


func _button(index: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventJoypadButton = InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = pressed
		send(event)
