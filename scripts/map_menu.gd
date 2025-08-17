extends PauseMenu

const MIN_SCALE: Vector2 = Vector2(0.8, 0.8)
const MAX_SCALE: Vector2 = Vector2(5, 5)
const SCALE_RANGE: Vector2 = MAX_SCALE - MIN_SCALE

const ZOOM_RATE: float = 0.01

@onready var map_sprite: TextureRect = $Control/MapWindow/MapTextureRect
@onready var map_window: Control = $Control/MapWindow

var dragging: bool = false

var current_zoom: float = 0:
	set(value):
		map_sprite.scale = value * SCALE_RANGE + MIN_SCALE
		current_zoom = value



func zoom(value: float) -> void:
	var zoom_before: float = current_zoom
	current_zoom = clamp(current_zoom + value, -0.05, 1)
	if zoom_before != current_zoom:
		var relative_mouse_pos: Vector2 = get_viewport().get_mouse_position() - map_sprite.global_position
		var scale_factor = (current_zoom * SCALE_RANGE + MIN_SCALE) / (zoom_before * SCALE_RANGE + MIN_SCALE) # percentage increase of scale relative to previous (i think)
		map_sprite.position -= relative_mouse_pos * (scale_factor.x - 1)


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("map"):
		if visible:
			close()
			dragging = false
			map_sprite.mouse_default_cursor_shape = Control.CursorShape.CURSOR_ARROW
		else:
			current_zoom = 0
			map_sprite.position = Vector2.ZERO
			open()
			
	elif visible:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom(ZOOM_RATE)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom(-ZOOM_RATE)
			
			if event.button_index == MOUSE_BUTTON_MIDDLE:
				if event.is_pressed():
					dragging = true
					map_sprite.mouse_default_cursor_shape = Control.CursorShape.CURSOR_DRAG
				else:
					dragging = false
					map_sprite.mouse_default_cursor_shape = Control.CursorShape.CURSOR_ARROW
					
		elif event is InputEventMouseMotion:
			if dragging:
				map_sprite.position += event.relative
				
		map_sprite.position = map_sprite.position.clamp((-map_sprite.size * map_sprite.scale) + 0.5 * map_window.size, 0.5 * map_window.size)
