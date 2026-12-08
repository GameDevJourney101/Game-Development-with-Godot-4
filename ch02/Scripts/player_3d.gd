extends CharacterBody3D

@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var rotation_speed: float = 12.0 # NEW: Controls how fast the character spins

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

# Reference both the AnimationPlayer and the visual 3D model
@onready var anim_player: AnimationPlayer = $walk/AnimationPlayer
@onready var visual_model: Node3D = $walk 

func _physics_process(delta: float) -> void:
	# 1. Apply gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# 2. Handle jumping
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	# 3. Get input direction
	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# 4. Convert 2D input into 3D space
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# 5. Apply movement, rotation, and animations
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		
		# NEW: Calculate the target angle and smoothly rotate towards it
		var target_angle = atan2(direction.x, direction.z)
		visual_model.rotation.y = lerp_angle(visual_model.rotation.y, target_angle, rotation_speed * delta)
		
		# Play walk animation
		if is_on_floor():
			anim_player.play("Walk")
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)
		
		# Return to idle animation
		if is_on_floor():
			anim_player.play("idle/idle")

	move_and_slide()
