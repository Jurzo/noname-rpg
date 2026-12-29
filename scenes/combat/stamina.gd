class_name Stamina
extends RefCounted
## What dodges and heavy attacks cost. Refills over time.

## Something was asked for that costs more than there is.
signal refused

const MAXIMUM: float = 100.0
## Points per second.
const REFILL_RATE: float = 30.0

var current: float = MAXIMUM


## Takes the cost and returns true, or takes nothing when there isn't enough.
func spend(cost: float) -> bool:
	if current < cost:
		refused.emit()
		return false
	current -= cost
	return true


func refill(delta: float) -> void:
	current = minf(MAXIMUM, current + REFILL_RATE * delta)
