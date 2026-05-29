# ABOUTME: Salvo weapon — on fire, raycasts the crosshair for an aim point and
# ABOUTME: launches a scattered volley of homing missiles toward it.
extends Node3D

@export var missile_count: int = 12
@export var spread_deg: float = 45.0
@export var aim_distance: float = 200.0
@export var cooldown: float = 0.6

var _cooldown_left: float = 0.0
var _seed: int = 0

@onready var camera: Camera3D = get_viewport().get_camera_3d()

func _process(delta: float) -> void:
	_cooldown_left = max(0.0, _cooldown_left - delta)
	if Input.is_action_pressed("fire") and _cooldown_left <= 0.0:
		_fire()
		_cooldown_left = cooldown

func _fire() -> void:
	if camera == null:
		camera = get_viewport().get_camera_3d()
		if camera == null:
			return

	var aim_point := _crosshair_aim_point()
	var aim_dir := (aim_point - global_position).normalized()
	_seed += 1
	var headings := SalvoSpread.scatter(aim_dir, missile_count, deg_to_rad(spread_deg), _seed)

	var missile_scene := preload("res://scenes/missile.tscn")
	for heading in headings:
		var missile := missile_scene.instantiate()
		get_tree().current_scene.add_child(missile)
		missile.global_position = global_position
		missile.launch(aim_point, heading)

func _crosshair_aim_point() -> Vector3:
	var center := get_viewport().get_visible_rect().size * 0.5
	var ray_from := camera.project_ray_origin(center)
	var ray_dir := camera.project_ray_normal(center)
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(ray_from, ray_from + ray_dir * aim_distance, 0x1)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return ray_from + ray_dir * aim_distance
	return hit.position
