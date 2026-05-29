# ABOUTME: A homing missile — launches on a scattered heading, curves toward a
# ABOUTME: target point at a capped turn rate, and detects hits via segment raycast.
extends Node3D

@export var speed: float = 60.0
@export var turn_rate_deg: float = 220.0  # degrees per second
@export var damage: float = 12.0
@export var lifetime: float = 4.0

var _heading: Vector3 = Vector3.FORWARD
var _target_point: Vector3 = Vector3.ZERO
var _age: float = 0.0

@onready var trail: MeshInstance3D = $Trail

# Launch from the current position toward `target_point`, but starting off on a
# scattered `initial_heading` so the salvo fans out before curving back in.
func launch(target_point: Vector3, initial_heading: Vector3) -> void:
	_target_point = target_point
	_heading = initial_heading.normalized()

func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return

	var desired := (_target_point - global_position)
	var max_turn := deg_to_rad(turn_rate_deg) * delta
	_heading = MissileSteering.steer(_heading, desired, max_turn)

	var from := global_position
	var to := from + _heading * speed * delta

	var hit := _raycast(from, to)
	if hit.is_empty():
		global_position = to
		_orient_trail(from.distance_to(to))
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
	queue_free()

func _spawn_bloom(at: Vector3) -> void:
	var bloom := preload("res://scenes/bloom.tscn").instantiate()
	get_tree().current_scene.add_child(bloom)
	bloom.global_position = at
