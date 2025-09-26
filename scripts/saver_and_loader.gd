extends Node

@onready var current_level_name: String:
	get:
		return get_tree().current_scene.scene_file_path.get_file().get_basename()

var current_save_folder: int = -1

const PREFERENCES_SAVE_PATH: String = "user://prefs.dat"

var save_folder_path: String:
	get():
		return "user://saves/" + str(current_save_folder)
var player_save_path: String:
	get():
		return "user://saves/" + str(current_save_folder) + "/player.tres"

func _ready() -> void:
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("saves"):
		dir.make_dir("saves")
	else:
		clear_temp_levels()
	load_preferences()


func clear_temp_levels() -> void:
	if current_save_folder != -1:
		var dir = DirAccess.open(save_folder_path)
		var level_save_list: Array = Array(dir.get_files()).filter(func(file_name: String): return file_name.ends_with(".tres") and not file_name.begins_with("player")) as Array[String]
		var temp_levels: Array = level_save_list.filter(func(file_name: String): return file_name.begins_with("temp_")) as Array[String]
		for i in temp_levels:
			var path: String = save_folder_path + "/" + i
			dir.remove(path)


func save_game() -> void:
	if current_save_folder != -1:
		var saved_player: SavedPlayer = SavedPlayer.new()
		var player: Player = get_tree().current_scene.player
		
		saved_player.current_level_name = current_level_name
		
		saved_player.player_equipment_inventory_slots = player.equipment_inventory.slots.duplicate()
		saved_player.player_equipped_accessories_inventory_slots = player.equipped_accessories_inventory.slots.duplicate(true)
		saved_player.player_inventory_slots = player.inventory.slots.duplicate()
		saved_player.player_hp = player.hp
		saved_player.player_position = player.position
		saved_player.quest_data = GlobalData.quest_data
		saved_player.map_marker_data = GlobalData.map_marker_data.duplicate(true)
		
		save_level()
		
		var dir = DirAccess.open(save_folder_path)
		var level_save_list: Array = Array(dir.get_files()).filter(func(file_name: String): return file_name.ends_with(".tres") and not file_name.begins_with("player")) as Array[String]
		var temp_levels: Array = level_save_list.filter(func(file_name: String): return file_name.begins_with("temp_")) as Array[String]
		for i in temp_levels:
			var path: String = save_folder_path + "/" + i
			if FileAccess.file_exists(path):
				var temp_level_save: SavedLevel = SafeResourceLoader.load(path)
				if temp_level_save:
					var perm_level_save: SavedLevel = temp_level_save.duplicate()
					ResourceSaver.save(perm_level_save, save_folder_path + "/" + i.replace("temp_", ""))
		
		ResourceSaver.save(saved_player, player_save_path)

func save_level() -> void:
	if current_save_folder != -1:
		var saved_level: SavedLevel = SavedLevel.new()
		
		for i in get_tree().get_nodes_in_group("persist"):
			i.on_save(saved_level.data)
		
		ResourceSaver.save(saved_level, save_folder_path + "/temp_" + current_level_name + ".tres")


func load_game() -> void:
	if not FileAccess.file_exists(player_save_path):
		return
	
	var saved_player: SavedPlayer = SafeResourceLoader.load(player_save_path)
	
	if not saved_player:
		return
	
	clear_temp_levels()
	
	GlobalData.quest_data = saved_player.quest_data
	GlobalData.map_marker_data = saved_player.map_marker_data.duplicate(true)
	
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
	
	
	player.inventory_ui.upadte_all_slots()
	
	get_tree().current_scene.camera.position = player.position
	get_tree().current_scene.camera.target_pos = player.position
	player.hud.snap()
	
	var dir = DirAccess.open(save_folder_path)
	var level_save_list: Array = Array(dir.get_files()).filter(func(file_name: String): return file_name.ends_with(".tres") and not file_name.begins_with("player")) as Array[String]
	var perm_levels: Array = level_save_list.filter(func(file_name: String): return not file_name.begins_with("temp_")) as Array[String]
	for i in perm_levels:
		var path: String = save_folder_path + "/" + i
		if FileAccess.file_exists(path):
			var perm_level_save: SavedLevel = SafeResourceLoader.load(path)
			if perm_level_save:
				var temp_level_save: SavedLevel = perm_level_save.duplicate()
				ResourceSaver.save(temp_level_save, save_folder_path + "/temp_" + i)
	
	load_level()

func load_level() -> void:
	if current_save_folder != -1:
		var path: String = save_folder_path + "/temp_" + current_level_name + ".tres"
		if FileAccess.file_exists(path):
			var saved_level: SavedLevel = SafeResourceLoader.load(path)
			if saved_level:
				for i in get_tree().get_nodes_in_group("persist"):
					if saved_level.data.keys().has(i.name):
						i.on_load(saved_level.data[i.name])
					else:
						i.queue_free()


func new_game() -> void:
	var dir = DirAccess.open("user://saves")
	var number_of_saves = len(dir.get_directories())
	dir.make_dir(str(number_of_saves))
	current_save_folder = number_of_saves
	
	FadeTransition.fade_out()
	await FadeTransition.faded_out
	
	get_tree().change_scene_to_file("res://scenes/levels/level.tscn")	
	while not get_tree().current_scene:
		await get_tree().process_frame
		
	save_game()
	
	get_tree().current_scene.player.hud.snap()
	
	get_tree().paused = true
	
	FadeTransition.fade_in()
	await FadeTransition.faded_in
	
	get_tree().paused = false


func save_preferences() -> void:
	var prefs = FileAccess.open(PREFERENCES_SAVE_PATH, FileAccess.WRITE_READ)
	prefs.store_var(GlobalData.preference_data)
	prefs.close()
	
func load_preferences() -> void:
	var prefs = FileAccess.open(PREFERENCES_SAVE_PATH, FileAccess.READ)
	if prefs:
		GlobalData.preference_data = prefs.get_var()
		prefs.close()
