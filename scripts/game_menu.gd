extends PauseMenu

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("esc"):
		if visible:
			close()
		else:
			open()

func _on_resume_button_pressed() -> void:
	close()

func _on_save_button_pressed() -> void:
	SaverLoader.save_game()

func _on_load_button_pressed() -> void:
	SaverLoader.load_game()
