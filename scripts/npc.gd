extends InteractableObject

class_name Npc

@export var dialog_box: DialogBox

func _ready() -> void:
	interact.connect(_on_interact)
	

func _on_interact() -> void:
	dialog_box.start_dialog()
