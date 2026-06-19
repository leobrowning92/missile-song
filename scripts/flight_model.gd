# ABOUTME: Pure flight math — bank angle, bank-to-turn yaw, speed, and velocity
# ABOUTME: momentum. No scene-tree dependencies so it can be unit-tested directly.
class_name FlightModel
extends RefCounted

# Signed bank angle of an orientation: how far the local up-vector has rolled
# about the nose. Zero when wings are level; sign indicates roll direction.
static func bank_angle(basis: Basis) -> float:
	# Compare how the wing (local right) and local up tilt against world up:
	# wings level -> right is horizontal (0 vertical component) and up aligns with world up.
	return atan2(basis.x.dot(Vector3.UP), basis.y.dot(Vector3.UP))

# Yaw rate (rad/s) produced by banking: proportional to sin(bank). Banking turns
# the nose toward the low wing, so the sign follows the bank.
static func bank_to_turn_yaw_rate(bank: float, turn_rate: float) -> float:
	return sin(bank) * turn_rate

# Integrate scalar speed under constant thrust and linear drag. Equilibrium speed
# is thrust/drag; the caller clamps to its min/max range.
static func integrate_speed(speed: float, thrust: float, drag: float, delta: float) -> float:
	return speed + (thrust - drag * speed) * delta

# Lerp the velocity vector toward the desired velocity so it lags the nose,
# giving steerable momentum. `responsiveness` higher = snappier.
static func steer_velocity(velocity: Vector3, desired: Vector3, responsiveness: float, delta: float) -> Vector3:
	return velocity.lerp(desired, clamp(responsiveness * delta, 0.0, 1.0))

# Step a value toward zero by at most `rate * delta`, without overshooting.
# Used to auto-level the wings when no roll input is held.
static func level_toward_zero(value: float, rate: float, delta: float) -> float:
	var step := rate * delta
	if abs(value) <= step:
		return -value
	return -signf(value) * step
