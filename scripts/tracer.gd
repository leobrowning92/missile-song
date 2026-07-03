# ABOUTME: A slow, dead-straight AA tracer round — flies along its fixed launch
# ABOUTME: heading and hits any missile or the player that comes within kill_radius.
extends Node3D

@export var speed: float = 30.0
@export var lifetime: float = 3.0
@export var kill_radius: float = 3.0

var _heading: Vector3 = Vector3.FORWARD
var _age: float = 0.0

# Fire from the current position along `heading`; the round never changes course,
# so a slowly-sweeping gun paints an arc from the stream of straight rounds.
func launch(heading: Vector3) -> void:
	_heading = heading.normalized()
	# Point the round's long axis along travel; guard the up-parallel degenerate case.
	var up := Vector3.UP if abs(_heading.dot(Vector3.UP)) < 0.999 else Vector3.RIGHT
	look_at(global_position + _heading, up)

func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return

	global_position += _heading * speed * delta

	var victim := _victim_within_kill_radius()
	if victim != null:
		victim.take_hit()
		queue_free()

func _victim_within_kill_radius() -> Node3D:
	var kill_sq := kill_radius * kill_radius
	for group in ["missiles", "player"]:
		for node in get_tree().get_nodes_in_group(group):
			if global_position.distance_squared_to(node.global_position) <= kill_sq:
				return node
	return null
