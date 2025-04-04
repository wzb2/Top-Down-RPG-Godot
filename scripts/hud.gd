extends CanvasLayer

@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var player: Player = get_parent()

func _ready() -> void:
	stamina_bar.max_value = player.MAX_STAMNA

func _process(_delta: float) -> void:
	stamina_bar.value = player.stamina
