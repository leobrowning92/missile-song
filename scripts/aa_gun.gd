# ABOUTME: A target's AA gun — a barrel that slowly tracks the nearest missile and
# ABOUTME: fires slow, dead-straight tracer rounds at it when one is within range.
extends Node3D

@export var turn_rate_deg: float = 30.0     # how fast the barrel can slew
@export var detection_range: float = 70.0   # only fires at threats within this
@export var fire_interval: float = 0.07     # seconds between rounds
@export var tracer_speed: float = 30.0
@export var tracer_kill_radius: float = 1.5

var _aim: Vector3 = Vector3.FORWARD
var _fire_cooldown: float = 0.0

@onready var barrel: Node3D = $Barrel
@onready var muzzle: Node3D = $Barrel/Muzzle

func _ready() -> void:
	add_to_group("guns")

func _physics_process(delta: float) -> void:
	_fire_cooldown = max(0.0, _fire_cooldown - delta)

	var target := _nearest_threat()
	if target == null:
		return

	var desired := target.global_position - global_position
	var max_turn := deg_to_rad(turn_rate_deg) * delta
	_aim = MissileSteering.steer(_aim, desired, max_turn)
	_orient_barrel()

	if desired.length() <= detection_range and _fire_cooldown <= 0.0:
		_fire()
		_fire_cooldown = fire_interval

# The nearest missile, or the player if one is closer — both are things tracers kill.
func _nearest_threat() -> Node3D:
	var threats: Array = get_tree().get_nodes_in_group("missiles").duplicate()
	threats.append_array(get_tree().get_nodes_in_group("player"))
	var points: Array = []
	for threat in threats:
		points.append(threat.global_position)
	var i := AaTargeting.nearest_index(global_position, points)
	if i < 0:
		return null
	return threats[i]

func _orient_barrel() -> void:
	var up := Vector3.UP if abs(_aim.dot(Vector3.UP)) < 0.999 else Vector3.RIGHT
	barrel.look_at(barrel.global_position + _aim, up)

# Fires along the barrel's current aim — the round is frozen to this heading, so
# a slowly-sweeping barrel paints an arc from the stream of straight tracers.
func _fire() -> void:
	var tracer := preload("res://scenes/tracer.tscn").instantiate()
	get_tree().current_scene.add_child(tracer)
	tracer.global_position = muzzle.global_position
	tracer.speed = tracer_speed
	tracer.kill_radius = tracer_kill_radius
	tracer.launch(_aim)
