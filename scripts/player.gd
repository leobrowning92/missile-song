# ABOUTME: Momentum flight controller — WASD steers the aircraft's own orientation
# ABOUTME: (pitch + bank), banking turns it, and velocity lags the nose for inertia.
extends CharacterBody3D

@export var pitch_rate: float = 1.8          # rad/s, nose up/down from W/S
@export var roll_rate: float = 1.5           # rad/s, bank from A/D
@export var turn_rate: float = 2.2           # rad/s yaw at full bank
@export var auto_level_rate: float = 2.0     # rad/s wings return to level when no roll input

@export var cruise_thrust: float = 10.0
@export var boost_thrust: float = 10.0       # extra thrust while holding boost
@export var brake_thrust: float = 8.0        # thrust removed while braking
@export var drag: float = 1.0
@export var min_speed: float = 2.0
@export var max_speed: float = 5.3           # well below the missile's 20 u/s so missiles outrun you

@export var velocity_responsiveness: float = 2.5  # how fast velocity steers to the nose
@export var show_debug_lines: bool = true
@export var debug_line_len: float = 12.0

@export var max_health: int = 100  # tracer hits the aircraft can absorb before going down

var health: int

var _speed: float = 30.0

var _debug_mesh: ImmediateMesh
var _debug_line: MeshInstance3D

func _ready() -> void:
	add_to_group("player")
	health = max_health
	_speed = clamp(cruise_thrust / drag, min_speed, max_speed)
	_setup_debug_lines()

# Absorb one tracer hit; the GameManager watches health to end the run.
func take_hit() -> void:
	health = max(0, health - 1)

func is_alive() -> bool:
	return health > 0

func _physics_process(delta: float) -> void:
	_integrate_orientation(delta)
	_integrate_velocity(delta)
	move_and_slide()
	_update_debug_lines()

func _integrate_orientation(delta: float) -> void:
	var pitch_input := Input.get_axis("move_back", "move_forward")  # W = nose down... tuned below
	var roll_input := Input.get_axis("move_right", "move_left")     # A = roll left

	var b := global_transform.basis

	# Bank-to-turn: yaw about world-relative up at a rate set by current bank.
	var yaw_delta := FlightModel.bank_to_turn_yaw_rate(FlightModel.bank_angle(b), turn_rate) * delta
	b = b.rotated(Vector3.UP, yaw_delta)

	# Pitch about the local wing axis (W pushes the nose down for a natural dive).
	b = b.rotated(b.x.normalized(), -pitch_input * pitch_rate * delta)

	# Roll about the local nose axis, or auto-level toward wings-flat when released.
	if absf(roll_input) > 0.01:
		b = b.rotated(b.z.normalized(), roll_input * roll_rate * delta)
	else:
		var level_delta := FlightModel.level_toward_zero(FlightModel.bank_angle(b), auto_level_rate, delta)
		b = b.rotated(b.z.normalized(), level_delta)

	global_transform.basis = b.orthonormalized()

func _integrate_velocity(delta: float) -> void:
	var thrust := cruise_thrust
	if Input.is_action_pressed("fly_thrust"):
		thrust += boost_thrust
	if Input.is_action_pressed("descend"):
		thrust -= brake_thrust

	_speed = clamp(FlightModel.integrate_speed(_speed, thrust, drag, delta), min_speed, max_speed)

	var nose := -global_transform.basis.z
	var desired := nose * _speed
	velocity = FlightModel.steer_velocity(velocity, desired, velocity_responsiveness, delta)

func _setup_debug_lines() -> void:
	_debug_mesh = ImmediateMesh.new()
	_debug_line = MeshInstance3D.new()
	_debug_line.mesh = _debug_mesh
	_debug_line.top_level = true  # draw in world coords, ignore the body's transform
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = true
	_debug_line.material_override = mat
	add_child(_debug_line)

func _update_debug_lines() -> void:
	_debug_mesh.clear_surfaces()
	if not show_debug_lines:
		return
	var origin := global_position
	_debug_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	# Velocity (direction of travel) in cyan.
	if velocity.length() > 0.01:
		_add_line(origin, origin + velocity.normalized() * debug_line_len, Color(0.1, 0.9, 1.0))
	# Nose direction in magenta — watch velocity lag this during turns.
	_add_line(origin, origin + (-global_transform.basis.z) * debug_line_len, Color(1.0, 0.2, 0.8))
	_debug_mesh.surface_end()

func _add_line(from: Vector3, to: Vector3, color: Color) -> void:
	_debug_mesh.surface_set_color(color)
	_debug_mesh.surface_add_vertex(from)
	_debug_mesh.surface_set_color(color)
	_debug_mesh.surface_add_vertex(to)
