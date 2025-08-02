extends CanvasLayer

func _on_title_screen_button_pressed() -> void:
	FadeTransition.fade_out()
	await FadeTransition.faded_out
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	FadeTransition.fade_in()

func update_pref(preference: String, value) -> void:
	GlobalData.preference_data[preference] = value
	SaverLoader.save_preferences()

func _process(delta: float) -> void:
	set_process_input(not FadeTransition.transitioning)
