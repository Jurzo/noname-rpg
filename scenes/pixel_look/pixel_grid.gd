class_name PixelGrid
## Maths for drawing the world at a low resolution, apart from the nodes that
## use it. "Pixel" here means one pixel of the low-resolution picture.

## The picture this look is made for. It fits 1920×1080 three times and
## 2560×1440 four times.
const BASE_SIZE: Vector2 = Vector2(640, 360)
## How much of the world one pixel covers, so that 360 pixels show 13 metres.
const METRES_PER_PIXEL: float = 13.0 / 360.0
## Where the grid lies in the world, in pixels. Uneven, because edges at round
## coordinates would otherwise run exactly through the middle of pixels, and
## rounding errors would make those pixels flicker.
const OFFSET: Vector2 = Vector2(0.37, 0.21)


## How many screen pixels wide one pixel is. Always whole, and the nearest fit
## for the window. The picture fills the window, so a window of another size sees
## a little more or less of the world instead of getting black bars.
static func scale_for(window: Vector2) -> int:
	return maxi(1, roundi(minf(window.x / BASE_SIZE.x, window.y / BASE_SIZE.y)))


## The size to draw, in pixels: enough to cover the window, plus an edge to shift
## into. Always even, so that the middle is a corner between pixels.
static func picture_size(window: Vector2, scale: int) -> Vector2i:
	var half: Vector2 = window / scale / 2.0
	return Vector2i(ceili(half.x) + 1, ceili(half.y) + 1) * 2


## Moves a camera sideways and up or down, as it sees it, to the nearest whole
## pixel. The grid lies still in the world, so still objects always cover the
## same pixels.
static func snap(position: Vector3, basis: Basis) -> Vector3:
	var off: Vector2 = leftover(position, basis) * METRES_PER_PIXEL
	return position - off.x * basis.x - off.y * basis.y


## How far the position is from its snapped one, in pixels: x right, y up.
static func leftover(position: Vector3, basis: Basis) -> Vector2:
	var exact: Vector2 = Vector2(position.dot(basis.x), position.dot(basis.y)) / METRES_PER_PIXEL
	return exact - ((exact - OFFSET).round() + OFFSET)
