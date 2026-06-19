# ABOUTME: Builds a low-poly dart/arrowhead mesh at runtime so the aircraft's
# ABOUTME: pitch and bank are visible — wide wings show roll, a raised spine shows up.
extends MeshInstance3D

# Nose points along -Z (the aircraft's forward). Wings spread along X, and the
# top spine vertex sits above the wing plane so "up" and pitch are readable.
const NOSE := Vector3(0, 0, -2.0)
const LEFT := Vector3(-1.2, 0, 1.0)
const RIGHT := Vector3(1.2, 0, 1.0)
const TOP := Vector3(0, 0.5, 0.8)

func _ready() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Faces wound so generated normals face outward.
	_add_tri(st, NOSE, RIGHT, LEFT)   # belly
	_add_tri(st, NOSE, LEFT, TOP)     # left flank
	_add_tri(st, NOSE, TOP, RIGHT)    # right flank
	_add_tri(st, LEFT, RIGHT, TOP)    # tail
	st.generate_normals()
	mesh = st.commit()

func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
