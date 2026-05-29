# ABOUTME: Impact bloom — an emissive sphere that scales up while fading, then frees itself.
# ABOUTME: Purely visual; driven by a tween over a short duration.
extends Node3D

@export var duration: float = 0.35
@export var max_scale: float = 4.0

@onready var mesh: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
	scale = Vector3.ONE * 0.2
	var material := mesh.get_active_material(0)
	if material is StandardMaterial3D:
		material = material.duplicate()
		mesh.material_override = material

	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector3.ONE * max_scale, duration)
	if material is StandardMaterial3D:
		tween.tween_property(material, "albedo_color:a", 0.0, duration)
		tween.tween_property(material, "emission_energy_multiplier", 0.0, duration)
	tween.chain().tween_callback(queue_free)
