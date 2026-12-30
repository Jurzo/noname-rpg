extends EnemyLook
## The colossus: a tall giant of old wood with antlers, a stone mask, and a heart behind
## ribs. It is built from simple shapes here, and moves between poses. While it is tired it
## kneels, and the ribs open. Sparks run into the heart while it heals.

const Phase := PlayerActions.Phase
## Metres above the ground of the hips.
const HIPS: float = 1.9
## Share of the way to a new pose that is left after a second.
const LAG: float = 0.0005
## Metres of walking for one swing of the legs and back.
const STRIDE: float = 3.2
## The share of its defeat in which it falls, before it shrinks.
const FALLS_FOR: float = 0.55
const SPARKS: int = 7
const HEART_CLOSED: float = 0.42
const HEART_OPEN: float = 1.05
## How it stands without anything to do. Angles in degrees: positive turns the trunk and
## the head back, twists to the left, and lifts the arms and forearms forwards. `sink` is
## how many metres lower the hips are, and `ribs` goes from 0, closed, to 1, open.
const STANDING: Dictionary[StringName, float] = {
	&"trunk": 0.0, &"twist": 0.0, &"sink": 0.0, &"arm_left": 12.0, &"arm_right": 12.0,
	&"spread": 12.0, &"elbow": 22.0, &"head": 0.0, &"ribs": 0.0
}
## What is different from standing in the other poses.
const FALLEN: Dictionary[StringName, float] = {
	&"trunk": -70.0, &"sink": 1.35, &"arm_left": 60.0, &"arm_right": 60.0, &"head": -30.0
}
const BEFORE_SLAM: Dictionary[StringName, float] = {
	&"trunk": 18.0, &"sink": -0.1, &"arm_left": 170.0, &"arm_right": 170.0, &"spread": 8.0,
	&"elbow": 25.0
}
const SLAM: Dictionary[StringName, float] = {
	&"trunk": -38.0, &"sink": 0.55, &"arm_left": 82.0, &"arm_right": 82.0, &"spread": 6.0,
	&"elbow": 0.0
}
const BEFORE_SWEEP: Dictionary[StringName, float] = {
	&"twist": -60.0, &"sink": 0.35, &"arm_left": 20.0, &"arm_right": 20.0, &"spread": 75.0,
	&"elbow": 5.0
}
const SWEEP: Dictionary[StringName, float] = {
	&"sink": 0.35, &"arm_left": 20.0, &"arm_right": 20.0, &"spread": 80.0, &"elbow": 0.0
}
const BEFORE_THROW: Dictionary[StringName, float] = {
	&"trunk": 14.0, &"twist": -25.0, &"arm_left": 45.0, &"arm_right": 195.0, &"elbow": 40.0
}
const THROW: Dictionary[StringName, float] = {
	&"trunk": -18.0, &"twist": 20.0, &"arm_right": 70.0, &"elbow": 5.0
}
const CALL: Dictionary[StringName, float] = {
	&"trunk": 16.0, &"arm_left": 60.0, &"arm_right": 60.0, &"spread": 70.0, &"elbow": 50.0,
	&"head": 35.0, &"ribs": 0.3
}
## Going down, before the heart opens.
const KNEELS: Dictionary[StringName, float] = {
	&"trunk": -20.0, &"sink": 0.75, &"arm_left": 30.0, &"arm_right": 30.0, &"spread": 20.0,
	&"elbow": 20.0
}
## The chest stays up, so that nothing covers the heart.
const TIRED: Dictionary[StringName, float] = {
	&"trunk": 6.0, &"sink": 0.75, &"arm_left": 14.0, &"arm_right": 14.0, &"spread": 30.0,
	&"elbow": 30.0, &"head": 22.0, &"ribs": 1.0
}

var _pose: Dictionary[StringName, float] = STANDING.duplicate()
var _walked: float = 0.0
var _seconds: float = 0.0
var _flashes: bool = false

