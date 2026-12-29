class_name PixelView
extends CanvasLayer
## Shows what a camera sees as a low-resolution picture, scaled up in whole steps.
##
## The given camera moves smoothly and draws nothing itself. A second one follows
## it in whole pixels, and the picture is shifted on screen by the leftover. What
## is on screen therefore matches the given camera, so aim with that one.

## Must be orthographic. Its size is set here, to fit the window.
@export var source: Camera3D
## Draws each pixel this many screen pixels smaller, to show more of the world.
@export var zoom_out: int = 0

@onready var viewport: SubViewport = $Viewport
@onready var camera: Camera3D = $Viewport/Camera
@onready var picture: TextureRect = $Picture


func _ready() -> void:
	# The world is drawn in `viewport` only, not a second time behind it.
	get_viewport().disable_3d = true
	picture.texture = viewport.get_texture()
	camera.near = source.near
	camera.far = source.far
	update()


func _process(_delta: float) -> void:
	update()


func update() -> void:
	var window: Vector2 = get_viewport().get_visible_rect().size
	var pixel: int = maxi(1, PixelGrid.scale_for(window) - zoom_out)
	var size: Vector2i = PixelGrid.picture_size(window, pixel)
	if viewport.size != size:
		viewport.size = size
	source.size = window.y / pixel * PixelGrid.METRES_PER_PIXEL
	camera.size = size.y * PixelGrid.METRES_PER_PIXEL

	var view: Transform3D = source.global_transform
	camera.global_transform = Transform3D(view.basis, PixelGrid.snap(view.origin, view.basis))
	var leftover: Vector2 = PixelGrid.leftover(view.origin, view.basis)
	var shift: Vector2 = Vector2(-leftover.x, leftover.y) * pixel
	picture.size = size * pixel
	# On whole screen pixels, or some pixels would look wider than others.
	picture.position = ((window - picture.size) / 2.0 + shift).round()
