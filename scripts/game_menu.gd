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

func _on_title_screen_button_pressed() -> void:
	$Control/VBoxContainer/TitleScreenButton/ConfirmationDialog.show()

func _on_confirmation_dialog_confirmed() -> void:
	FadeTransition.fade_out()
	await FadeTransition.faded_out
	close()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	FadeTransition.fade_in()
