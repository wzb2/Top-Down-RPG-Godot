extends PauseMenu

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("esc"):
		if visible:
			close()
		else:
			open()

func _on_resume_button_pressed() -> void:
	close()
