class_name Effects
extends RefCounted
## What attacks leave behind on whoever they hit, for a while: poison and a slow.
## The same effect again starts its time over, and doesn't add up.

## Seconds between two losses of health to poison.
const POISON_EVERY: float = 1.0
## Ticks can add up to a hair less than the times they should reach.
const ROUNDING: float = 0.0001

## The poison as an attack of its own, with the damage of one loss.
var poison: AttackData = AttackData.new()
## Where the poisoned one was hit towards.
var poison_direction: Vector3 = Vector3.ZERO

var _poison_left: float = 0.0
var _poison_wait: float = 0.0
var _slow_left: float = 0.0
var _slowed_to: float = 1.0


func add(attack: AttackData, direction: Vector3) -> void:
	if attack.poison_time > 0.0:
		# Poison that is under way keeps its rhythm, or quick hits would hold it off.
		if not is_poisoned():
			_poison_wait = POISON_EVERY
		_poison_left = attack.poison_time
		poison.damage = attack.poison_damage
		poison_direction = direction
	if attack.slow_time > 0.0:
		_slow_left = attack.slow_time
		_slowed_to = attack.slowed_to


## Returns whether poison takes health now.
func tick(delta: float) -> bool:
	_slow_left = maxf(0.0, _slow_left - delta)
	if not is_poisoned():
		return false
	_poison_left -= delta
	_poison_wait -= delta
	if _poison_left <= ROUNDING:
		_poison_left = 0.0
	if _poison_wait > ROUNDING:
		return false
	_poison_wait += POISON_EVERY
	return true


func clear() -> void:
	_poison_left = 0.0
	_slow_left = 0.0


func is_poisoned() -> bool:
	return _poison_left > 0.0


func is_slowed() -> bool:
	return _slow_left > 0.0


## Share of the walking speed that is left.
func move_share() -> float:
	return _slowed_to if is_slowed() else 1.0
