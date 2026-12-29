extends "res://tests/test_case.gd"
## The maths and the scene that draw the world at a low resolution. How it looks
## needs eyes: light, outlines and shimmer aren't tested here.

const WINDOWS: Array[Vector2] = [
	Vector2(1920, 1080), Vector2(2560, 1440), Vector2(1280, 720), Vector2(1366, 768),
	Vector2(1920, 1009), Vector2(3440, 1440), Vector2(1001, 777), Vector2(320, 200)
]


func test_common_screens_fit_whole_pixels() -> void:
	check_eq(PixelGrid.scale_for(Vector2(1920, 1080)), 3, "1920×1080")
	check_eq(PixelGrid.scale_for(Vector2(2560, 1440)), 4, "2560×1440")
	check_eq(PixelGrid.scale_for(Vector2(1920, 1009)), 3, "1920×1080 with a title bar")
	check_eq(PixelGrid.scale_for(Vector2(100, 100)), 1, "a tiny window")


func test_the_camera_moves_in_whole_pixels() -> void:
	for step: int in CameraRig.STEPS_PER_TURN:
		var view: Basis = Basis(Vector3.UP, step * PI / 4) * Basis(Vector3.RIGHT, -PI / 4)
		var first: Vector3 = PixelGrid.snap(Vector3.ZERO, view)
		for i: int in 50:
			var exact: Vector3 = Vector3(0.031, 0.007, -0.019) * i
			var snapped_to: Vector3 = PixelGrid.snap(exact, view)
			var moved: Vector3 = (snapped_to - first) * view / PixelGrid.METRES_PER_PIXEL
			check_near(moved.x, roundf(moved.x), 0.001, "pixels sideways")
			check_near(moved.y, roundf(moved.y), 0.001, "pixels up")
			var off: Vector3 = (exact - snapped_to) * view / PixelGrid.METRES_PER_PIXEL
			check(maxf(absf(off.x), absf(off.y)) <= 0.501, "at most half a pixel off: %s" % off)
			check_near(off.z, 0.0, 0.001, "same distance")


func test_the_picture_matches_the_smooth_camera_and_fills_the_window() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var rig: CameraRig = main.get_node("CameraRig")
	var view: PixelView = main.get_node("PixelView")
	var window_before: Vector2i = tree().root.size
	tree().root.add_child(main)
	rig.set_process(false)
	for window: Vector2 in WINDOWS:
		tree().root.size = window
		check_eq(view.get_viewport().get_visible_rect().size, window, "window size")
		for i: int in 16:
			rig.rotation.y = i * PI / 4
			rig.position = Vector3(0.31, 0.07, -0.19) * i
			view.update()
			_check_picture(view, rig.camera, window)
	main.free()
	tree().root.size = window_before


func test_zooming_out_shows_more_in_smaller_pixels() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var view: PixelView = main.get_node("PixelView")
	var window_before: Vector2i = tree().root.size
	tree().root.add_child(main)
	tree().root.size = Vector2i(1920, 1080)
	view.zoom_out = 1
	view.update()
	check_eq(view.picture.size, Vector2(view.viewport.size * 2), "2 screen pixels instead of 3")
	check_near(view.source.size, 19.5, 0.001, "metres from top to bottom")
	view.zoom_out = 9
	view.update()
	check_eq(view.picture.size, Vector2(view.viewport.size), "never smaller than a screen pixel")
	main.free()
	tree().root.size = window_before


func test_the_picture_follows_by_itself() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var rig: CameraRig = main.get_node("CameraRig")
	var view: PixelView = main.get_node("PixelView")
	tree().root.add_child(main)
	rig.set_process(false)
	rig.position += Vector3(3.3, 0, 1.7)
	for _frame: int in 2:
		await tree().process_frame
	_check_picture(view, rig.camera, view.get_viewport().get_visible_rect().size)
	main.free()


func test_the_drawing_camera_is_not_moved_off_the_grid() -> void:
	# Interpolation between physics ticks would. A viewport doesn't pass on the
	# setting of the node above it, so it must be off on the camera itself.
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	tree().root.add_child(main)
	var view: PixelView = main.get_node("PixelView")
	check(not view.camera.is_physics_interpolated(), "no interpolation")
	main.free()


func _check_picture(view: PixelView, source: Camera3D, window: Vector2) -> void:
	var pixel: Vector2 = view.picture.size / Vector2(view.viewport.size)
	check_eq(pixel, Vector2.ONE * PixelGrid.scale_for(window), "whole and square pixels")
	var shown: Rect2 = view.picture.get_rect()
	check(shown.encloses(Rect2(Vector2.ZERO, window)), "%s covers %s" % [shown, window])
	for point: Vector3 in [Vector3.ZERO, Vector3(3, 1, -2), Vector3(-4, 0, 5)]:
		var aimed_at: Vector2 = source.unproject_position(point)
		var drawn_at: Vector2 = shown.position + view.camera.unproject_position(point) * pixel
		check(
			aimed_at.distance_to(drawn_at) < 1.0,
			"%s is drawn at %s but aimed at %s" % [point, drawn_at, aimed_at]
		)
