extends InteractableObject

class_name ItemPickup

@export var item: InventoryItem
@export_range(1, 99) var amount: int = 1

@onready var main_sprite: Sprite2D = $MainSprite
@onready var secondary_sprite: Sprite2D = $MultipleItemSprite

var spawner: EntitySpawner

func _ready() -> void:
	#item.resource_local_to_scene = true
	interact.connect(pickup)
	main_sprite.frame = item.texture_index
	secondary_sprite.frame = item.texture_index
	if amount < 2:
		secondary_sprite.hide()

func pickup() -> void:
	if is_instance_valid(self):
		var player: Player = get_tree().current_scene.player
		player.pickup_item(item, amount)
		queue_free()

func on_save(data_list: Dictionary) -> void:
	if not spawner:
		var save_data: Dictionary = {
			
		}
		data_list[name] = save_data
	
func on_load(data: Dictionary) -> void:
	if spawner:
		queue_free()
