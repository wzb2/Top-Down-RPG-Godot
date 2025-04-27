extends CharacterBody2D

class_name InteractableObject

signal interact

#func _ready() -> void:
	#interact.connect(_on_interact)
	#print(interact.get_connections())
#
#func player_interact() -> void:
	#print("interact")
	#interact.emit()
