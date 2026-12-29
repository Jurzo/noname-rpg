extends "res://tests/test_case.gd"
## The crystal cave's concept art opens, and its keys lead to places where the
## player stands on open floor. How it looks needs eyes.


func test_the_number_keys_lead_to_places_on_the_floor() -> void:
	var cave: Node3D = (
		(load("res://scenes/concepts/crystal-cave/cave.tscn") as PackedScene).instantiate()
	)
	tree().root.add_child(cave)
	await tree().physics_frame
	var player: Node3D = cave.get_node("Player")
	var seen: Array[Vector3] = []
	for key: Key in [KEY_1, KEY_2, KEY_3, KEY_4] as Array[Key]:
		var event: InputEventKey = InputEventKey.new()
		event.physical_keycode = key
		event.pressed = true
		cave.call("_unhandled_input", event)
		var at: Vector3 = player.position
		check(at not in seen, "key %s leads somewhere new" % OS.get_keycode_string(key))
		seen.append(at)
		# The player is 0.4 m from middle to side.
		var out: float = (cave.call("_shape", at.x, at.z) as Vector2).y
		check(out < -0.5, "key %s leads to open floor" % OS.get_keycode_string(key))
	cave.free()
