extends InteractableObject

class_name Npc

@export var dialog_box: DialogBox

func _ready() -> void:
	add_to_group("persist", true)
	interact.connect(_on_interact)
	

func _on_interact() -> void:
	dialog_box.start_dialog()

func on_save(data_list: Dictionary) -> void:
	var save_data: Dictionary = {
		"dialog_tree_index": dialog_box.current_dialog_tree_index
	}
	data_list[name] = save_data
	
func on_load(data: Dictionary) -> void:
	dialog_box.current_dialog_tree_index = data["dialog_tree_index"]