var _wood: ShaderMaterial = ConceptKit.plain("7a6a62")
var _old_wood: ShaderMaterial = ConceptKit.plain("6e4a44")
var _pale_wood: ShaderMaterial = ConceptKit.plain("e8c08a")
var _stone: ShaderMaterial = ConceptKit.plain("a8a898")
var _moss: ShaderMaterial = ConceptKit.plain("5aa86a")
var _pink: ShaderMaterial = ConceptKit.glow("ff5a9a")
var _bright: ShaderMaterial = ConceptKit.glow("ffc4dc")

var _trunk: Node3D
var _head: Node3D
var _heart: Node3D
var _held_stone: Node3D
var _sparks: Array[MeshInstance3D] = []
## Pairs, the left one first.
var _arms: Array[Node3D] = []
var _forearms: Array[Node3D] = []
var _thighs: Array[Node3D] = []
var _shins: Array[Node3D] = []
var _ribs: Array[Node3D] = []
## Those that can flash.
var _meshes: Array[MeshInstance3D] = []

@onready var _colossus: Colossus = enemy
@onready var _area: AreaWarning = $"../Area"
@onready var _light: OmniLight3D = $"../HeartLight"


func _ready() -> void:
	_trunk = ConceptKit.group(self, Vector3(0, HIPS, 0.3))
	_build_trunk()
	_build_head()
	for side: float in [-1.0, 1.0]:
		_build_arm(side)
		_build_leg(side)
	for i: int in SPARKS:
		_sparks.append(ConceptKit.ball(self, Vector3.ONE * 0.3, Vector3.ZERO, _bright))
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if mesh.material_override not in [_pink, _bright]:
			_meshes.append(mesh)
	_take_pose()


func _physics_process(delta: float) -> void:
	super(delta)
	_seconds += delta
	_walked += _ground_speed() * delta
	var wanted: Dictionary[StringName, float] = _wanted_pose()
	var share: float = 1.0 - pow(LAG, delta * _haste())
	for part: StringName in STANDING:
		_pose[part] = lerpf(_pose[part], wanted.get(part, STANDING[part]), share)
	if enemy.actions.phase == Phase.HIT and enemy.actions.attack == _colossus.sweep:
		# Once around to the left, as the warning goes.
		_pose[&"twist"] = lerpf(-60.0, 300.0, enemy.actions.progress())
	elif _pose[&"twist"] > 180.0:
		_pose[&"twist"] -= 360.0
	_take_pose()


func _lean() -> float:
	return 0.0


func _size() -> float:
	return 1.0 - smoothstep(FALLS_FOR, 1.0, enemy.vanished())


func _flash(amount: float) -> void:
	if _flashes == (amount > 0.0):
		return
	_flashes = amount > 0.0
	for mesh: MeshInstance3D in _meshes:
		mesh.set_instance_shader_parameter(&"flash", amount)


func _show_warning() -> void:
	var attack: AttackData = enemy.actions.attack
	if attack == _colossus.kneel and enemy.actions.phase == Phase.HIT:
		_area.show_burning(attack, 0.8 + 0.15 * sin(_seconds * 20.0))
	elif attack == _colossus.kneel and enemy.actions.phase == Phase.RECOVERY:
		_area.visible = false
	elif attack in [_colossus.attack, _colossus.sweep, _colossus.kneel]:
		_area.show_attack(enemy.actions)
	else:
		_area.visible = false


## How much faster than usual it changes its pose. Fast for a hit.
func _haste() -> float:
	if enemy.is_defeated():
		return 0.7
	match enemy.actions.phase:
		Phase.HIT:
			return 5.0
		Phase.RECOVERY:
			return 1.2
	return 0.8


func _wanted_pose() -> Dictionary[StringName, float]:
	if enemy.is_defeated():
		return FALLEN
	var attack: AttackData = enemy.actions.attack
	var throws: bool = attack in [_colossus.throw, _colossus.volley]
	if _colossus.is_tired():
		return TIRED
	match enemy.actions.phase:
		Phase.WIND_UP:
			if attack == _colossus.kneel:
				return KNEELS
			if attack == _colossus.sweep:
				return BEFORE_SWEEP
			if throws:
				return BEFORE_THROW
			return CALL if attack == _colossus.call_helpers else BEFORE_SLAM
		Phase.HIT:
			return SWEEP if attack == _colossus.sweep else SLAM
		Phase.RECOVERY:
			# It stays bent for a moment after a slam, so that the hit can be seen.
			if attack == _colossus.attack and enemy.actions.progress() < 0.5:
				return SLAM
			if throws:
				return THROW
	return STANDING


