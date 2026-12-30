extends CanvasLayer
## The health and stamina of one character.

const REFUSED_COLOR: Color = Color(1.0, 0.35, 0.3)

@export var player: Player

@onready var _health: ProgressBar = $Bars/Health
@onready var _stamina: ProgressBar = $Bars/Stamina
@onready var _defeated: Label = $Defeated


func _ready() -> void:
	player.actions.stamina.refused.connect(_show_refused)


func _process(_delta: float) -> void:
	_health.max_value = player.hurtbox.health.maximum
	_health.value = player.hurtbox.health.current
	_stamina.max_value = Stamina.MAXIMUM
	_stamina.value = player.actions.stamina.current
	_defeated.visible = player.is_defeated()


## Blinks, so that a press without enough stamina doesn't seem lost.
func _show_refused() -> void:
	_stamina.modulate = REFUSED_COLOR
	create_tween().tween_property(_stamina, ^"modulate", Color.WHITE, 0.3)
