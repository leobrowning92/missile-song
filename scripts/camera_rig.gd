# ABOUTME: Upright chase camera — trails behind the aircraft's heading and keeps
# ABOUTME: the horizon level (ignores the body's pitch/roll). Mouse is free for aiming.
extends Node3D

@export var camera_pitch: float = -0.25   # fixed downward look, radians
@export var follow_lerp: float = 8.0       # position/heading smoothing

@onready var player: CharacterBody3D = get_parent()

var _yaw: float = 0.0

func _ready() -> void:
	top_level = true  # don't inherit the banking body's transform
	# Free the cursor so it can move the aiming reticle; ESC toggles UI interaction.
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
	_yaw = _heading_yaw()
	global_position = player.global_position
	basis = Basis.from_euler(Vector3(camera_pitch, _yaw, 0.0))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN

func _physics_process(delta: float) -> void:
	var t := clampf(follow_lerp * delta, 0.0, 1.0)
	global_position = global_position.lerp(player.global_position, t)
	_yaw = lerp_angle(_yaw, _heading_yaw(), t)
	basis = Basis.from_euler(Vector3(camera_pitch, _yaw, 0.0))

# Yaw that points the camera's forward (-Z) along the aircraft's horizontal heading.
func _heading_yaw() -> float:
	var forward := -player.global_transform.basis.z
	var flat := Vector3(forward.x, 0.0, forward.z)
	if flat.length() < 0.01:
		return _yaw  # nose near-vertical: keep the last heading
	flat = flat.normalized()
	return atan2(-flat.x, -flat.z)
