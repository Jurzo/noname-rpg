class_name PlayerActions
extends RefCounted
## What a character is busy with: an attack, a dodge or nothing. Holds the rules
## and timing, and knows nothing about the scene.

signal dodge_started
signal attack_started
## A drawn weapon was let go, `drawn` from 0, as quickly as possible, to 1, fully.
signal shot(drawn: float)
## The wind-up of an attack that isn't drawn is over.
signal wound_up

enum Phase { FREE, WIND_UP, HIT, RECOVERY, DODGE, DRAW }

const DODGE_STAMINA: float = 25.0
## Points per second.
const STAMINA_REFILL: float = 30.0
const FOCUS_REFILL: float = 5.0
## Seconds.
const DODGE_LENGTH: float = 0.4
## The first part of a dodge, during which attacks pass through.
const DODGE_UNTOUCHABLE: float = 0.25
## A press this many seconds too early still counts.
const EARLY_PRESS: float = 0.15
## Ticks can add up to a hair less than the times they should reach.
const ROUNDING: float = 0.0001

var stamina: Reserve = Reserve.new(STAMINA_REFILL)
## What spells cost.
var focus: Reserve = Reserve.new(FOCUS_REFILL)
var phase: Phase = Phase.FREE
## The attack under way, or the last one.
var attack: AttackData = null
## What the current attack has hit already.
var struck: Array[Hurtbox] = []

## Seconds since the attack or dodge began, without freezes.
var _elapsed: float = 0.0
var _freeze_left: float = 0.0
## Seconds that a press still waits for its turn.
var _dodge_wait: float = 0.0
var _attack_wait: float = 0.0
var _next_attack: AttackData = null
## Whether the button of the last attack is still down.
var _held: bool = false
## Whether it was let go since the draw under way began.
var _let_go: bool = false


func press_attack(wanted: AttackData) -> void:
	_next_attack = wanted
	_attack_wait = EARLY_PRESS
	_held = true


## The attack button was let go. Only matters for weapons that are drawn.
func release_attack() -> void:
	_held = false
	_let_go = true


## Forgets a press that still waits for its turn.
func forget_attack() -> void:
	_attack_wait = 0.0


## During an attack, the dodge waits for the end of the hit, however long. A draw
## it ends at once, without a shot.
func press_dodge() -> void:
	_dodge_wait = INF if phase == Phase.WIND_UP or phase == Phase.HIT else EARLY_PRESS


## Ends an attack or dodge at once, and forgets early presses.
func interrupt() -> void:
	phase = Phase.FREE
	_freeze_left = 0.0
	_dodge_wait = 0.0
	forget_attack()


func tick(delta: float) -> void:
	if not _is_tiring():
		stamina.refill(delta)
	focus.refill(delta)
	_advance(delta)
	if _dodge_wait > 0.0 and phase in [Phase.FREE, Phase.RECOVERY, Phase.DRAW]:
		_start_dodge()
	if _attack_wait > 0.0 and phase == Phase.FREE:
		_start_attack()
	_dodge_wait = maxf(0.0, _dodge_wait - delta)
	# A press that is held for a draw waits for as long as it is held.
	if not (_held and _next_attack.is_drawn()):
		_attack_wait = maxf(0.0, _attack_wait - delta)


## Notes a target that the current attack landed on. The first one stops the
## attacker for a moment.
func land_on(target: Hurtbox) -> void:
	if struck.is_empty():
		_freeze_left = attack.freeze
	struck.append(target)


func is_untouchable() -> bool:
	return phase == Phase.DODGE and _elapsed < DODGE_UNTOUCHABLE - ROUNDING


func is_attacking() -> bool:
	return phase != Phase.FREE and phase != Phase.DODGE


## Share of the walking speed that the character has while it isn't dodging.
func move_share() -> float:
	if phase == Phase.FREE:
		return 1.0
	return 0.0 if _freeze_left > 0.0 else attack.move_share


## How far the current phase has come, from 0 to 1.
func progress() -> float:
	match phase:
		Phase.WIND_UP:
			return _elapsed / attack.wind_up
		Phase.HIT:
			return (_elapsed - attack.wind_up) / attack.hit
		Phase.RECOVERY:
			return (_elapsed - attack.wind_up - attack.hit) / attack.recovery
		Phase.DODGE:
			return _elapsed / DODGE_LENGTH
		Phase.DRAW:
			return minf(1.0, _elapsed / (attack as ShotData).draw_time)
	return 0.0


## How much of its arc the weapon has come through by the end of this tick, from
## 0 to 1, while the attack can hit.
func swept(delta: float) -> float:
	return minf(1.0, (_elapsed + delta + ROUNDING - attack.wind_up) / attack.hit)


## Stamina doesn't refill during what it was spent on.
func _is_tiring() -> bool:
	return phase == Phase.DODGE or phase != Phase.FREE and attack.stamina > 0.0


func _advance(delta: float) -> void:
	if phase == Phase.FREE:
		return
	var frozen: float = minf(_freeze_left, delta)
	_freeze_left -= frozen
	_elapsed += delta - frozen
	var now: float = _elapsed + ROUNDING
	if phase == Phase.DODGE:
		if now >= DODGE_LENGTH:
			phase = Phase.FREE
		return
	if phase == Phase.DRAW:
		# A dodge that waits comes first, and leaves no shot.
		if _let_go and now >= attack.wind_up and _dodge_wait <= 0.0:
			var drawn: float = (attack as ShotData).drawn_after(now)
			phase = Phase.RECOVERY
			_elapsed = attack.wind_up + attack.hit
			shot.emit(drawn)
		return
	var was_winding_up: bool = phase == Phase.WIND_UP
	if now >= attack.wind_up + attack.hit + attack.recovery:
		phase = Phase.FREE
	elif now >= attack.wind_up + attack.hit:
		phase = Phase.RECOVERY
	elif now >= attack.wind_up:
		phase = Phase.HIT
	if was_winding_up and phase != Phase.WIND_UP:
		wound_up.emit()


func _start_dodge() -> void:
	_dodge_wait = 0.0
	if stamina.spend(DODGE_STAMINA):
		phase = Phase.DODGE
		_elapsed = 0.0
		dodge_started.emit()


func _start_attack() -> void:
	_attack_wait = 0.0
	if focus.allows(_next_attack.focus) and stamina.spend(_next_attack.stamina):
		attack = _next_attack
		focus.spend(attack.focus)
		phase = Phase.DRAW if attack.is_drawn() else Phase.WIND_UP
		_let_go = not _held
		_elapsed = 0.0
		struck.clear()
		attack_started.emit()
