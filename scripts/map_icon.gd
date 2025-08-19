extends Sprite2D

class_name MapIcon

signal pressed

const SCALE_UPDATE_RATE: float = 10
const DEFAULT_SCALE: Vector2 = Vector2(0.5, 0.5)

@export var is_permanent: bool = false

@onready var menu_button: MenuButton = $MenuButton
@onready var popup: PopupMenu = menu_button.get_popup()

var scale_setpoint: Vector2 = Vector2(1, 1) * DEFAULT_SCALE

func _ready() -> void:
	#menu_button.disabled = is_permanent
	popup.window_input.connect(popup_input)
	popup.index_pressed.connect(menu_item_clicked)
	popup.add_theme_font_size_override("font_size", 4)
	popup.visibility_changed.connect(func(): if is_permanent: popup.hide())

func popup_input(event: InputEvent) -> void:
	if event.is_action_pressed("map"):
		popup.hide()

func menu_item_clicked(index: int) -> void:
	queue_free()


func _on_menu_button_mouse_entered() -> void:
	scale_setpoint = Vector2(1.05, 1.05) * DEFAULT_SCALE

func _on_menu_button_mouse_exited() -> void:
	scale_setpoint = Vector2(1, 1) * DEFAULT_SCALE


func _process(delta: float) -> void:
	scale = Globals.update_proportional_controller_vector(scale, scale_setpoint, SCALE_UPDATE_RATE, delta)

func _on_menu_button_about_to_popup() -> void:
	pressed.emit()
