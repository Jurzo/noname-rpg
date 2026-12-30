class_name ShotData
extends AttackData
## An attack that flies. If it is drawn while the button is held, `damage`, `flight`
## and `wind_up` are those of the quickest shot.

## Damage of a full draw.
@export var full_damage: int = 20
## Seconds from the press to a full draw. 0 for a shot that isn't drawn.
@export var draw_time: float = 0.8
## Metres that it flies, after a quick and after a full draw.
@export var flight: float = 9.0
@export var full_flight: float = 18.0
## Metres per second.
@export var speed: float = 35.0
## What flies. Its root is an `Arrow`.
@export var projectile: PackedScene


func is_drawn() -> bool:
	return draw_time > 0.0


## How far it is drawn after this many seconds, from 0, a quick shot, to 1.
func drawn_after(seconds: float) -> float:
	return clampf(inverse_lerp(wind_up, draw_time, seconds), 0.0, 1.0)


func damage_at(drawn: float) -> int:
	return roundi(lerpf(damage, full_damage, drawn))


func flight_at(drawn: float) -> float:
	return lerpf(flight, full_flight, drawn)