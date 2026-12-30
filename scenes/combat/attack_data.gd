class_name AttackData
extends Resource
## The numbers of one kind of attack. Kept in the data file of its weapon.

enum Weight { NORMAL, LIGHT, HEAVY }

@export var damage: int = 10
@export var stamina: float = 0.0
@export var focus: float = 0.0
## Seconds from the press until the attack can hit.
@export var wind_up: float = 0.1
## Seconds during which it can hit.
@export var hit: float = 0.1
## Seconds after the hit until the next attack can start.
@export var recovery: float = 0.2
## Metres from the middle of the attacker to the nearest side of the target.
@export var reach: float = 1.8
## Degrees, centred on where the attacker faces.
@export var arc: float = 120.0
## Share of the walking speed that is left during the attack.
@export var move_share: float = 0.5
## Seconds that the attacker stands still when it lands, to give it weight.
@export var freeze: float = 0.05
## Whether it stops what a normal enemy is doing.
@export var interrupts: bool = false
## Matters to those whose armour stops light attacks. A drawn weapon sets it with each shot.
@export var weight: Weight = Weight.NORMAL
## Damage of poison once a second, for so many seconds.
@export var poison_damage: int = 0
@export var poison_time: float = 0.0
## Share of the walking speed that is left to an enemy, for so many seconds.
@export var slowed_to: float = 1.0
@export var slow_time: float = 0.0


## Whether it is drawn while the button is held, instead of starting with the press.
func is_drawn() -> bool:
	return false
