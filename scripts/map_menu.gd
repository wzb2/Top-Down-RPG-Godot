extends PauseMenu

const MIN_SCALE: Vector2 = Vector2(0.8, 0.8)
const MAX_SCALE: Vector2 = Vector2(5, 5)
const SCALE_RANGE: Vector2 = MAX_SCALE - MIN_SCALE
const WORLD_TO_MAP_RATIO: float = 1.0/16.0

const ZOOM_RATE: float = 0.01

@onready var map_sprite: TextureRect = $Control/MapWindow/MapSprite
@onready var map_window: Control = $Control/MapWindow
@onready var player_icon: MapIcon = $Control/MapWindow/PlayerIcon
@onready var marker_menu: PanelContainer = $Control/MarkerMenu

var dragging: bool = false
var place_marker_relative_pos: Vector2 = Vector2.ZERO

var marker_list: Array[MapMarkerData]

var current_zoom: float = 0:
	set(value):
		map_sprite.scale = value * SCALE_RANGE + MIN_SCALE
		current_zoom = value



func _ready() -> void:
	super._ready()
	
	for marker_data in GlobalData.map_marker_data:
		var new_data: MapMarkerData = MapMarkerData.new()
		new_data.frame = marker_data["frame"]
		new_data.relative_pos = marker_data["pos"]
		
		var marker: MapIcon = preload("res://scenes/map_icon.tscn").instantiate()
		marker.frame = new_data.frame
		map_window.add_child(marker)
		new_data.node = marker
		
		marker_list.append(new_data)
		
	update_markers()
	
	if SaverLoader.current_level_name != Globals.MAIN_LEVEL_NAME:
		player_icon.hide()


func zoom(value: float) -> void:
	var zoom_before: float = current_zoom
	current_zoom = clamp(current_zoom + value, -0.05, 1)
	if zoom_before != current_zoom:
		var relative_mouse_pos: Vector2 = get_viewport().get_mouse_position() - map_sprite.global_position
		var scale_factor = (current_zoom * SCALE_RANGE + MIN_SCALE) / (zoom_before * SCALE_RANGE + MIN_SCALE) # percentage increase of scale relative to previous (i think)
		map_sprite.position -= relative_mouse_pos * (scale_factor.x - 1)

func stop_dragging() -> void:
	dragging = false
	#map_sprite.mouse_default_cursor_shape = Control.CursorShape.CURSOR_ARROW

func start_dragging() -> void:
	dragging = true
	#map_sprite.mouse_default_cursor_shape = Control.CursorShape.CURSOR_DRAG

func move_player_icon() -> void:
	player_icon.position = map_sprite.position + player.position * map_sprite.scale * WORLD_TO_MAP_RATIO
	player_icon.rotation = player.direction.angle() + PI/2

func update_markers() -> void:
	if not marker_list.is_empty():
		for m in range(len(marker_list) - 1, -1, -1): # Iterate backwards to prevent unwanted shifting of elements yet to be iterated through
			var marker = marker_list[m]
			if is_instance_valid(marker.node):
				marker.node.position = map_sprite.position + marker.relative_pos * map_sprite.scale
			else:
				marker_list.remove_at(m)
				
	GlobalData.map_marker_data = []
	for marker_data in marker_list:
		var new_data: Dictionary = {}
		new_data["frame"] = marker_data.frame
		new_data["pos"] = marker_data.relative_pos
		GlobalData.map_marker_data.append(new_data)


func _input(event: InputEvent) -> void:
	if marker_menu.visible:
		if Input.is_action_just_pressed("esc") or Input.is_action_just_pressed("map"):
			marker_menu.hide()
		elif event is InputEventMouseButton:
			if event.pressed:
				if not marker_menu.get_global_rect().has_point(event.global_position):
					marker_menu.hide()
	else:
		if visible:
			if Input.is_action_just_pressed("esc"):
				close()
				stop_dragging()
			
		if Input.is_action_just_pressed("map"):
			if visible:
				close()
				stop_dragging()
			else:
				current_zoom = 0
				map_sprite.position = Vector2.ZERO
				move_player_icon()
				open()
				
		elif visible:
			if event is InputEventMouseButton:
				if event.button_index == MOUSE_BUTTON_WHEEL_UP:
					zoom(ZOOM_RATE)
				elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
					zoom(-ZOOM_RATE)
				
				if event.button_index == MOUSE_BUTTON_MIDDLE:
					if event.is_pressed():
						start_dragging()
					else:
						stop_dragging()
						
			elif event is InputEventMouseMotion:
				if dragging:
					map_sprite.position += event.relative
					
			map_sprite.position = map_sprite.position.clamp((-map_sprite.size * map_sprite.scale) + 0.5 * map_window.size, 0.5 * map_window.size)
			move_player_icon()
			update_markers()


func open_marker_menu(global_pos: Vector2) -> void:
	marker_menu.position = global_pos
	place_marker_relative_pos = (marker_menu.position - map_sprite.global_position) / map_sprite.scale
	
	if marker_menu.global_position.y + marker_menu.size.y * marker_menu.scale.y > marker_menu.get_viewport_rect().size.y:
		marker_menu.position.y -= marker_menu.size.y * marker_menu.scale.y
	if marker_menu.global_position.x + marker_menu.size.x * marker_menu.scale.x > marker_menu.get_viewport_rect().size.x:
		marker_menu.position.x -= marker_menu.size.x * marker_menu.scale.x
		
	marker_menu.show()

func _on_map_sprite_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			open_marker_menu(get_viewport().get_mouse_position())


func add_temp_marker(frame: int, relative_pos: Vector2) -> void:
	marker_menu.hide()
	
	var marker: MapIcon = preload("res://scenes/map_icon.tscn").instantiate()
	marker.frame = frame
	map_window.add_child(marker)
	
	var marker_data: MapMarkerData = MapMarkerData.new()
	marker_data.frame = frame
	marker_data.relative_pos = relative_pos
	marker_data.node = marker
	marker_list.append(marker_data)
	
	update_markers()


func _on_marker_1_button_pressed() -> void:
	add_temp_marker(1, place_marker_relative_pos)

func _on_marker_2_button_pressed() -> void:
	add_temp_marker(2, place_marker_relative_pos)

func _on_marker_3_button_pressed() -> void:
	add_temp_marker(3, place_marker_relative_pos)


func _on_player_icon_pressed() -> void:
	open_marker_menu(player_icon.global_position)
