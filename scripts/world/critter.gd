class_name Critter
extends Node3D
## Small village animals that make Saltwick feel inhabited: chickens that wander, stop and peck.
## Built from a few smooth shapes; no physics (snaps to the terrain), cheap enough for a flock.

var arena: TestArena
var home: Vector3
var roam: float = 3.5
var _target: Vector3
var _wait: float = 0.0
var _peck: float = 0.0
var _body: Node3D
var _head: Node3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_body = Node3D.new()
	add_child(_body)
	var white := ArmorKit.painted(Color(0.92, 0.88, 0.80) if _rng.randf() < 0.6 else Color(0.62, 0.40, 0.24), 0.1)
	var red := ArmorKit.painted(Color(0.78, 0.18, 0.12), 0.1)
	var yellow := ArmorKit.painted(Color(0.90, 0.70, 0.25), 0.1)
	var body := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.28
	body.mesh = sm
	body.material_override = white
	body.position = Vector3(0, 0.26, 0)
	body.scale = Vector3(0.9, 1.0, 1.25)
	_body.add_child(body)
	var tail := MeshInstance3D.new()
	var tm := PrismMesh.new()
	tm.size = Vector3(0.14, 0.18, 0.06)
	tail.mesh = tm
	tail.material_override = white
	tail.position = Vector3(0, 0.38, -0.17)
	tail.rotation.x = -0.5
	_body.add_child(tail)
	_head = Node3D.new()
	_head.position = Vector3(0, 0.42, 0.15)
	_body.add_child(_head)
	var hm := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.075
	hs.height = 0.15
	hm.mesh = hs
	hm.material_override = white
	_head.add_child(hm)
	var comb := MeshInstance3D.new()
	var cb := BoxMesh.new()
	cb.size = Vector3(0.02, 0.06, 0.08)
	comb.mesh = cb
	comb.material_override = red
	comb.position = Vector3(0, 0.08, 0.0)
	_head.add_child(comb)
	var beak := MeshInstance3D.new()
	var bk := CylinderMesh.new()
	bk.top_radius = 0.0
	bk.bottom_radius = 0.025
	bk.height = 0.06
	beak.mesh = bk
	beak.material_override = yellow
	beak.position = Vector3(0, 0, 0.09)
	beak.rotation.x = PI * 0.5
	_head.add_child(beak)
	for sx: float in [-0.05, 0.05]:
		var leg := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.012
		lm.bottom_radius = 0.012
		lm.height = 0.16
		leg.mesh = lm
		leg.material_override = yellow
		leg.position = Vector3(sx, 0.08, 0)
		_body.add_child(leg)
	_target = home
	global_position = _ground(home)


func _ground(p: Vector3) -> Vector3:
	return Vector3(p.x, arena.height_at(p.x, p.z) if arena else p.y, p.z)


func _process(delta: float) -> void:
	if _wait > 0.0:
		_wait -= delta
		# Pecking: quick head bobs while standing.
		_peck += delta * 9.0
		_head.position.y = 0.42 - maxf(sin(_peck), 0.0) * 0.12
		_head.position.z = 0.15 + maxf(sin(_peck), 0.0) * 0.06
		return
	var to: Vector3 = _target - global_position
	to.y = 0.0
	if to.length() < 0.15:
		_wait = _rng.randf_range(1.0, 4.0)
		var a: float = _rng.randf() * TAU
		_target = home + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(0.5, roam)
		return
	var step: Vector3 = to.normalized() * 0.9 * delta
	global_position = _ground(global_position + step)
	rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 1.0 - exp(-8.0 * delta))
	# A little waddle.
	_body.rotation.z = sin(Time.get_ticks_msec() * 0.02) * 0.12
	_head.position.y = 0.42
