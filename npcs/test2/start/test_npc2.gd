extends Npc

@onready var player: Player = get_tree().current_scene.player
@onready var camera: Camera = get_tree().current_scene.camera

func _on_dialog_box_dialog_ended(tree: int, branch: int) -> void:
	camera.follow_player = true
	if branch == 0 and tree == 3:
		GlobalData.quest_data["jimbob_happy"] = true
		FadeTransition.fade_out()
		await FadeTransition.faded_out
		FadeTransition.fade_in()
		queue_free()

func _on_dialog_box_dialog_changed(tree: int, branch_before_change: int, index_before_change: int, branch_after_change: int, index_after_change: int) -> void:
	if tree == 1 and branch_after_change == 1:
		camera.follow_player = false
		camera.zoom_setpoint = Vector2(2, 2)
		camera.target_pos = Vector2(136, -24)
	else:
		camera.follow_player = true


func _on_interact() -> void:
	dialog_box.start_dialog()
