# ABOUTME: Tests for the shared terrain height sampler — determinism, seed variation,
# ABOUTME: flat case, and amplitude bounding.
extends GutTest

func test_same_seed_same_height() -> void:
	var a := TerrainHeight.new(1, 0.02, 10.0)
	var b := TerrainHeight.new(1, 0.02, 10.0)
	assert_almost_eq(a.height_at(12.0, -7.0), b.height_at(12.0, -7.0), 0.0001)

func test_different_seed_differs_somewhere() -> void:
	var a := TerrainHeight.new(1, 0.02, 10.0)
	var b := TerrainHeight.new(2, 0.02, 10.0)
	# At least one of a few sample points should differ between seeds.
	var differs := false
	for p in [Vector2(0, 0), Vector2(10, 10), Vector2(-20, 5), Vector2(33, -14)]:
		if absf(a.height_at(p.x, p.y) - b.height_at(p.x, p.y)) > 0.0001:
			differs = true
	assert_true(differs, "different seeds should change the heightfield")

func test_zero_amplitude_is_flat() -> void:
	var t := TerrainHeight.new(1, 0.02, 0.0)
	assert_almost_eq(t.height_at(5.0, 9.0), 0.0, 0.0001)
	assert_almost_eq(t.height_at(-30.0, 100.0), 0.0, 0.0001)

func test_height_bounded_by_amplitude() -> void:
	var t := TerrainHeight.new(7, 0.05, 8.0)
	for x in range(-50, 50, 7):
		for z in range(-50, 50, 7):
			assert_lte(absf(t.height_at(x, z)), 8.0 + 0.0001)
