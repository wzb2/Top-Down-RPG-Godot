extends Area2D

class_name SceneChanger

@export var next_scene_path: String
@export var relative_postioning: bool = false
@export var new_player_pos: Vector2

func _on_body_entered(_area: PhysicsBody2D) -> void:
	SaverLoader.save_level()
	if relative_postioning:
		SceneTransitionManager.change_scene(next_scene_path, get_tree().current_scene.player.position + new_player_pos)
	else:
		SceneTransitionManager.change_scene(next_scene_path, new_player_pos)
