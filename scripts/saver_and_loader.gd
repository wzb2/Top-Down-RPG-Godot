extends Node

class_name SaverAndLoader

@onready var current_level_name: String:
	get:
		return get_tree().current_scene.scene_file_path.get_file().get_basename()

const SAVE_FOLDER_PATH: String = "user://saves"
const PLAYER_SAVE_PATH: String = "user://saves/player.tres"

func _ready() -> void:
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("saves"):
		dir.make_dir("saves")
	else:
		clear_temp_levels()


func clear_temp_levels() -> void:
	var dir = DirAccess.open(SAVE_FOLDER_PATH)
	var level_save_list: Array = Array(dir.get_files()).filter(func(file_name: String): return file_name.ends_with(".tres") and not file_name.begins_with("player")) as Array[String]
	var temp_levels: Array = level_save_list.filter(func(file_name: String): return file_name.begins_with("temp_")) as Array[String]
	for i in temp_levels:
		var path: String = SAVE_FOLDER_PATH + "/" + i
		dir.remove(path)


func save_game() -> void:
	var saved_player: SavedPlayer = SavedPlayer.new()
	var player: Player = get_tree().current_scene.player
	
	saved_player.current_level_name = current_level_name
	
	saved_player.player_equipment_inventory_slots = player.equipment_inventory.slots.duplicate()
	saved_player.player_equipped_accessories_inventory_slots = player.equipped_accessories_inventory.slots.duplicate(true)
	saved_player.player_inventory_slots = player.inventory.slots.duplicate()
	saved_player.player_hp = player.hp
	saved_player.player_position = player.position
	saved_player.quest_data = QuestData.data
	
	save_level()
	
	var dir = DirAccess.open(SAVE_FOLDER_PATH)
	var level_save_list: Array = Array(dir.get_files()).filter(func(file_name: String): return file_name.ends_with(".tres") and not file_name.begins_with("player")) as Array[String]
	var temp_levels: Array = level_save_list.filter(func(file_name: String): return file_name.begins_with("temp_")) as Array[String]
	for i in temp_levels:
		var path: String = SAVE_FOLDER_PATH + "/" + i
		if FileAccess.file_exists(path):
			var temp_level_save: SavedLevel = SafeResourceLoader.load(path)
			if temp_level_save:
				var perm_level_save: SavedLevel = temp_level_save.duplicate()
				ResourceSaver.save(perm_level_save, SAVE_FOLDER_PATH + "/" + i.replace("temp_", ""))
	
	ResourceSaver.save(saved_player, "user://saves/player.tres")#, ResourceSaver.FLAG_BUNDLE_RESOURCES)

func save_level() -> void:
	var saved_level: SavedLevel = SavedLevel.new()
	
	for i in get_tree().get_nodes_in_group("persist"):
		i.on_save(saved_level.data)
	
	ResourceSaver.save(saved_level, "user://saves/temp_" + current_level_name + ".tres")


func load_game() -> void:
	if not FileAccess.file_exists(PLAYER_SAVE_PATH):
		return
	
	var saved_player: SavedPlayer = SafeResourceLoader.load(PLAYER_SAVE_PATH)
	
	if not saved_player:
		return
	
	clear_temp_levels()
	
	get_tree().change_scene_to_file("res://scenes/levels/" + saved_player.current_level_name + ".tscn")
	while not get_tree().current_scene:
		await get_tree().process_frame
	
	var player: Player = get_tree().current_scene.player
	
	if saved_player.player_equipment_inventory_slots:
		player.equipment_inventory.slots = []
		for slot in saved_player.player_equipment_inventory_slots:
			player.equipment_inventory.slots.append(slot.duplicate())
		
	if saved_player.player_equipped_accessories_inventory_slots:
		player.equipped_accessories_inventory.slots = []
		for slot in saved_player.player_equipped_accessories_inventory_slots:
			player.equipped_accessories_inventory.slots.append(slot.duplicate())
		
	if saved_player.player_inventory_slots:
		player.inventory.slots = []
		for slot in saved_player.player_inventory_slots:
			player.inventory.slots.append(slot.duplicate())
	
	
	player.hp = saved_player.player_hp
	player.position = saved_player.player_position
	QuestData.data = saved_player.quest_data
	
	
	player.inventory_ui.upadte_all_slots()
	
	get_tree().current_scene.camera.position = player.position
	get_tree().current_scene.camera.target_pos = player.position
	player.hud.snap()
	
	var dir = DirAccess.open(SAVE_FOLDER_PATH)
	var level_save_list: Array = Array(dir.get_files()).filter(func(file_name: String): return file_name.ends_with(".tres") and not file_name.begins_with("player")) as Array[String]
	var perm_levels: Array = level_save_list.filter(func(file_name: String): return not file_name.begins_with("temp_")) as Array[String]
	for i in perm_levels:
		var path: String = SAVE_FOLDER_PATH + "/" + i
		if FileAccess.file_exists(path):
			var perm_level_save: SavedLevel = SafeResourceLoader.load(path)
			if perm_level_save:
				var temp_level_save: SavedLevel = perm_level_save.duplicate()
				ResourceSaver.save(temp_level_save, SAVE_FOLDER_PATH + "/temp_" + i)
	
	load_level()

func load_level() -> void:
	var path: String = "user://saves/temp_" + current_level_name + ".tres"
	if FileAccess.file_exists(path):
		var saved_level: SavedLevel = SafeResourceLoader.load(path)
		if saved_level:
			for i in get_tree().get_nodes_in_group("persist"):
				if saved_level.data.keys().has(i.name):
					i.on_load(saved_level.data[i.name])
				else:
					i.queue_free()
