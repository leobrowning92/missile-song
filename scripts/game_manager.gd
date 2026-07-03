# ABOUTME: Runs the kill-all-targets game loop — shows a live timer and X/Y kill
# ABOUTME: counter, and freezes on a big yellow time-to-kill splash once all die.
extends CanvasLayer

var _elapsed: float = 0.0
var _total: int = 0
var _won: bool = false

@onready var _hud: Label = $Hud
@onready var _splash: Label = $Splash

func _ready() -> void:
	_splash.visible = false
	# Count targets after the first frame so the spawner has placed them all.
	_capture_total.call_deferred()

func _capture_total() -> void:
	await get_tree().process_frame
	_total = get_tree().get_nodes_in_group("targets").size()
	_refresh_hud()

func _process(delta: float) -> void:
	if _won or _total == 0:
		return
	_elapsed += delta
	var remaining := get_tree().get_nodes_in_group("targets").size()
	_refresh_hud()
	if remaining == 0:
		_win()

func _refresh_hud() -> void:
	var killed := _total - get_tree().get_nodes_in_group("targets").size()
	_hud.text = "%s    %d/%d" % [GameClock.format(_elapsed), killed, _total]

func _win() -> void:
	_won = true
	_splash.text = "TARGETS DOWN\n%s" % GameClock.format(_elapsed)
	_splash.visible = true
