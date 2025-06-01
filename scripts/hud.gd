extends CanvasLayer


const HP_SMOOTHING_RATE: float = 7

@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var hp_bar: ProgressBar = $HPBar
@onready var player: Player = get_parent()

@onready var true_hp: float = player.hp
@onready var display_hp: float = player.hp

func _ready() -> void:
	stamina_bar.max_value = player.MAX_STAMNA
	hp_bar.max_value = player.MAX_HP

func snap() -> void:
	stamina_bar.value = player.stamina
	true_hp = player.hp
	display_hp = true_hp
	hp_bar.value = true_hp

func _process(_delta: float) -> void:
	stamina_bar.value = player.stamina
	true_hp = player.hp
	display_hp = Globals.update_proportional_controller_float(display_hp, true_hp, HP_SMOOTHING_RATE, _delta)
	hp_bar.value = display_hp
	
	stamina_bar.get("theme_override_styles/fill").bg_color = Color(0.14, 0.355, 0) if player.tired else Color(0.28, 0.71, 0)
	hp_bar.get("theme_override_styles/fill").bg_color = Color(1, 0, 0.2) if abs(display_hp - true_hp) > 1 else Color(0.55, 0, 0.12)
