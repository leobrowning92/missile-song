# ABOUTME: Scatters targets across the terrain at runtime, dropping each to the
# ABOUTME: terrain surface so they sit on the hills. Seeded for reproducibility.
extends Node3D

@export var terrain_path: NodePath
@export var target_scene: PackedScene = preload("res://scenes/target.tscn")
@export var target_count: int = 10
@export var scatter_seed: int = 1
@export var area_size: float = 160.0   # spawn within this square, kept inside the terrain
@export var height_offset: float = 1.0 # lifts the 2-unit box so it rests on the surface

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
