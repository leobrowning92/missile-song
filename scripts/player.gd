# ABOUTME: Arcade flight controller — thrust along the camera's look direction.
# ABOUTME: Strafe/forward from WASD, ascend/descend from thrust/descend keys.
extends CharacterBody3D

@export var fly_speed: float = 22.0
@export var fly_accel: float = 8.0
@export var fly_vertical_speed: float = 14.0

@onready var camera_rig: Node3D = $CameraRig

func _physics_process(delta: float) -> void:
	var input := _movement_input()
	var basis := camera_rig.global_transform.basis
	# Forward/back and strafe along the camera's full 3D orientation.
	var horizontal := (-basis.z * input.y) + (basis.x * input.x)
	var target := horizontal.normalized() * fly_speed if horizontal.length() > 0.01 else Vector3.ZERO

	if Input.is_action_pressed("fly_thrust"):
		target.y += fly_vertical_speed
	if Input.is_action_pressed("descend"):
		target.y -= fly_vertical_speed

	velocity = velocity.lerp(target, fly_accel * delta)
	move_and_slide()

func _movement_input() -> Vector2:
	return Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_back", "move_forward")
	)
