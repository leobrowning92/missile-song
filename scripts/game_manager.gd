# ABOUTME: Runs the kill-all-targets game loop — shows a live timer, X/Y kill
# ABOUTME: counter, and a health bar; freezes on a splash when you win or are shot down.
extends CanvasLayer

var _elapsed: float = 0.0
var _total: int = 0
var _over: bool = false

@onready var _hud: Label = $Hud
@onready var _splash: Label = $Splash
@onready var _health_bar: ProgressBar = $HealthBar

func _ready() -> void:
	_splash.visible = false
	# Count targets after the first frame so the spawner has placed them all.
	_capture_total.call_deferred()

func _capture_total() -> void:
	await get_tree().process_frame
	_total = get_tree().get_nodes_in_group("targets").size()
	var player := _player()
	if player != null:
		_health_bar.max_value = player.max_health
		_health_bar.value = player.health
	_refresh_hud()

func _process(delta: float) -> void:
	if _over or _total == 0:
		return
	_elapsed += delta
	_refresh_hud()

	var player := _player()
	if player != null:
		_health_bar.value = player.health
		if not player.is_alive():
			_lose()
			return

	if get_tree().get_nodes_in_group("targets").size() == 0:
		_win()

func _player() -> Node:
	return get_tree().get_first_node_in_group("player")

func _refresh_hud() -> void:
	var killed := _total - get_tree().get_nodes_in_group("targets").size()
	_hud.text = "%s    %d/%d" % [GameClock.format(_elapsed), killed, _total]

func _win() -> void:
	_over = true
	_splash.text = "TARGETS DOWN\n%s" % GameClock.format(_elapsed)
	_splash.visible = true

func _lose() -> void:
	_over = true
	_splash.text = "SHOT DOWN\n%s" % GameClock.format(_elapsed)
	_splash.visible = true
