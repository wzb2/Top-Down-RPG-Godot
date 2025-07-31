extends CanvasLayer

func _on_play_button_pressed() -> void:
	FadeTransition.fade_out()
	await FadeTransition.faded_out
	get_tree().change_scene_to_file("res://scenes/save_menu.tscn")
	FadeTransition.fade_in()

func _on_options_button_pressed() -> void:
	FadeTransition.fade_out()
	await FadeTransition.faded_out
	get_tree().change_scene_to_file("res://scenes/options_menu.tscn")
	FadeTransition.fade_in()

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _process(delta: float) -> void:
	set_process_input(not FadeTransition.transitioning)
