extends Node

class_name  Globals

const PLAYER_DOWN_FRAME: int = 1
const PLAYER_UP_FRAME: int = 3
const PLAYER_LEFT_FRAME: int = 5
const PLAYER_RIGHT_FRAME: int = 7

const ENEMY_COLLISION_LAYER: int = 2

const MAIN_LEVEL_NAME: String = "level"

static func make_null_false(input) -> bool:
	if input == null:
		return false
	return input

static func update_proportional_controller_float(current: float, setpoint: float, rate: float, _delta: float) -> float:
	var error: float = setpoint - current
	var new_val: float = current + error * rate * _delta
	if abs(error) < 0.001:
		new_val = setpoint
	return new_val

static func update_proportional_controller_vector(current: Vector2, setpoint: Vector2, rate: float, _delta: float) -> Vector2:
	var error: Vector2 = setpoint - current
	var new_val: Vector2 = current + error * rate * _delta
	if error.length() < 0.001:
		new_val = setpoint
	return new_val

static func velocity_update(current_velocity: Vector2, update_by_vector: Vector2, friction: float, max_velocity_length: float = 99999999) -> Vector2:
	var unmodified_new_velocity: Vector2 = current_velocity
	unmodified_new_velocity *= friction
	unmodified_new_velocity += update_by_vector
	var new_velocity: Vector2
	
	new_velocity = unmodified_new_velocity
		
	if new_velocity.length() > max_velocity_length:
		new_velocity = new_velocity.normalized() * max_velocity_length
	
	return new_velocity


static func velocity_update_with_stairs(current_velocity: Vector2, update_by_vector: Vector2, friction: float, position: Vector2, tilemap_stairs: TileMapLayer, is_on_slope: bool, max_velocity_length: float = 99999999) -> Vector2:
	var unmodified_new_velocity: Vector2 = current_velocity
	unmodified_new_velocity *= friction
	unmodified_new_velocity += update_by_vector
	var new_velocity: Vector2
	
	if unmodified_new_velocity.length() > 0:
		if is_on_slope:
			new_velocity = unmodified_new_velocity + unmodified_new_velocity.x * Vector2(0, get_tile_incline(position, tilemap_stairs))
		else:
			new_velocity = unmodified_new_velocity
		new_velocity = new_velocity.normalized() * get_tile_speed_modifier(position, tilemap_stairs) * unmodified_new_velocity.length()
			
	if new_velocity.length() > max_velocity_length:
		new_velocity = new_velocity.normalized() * max_velocity_length
	
	return new_velocity


static func get_custom_tile_data(pos: Vector2, key: String, tilemap_layer: TileMapLayer):
	var current_cell = tilemap_layer.local_to_map(tilemap_layer.to_local(pos))
	var data = tilemap_layer.get_cell_tile_data(current_cell)
	if data:
		return data.get_custom_data(key)
	else:
		return null


static func get_tile_incline(position: Vector2, tilemap_stairs: TileMapLayer) -> float:
	var data = get_custom_tile_data(position, "Incline", tilemap_stairs)
	if data != null:
		return data
	else:
		return 0


static func get_tile_speed_modifier(position: Vector2, tilemap_layer: TileMapLayer) -> Vector2:
	var data = get_custom_tile_data(position, "Speed Reduction", tilemap_layer)
	if data != null:
		return Vector2(1, 1) - data
	else:
		return Vector2(1, 1)
		

static func get_tile_damage_rate(position: Vector2, tilemap_layer: TileMapLayer) -> float:
	var data = get_custom_tile_data(position, "Damage Per Tick", tilemap_layer)
	if data != null:
		return data
	else:
		return 0
