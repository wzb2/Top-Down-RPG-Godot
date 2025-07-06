extends CanvasLayer

signal faded_out
signal faded_in

const TRANSITION_TIME: float = 1

@onready var colorRect: ColorRect = $ColorRect

var scene_path: String
var transitioning: bool = false

func _ready() -> void:
	colorRect.hide()

func fade_out() -> void:
	if not transitioning:
		transitioning = true
		colorRect.modulate.a = 0
		colorRect.show()
		var tween = get_tree().create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(colorRect, "modulate:a", 1, TRANSITION_TIME)
		tween.finished.connect(func(): faded_out.emit())

func fade_in() -> void:
	colorRect.modulate.a = 1
	colorRect.show()
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(colorRect, "modulate:a", 0, TRANSITION_TIME)
	await tween.finished
	colorRect.hide()
	transitioning = false
	faded_in.emit()
