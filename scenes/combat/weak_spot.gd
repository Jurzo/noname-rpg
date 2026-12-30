class_name WeakSpot
extends Hurtbox
## A part of an armoured body that opens for a while. Shots hit it by itself. Swings and
## blasts hit the body instead. It has no health of its own.

@export var body: ArmouredHurtbox
## Metres.
@export var radius: float = 0.7

var is_open: bool = false:
	set(value):
		is_open = value
		collision_layer = Melee.HURTBOX_LAYER if value else 0


func _ready() -> void:
	health = body.health
	is_enemy = body.is_enemy
	is_open = false
	var ball: SphereShape3D = SphereShape3D.new()
	ball.radius = radius
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.shape = ball
	add_child(shape)


func take(attack: AttackData, direction: Vector3) -> bool:
	return is_open and body.take_on_weak_spot(attack, direction)
