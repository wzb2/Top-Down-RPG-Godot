extends Camera2D

class_name Camera

const ZOOM_SPEED: float = 5
const NORMAL_SMOOTHING_SPEED: float = 4
const ZOOMING_SMOOTHING_SPEED: float = 1.3
const ZOOM_OFFSET_MULTIPLIER: Vector2 = Vector2(0.012, 0.015)

const MAX_CAMERA_ZOOM_POSITION_OFFSET: float = 150

const BUMP_MULTIPLIER: float = 0.01
const BUMP_DURATION: float = 0.05

var zoom_setpoint: Vector2 = Vector2(1, 1)
var zooming: bool = false
var follow_player: bool = true:
	set(value):
		position_smoothing_speed = NORMAL_SMOOTHING_SPEED
		follow_player = value

var target_pos: Vector2 = position

@onready var player: Player = get_tree().current_scene.player
@onready var bump_timer: Timer = $BumpTimer

func _ready() -> void:
	position = player.position
	target_pos = player.position

func _process(_delta: float) -> void:
	zooming = Input.is_action_pressed("zoom")
	
	update_pos()
	update_camera_bump()
	
	# zoom
	zoom = Globals.update_proportional_controller_vector(zoom, zoom_setpoint, ZOOM_SPEED, _delta)

func _physics_process(delta: float) -> void:
	position = Globals.update_proportional_controller_vector(position, target_pos, position_smoothing_speed, delta)

func update_pos() -> void:
	if follow_player:
		if zooming:
			target_pos = (Vector2.ZERO if player.collide else player.velocity) * get_viewport_rect().size * ZOOM_OFFSET_MULTIPLIER
			if target_pos.length() > MAX_CAMERA_ZOOM_POSITION_OFFSET:
				target_pos = target_pos.normalized() * MAX_CAMERA_ZOOM_POSITION_OFFSET
			target_pos += player.position
			zoom_setpoint = Vector2(0.6, 0.6)
			position_smoothing_speed = ZOOMING_SMOOTHING_SPEED
		else:
			target_pos = player.position
			zoom_setpoint = Vector2(1, 1)
			position_smoothing_speed = NORMAL_SMOOTHING_SPEED

func update_camera_bump() -> void:
	if player.collide && player.velocity.length() > Player.BUMP_VELOCITY_THRESHOLD:
		camera_bump(player.velocity * BUMP_MULTIPLIER, BUMP_DURATION, Vector2(0.2, 0.2))

func camera_bump(vector: Vector2, duration: float, min_percent: Vector2 = Vector2.ZERO) -> void:
	var new_vector: Vector2 = vector * 2
	new_vector.x *= randf()
	new_vector.y *= randf()
	new_vector = new_vector.min(new_vector * min_percent)
	new_vector -= vector
	offset += new_vector
	bump_timer.start(duration)
	

func _on_bump_timer_timeout() -> void:
	offset = Vector2.ZERO
