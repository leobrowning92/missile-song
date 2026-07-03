# ABOUTME: Salvo weapon — on fire, raycasts the crosshair for an aim point and
# ABOUTME: launches a scattered volley of homing missiles toward it.
extends Node3D

@export var missile_count: int = 16
@export var spread_deg: float = 120.0
@export var aim_distance: float = 200.0
@export var cooldown: float = 0.6
@export var missile_speed: float = 20.0
@export var missile_turn_rate_deg: float = 100.0
@export var fire_jitter: float = 1.0  # max random launch delay per missile, seconds
@export var corkscrew_amount: float = 0.02      # mean helix radius
@export var corkscrew_amount_jitter: float = 0.02  # +/- variation per missile
@export var corkscrew_freq: float = 9.0         # mean helix rate
@export var corkscrew_freq_jitter: float = 4.0     # +/- variation per missile
@export var show_aim_ray: bool = true

var _cooldown_left: float = 0.0
var _seed: int = 0
# Launches waiting out their fire-jitter delay. Each spawns from the weapon's
# live position when its timer expires, so missiles always come off the moving
# character rather than from where it was at click time.
var _pending: Array = []

@onready var camera: Camera3D = get_viewport().get_camera_3d()

var _aim_line: MeshInstance3D
var _aim_mesh: ImmediateMesh

func _ready() -> void:
	_aim_mesh = ImmediateMesh.new()
	_aim_line = MeshInstance3D.new()
	_aim_line.mesh = _aim_mesh
	_aim_line.top_level = true  # draw in world coords, ignore the weapon's transform
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.2, 1.0, 0.3)
	mat.no_depth_test = true
	_aim_line.material_override = mat
	add_child(_aim_line)

func _process(delta: float) -> void:
	_cooldown_left = max(0.0, _cooldown_left - delta)
	_update_aim_ray()
	_release_pending(delta)
	# Only fire while flying (reticle hidden) so clicking the debug panel doesn't launch a salvo.
	if Input.mouse_mode == Input.MOUSE_MODE_CONFINED_HIDDEN \
			and Input.is_action_pressed("fire") and _cooldown_left <= 0.0:
		_fire()
		_cooldown_left = cooldown

func _fire() -> void:
	if not _ensure_camera():
		return

	var aim_point := _crosshair_aim_point()
	var aim_dir := (aim_point - global_position).normalized()
	_seed += 1
	var headings := SalvoSpread.scatter(aim_dir, missile_count, deg_to_rad(spread_deg), _seed)

	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	for heading in headings:
		_pending.append({
			"delay": rng.randf_range(0.0, fire_jitter),
			"aim_point": aim_point,
			"heading": heading,
			"phase": rng.randf_range(0.0, TAU),
			"amount": max(0.0, corkscrew_amount + rng.randf_range(-corkscrew_amount_jitter, corkscrew_amount_jitter)),
			"freq": max(0.0, corkscrew_freq + rng.randf_range(-corkscrew_freq_jitter, corkscrew_freq_jitter)),
		})

func _release_pending(delta: float) -> void:
	if _pending.is_empty():
		return
	var still_waiting: Array = []
	for launch in _pending:
		launch.delay -= delta
		if launch.delay <= 0.0:
			_spawn_missile(launch)
		else:
			still_waiting.append(launch)
	_pending = still_waiting

func _spawn_missile(launch: Dictionary) -> void:
	var missile := preload("res://scenes/missile.tscn").instantiate()
	get_tree().current_scene.add_child(missile)
	missile.global_position = global_position
	missile.speed = missile_speed
	missile.turn_rate_deg = missile_turn_rate_deg
	missile.corkscrew_amount = launch.amount
	missile.corkscrew_freq = launch.freq
	missile.launch(launch.aim_point, launch.heading, launch.phase)

func _update_aim_ray() -> void:
	_aim_mesh.clear_surfaces()
	if not show_aim_ray or not _ensure_camera():
		return
	var aim_point := _crosshair_aim_point()
	_aim_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	_aim_mesh.surface_add_vertex(global_position)
	_aim_mesh.surface_add_vertex(aim_point)
	_aim_mesh.surface_end()

func _ensure_camera() -> bool:
	if camera == null:
		camera = get_viewport().get_camera_3d()
	return camera != null

func _crosshair_aim_point() -> Vector3:
	# Aim from the mouse reticle; fall back to screen center if the cursor is off-window.
	var screen := get_viewport().get_mouse_position()
	var rect := get_viewport().get_visible_rect()
	if not rect.has_point(screen):
		screen = rect.size * 0.5
	var ray_from := camera.project_ray_origin(screen)
	var ray_dir := camera.project_ray_normal(screen)
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(ray_from, ray_from + ray_dir * aim_distance, 0x1)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return ray_from + ray_dir * aim_distance
	return hit.position
