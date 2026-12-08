extends CharacterBody2D

@export var player_id: int = 1
@export var speed: float = 150.0
@export var jump_velocity: float = -200.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

func _physics_process(delta: float) -> void:
	# 1. Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# 2. Handle Jumping
	var jump_action = "p%d_up" % player_id
	if Input.is_action_just_pressed(jump_action) and is_on_floor():
		velocity.y = jump_velocity

	# 3. Handle Horizontal Movement
	var left_action = "p%d_left" % player_id
	var right_action = "p%d_right" % player_id
	
	var direction := Input.get_axis(left_action, right_action)
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()
