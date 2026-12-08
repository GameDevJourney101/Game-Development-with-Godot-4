extends CharacterBody3D

@export var speed: float = 5.5
@export var jump_velocity: float = 4.5
@export var rotation_speed: float = 12.0
@export var screen_effects: ScreenEffectsController

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var is_attacking: bool = false

@onready var visual_model: Node3D = $VisualModel
@onready var anim_player: AnimationPlayer = $VisualModel/AnimationPlayer
@onready var attack_hitbox: Area3D = $VisualModel/AttackHitbox
@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

func _ready() -> void:
	attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)
	anim_player.animation_finished.connect(_on_animation_finished)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and not is_attacking and is_on_floor():
		_perform_attack()
		
	# Simulate taking heavy damage to test the red vignette + camera shake
	if event.is_action_pressed("take_damage"):
		_take_damage()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and not is_attacking:
		velocity.y = jump_velocity

	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# Align movement direction with the CameraPivot's horizontal facing
	var cam_basis: Basis = camera_pivot.global_transform.basis
	var forward: Vector3 = Vector3(cam_basis.z.x, 0.0, cam_basis.z.z).normalized()
	var right: Vector3 = Vector3(cam_basis.x.x, 0.0, cam_basis.x.z).normalized()
	var direction: Vector3 = (right * input_dir.x + forward * input_dir.y).normalized()

	if direction and not is_attacking:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		
		var target_angle: float = atan2(direction.x, direction.z)
		visual_model.rotation.y = lerp_angle(visual_model.rotation.y, target_angle, rotation_speed * delta)
		
		if is_on_floor() and anim_player.has_animation("Rig_Medium_MovementBasic/Walking_A"):
			anim_player.play("Rig_Medium_MovementBasic/Walking_A")
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)
		
		if is_on_floor() and not is_attacking and anim_player.has_animation("Rig_Medium_General/Idle_A"):
			anim_player.play("Rig_Medium_General/Idle_A")

	move_and_slide()

func _perform_attack() -> void:
	is_attacking = true
	attack_hitbox.monitoring = true
	
	if anim_player.has_animation("Rig_Medium_General/Throw"):
		anim_player.play("Rig_Medium_General/Throw")
	else:
		# Fallback timer if using a model without melee animations
		await get_tree().create_timer(0.3).timeout
		attack_hitbox.monitoring = false
		is_attacking = false

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"Rig_Medium_General/Throw":
		attack_hitbox.monitoring = false
		is_attacking = false

func _on_attack_hitbox_area_entered(area: Area3D) -> void:
	if area.is_in_group("hittable"):
		# Disable monitoring immediately so one swing only registers once
		attack_hitbox.set_deferred("monitoring", false)
		
		if screen_effects:
			screen_effects.trigger_hitstop(0.07)
			screen_effects.trigger_flash(Color.WHITE, 0.10, 0.25)
		if camera.has_method("add_trauma"):
			camera.add_trauma(0.35)

func _take_damage() -> void:
	if screen_effects:
		screen_effects.trigger_hitstop(0.10)
		screen_effects.trigger_flash(Color(1.0, 0.15, 0.15), 0.20, 0.40)
		screen_effects.pulse_vignette(0.85, 0.60)
	if camera.has_method("add_trauma"):
		camera.add_trauma(0.75)
