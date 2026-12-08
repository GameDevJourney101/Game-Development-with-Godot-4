extends CharacterBody2D

@export_group("Horizontal Movement")
@export var max_speed: float = 320.0
@export var acceleration: float = 1800.0
@export var air_acceleration: float = 1200.0
@export var friction: float = 2200.0

@export_group("Jump Mechanics")
@export var jump_velocity: float = -460.0
@export var jump_cut_multiplier: float = 0.45
@export var fall_gravity_multiplier: float = 1.35
@export var max_fall_speed: float = 950.0
@export_range(0.0, 0.3, 0.01) var coyote_time: float = 0.12
@export_range(0.0, 0.3, 0.01) var jump_buffer_time: float = 0.10

@export_group("Double Jump")
@export var can_double_jump: bool = true
@export var double_jump_velocity: float = -400.0

@export_group("Debugging")
@export var show_debug_overlay: bool = true

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _can_air_jump: bool = false
var _was_on_floor: bool = false


func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal_movement(delta)
	
	_was_on_floor = is_on_floor()
	move_and_slide()
	_update_animations()
	
	if show_debug_overlay:
		queue_redraw()


func _update_timers(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = coyote_time
		if can_double_jump:
			_can_air_jump = true
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		var gravity_vec: Vector2 = get_gravity()
		var mult: float = fall_gravity_multiplier if velocity.y > 0.0 else 1.0
		velocity.y = minf(velocity.y + gravity_vec.y * mult * delta, max_fall_speed)


func _handle_jump() -> void:
	var can_jump_ground: bool = is_on_floor() or _coyote_timer > 0.0
	
	if _jump_buffer_timer > 0.0 and can_jump_ground:
		velocity.y = jump_velocity
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_can_air_jump = true
		return
	
	# Double Jump (Air Jump) execution
	if Input.is_action_just_pressed("jump") and not can_jump_ground and _can_air_jump and can_double_jump:
		velocity.y = double_jump_velocity
		_can_air_jump = false
		_jump_buffer_timer = 0.0
	
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier


func _handle_horizontal_movement(delta: float) -> void:
	var input_dir: float = Input.get_axis("move_left", "move_right")
	if not is_zero_approx(input_dir):
		var current_accel: float = acceleration if is_on_floor() else air_acceleration
		velocity.x = move_toward(velocity.x, input_dir * max_speed, current_accel * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)


func _update_animations() -> void:
	if not is_zero_approx(velocity.x):
		animated_sprite.flip_h = velocity.x < 0.0
	
	var target_anim: String = "idle"
	if not is_on_floor():
		target_anim = "jump"
	elif not is_zero_approx(velocity.x):
		target_anim = "walk"
	
	if animated_sprite.animation != target_anim:
		animated_sprite.play(target_anim)


func _draw() -> void:
	if not show_debug_overlay:
		return
	draw_line(Vector2.ZERO, velocity * 0.15, Color.CYAN, 2.5)
	if _coyote_timer > 0.0 and not is_on_floor():
		var c_ratio: float = _coyote_timer / coyote_time
		draw_rect(Rect2(-20, -48, 40.0 * c_ratio, 5), Color.LIME_GREEN, true)
	if _jump_buffer_timer > 0.0:
		var b_ratio: float = _jump_buffer_timer / jump_buffer_time
		draw_rect(Rect2(-20, -56, 40.0 * b_ratio, 5), Color.GOLD, true)
