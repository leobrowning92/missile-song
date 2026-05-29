# ABOUTME: Pure salvo spread generator — scatters N headings within a cone around an aim.
# ABOUTME: Deterministic for a given seed so launches can be tested and replayed.
class_name SalvoSpread
extends RefCounted

# Returns `count` unit headings randomly scattered within `max_spread` radians
# of `aim`. `seed_value` makes the scatter deterministic.
static func scatter(aim: Vector3, count: int, max_spread: float, seed_value: int) -> Array:
	var result: Array = []
	if count <= 0:
		return result

	var forward := aim.normalized()
	# Build an orthonormal basis around the aim direction.
	var up := Vector3.UP if abs(forward.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var right := forward.cross(up).normalized()
	up = right.cross(forward).normalized()

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	for i in count:
		var angle := rng.randf_range(0.0, max_spread)
		var roll := rng.randf_range(0.0, TAU)
		# Tilt `forward` by `angle` in the direction given by `roll` around the cone.
		var tilt_axis := (right * cos(roll) + up * sin(roll)).normalized()
		result.append(forward.rotated(tilt_axis, angle).normalized())
	return result
