extends Npc

@onready var player: Player = get_tree().current_scene.player

func _on_interact() -> void:
	dialog_box.start_dialog()
