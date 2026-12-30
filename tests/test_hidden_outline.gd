extends "res://tests/test_case.gd"
## The parts that make the outline of a hidden character. Whether it shows in the
## right places needs a graphics card and eyes, so that isn't tested here.

const OUTLINE: ShaderMaterial = preload("res://scenes/pixel_look/hidden_outline.tres")


func test_every_solid_part_of_every_player_has_it() -> void:
	var main: Node = room_without_rushers()
	main.add_child((load("res://scenes/player/player.tscn") as PackedScene).instantiate())
	tree().root.add_child(main)
	var players: Array[Node] = tree().get_nodes_in_group(&"players")
	check_eq(players.size(), 2, "players")
	for player: Node in players:
		for mesh: MeshInstance3D in player.find_children("*", "MeshInstance3D", true, false):
			var expected: Material = null if mesh.name == &"Slash" else OUTLINE
			check_eq(mesh.material_overlay, expected, "outline of %s" % mesh.name)
	main.free()


func test_a_defeated_player_has_none() -> void:
	var main: Node = room_without_rushers()
	tree().root.add_child(main)
	var player: Player = main.get_node("Player")
	player.hurtbox.health.lose(player.hurtbox.health.maximum)
	await run_physics(0.1)
	for mesh: MeshInstance3D in player.find_children("*", "MeshInstance3D", true, false):
		check_eq(mesh.material_overlay, null, "outline of %s" % mesh.name)
	main.free()


func test_the_line_goes_around_all_four_sides() -> void:
	var sides: Array[Vector2] = []
	var line: ShaderMaterial = OUTLINE.next_pass
	while line != null:
		check(line.render_priority > OUTLINE.render_priority, "drawn after the silhouette")
		sides.append(line.get_shader_parameter(&"shift"))
		line = line.next_pass
	sides.sort()
	check_eq(
		sides,
		[Vector2.LEFT, Vector2(0, -1), Vector2(0, 1), Vector2.RIGHT] as Array[Vector2],
		"one pixel to each side"
	)


func test_faded_things_are_in_front_before_the_outline_is_drawn() -> void:
	check(SeeThrough.FADED_DEPTH.render_priority > 0, "after everything see-through")
	check(SeeThrough.FADED_DEPTH.render_priority < OUTLINE.render_priority, "before the outline")
