# ABOUTME: Tests for the corkscrew offset math — a rotating sideways vector that
# ABOUTME: turns a straight heading into a helix. Must stay perpendicular to forward.
extends GutTest

func test_offset_is_perpendicular_to_forward() -> void:
	var forward := Vector3(0, 0, -1)
	for t in [0.0, 0.3, 0.7, 1.1, 2.5]:
		var offset := MissileSteering.corkscrew_offset(forward, t, 8.0, 0.5, 0.0)
		assert_almost_eq(forward.dot(offset), 0.0, 0.0001)

func test_offset_magnitude_equals_amplitude() -> void:
	var offset := MissileSteering.corkscrew_offset(Vector3(1, 0, 0), 0.4, 6.0, 0.7, 1.3)
	assert_almost_eq(offset.length(), 0.7, 0.0001)

func test_zero_amplitude_gives_zero_offset() -> void:
	var offset := MissileSteering.corkscrew_offset(Vector3(0, 1, 0), 1.0, 8.0, 0.0, 0.0)
	assert_almost_eq(offset.length(), 0.0, 0.0001)

func test_phase_shifts_the_spiral() -> void:
	var forward := Vector3(0, 0, -1)
	var a := MissileSteering.corkscrew_offset(forward, 0.0, 8.0, 0.5, 0.0)
	var b := MissileSteering.corkscrew_offset(forward, 0.0, 8.0, 0.5, PI)
	# Half a turn of phase should roughly flip the offset.
	assert_gt(a.distance_to(b), 0.5)

func test_rotates_over_time() -> void:
	var forward := Vector3(0, 0, -1)
	var early := MissileSteering.corkscrew_offset(forward, 0.0, 8.0, 0.5, 0.0)
	var later := MissileSteering.corkscrew_offset(forward, 0.1, 8.0, 0.5, 0.0)
	assert_gt(early.distance_to(later), 0.001)
