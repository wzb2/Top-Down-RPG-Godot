extends PauseMenu

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("map"):
		if visible:
			close()
		else:
			open()
