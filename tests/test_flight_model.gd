# ABOUTME: Tests for the pure flight math — bank angle, bank-to-turn yaw, speed
# ABOUTME: integration, velocity momentum, and auto-leveling toward zero.
extends GutTest

func test_bank_angle_is_zero_when_level() -> void:
	assert_almost_eq(FlightModel.bank_angle(Basis.IDENTITY), 0.0, 0.0001)

func test_bank_angle_magnitude_matches_roll() -> void:
	# Roll the identity basis about its forward axis (-Z) by a known angle.
	var rolled := Basis(Vector3(0, 0, -1), 0.5)
	assert_almost_eq(abs(FlightModel.bank_angle(rolled)), 0.5, 0.001)

func test_bank_angle_sign_flips_with_roll_direction() -> void:
	var left := FlightModel.bank_angle(Basis(Vector3(0, 0, -1), 0.4))
	var right := FlightModel.bank_angle(Basis(Vector3(0, 0, -1), -0.4))
	assert_almost_eq(left, -right, 0.001)
	assert_ne(signf(left), signf(right))

func test_yaw_rate_is_zero_at_no_bank() -> void:
	assert_almost_eq(FlightModel.bank_to_turn_yaw_rate(0.0, 2.0), 0.0, 0.0001)

func test_yaw_rate_scales_with_sin_of_bank() -> void:
	# At 90 deg bank, sin = 1, so yaw rate == turn_rate.
	assert_almost_eq(FlightModel.bank_to_turn_yaw_rate(PI / 2.0, 2.0), 2.0, 0.001)

func test_yaw_rate_flips_sign_with_bank() -> void:
	var a := FlightModel.bank_to_turn_yaw_rate(0.6, 2.0)
	var b := FlightModel.bank_to_turn_yaw_rate(-0.6, 2.0)
	assert_almost_eq(a, -b, 0.001)

func test_speed_increases_under_net_thrust() -> void:
	var s := FlightModel.integrate_speed(10.0, 30.0, 1.0, 0.1)
	assert_gt(s, 10.0)

func test_speed_decays_toward_equilibrium() -> void:
	# Equilibrium is thrust/drag = 20. Starting above it, speed should drop.
	var s := FlightModel.integrate_speed(40.0, 20.0, 1.0, 0.1)
	assert_lt(s, 40.0)

func test_speed_holds_at_equilibrium() -> void:
	# At speed == thrust/drag, net acceleration is zero.
	var s := FlightModel.integrate_speed(20.0, 20.0, 1.0, 0.1)
	assert_almost_eq(s, 20.0, 0.0001)

func test_steer_velocity_moves_toward_desired() -> void:
	var v := Vector3(10, 0, 0)
	var desired := Vector3(0, 0, 10)
	var result := FlightModel.steer_velocity(v, desired, 4.0, 0.1)
	assert_lt(result.distance_to(desired), v.distance_to(desired))

func test_steer_velocity_snaps_when_responsiveness_high() -> void:
	var result := FlightModel.steer_velocity(Vector3(10, 0, 0), Vector3(0, 5, 0), 100.0, 0.1)
	assert_almost_eq(result.distance_to(Vector3(0, 5, 0)), 0.0, 0.0001)

func test_steer_velocity_unchanged_when_already_at_desired() -> void:
	var v := Vector3(3, 4, 5)
	var result := FlightModel.steer_velocity(v, v, 4.0, 0.1)
	assert_almost_eq(result.distance_to(v), 0.0, 0.0001)

func test_level_toward_zero_returns_zero_when_already_level() -> void:
	assert_almost_eq(FlightModel.level_toward_zero(0.0, 3.0, 0.1), 0.0, 0.0001)

func test_level_toward_zero_steps_against_the_value() -> void:
	# Positive value -> negative correction, clamped to rate*delta.
	assert_almost_eq(FlightModel.level_toward_zero(1.0, 3.0, 0.1), -0.3, 0.0001)
	assert_almost_eq(FlightModel.level_toward_zero(-1.0, 3.0, 0.1), 0.3, 0.0001)

func test_level_toward_zero_does_not_overshoot() -> void:
	# Value smaller than the step should go exactly to zero, not past it.
	assert_almost_eq(FlightModel.level_toward_zero(0.05, 3.0, 0.1), -0.05, 0.0001)
