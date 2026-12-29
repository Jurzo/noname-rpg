extends Label
## Shows how fast the game runs, for judging it on a real computer.

var _seconds: float = 0.0
var _frames: int = 0
var _slowest: float = 0.0


func _process(delta: float) -> void:
	_seconds += delta
	_frames += 1
	_slowest = maxf(_slowest, delta)
	if _seconds >= 1.0:
		text = "%d fps, slowest frame %.1f ms" % [roundi(_frames / _seconds), _slowest * 1000.0]
		_seconds = 0.0
		_frames = 0
		_slowest = 0.0
