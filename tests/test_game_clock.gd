# ABOUTME: Tests for the pure game-clock time formatting.
# ABOUTME: Verifies MM:SS.mmm rendering across boundaries.
extends GutTest

func test_zero() -> void:
	assert_eq(GameClock.format(0.0), "00:00.000")

func test_sub_second_milliseconds() -> void:
	assert_eq(GameClock.format(1.234), "00:01.234")

func test_rounds_down_to_millisecond() -> void:
	assert_eq(GameClock.format(2.0009), "00:02.000")

func test_minutes_and_seconds() -> void:
	assert_eq(GameClock.format(83.456), "01:23.456")

func test_pads_all_fields() -> void:
	assert_eq(GameClock.format(5.07), "00:05.070")
