# ABOUTME: Builds a low-poly dart/arrowhead mesh at runtime so the aircraft's
# ABOUTME: pitch and bank are visible — wide wings show roll, a raised spine shows up.
extends MeshInstance3D

# Nose points along -Z (the aircraft's forward). Wings spread along X, and the
# spine rises above and dips below the wing plane so the body has volume and
# "up" reads clearly. The tail is split into top/bottom to close the hull.
const NOSE := Vector3(0, 0, -2.0)
const LEFT := Vector3(-1.2, 0, 1.0)
const RIGHT := Vector3(1.2, 0, 1.0)
const TOP := Vector3(0, 0.5, 0.8)
const BOTTOM := Vector3(0, -0.3, 0.8)

func _ready() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Faces wound so generated normals face outward.
	# Upper hull: nose to the top spine over each wing.
	_add_tri(st, NOSE, LEFT, TOP)     # upper-left flank
	_add_tri(st, NOSE, TOP, RIGHT)    # upper-right flank
	# Lower hull: nose to the bottom spine under each wing.
	_add_tri(st, NOSE, BOTTOM, LEFT)  # lower-left flank
	_add_tri(st, NOSE, RIGHT, BOTTOM) # lower-right flank
	# Tail caps closing the rear between the spines and wingtips.
	_add_tri(st, LEFT, RIGHT, TOP)    # upper tail
	_add_tri(st, LEFT, BOTTOM, RIGHT) # lower tail
	st.generate_normals()
	mesh = st.commit()

func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
