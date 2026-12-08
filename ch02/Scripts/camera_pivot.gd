extends Node3D

@export var mouse_sensitivity: float = 0.003
@export var min_pitch: float = -75.0
@export var max_pitch: float = 75.0

@onready var spring_arm: SpringArm3D = $SpringArm3D

func _ready() -> void:
	# Hide the cursor and lock it to the center of the game window
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event: InputEvent) -> void:
	# Pressing ESC frees the mouse so you can close the game
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
	# Clicking on the game window re-captures the mouse
	if event is InputEventMouseButton and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	# Process camera rotation only if the mouse is captured
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		
		# Horizontal rotation (Yaw): Rotate the entire pivot structure
		rotate_y(-event.relative.x * mouse_sensitivity)
		
		# Vertical rotation (Pitch): Rotate only the SpringArm3D
		spring_arm.rotate_x(-event.relative.y * mouse_sensitivity)
		
		# Clamp the vertical rotation to prevent the camera from flipping over
		spring_arm.rotation.x = clamp(
			spring_arm.rotation.x,
			deg_to_rad(min_pitch),
			deg_to_rad(max_pitch)
		)
