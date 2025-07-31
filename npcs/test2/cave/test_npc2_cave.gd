extends Npc

@onready var player: Player = get_tree().current_scene.player

func _ready() -> void:
	if not QuestData.data.get("jimbob_happy"):
		$StaticBody2D/CollisionShape2D2.disabled = true
		hide()

func _on_interact() -> void:
	if QuestData.data.get("jimbob_happy"):
		dialog_box.start_dialog()
