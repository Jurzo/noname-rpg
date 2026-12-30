extends "res://tests/test_case.gd"

var _main: Node
var _player: Player
var _sword: WeaponData = load("res://scenes/combat/starting_sword.tres")
var _bow: WeaponData = load("res://scenes/combat/starting_bow.tres")
var _staff: WeaponData = load("res://scenes/combat/starting_staff.tres")


func test_switches_at_once_when_free_or_dodging() -> void:
	await _open_room()
	check_eq(_player.weapon, _sword, "weapon at the start")
	_player.switch_to(1)
	await run_physics(0.05)
	check_eq(_player.weapon, _bow, "weapon after picking the bow")
	_player.dodge()
	await run_physics(0.05)
	_player.switch_to_next()
	await run_physics(0.05)
	check_eq(_player.actions.phase, PlayerActions.Phase.DODGE, "phase")
	check_eq(_player.weapon, _staff, "weapon during the dodge")
	_main.free()


func test_waits_for_the_end_of_an_attack() -> void:
	await _open_room()
	_player.attack_heavy()
	await run_physics(0.1)
	_player.switch_to(1)
	await run_physics(0.7)
	check_eq(_player.weapon, _sword, "weapon during the attack")
	await run_physics(0.2)
	check_eq(_player.weapon, _bow, "weapon after the attack")
	_player.attack_light()
	await run_physics(0.3)
	_player.switch_to(0)
	await run_physics(0.3)
	check_eq(_player.weapon, _bow, "weapon while the bow is drawn")
	_player.release_attack()
	await run_physics(0.4)
	check_eq(_player.weapon, _sword, "weapon after the shot")
	_main.free()


func test_an_attack_always_uses_the_weapon_in_hand() -> void:
	# Pressed just before the end of a light attack, in both orders.
	for attack_first: bool in [true, false]:
		await _open_room()
		_player.attack_light()
		await run_physics(0.3)
		if attack_first:
			_player.attack_light()
			_player.switch_to(1)
		else:
			_player.switch_to(1)
			_player.attack_light()
		await run_physics(0.3, func() -> void:
			if _player.actions.is_attacking():
				check_eq(_player.actions.attack, _player.weapon.light, "attack")
		)
		check_eq(_player.weapon, _bow, "weapon")
		var expected: PlayerActions.Phase = (
			PlayerActions.Phase.FREE if attack_first else PlayerActions.Phase.DRAW
		)
		check_eq(_player.actions.phase, expected, "phase, attack pressed first: %s" % attack_first)
		_main.free()


func test_shows_the_weapon_in_hand() -> void:
	await _open_room()
	var hud: Node = _main.get_node("Hud")
	for index: int in [1, 0]:
		_player.switch_to(index)
		await run_physics(0.05)
		check_eq((_player.get_node("Look/Weapon") as Node3D).visible, index == 0, "sword shows")
		check_eq((_player.get_node("Look/Bow") as Node3D).visible, index == 1, "bow shows")
		# Drawn frames are rare while physics runs fast.
		hud.call(&"_process", 0.0)
		for slot: int in 2:
			var label: Label = hud.get_node("Bars/Weapons").get_child(slot)
			check(label.text.contains(_player.weapons[slot].title), "slot %d has a name" % slot)
			var lit: bool = label.get_theme_stylebox(&"normal") == hud.get("in_hand_style")
			check_eq(lit, slot == index, "slot %d is lit" % slot)
	_main.free()


func test_a_defeated_player_does_not_switch() -> void:
	await _open_room()
	_player.hurtbox.health.lose(100)
	_player.switch_to_next()
	await run_physics(0.1)
	check_eq(_player.weapon, _sword, "weapon")
	_main.free()


func _open_room() -> void:
	_main = room_without_rushers()
	_main.get_node("PlayerInput").free()
	_player = _main.get_node("Player")
	tree().root.add_child(_main)
	await run_physics(0.1)
