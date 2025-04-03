extends Camera2D

class_name Camera

const ZOOM_SPEED: float = 5

var zoom_setpoint: Vector2 = Vector2(1, 1)

# change when in low visibility conditions (room, snow, etc. )
@export var zoom_multiplier: float = 1

func _process(_delta) -> void:
	var error = zoom_setpoint - zoom
	zoom += error * ZOOM_SPEED * _delta
	if error.length() < 0.001:
		zoom = zoom_setpoint
