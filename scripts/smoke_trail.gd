# ABOUTME: Fading smoke trail — drops short yellow line segments behind a missile
# ABOUTME: at a fixed spacing; each segment fades over its lifetime then is dropped.
extends Node3D

@export var color: Color = Color(1.0, 0.9, 0.3)
@export var segment_lifetime: float = 0.5
@export var min_spacing: float = 0.6

var _mesh: ImmediateMesh
var _last_point: Vector3
var _has_last: bool = false
# Each puff: {"from": Vector3, "to": Vector3, "age": float}
var _puffs: Array = []

func _ready() -> void:
	top_level = true  # we manage world-space points ourselves
	global_position = Vector3.ZERO
	_mesh = ImmediateMesh.new()
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	add_child(mi)

# Call each frame with the missile's current world position.
func add_point(point: Vector3) -> void:
	if not _has_last:
		_last_point = point
		_has_last = true
		return
	if _last_point.distance_to(point) >= min_spacing:
		_puffs.append({"from": _last_point, "to": point, "age": 0.0})
		_last_point = point

# Stop emitting but keep the node alive until existing puffs have faded.
func finish() -> void:
	set_process(false)
	_fade_out_and_free()

func _process(delta: float) -> void:
	_advance(delta)
	_redraw()

func _advance(delta: float) -> void:
	for puff in _puffs:
		puff.age += delta
	_puffs = _puffs.filter(func(p): return p.age < segment_lifetime)

func _redraw() -> void:
	_mesh.clear_surfaces()
	if _puffs.is_empty():
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	for puff in _puffs:
		var alpha: float = 1.0 - (puff.age / segment_lifetime)
		var c := Color(color.r, color.g, color.b, alpha)
		_mesh.surface_set_color(c)
		_mesh.surface_add_vertex(puff.from)
		_mesh.surface_set_color(c)
		_mesh.surface_add_vertex(puff.to)
	_mesh.surface_end()

func _fade_out_and_free() -> void:
	var elapsed := 0.0
	while elapsed < segment_lifetime and not _puffs.is_empty():
		var delta := get_process_delta_time()
		elapsed += delta
		_advance(delta)
		_redraw()
		await get_tree().process_frame
	queue_free()
