# ABOUTME: Stationary target with health; flashes on hit and frees itself when destroyed.
# ABOUTME: take_damage() is pure logic so it can be unit-tested without a scene tree.
extends StaticBody3D

@export var max_health: float = 30.0

var health: float

@onready var mesh: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
	add_to_group("targets")
	health = max_health

func take_damage(amount: float) -> void:
	health -= amount
	_flash()
	if health <= 0.0:
		_destroy()

func is_alive() -> bool:
	return health > 0.0

func _flash() -> void:
	if mesh == null:
		return
	var material := mesh.get_active_material(0)
	if material is StandardMaterial3D:
		var flashed := material.duplicate() as StandardMaterial3D
		flashed.emission_enabled = true
		flashed.emission = Color(1, 1, 1)
		mesh.material_override = flashed
		await get_tree().create_timer(0.08).timeout
		mesh.material_override = null

func _destroy() -> void:
	queue_free()
