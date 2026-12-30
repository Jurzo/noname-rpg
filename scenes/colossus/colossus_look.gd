extends EnemyLook
## The colossus. The body is a stand-in until its look is picked.

@onready var _area: AreaWarning = $"../Area"


func _lean() -> float:
	return 0.0


func _show_warning() -> void:
	var colossus: Colossus = enemy
	if enemy.actions.attack in [colossus.attack, colossus.sweep]:
		_area.show_attack(enemy.actions)
	else:
		_area.visible = false
