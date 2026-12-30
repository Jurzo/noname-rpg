class_name Health
extends RefCounted
## Health of anything that can be hit.

var maximum: int
var current: int


func _init(full: int) -> void:
	maximum = full
	current = full


## Damage that is left after armour, rounded once.
static func after_armour(damage: int, armour: int) -> int:
	return roundi(damage * 100.0 / (100 + armour))


func lose(points: int) -> void:
	current = maxi(0, current - points)


func gain(points: int) -> void:
	current = mini(maximum, current + points)


func refill() -> void:
	current = maximum


func is_empty() -> bool:
	return current == 0
