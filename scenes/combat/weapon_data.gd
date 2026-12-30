class_name WeaponData
extends Resource
## One weapon that a character can hold.

enum Kind { MELEE, RANGED, MAGIC }

## As written on the screen.
@export var title: String = ""
@export var kind: Kind = Kind.MELEE
@export var light: AttackData
## Empty when the heavy attack button does nothing.
@export var heavy: AttackData
