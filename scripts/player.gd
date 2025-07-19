extends CharacterBody2D

class_name Player


const FRICTION: float = 0.85

const NORMAL_SPEED: float = 8
const TIRED_SPEED: float = 5
const DASH_SPEED_MULTIPLIER: float = 50
const SPRINT_SPEED_MULTIPLIER: float = 1.75

const MAX_VELOCITY: float = 500

const PLAYER_ANIMATION_SPEED: float = 0.01

const STAMINA_REGEN_REDUCTION_MULTIPLIER: float = 0.07
const TIRED_RESET_PERCENTAGE_THRESHOLD: float = 0.35
const STAMINA_REGEN_RATE: float = 20
const MAX_STAMNA: float = 100
const SPRINT_STAMINA_DECREASE: float = 0.2
const DASH_STAMINA_DECREASE: float = 5

const MAX_HP: float = 100

const SLICE_DAMAGE: float = 1
const STAB_DAMAGE: float = 2
const TIRED_DAMAGE_MULTIPLIER: float = 0.5
const SLICE_KNOCKBACK: float = 200
const STAB_KNOCKBACK: float = 75
const TIRED_KNOCKBACK_MULTIPLIER: float = 0.25

const INTERACT_DISTANCE: float = 24

const BUMP_VELOCITY_THRESHOLD: float = 60
const BUMP_VELOCITY_MULTIPLIER: float = 0.5
const BOUNCE_VELOCITY_THRESHOLD: float = 50

const COLLIDE_VELOCITY_MULTIPLIER: float = 0.8

@export var inventory: Inventory
@export var equipment_inventory: Inventory
@export var equipped_accessories_inventory: Inventory

@onready var inventory_ui: InventoryUI = $InventoryUI

@onready var hud: CanvasLayer = $HUD

@onready var animation_tree: AnimationTree = $PlayerAnimationTree
@onready var attack: Node2D = $Attack
@onready var attack_animation_player: AnimationPlayer = $Attack/AttackAnimationPlayer
@onready var slice_collision_shape: CollisionShape2D = $Attack/AttackArea2D/SliceCollisionShape2D
@onready var stab_collision_shape: CollisionShape2D = $Attack/AttackArea2D/StabCollisionShape2D
@onready var player_sprite: Sprite2D = $PlayerSprite
@onready var attack_wall_raycast: RayCast2D = $AttackRayCast2D
@onready var interact_raycast: RayCast2D = $InteractRayCast2D
@onready var interact_wall_check_raycast: RayCast2D = $InteractWallCheckRaycast2D

@onready var tilemap_floor: TileMapLayer = get_tree().current_scene.tilemap_floor

@onready var camera: Camera = get_tree().current_scene.camera

var movement_vector: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.DOWN
var unmodified_velocity: Vector2 = Vector2.ZERO

var is_talking: bool = false

var collide: bool = false

var sprinting: bool = false
var tired: bool = false

var effects_dict: Dictionary = EquipmentItem.DEFAULT_EFFECTS.duplicate()

var slicing: bool:
	get():
		return attack_animation_player.assigned_animation == "Slice"
var stabbing: bool:
	get():
		return attack_animation_player.assigned_animation == "Stab"

var base_damage: float:
	get():
		if slicing:
			return SLICE_DAMAGE
		elif stabbing:
			return STAB_DAMAGE
		return 0

var knockback: float:
	get():
		var kb: float = 0
		if slicing:
			kb = SLICE_KNOCKBACK
		elif stabbing:
			kb = STAB_KNOCKBACK
		if tired:
			kb *= TIRED_KNOCKBACK_MULTIPLIER
		return kb

var speed: float:
	get():
		if tired:
			return TIRED_SPEED
		else:
			return NORMAL_SPEED

var stamina: float = MAX_STAMNA:
	set(value):
		if value > MAX_STAMNA * TIRED_RESET_PERCENTAGE_THRESHOLD and tired:
			tired = false
		if value > MAX_STAMNA:
			value = MAX_STAMNA
		elif value < 0:
			value = 0
			tired = true
		var stamina_increase: float = value - stamina
		value = stamina + stamina_increase * (effects_dict["stamina_usage_multiplier"] if stamina_increase < 0 else effects_dict["stamina_regen_multiplier"])
		stamina = value
		
var hp: float = MAX_HP:
	set(value):
		if value > MAX_HP:
			value = MAX_HP
		elif value < 0:
			value = 0
		hp = value


const JUMP_VELOCITY: float = 2
const JUMP_GRAVITY: float = 0.2

const SPRITE_OFFSET: float = -6

var on_ground: bool = true
var current_jump_height: float = 0
var current_jump_velocity: float = 0



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	slice_collision_shape.disabled = true
	stab_collision_shape.disabled = true
	
	velocity = Vector2.ZERO

func _physics_process(_delta: float) -> void:
	update_inputs()
	movement(_delta)
	jump_and_floor_damage_update()
	player_animation()




func _input(_event: InputEvent) -> void:
	if Input.is_action_pressed("jump"):
		jump()
		
	if Input.is_action_just_pressed("dash"):
		if not tired:
			stamina -= DASH_STAMINA_DECREASE
			unmodified_velocity += direction * DASH_SPEED_MULTIPLIER
			
	if Input.is_action_just_pressed("slice"):
		attack_animation_player.play("Slice")
		
	if Input.is_action_just_pressed("stab"):
		attack_animation_player.play("Stab")
		
	if Input.is_action_just_pressed("interact"):
		interact_raycast.target_position = direction * INTERACT_DISTANCE
		interact_wall_check_raycast.target_position = direction * INTERACT_DISTANCE
		interact_raycast.force_raycast_update()
		interact_wall_check_raycast.force_raycast_update()
		var interact_raycast_distance: float = (interact_raycast.get_collision_point() - interact_raycast.global_position).length()
		var wall_raycast_distance: float = (interact_wall_check_raycast.get_collision_point() - interact_wall_check_raycast.global_position).length()
		if (interact_raycast.is_colliding() and not interact_wall_check_raycast.is_colliding()) or (interact_raycast.is_colliding() and interact_wall_check_raycast.is_colliding() and (interact_raycast_distance < wall_raycast_distance)):
			var obj: InteractableObject = interact_raycast.get_collider()
			obj.interact.emit()

