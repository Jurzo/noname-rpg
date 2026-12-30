class_name Hurtbox
extends Area3D
## The part of a character or object that attacks can hit, and its health. Place
## it in the middle of the body.

## An attack landed. `direction` points away from the attacker, along the floor.
signal was_hit(attack: AttackData, direction: Vector3)

## Seconds that a hit shows as a bright flash.
const FLASH_TIME: float = 0.1

@export var max_health: int = 100
@export var armour: int = 0
## Attacks of enemies pass through other enemies.
@export var is_enemy: bool = false

## While true, attacks pass through.
var untouchable: bool = false
var health: Health

var _flash_left: float = 0.0


func _ready() -> void:
	health = Health.new(max_health)


func _physics_process(delta: float) -> void:
	_flash_left = maxf(0.0, _flash_left - delta)


## Returns whether the attack landed.
func take(attack: AttackData, direction: Vector3) -> bool:
	if untouchable or health.is_empty():
		return false
	health.lose(Health.after_armour(attack.damage, armour))
	_flash_left = FLASH_TIME
	was_hit.emit(attack, direction)
	return true


func is_flashing() -> bool:
	return _flash_left > 0.0
