# ABOUTME: Noise-based hill terrain — builds a grid mesh and matching trimesh
# ABOUTME: collision from a shared TerrainHeight field. On layer 1 so missiles hit it.
extends StaticBody3D

@export var noise_seed: int = 1
@export var frequency: float = 0.015
@export var amplitude: float = 24.0
@export var size: float = 200.0       # world span on each side
@export var resolution: int = 64      # vertices per side
@export var color: Color = Color(0.18, 0.2, 0.22)

var _height: TerrainHeight

func _ready() -> void:
	_height = TerrainHeight.new(noise_seed, frequency, amplitude)
	var mesh := _build_mesh()
	_add_mesh_instance(mesh)
	_add_collision(mesh)

# Surface height at world (x, z) — shared source of truth for target placement.
func height_at(x: float, z: float) -> float:
	return _height.height_at(x, z)

func _build_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := size / float(resolution)
	var half := size * 0.5
	for ix in range(resolution):
		for iz in range(resolution):
			var x0 := -half + ix * step
			var z0 := -half + iz * step
			var x1 := x0 + step
			var z1 := z0 + step
			var v00 := Vector3(x0, _height.height_at(x0, z0), z0)
			var v10 := Vector3(x1, _height.height_at(x1, z0), z0)
			var v01 := Vector3(x0, _height.height_at(x0, z1), z1)
			var v11 := Vector3(x1, _height.height_at(x1, z1), z1)
			# Two triangles per cell, wound so normals face up.
			st.add_vertex(v00)
			st.add_vertex(v11)
			st.add_vertex(v01)
			st.add_vertex(v00)
			st.add_vertex(v10)
			st.add_vertex(v11)
	st.generate_normals()
	return st.commit()

func _add_mesh_instance(mesh: ArrayMesh) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	add_child(mi)

func _add_collision(mesh: ArrayMesh) -> void:
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	add_child(shape)
