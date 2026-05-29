# ABOUTME: A homing missile — launches on a scattered heading after a small delay,
# ABOUTME: corkscrews while curving toward a target point, hit-tests via raycast.
extends Node3D

@export var speed: float = 20.0
@export var turn_rate_deg: float = 100.0  # degrees per second
@export var damage: float = 12.0
@export var lifetime: float = 5.0
@export var corkscrew_freq: float = 9.0
@export var corkscrew_amount: float = 0.05

var _heading: Vector3 = Vector3.FORWARD
var _target_point: Vector3 = Vector3.ZERO
var _age: float = 0.0
var _launch_delay: float = 0.0
var _phase: float = 0.0

@onready var trail: MeshInstance3D = $Trail

var _smoke

# Launch from the current position toward `target_point`, starting off on a
# scattered `initial_heading` so the salvo fans out before curving back in.
# `delay` staggers the launch; `phase` desyncs the corkscrew between missiles.
func launch(target_point: Vector3, initial_heading: Vector3, delay: float = 0.0, phase: float = 0.0) -> void:
	_target_point = target_point
	_heading = initial_heading.normalized()
	_launch_delay = delay
	_phase = phase

func _ready() -> void:
	_smoke = preload("res://scenes/smoke_trail.tscn").instantiate()
	get_tree().current_scene.add_child(_smoke)

func _physics_process(delta: float) -> void:
	_age += delta
	if _age < _launch_delay:
		return  # held on the rail before launch
	if _age >= lifetime:
		_finish()
		queue_free()
		return

	var desired := (_target_point - global_position)
	var max_turn := deg_to_rad(turn_rate_deg) * delta
	var homing := MissileSteering.steer(_heading, desired, max_turn)
	var cork := MissileSteering.corkscrew_offset(homing, _age, corkscrew_freq, corkscrew_amount, _phase)
	_heading = (homing + cork).normalized()

	var from := global_position
	var to := from + _heading * speed * delta

	var hit := _raycast(from, to)
	if hit.is_empty():
		global_position = to
		_orient_trail(from.distance_to(to))
		_smoke.add_point(global_position)
	else:
		global_position = hit.position
		_on_impact(hit)

func _raycast(from: Vector3, to: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to, 0x1)
	return space.intersect_ray(query)

func _orient_trail(length: float) -> void:
	if trail == null:
		return
	trail.scale = Vector3(1, 1, max(length, 0.1))
	# Face along the heading; guard against a zero/parallel-to-up heading.
	var look_target := global_position + _heading
	if abs(_heading.normalized().dot(Vector3.UP)) < 0.999:
		look_at(look_target, Vector3.UP)
	else:
		look_at(look_target, Vector3.RIGHT)

func _on_impact(hit: Dictionary) -> void:
	var body = hit.get("collider")
	if body != null and body.has_method("take_damage"):
		body.take_damage(damage)
	_spawn_bloom(hit.position)
	_finish()
	queue_free()

func _spawn_bloom(at: Vector3) -> void:
	var bloom := preload("res://scenes/bloom.tscn").instantiate()
	get_tree().current_scene.add_child(bloom)
	bloom.global_position = at

func _finish() -> void:
	if _smoke != null and is_instance_valid(_smoke):
		_smoke.finish()
