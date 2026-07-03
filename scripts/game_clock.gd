# ABOUTME: Pure clock formatting — turns elapsed seconds into MM:SS.mmm text.
# ABOUTME: No scene tree dependencies so it can be unit-tested directly.
class_name GameClock
extends RefCounted

# Formats `seconds` as MM:SS.mmm, truncating to whole milliseconds.
static func format(seconds: float) -> String:
	var total_ms := int(seconds * 1000.0)
	var minutes := total_ms / 60000
	var secs := (total_ms / 1000) % 60
	var millis := total_ms % 1000
	return "%02d:%02d.%03d" % [minutes, secs, millis]
