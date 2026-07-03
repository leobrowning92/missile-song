# ABOUTME: Scatters targets across the terrain at runtime, dropping each to the
# ABOUTME: terrain surface so they sit on the hills. Seeded for reproducibility.
# ABOUTME: Also broadcasts live gun tuning to every spawned turret.
extends Node3D

@export var terrain_path: NodePath
@export var target_scene: PackedScene = preload("res://scenes/target.tscn")
@export var target_count: int = 10
@export var scatter_seed: int = 1
@export var area_size: float = 160.0   # spawn within this square, kept inside the terrain
@export var height_offset: float = 1.0 # lifts the 2-unit box so it rests on the surface

# Live gun tuning, pushed to every turret each frame so the debug sliders reach them.
@export var gun_turn_rate_deg: float = 30.0
@export var gun_tracer_speed: float = 30.0
@export var gun_detection_range: float = 70.0
@export var gun_rpm: float = 857.0  # rounds per minute; converted to each gun's fire interval

func _process(_delta: float) -> void:
	var fire_interval: float = 60.0 / max(1.0, gun_rpm)
	for gun in get_tree().get_nodes_in_group("guns"):
		gun.turn_rate_deg = gun_turn_rate_deg
		gun.tracer_speed = gun_tracer_speed
		gun.detection_range = gun_detection_range
		gun.fire_interval = fire_interval

func _ready() -> void:
	var terrain := get_node_or_null(terrain_path)
	if terrain == null or not terrain.has_method("height_at"):
		push_warning("TargetSpawner: terrain with height_at() not found at %s" % terrain_path)
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = scatter_seed
	var half := area_size * 0.5
	for i in target_count:
		var x := rng.randf_range(-half, half)
		var z := rng.randf_range(-half, half)
		var y: float = terrain.height_at(x, z) + height_offset
		var target := target_scene.instantiate()
		add_child(target)
		target.global_position = Vector3(x, y, z)
