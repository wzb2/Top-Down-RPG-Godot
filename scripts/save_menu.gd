extends CanvasLayer

var number_of_saves: int

var button_scene: PackedScene = preload("res://scenes/save_menu_button.tscn")

@onready var v_box_container: VBoxContainer = $Control/ScrollContainer/VBoxContainer

func _ready() -> void:
	var dir = DirAccess.open("user://saves")
	number_of_saves = len(dir.get_directories())
	
	for i in number_of_saves:
		var button: Button = button_scene.instantiate()
		button.text = "Load Save " + str(i + 1)
		v_box_container.add_child(button)
		button.pressed.connect(func():
			FadeTransition.fade_out()
			await FadeTransition.faded_out
			
			SaverLoader.current_save_folder = i
			SaverLoader.load_game()
			
			FadeTransition.fade_in()
		)
	var new_game_button: Button = button_scene.instantiate()
	new_game_button.pressed.connect(_on_new_game_button_pressed)
	v_box_container.add_child(new_game_button)
	
func _on_return_to_title_screen_button_pressed() -> void:
	FadeTransition.fade_out()
	await FadeTransition.faded_out
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	FadeTransition.fade_in()
	

func _on_new_game_button_pressed() -> void:
	SaverLoader.new_game()

func _process(delta: float) -> void:
	set_process_input(not FadeTransition.transitioning)
