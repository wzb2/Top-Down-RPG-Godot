extends Node2D


func camera_bump(magnitude_x: int, magnitude_y: int, duration: float) -> void:
	$Camera2D.offset.x = magnitude_x
	$Camera2D.offset.y = magnitude_y
	$CameraBumpTimer.wait_time = duration
	$CameraBumpTimer.start()
