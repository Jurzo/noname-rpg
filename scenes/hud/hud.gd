extends CanvasLayer
## The health, stamina, focus and weapons of one character, and the health of a boss that
## is being fought.

const REFUSED_COLOR: Color = Color(1.0, 0.35, 0.3)

## Seconds that the note above the character stays.
const NOTE_TIME: float = 0.9
## Metres above the middle of the character.
const NOTE_HEIGHT: float = 1.6

@export var player: Player
@export var slot_style: StyleBox
## For the weapon in hand.
@export var in_hand_style: StyleBox

var _note_left: float = 0.0

@onready var _health: ProgressBar = $Bars/Health
@onready var _stamina: ProgressBar = $Bars/Stamina
@onready var _focus: ProgressBar = $Bars/Focus
@onready var _weapons: HBoxContainer = $Bars/Weapons
@onready var _boss: ProgressBar = $Boss
@onready var _defeated: Label = $Defeated
@onready var _no_focus: Label = $NoFocus


func _ready() -> void:
	player.actions.stamina.refused.connect(_blink.bind(_stamina))
	player.actions.focus.refused.connect(_show_no_focus)
	for i: int in player.weapons.size():
		var slot: Label = Label.new()
		slot.text = "%d  %s" % [i + 1, player.weapons[i].title]
		slot.add_theme_font_size_override(&"font_size", 15)
		_weapons.add_child(slot)


func _process(delta: float) -> void:
	_health.max_value = player.hurtbox.health.maximum
	_health.value = player.hurtbox.health.current
	_stamina.max_value = Reserve.MAXIMUM
	_stamina.value = player.actions.stamina.current
	_focus.max_value = Reserve.MAXIMUM
	_focus.value = player.actions.focus.current
	_place_note(delta)
	_show_boss()
	_defeated.visible = player.is_defeated()
	for i: int in player.weapons.size():
		var in_hand: bool = player.weapons[i] == player.weapon
		var slot: Label = _weapons.get_child(i)
		slot.add_theme_stylebox_override(&"normal", in_hand_style if in_hand else slot_style)
		slot.modulate.a = 1.0 if in_hand else 0.6


func _show_boss() -> void:
	_boss.visible = false
	for boss: Colossus in get_tree().get_nodes_in_group(&"bosses"):
		if boss.is_fighting():
			_boss.visible = true
			_boss.max_value = boss.hurtbox.health.maximum
			_boss.value = boss.hurtbox.health.current


## So that a press without enough of something doesn't seem lost.
func _blink(bar: ProgressBar) -> void:
	bar.modulate = REFUSED_COLOR
	create_tween().tween_property(bar, ^"modulate", Color.WHITE, 0.3)


## Also above the character, because that is where the player looks in a fight.
func _show_no_focus() -> void:
	_blink(_focus)
	_note_left = NOTE_TIME


func _place_note(delta: float) -> void:
	_note_left = maxf(0.0, _note_left - delta)
	var camera: Camera3D = get_viewport().get_camera_3d()
	_no_focus.visible = _note_left > 0.0 and camera != null
	if _no_focus.visible:
		var above: Vector3 = player.center() + Vector3.UP * NOTE_HEIGHT
		_no_focus.position = (camera.unproject_position(above) - _no_focus.size / 2.0).round()
