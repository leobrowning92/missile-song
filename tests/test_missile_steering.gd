# ABOUTME: Tests for the pure missile steering math.
# ABOUTME: Verifies turn-rate clamping, snap-when-close, and degenerate cases.
extends GutTest

func test_snaps_to_target_when_within_max_turn() -> void:
	var current := Vector3(1, 0, 0)
	var desired := Vector3(0, 0, 1)  # 90 degrees away
	var result := MissileSteering.steer(current, desired, PI)  # allowed 180 deg
	assert_almost_eq(result.x, desired.x, 0.0001)
	assert_almost_eq(result.z, desired.z, 0.0001)

func test_clamps_to_max_turn_when_target_is_far() -> void:
	var current := Vector3(1, 0, 0)
	var desired := Vector3(-1, 0, 0)  # 180 degrees away
	var max_turn := deg_to_rad(30.0)
	var result := MissileSteering.steer(current, desired, max_turn)
	var turned := current.angle_to(result)
	assert_almost_eq(turned, max_turn, 0.001)

func test_turns_toward_target_not_away() -> void:
	var current := Vector3(1, 0, 0)
	var desired := Vector3(0, 0, 1)
	var max_turn := deg_to_rad(10.0)
	var result := MissileSteering.steer(current, desired, max_turn)
	# Result should be closer to desired than current was.
	assert_lt(result.angle_to(desired), current.angle_to(desired))

func test_result_is_normalized() -> void:
	var result := MissileSteering.steer(Vector3(2, 0, 0), Vector3(0, 5, 0), deg_to_rad(15.0))
	assert_almost_eq(result.length(), 1.0, 0.0001)

func test_already_aligned_returns_target() -> void:
	var current := Vector3(0, 0, -1)
	var result := MissileSteering.steer(current, current, deg_to_rad(45.0))
	assert_almost_eq(result.angle_to(current), 0.0, 0.0001)

func test_antiparallel_does_not_crash_and_turns() -> void:
	var current := Vector3(0, 0, -1)
	var desired := Vector3(0, 0, 1)  # exactly 180, degenerate cross product
	var max_turn := deg_to_rad(20.0)
	var result := MissileSteering.steer(current, desired, max_turn)
	assert_almost_eq(result.length(), 1.0, 0.0001)
	assert_almost_eq(current.angle_to(result), max_turn, 0.001)
