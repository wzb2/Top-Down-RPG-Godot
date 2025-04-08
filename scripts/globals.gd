extends Node

class_name  Globals

static func velocity_update(current_velocity: Vector2, update_by_vector: Vector2, friction: float, max_velocity_length: float = 99999999) -> Vector2:
	var unmodified_new_velocity: Vector2 = current_velocity
	unmodified_new_velocity *= friction
	unmodified_new_velocity += update_by_vector
	var new_velocity: Vector2
	
	new_velocity = unmodified_new_velocity
		
	if new_velocity.length() > max_velocity_length:
		new_velocity = new_velocity.normalized() * max_velocity_length
	
	return new_velocity


static func velocity_update_with_stairs(current_velocity: Vector2, update_by_vector: Vector2, friction: float, position: Vector2 = Vector2.ZERO, tilemap_floor: TileMapLayer = null, max_velocity_length: float = 99999999) -> Vector2:
	var unmodified_new_velocity: Vector2 = current_velocity
	unmodified_new_velocity *= friction
	unmodified_new_velocity += update_by_vector
	var new_velocity: Vector2
	
	if unmodified_new_velocity.length() > 0:
		new_velocity = unmodified_new_velocity + unmodified_new_velocity.x * Vector2(0, tan(deg_to_rad(get_tile_incline_angle(position, tilemap_floor))))
		new_velocity = new_velocity.normalized() * get_tile_speed_modifier(position, tilemap_floor) * unmodified_new_velocity.length()
			
	if new_velocity.length() > max_velocity_length:
		new_velocity = new_velocity.normalized() * max_velocity_length
	
	return new_velocity


static func get_custom_floor_tile_data(pos: Vector2, key: String, tilemap_floor: TileMapLayer):
	var current_cell = tilemap_floor.local_to_map(tilemap_floor.to_local(pos))
	var data = tilemap_floor.get_cell_tile_data(current_cell)
	if data:
		return data.get_custom_data(key)
	else:
		return null


static func get_tile_incline_angle(position: Vector2, tilemap_floor: TileMapLayer) -> float:
	var data = get_custom_floor_tile_data(position, "Incline Angle", tilemap_floor)
	if data != null:
		return data
	else:
		return 0


static func get_tile_speed_modifier(position: Vector2, tilemap_floor: TileMapLayer) -> Vector2:
	var data = get_custom_floor_tile_data(position, "Speed Reduction", tilemap_floor)
	if data != null:
		return Vector2(1, 1) - data
	else:
		return Vector2(1, 1)
		

static func get_tile_damage_rate(position: Vector2, tilemap_floor: TileMapLayer) -> float:
	var data = get_custom_floor_tile_data(position, "Damage Per Tick", tilemap_floor)
	if data != null:
		return data
	else:
		return 0
