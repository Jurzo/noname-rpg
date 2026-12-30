class_name BlastData
extends AttackData
## A spell that hits everyone around a point on the ground at once. `reach` is
## measured from that point.

## Metres from the caster to the farthest point.
@export var distance: float = 10.0
## Seconds that the ground shows where it will hit.
@export var delay: float = 0.4
## For aim that is only a direction: degrees to each side within which it looks for
## the nearest enemy, and metres to the point when there is none.
@export var search: float = 30.0
@export var without_enemy: float = 6.0
## What shows it and hits. Its root is a `Blast`.
@export var scene: PackedScene
