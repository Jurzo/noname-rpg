extends CanvasLayer
## The health, stamina and weapons of one character.

const REFUSED_COLOR: Color = Color(1.0, 0.35, 0.3)

@export var player: Player
@export var slot_style: StyleBox
## For the weapon in hand.
@export var in_hand_style: StyleBox

@onready var _health: ProgressBar = $Bars/Health
@onready var _stamina: ProgressBar = $Bars/Stamina
@onready var _weapons: HBoxContainer = $Bars/Weapons
@onready var _defeated: Label = $Defeated


func _ready() -> void:
	player.actions.stamina.refused.connect(_show_refused)
	for i: int in player.weapons.size():
		var slot: Label = Label.new()
		slot.text = "%d  %s" % [i + 1, player.weapons[i].title]
		slot.add_theme_font_size_override(&"font_size", 15)
		_weapons.add_child(slot)


func _process(_delta: float) -> void:
	_health.max_value = player.hurtbox.health.maximum
	_health.value = player.hurtbox.health.current
	_stamina.max_value = Stamina.MAXIMUM
	_stamina.value = player.actions.stamina.current
	_defeated.visible = player.is_defeated()
	for i: int in player.weapons.size():
		var in_hand: bool = player.weapons[i] == player.weapon
		var slot: Label = _weapons.get_child(i)
		slot.add_theme_stylebox_override(&"normal", in_hand_style if in_hand else slot_style)
		slot.modulate.a = 1.0 if in_hand else 0.6


## Blinks, so that a press without enough stamina doesn't seem lost.
func _show_refused() -> void:
	_stamina.modulate = REFUSED_COLOR
	create_tween().tween_property(_stamina, ^"modulate", Color.WHITE, 0.3)
