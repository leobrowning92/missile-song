# ABOUTME: Tests for the salvo spread generator — count, cone containment, normalization.
# ABOUTME: Uses a fixed seed so the random scatter is deterministic under test.
extends GutTest

func test_returns_requested_count() -> void:
	var dirs := SalvoSpread.scatter(Vector3.FORWARD, 8, deg_to_rad(40.0), 1)
	assert_eq(dirs.size(), 8)

func test_all_headings_normalized() -> void:
	var dirs := SalvoSpread.scatter(Vector3.FORWARD, 5, deg_to_rad(40.0), 1)
	for d in dirs:
		assert_almost_eq(d.length(), 1.0, 0.0001)

func test_all_within_spread_cone() -> void:
	var forward := Vector3(0, 0, -1)
	var max_spread := deg_to_rad(40.0)
	var dirs := SalvoSpread.scatter(forward, 12, max_spread, 1)
	for d in dirs:
		assert_lte(forward.angle_to(d), max_spread + 0.0001)

func test_same_seed_is_deterministic() -> void:
	var a := SalvoSpread.scatter(Vector3.FORWARD, 6, deg_to_rad(30.0), 42)
	var b := SalvoSpread.scatter(Vector3.FORWARD, 6, deg_to_rad(30.0), 42)
	for i in a.size():
		assert_almost_eq(a[i].distance_to(b[i]), 0.0, 0.0001)

func test_zero_count_returns_empty() -> void:
	var dirs := SalvoSpread.scatter(Vector3.FORWARD, 0, deg_to_rad(40.0), 1)
	assert_eq(dirs.size(), 0)
