# ABOUTME: Pure steering math for homing missiles — no scene tree dependencies.
# ABOUTME: Rotates a heading toward a target heading, capped at a max turn this step.
class_name MissileSteering
extends RefCounted

# Returns `current` rotated toward `desired`, limited to `max_turn` radians.
# Both headings are expected to be unit vectors; the result is normalized.
static func steer(current: Vector3, desired: Vector3, max_turn: float) -> Vector3:
	if current.length() < 0.0001 or desired.length() < 0.0001:
		return current
	var from := current.normalized()
	var to := desired.normalized()
	var angle := from.angle_to(to)
	if angle <= max_turn or angle < 0.0001:
		return to
	var axis := from.cross(to)
	if axis.length() < 0.0001:
		# Antiparallel: no unique rotation axis; nudge around an arbitrary perpendicular.
		axis = from.cross(Vector3.UP)
		if axis.length() < 0.0001:
			axis = from.cross(Vector3.RIGHT)
	return from.rotated(axis.normalized(), max_turn).normalized()

# Returns a sideways offset perpendicular to `forward` that rotates around it over
# `time`, producing a helix. `freq` is turns-per-second-ish, `amplitude` the radius,
# `phase` offsets where the spiral starts so missiles don't corkscrew in lockstep.
static func corkscrew_offset(forward: Vector3, time: float, freq: float, amplitude: float, phase: float) -> Vector3:
	if amplitude < 0.0001 or forward.length() < 0.0001:
		return Vector3.ZERO
	var f := forward.normalized()
	# Build two axes perpendicular to forward.
	var up := Vector3.UP if abs(f.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var right := f.cross(up).normalized()
	up = right.cross(f).normalized()
	var angle := time * freq + phase
	return (right * cos(angle) + up * sin(angle)) * amplitude
