extends CanvasLayer

const TRANSITION_TIME: float = 1

const PLAYER_DOWN_FRAME: int = 1
const PLAYER_UP_FRAME: int = 3
const PLAYER_LEFT_FRAME: int = 5
const PLAYER_RIGHT_FRAME: int = 7

@onready var colorRect: ColorRect = $ColorRect

var scene_path: String
var transitioning: bool = false

var player_pos: Vector2
var player_hp: float
var player_stamina: float
var player_direction: Vector2

func _ready() -> void:
	colorRect.hide()

func fade_out() -> void:
	get_tree().paused = true
	transitioning = true
	colorRect.modulate.a = 0
	colorRect.show()
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(colorRect, "modulate:a", 1, TRANSITION_TIME)
	tween.finished.connect(fade_in)

func fade_in() -> void:
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var player: Player = get_tree().current_scene.player
	player.position = player_pos
	player.hp = player_hp
	player.stamina = player_stamina
	
	player.movement_vector = Vector2.ZERO
	player.unmodified_velocity = Vector2.ZERO
	player.velocity = Vector2.ZERO
	player.direction = player_direction
	match player_direction:
		Vector2.DOWN:
			player.player_sprite.frame = PLAYER_DOWN_FRAME
		Vector2.UP:
			player.player_sprite.frame = PLAYER_UP_FRAME
		Vector2.LEFT:
			player.player_sprite.frame = PLAYER_LEFT_FRAME
		Vector2.RIGHT:
			player.player_sprite.frame = PLAYER_RIGHT_FRAME
	
	get_tree().current_scene.camera.position = player_pos
	get_tree().current_scene.camera.target_pos = player_pos
	player.hud.snap()
	
	get_tree().paused = true
	
	colorRect.modulate.a = 1
	colorRect.show()
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(colorRect, "modulate:a", 0, TRANSITION_TIME)
	await tween.finished
	colorRect.hide()
	transitioning = false
	get_tree().paused = false

func change_scene(path: String, new_player_pos: Vector2) -> void:
	if not transitioning:
		scene_path = path
		var player: Player = get_tree().current_scene.player
		player_pos = new_player_pos
		player_hp = player.hp
		player_stamina = player.stamina
		player_direction = (new_player_pos - player.position).normalized()
		fade_out()
