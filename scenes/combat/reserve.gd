class_name Reserve
extends RefCounted
## Points that actions cost and that refill over time: stamina, or focus.

## Something was asked for that costs more than there is.
signal refused

const MAXIMUM: float = 100.0

var current: float = MAXIMUM
## Points per second.
var refill_rate: float


func _init(per_second: float) -> void:
	refill_rate = per_second


## Whether there is enough. Tells `refused` when there isn't.
func allows(cost: float) -> bool:
	if current < cost:
		refused.emit()
		return false
	return true


## Takes the cost and returns true, or takes nothing when there isn't enough.
func spend(cost: float) -> bool:
	if not allows(cost):
		return false
	current -= cost
	return true


func refill(delta: float) -> void:
	current = minf(MAXIMUM, current + refill_rate * delta)