func _ground_speed() -> float:
	return Vector2(enemy.velocity.x, enemy.velocity.z).length()


func _take_pose() -> void:
	# Legs and arms swing against each other while it walks.
	var swing: float = sin(_walked / STRIDE * TAU) * minf(1.0, _ground_speed() / maxf(enemy.speed, 0.1))
	var breath: float = sin(_seconds * 5.0) * 2.0 * _pose[&"ribs"]
	var hips: float = HIPS - _pose[&"sink"]
	_trunk.position.y = hips
	_trunk.rotation_degrees = Vector3(_pose[&"trunk"] + breath, _pose[&"twist"], 0)
	_head.rotation_degrees.x = _pose[&"head"]
	# Lower hips push the knees forwards. Thighs and shins are equally long.
	var bend: float = rad_to_deg(acos(clampf(hips / HIPS, 0.0, 1.0)))
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var lift: float = _pose[&"arm_left" if i == 0 else &"arm_right"] - 14.0 * side * swing
		# The arms keep hanging down when the trunk bends.
		_arms[i].rotation_degrees = Vector3(lift - _pose[&"trunk"], 0, side * _pose[&"spread"])
		_forearms[i].rotation_degrees.x = _pose[&"elbow"]
		_ribs[i].rotation_degrees.y = -side * 52.0 * _pose[&"ribs"]
		var step: float = 26.0 * side * swing
		_thighs[i].position.y = hips
		_thighs[i].rotation_degrees.x = bend + step
		_shins[i].rotation_degrees.x = -2.0 * bend - maxf(0.0, step) * 0.8
	var beat: float = 0.08 * maxf(0.0, sin(_seconds * 9.0)) * _pose[&"ribs"]
	_heart.scale = Vector3.ONE * (lerpf(HEART_CLOSED, HEART_OPEN, _pose[&"ribs"]) + beat)
	_light.visible = _pose[&"ribs"] > 0.05
	_light.light_energy = 1.4 * _pose[&"ribs"]
	_held_stone.visible = (
		enemy.actions.phase == Phase.WIND_UP
		and enemy.actions.attack in [_colossus.throw, _colossus.volley]
	)
	_run_sparks()


## From the ground all around to the heart.
func _run_sparks() -> void:
	for i: int in SPARKS:
		var way: float = fmod(_seconds * 0.8 + float(i) / SPARKS, 1.0)
		var angle: float = TAU * i / SPARKS + way * 1.5
		var out: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, angle) * lerpf(2.8, 0.7, way)
		_sparks[i].position = out + Vector3.UP * lerpf(0.1, 1.8, way * way)
		_sparks[i].visible = _colossus.is_healing()


func _build_trunk() -> void:
	_limb(_trunk, Vector3(0, -0.15, 0), Vector3(0, 1.6, -0.25), 0.42, 0.5, _wood)
	ConceptKit.ball(_trunk, Vector3(1.9, 0.65, 1.3), Vector3(0, 1.45, -0.1), _moss)
	_heart = ConceptKit.group(_trunk, Vector3(0, 0.72, -0.85))
	ConceptKit.ball(_heart, Vector3.ONE, Vector3(0, -0.5, 0), _pink)
	ConceptKit.ball(_heart, Vector3.ONE * 0.55, Vector3(0, -0.1, -0.3), _bright)
	for side: float in [-1.0, 1.0]:
		var ribs: Node3D = ConceptKit.group(_trunk, Vector3(side * 0.3, 0, -0.1))
		for i: int in 3:
			var from: Vector3 = Vector3(0, 0.45 + i * 0.36, -i * 0.05)
			var bend: Vector3 = from + Vector3(side * 0.5, 0.02, -0.5)
			_limb(ribs, from, bend, 0.19, 0.16, _old_wood, 6)
			_limb(ribs, bend, from + Vector3(side * -0.12, -0.05, -1.15), 0.16, 0.05, _old_wood, 6)
		_ribs.append(ribs)