func update_inputs() -> void:
	if is_processing_input():
		sprinting = Input.is_action_pressed("sprint")
		movement_vector = Input.get_vector("left", "right", "up", "down")
	else:
		sprinting = false
		movement_vector = Vector2.ZERO
	if movement_vector and not (stabbing and attack_animation_player.is_playing()):
		direction = movement_vector.normalized()



func movement(_delta) -> void:
	# bounce off wall
	if collide and velocity.length() > BOUNCE_VELOCITY_THRESHOLD:
		var bounce_vector: Vector2 = get_last_slide_collision().get_normal()
		var bounced_vel: Vector2 = unmodified_velocity.bounce(bounce_vector)
		unmodified_velocity = bounced_vel
		#if velocity.length() > BUMP_VELOCITY_THRESHOLD:
		unmodified_velocity *= BUMP_VELOCITY_MULTIPLIER
	
	# stamina
	var stamina_increase: float = 1 - unmodified_velocity.length() * STAMINA_REGEN_REDUCTION_MULTIPLIER
	stamina += stamina_increase * (_delta * STAMINA_REGEN_RATE)
	
	# attack depth sorting and collision shape toggle
	if attack_animation_player.is_playing():
		if slicing:
			slice_collision_shape.disabled = false
		elif stabbing:
			stab_collision_shape.disabled = false
		
		attack.global_rotation = direction.angle() - deg_to_rad(90)
		
		if Vector2.from_angle(direction.angle()).y > 0.2:
			attack.z_index = 0
		else:
			attack.z_index = -1
	else:
		slice_collision_shape.disabled = true
		stab_collision_shape.disabled = true
	
	
	# sprint
	if sprinting and not tired:
		stamina -= SPRINT_STAMINA_DECREASE * _delta * 60
		movement_vector *= SPRINT_SPEED_MULTIPLIER
	
	unmodified_velocity = Globals.velocity_update(unmodified_velocity, movement_vector, FRICTION)
	var point_quary_params: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	point_quary_params.position = position
	point_quary_params.collision_mask = Globals.ENEMY_COLLISION_LAYER
	var is_on_slope: bool = not get_world_2d().direct_space_state.intersect_point(point_quary_params, 1).is_empty()
	velocity = Globals.velocity_update_with_stairs(unmodified_velocity, Vector2.ZERO, FRICTION, position, tilemap_floor, is_on_slope, MAX_VELOCITY) * speed * effects_dict["speed_multiplier"]
	if collide:
		velocity *= COLLIDE_VELOCITY_MULTIPLIER
	
	collide = move_and_slide()
	
 

func jump_and_floor_damage_update():
	if not on_ground:
		slice_collision_shape.disabled = true # possibly replace with an attacking in air state for flying enemies? or just have the enemy use the player jump height
		stab_collision_shape.disabled = true
		attack_animation_player.stop()
		current_jump_velocity -= JUMP_GRAVITY
		current_jump_height -= current_jump_velocity
		if current_jump_height > 0:
			on_ground = true
			current_jump_velocity = 0
			current_jump_height = 0
	else:
		var dmg: float = Globals.get_tile_damage_rate(position, tilemap_floor)
		if dmg > 0:
			damage_player(dmg)

	player_sprite.position.y = current_jump_height + SPRITE_OFFSET
	attack.position.y = current_jump_height + SPRITE_OFFSET


func player_animation() -> void:
	animation_tree.set("parameters/TimeScale/scale", PLAYER_ANIMATION_SPEED * velocity.length() + 1)
	animation_tree.set("parameters/PlayerAnimationStates/WalkBlendSpace/blend_position", direction)
	animation_tree.set("parameters/PlayerAnimationStates/IdleBlendSpace/blend_position", direction)
	



func jump():
	if on_ground:
		current_jump_velocity = JUMP_VELOCITY
		on_ground = false


func damage_player(amount: float):
	var new_amount: float = amount * effects_dict["damage_in_multiplier"]
	hp -= new_amount
	camera.camera_bump(Vector2(0.15, 0.15) * new_amount, 0.05, Vector2(0.05, 0.05))

func pickup_item(item: InventoryItem, amount: int) -> void:
	if item is EquipmentItem:
		equipment_inventory.insert(item, amount)
	else:
		inventory.insert(item, amount)

func _on_attack_area_2d_body_entered(body: Enemy) -> void:
	attack_wall_raycast.target_position = to_local(body.position)
	attack_wall_raycast.force_raycast_update()
	
	camera.camera_bump(Vector2(1, 1), 0.05, Vector2(0.2, 0.2))
	
	var damage_with_modifier: float = base_damage + effects_dict["damage_out_modifier"]
	var damage_with_multiplier: float = (TIRED_DAMAGE_MULTIPLIER * damage_with_modifier if tired else damage_with_modifier) * effects_dict["damage_out_multiplier"]
	if not body.invincible and not attack_wall_raycast.is_colliding():
		body.velocity += direction * knockback
		body.velocity += velocity.rotated(deg_to_rad(randf() * -60))
		body.damage(damage_with_multiplier)
