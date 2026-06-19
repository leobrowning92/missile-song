# ABOUTME: Toggles the scene-tree pause when Escape is pressed. Runs with an
# ABOUTME: always-on process mode so it still hears input while the game is paused.
extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
