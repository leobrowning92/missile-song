# ABOUTME: In-game tuning panel — generates a labeled slider per parameter and
# ABOUTME: writes changes straight back onto the target node. Toggle with Tab.
extends CanvasLayer

# Each entry: target node path, property name, min, max, step.
const PARAMS := [
	["../Player", "pitch_rate", 0.5, 5.0, 0.1],
	["../Player", "roll_rate", 0.5, 6.0, 0.1],
	["../Player", "turn_rate", 0.2, 4.0, 0.1],
	["../Player", "auto_level_rate", 0.0, 5.0, 0.1],
	["../Player", "cruise_thrust", 2.0, 40.0, 0.5],
	["../Player", "boost_thrust", 0.0, 40.0, 0.5],
	["../Player", "brake_thrust", 0.0, 40.0, 0.5],
	["../Player", "drag", 0.1, 3.0, 0.05],
	["../Player", "min_speed", 0.0, 10.0, 0.5],
	["../Player", "max_speed", 2.0, 40.0, 0.5],
	["../Player", "velocity_responsiveness", 0.2, 8.0, 0.1],
	["../Player", "debug_line_len", 2.0, 40.0, 1.0],
	["../Player/CameraRig", "camera_pitch", -1.0, 0.3, 0.05],
	["../Player/Weapon", "missile_count", 1.0, 40.0, 1.0],
	["../Player/Weapon", "spread_deg", 0.0, 120.0, 1.0],
	["../Player/Weapon", "missile_speed", 5.0, 120.0, 1.0],
	["../Player/Weapon", "missile_turn_rate_deg", 20.0, 400.0, 5.0],
	["../Player/Weapon", "fire_jitter", 0.0, 1.0, 0.05],
	["../Player/Weapon", "corkscrew_amount", 0.0, 0.1, 0.005],
	["../Player/Weapon", "corkscrew_amount_jitter", 0.0, 0.05, 0.005],
	["../Player/Weapon", "corkscrew_freq", 0.0, 25.0, 0.5],
	["../Player/Weapon", "corkscrew_freq_jitter", 0.0, 10.0, 0.5],
	["../Player/Weapon", "cooldown", 0.1, 2.0, 0.05],
	["../TargetSpawner", "gun_turn_rate_deg", 5.0, 180.0, 1.0],
	["../TargetSpawner", "gun_tracer_speed", 5.0, 120.0, 1.0],
	["../TargetSpawner", "gun_detection_range", 10.0, 200.0, 5.0],
	["../TargetSpawner", "gun_rpm", 30.0, 1500.0, 10.0],
]

var _container: VBoxContainer

func _ready() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	panel.custom_minimum_size = Vector2(320, 0)
	add_child(panel)

	_container = VBoxContainer.new()
	panel.add_child(_container)

	var title := Label.new()
	title.text = "Tuning  (Tab to toggle)"
	_container.add_child(title)

	for entry in PARAMS:
		_add_slider(entry[0], entry[1], entry[2], entry[3], entry[4])

func _add_slider(node_path: String, prop: String, min_v: float, max_v: float, step: float) -> void:
	var target := get_node_or_null(node_path)
	if target == null:
		return

	var row := VBoxContainer.new()
	var label := Label.new()
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step
	slider.value = target.get(prop)
	slider.custom_minimum_size = Vector2(0, 16)

	var update_label := func() -> void:
		label.text = "%s = %s" % [prop, snappedf(target.get(prop), step)]
	update_label.call()

	slider.value_changed.connect(func(v: float) -> void:
		target.set(prop, v)
		update_label.call()
	)

	row.add_child(label)
	row.add_child(slider)
	_container.add_child(row)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		visible = not visible
