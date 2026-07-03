# ABOUTME: Tests for the pure AA-gun targeting math.
# ABOUTME: Verifies nearest-point selection and its degenerate cases.
extends GutTest

func test_returns_negative_one_for_no_points() -> void:
	assert_eq(AaTargeting.nearest_index(Vector3.ZERO, []), -1)

func test_picks_the_only_point() -> void:
	assert_eq(AaTargeting.nearest_index(Vector3.ZERO, [Vector3(5, 0, 0)]), 0)

func test_picks_the_nearest_of_several() -> void:
	var points := [Vector3(10, 0, 0), Vector3(2, 0, 0), Vector3(0, 0, 8)]
	assert_eq(AaTargeting.nearest_index(Vector3.ZERO, points), 1)

func test_measures_from_the_given_origin() -> void:
	var points := [Vector3(0, 0, 0), Vector3(9, 0, 0)]
	# From x=10, the far-right point is nearest.
	assert_eq(AaTargeting.nearest_index(Vector3(10, 0, 0), points), 1)
