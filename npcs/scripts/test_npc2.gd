extends Npc

@onready var player: Player = get_tree().current_scene.player

func _on_dialog_box_dialog_ended(tree: int, branch: int) -> void:
	if branch == 0 and tree == 3:
		QuestData.data["jimbob_happy"] = true
		FadeTransition.fade_out()
		await FadeTransition.faded_out
		FadeTransition.fade_in()
		queue_free()

func _on_interact() -> void:
	dialog_box.start_dialog()
