extends CanvasLayer

class_name DialogBox

## or tree ended
signal dialog_ended(tree: int, branch: int)
## within tree
signal dialog_changed(tree: int, branch_before_change: int, index_before_change: int, branch_after_change: int, index_after_change: int)

@export_file("*.json") var dialog_path: String:
	set(value):
		dialog_path = value
		dialog_data = load_dialog()

@onready var player: Player = get_tree().current_scene.player

@onready var name_label: Label = $Control/ColorRect/NameLabel
@onready var text_label: Label = $Control/ColorRect/TextLabel
@onready var answer_label: Label = $Control/ColorRect/AnswerLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var dialog_data: Array = load_dialog()

## The persistent one. 
var current_dialog_tree_index: int = 0
var current_dialog_branch_index: int = 0
var current_dialog_index: int = 0

var available_options: Array

#func _ready() -> void:
	#start_dialog()

func load_dialog() -> Array:
	var file = FileAccess.open(dialog_path, FileAccess.READ)
	return JSON.parse_string(file.get_as_text())


func set_name_label(npc_name: String) -> void:
	name_label.text = npc_name
	
func set_text_label(text: String, text_animation_speed: float = 50) -> void:
	text_label.text = text
	animation_player.play("typewriter", -1, text_animation_speed / len(text))
	answer_label.hide()
	
func set_answer_label(options: Array) -> void:
	var string: String = ""
	available_options = options.filter(func(option: Dictionary): return Globals.make_null_false(GlobalData.quest_data.get(option.get("condition"))) != Globals.make_null_false(option.get("invert_condition")) if option.get("condition") else true)
	
	for i in len(available_options):
		string += "[" + str(i + 1) + "] "
		string += available_options[i]["text"] + "   "
	answer_label.text = string

func get_current_dialog_branch() -> Array:
	return dialog_data[current_dialog_tree_index][current_dialog_branch_index]
	
func update_labels() -> void:
	set_name_label(get_current_dialog_branch()[current_dialog_index]["name"])
	set_text_label(get_current_dialog_branch()[current_dialog_index]["text"])
	set_answer_label(get_current_dialog_branch()[current_dialog_index]["options"])


func start_dialog() -> void:
	show()
	player.set_process_input(false)
	player.is_talking = true
	current_dialog_branch_index = 0
	current_dialog_index = 0
	update_labels()

func end_dialog() -> void:
	hide()
	player.set_process_input(true)
	player.is_talking = false
	dialog_ended.emit(current_dialog_tree_index, current_dialog_branch_index)

func change_dialog(option_pressed_index: int) -> void:
	if option_pressed_index >= len(available_options):
		return
	var option_data: Dictionary = available_options[option_pressed_index]
	var new_branch_index = option_data.get("go_to_branch_index")
	var new_tree = option_data.get("go_to_tree_index")
	
	if new_branch_index:
		dialog_changed.emit(current_dialog_tree_index, current_dialog_branch_index, current_dialog_index, new_branch_index, 0)
		current_dialog_branch_index = new_branch_index
		current_dialog_index = 0
		update_labels()
	else:
		current_dialog_index += 1
		if current_dialog_index >= len(get_current_dialog_branch()):
			end_dialog()
			if new_tree:
				current_dialog_tree_index = new_tree
				if option_data.get("start_next"):
					start_dialog()
		else:
			dialog_changed.emit(current_dialog_tree_index, current_dialog_branch_index, current_dialog_index - 1, current_dialog_branch_index, current_dialog_index)
			update_labels()

func _input(_event: InputEvent) -> void:
	if visible and answer_label.visible:
		if Input.is_action_just_pressed("dialog 1"):
			change_dialog(0)
		elif Input.is_action_just_pressed("dialog 2"):
			change_dialog(1)
		elif Input.is_action_just_pressed("dialog 3"):
			change_dialog(2)

func _process(_delta: float) -> void:
	if not animation_player.is_playing():
		answer_label.show()