func _build_head() -> void:
	_head = ConceptKit.group(_trunk, Vector3(0, 1.75, -0.45))
	ConceptKit.tube(
		_head, 0.2, 0.5, 1.1, Vector3(0, -0.15, -0.15), _stone, Vector3(-14, 30, 0), 6
	)
	for side: float in [-1.0, 1.0]:
		ConceptKit.box(_head, Vector3(0.18, 0.22, 0.14), Vector3(side * 0.2, 0.42, -0.62), _pink)
		var root: Vector3 = Vector3(side * 0.25, 0.8, -0.05)
		var middle: Vector3 = root + Vector3(side * 0.9, 0.5, 0.2)
		_limb(_head, root, middle, 0.16, 0.12, _pale_wood, 6)
		var fork: Vector3 = root.lerp(middle, 0.45)
		for tip: Array in [
			[middle, Vector3(0.4, 0.85, 0)], [middle, Vector3(0.8, 0.2, -0.25)],
			[fork, Vector3(-0.05, 0.75, -0.1)]
		]:
			var from: Vector3 = tip[0]
			var out: Vector3 = tip[1]
			_limb(_head, from, from + out * Vector3(side, 1, 1), 0.11, 0.02, _pale_wood, 6)


func _build_arm(side: float) -> void:
	var arm: Node3D = ConceptKit.group(_trunk, Vector3(side * 1.0, 1.4, -0.15))
	_limb(_trunk, Vector3(side * 0.2, 1.4, -0.2), arm.position, 0.42, 0.4, _wood)
	_limb(arm, Vector3.ZERO, Vector3(0, -1.3, 0), 0.4, 0.27, _wood)
	var forearm: Node3D = ConceptKit.group(arm, Vector3(0, -1.25, 0))
	_limb(forearm, Vector3.ZERO, Vector3(0, -1.2, 0), 0.27, 0.36, _wood)
	_rock(forearm, Vector3(0, -1.35, 0), 0.95)
	for i: int in 3:
		var root: Vector3 = Vector3((i - 1) * 0.2, -1.5, -0.2)
		var tip: Vector3 = Vector3((i - 1) * 0.3, -1.95, -0.35)
		_limb(forearm, root, tip, 0.15, 0.03, _old_wood, 5)
	if side > 0.0:
		_held_stone = ConceptKit.group(forearm, Vector3(0, -1.9, -0.2))
		_rock(_held_stone, Vector3.ZERO, 1.2)
	_arms.append(arm)
	_forearms.append(forearm)


func _build_leg(side: float) -> void:
	var half: float = HIPS / 2.0
	var thigh: Node3D = ConceptKit.group(self, Vector3(side * 0.42, HIPS, 0.3))
	_limb(thigh, Vector3.ZERO, Vector3(0, -half, 0), 0.4, 0.3, _wood)
	var shin: Node3D = ConceptKit.group(thigh, Vector3(0, -half, 0))
	_limb(shin, Vector3(0, 0.05, 0), Vector3(0, -half, 0), 0.31, 0.42, _wood)
	_thighs.append(thigh)
	_shins.append(shin)


## A tapered piece between two points.
func _limb(
	parent: Node3D, from: Vector3, to: Vector3, start: float, end: float, look: Material,
	sides: int = 8
) -> void:
	var made: MeshInstance3D = ConceptKit.tube(
		parent, start, end, from.distance_to(to), Vector3.ZERO, look, Vector3.ZERO, sides
	)
	var up: Vector3 = from.direction_to(to)
	var side: Vector3 = up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	made.transform = Transform3D(Basis(side, up, side.cross(up)), (from + to) / 2.0)


## An angular stone. `at` is its middle.
func _rock(parent: Node3D, at: Vector3, size: float) -> void:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radial_segments = 7
	mesh.rings = 3
	ConceptKit.put(parent, mesh, _stone, at, Vector3(0, 30, 0), 0.0).scale = Vector3.ONE * size
