# ABOUTME: Draws a simple aiming crosshair at the mouse position, since the
# ABOUTME: hardware cursor is hidden during flight.
extends Control

@export var arm_length: float = 10.0
@export var color: Color = Color(0.2, 1.0, 0.3)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var p := get_viewport().get_mouse_position()
	draw_line(p + Vector2(-arm_length, 0), p + Vector2(-3, 0), color, 2.0)
	draw_line(p + Vector2(3, 0), p + Vector2(arm_length, 0), color, 2.0)
	draw_line(p + Vector2(0, -arm_length), p + Vector2(0, -3), color, 2.0)
	draw_line(p + Vector2(0, 3), p + Vector2(0, arm_length), color, 2.0)
