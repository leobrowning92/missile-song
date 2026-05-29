# ABOUTME: 3rd-person camera rig — mouse-look yaw/pitch on a SpringArm3D.
# ABOUTME: Captures the mouse and trails the player; ESC releases the mouse.
extends Node3D

@export var mouse_sensitivity: float = 0.003
@export var min_pitch: float = -1.3
@export var max_pitch: float = 1.3

var yaw: float = 0.0
var pitch: float = -0.3

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, min_pitch, max_pitch)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
	basis = Basis.from_euler(Vector3(pitch, yaw, 0.0))
