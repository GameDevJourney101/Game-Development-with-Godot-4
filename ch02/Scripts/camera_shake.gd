extends Camera3D

@export var trauma_reduction_rate: float = 1.0
@export var max_x: float = 10.0
@export var max_y: float = 10.0
@export var max_r: float = 5.0
@export var accessibility_screenshake_enabled: bool = true

# Adding an exported speed variable gives more control over the shake frequency
@export var noise_speed: float = 50.0 

var trauma: float = 0.0
var time: float = 0.0
var noise: FastNoiseLite = FastNoiseLite.new()

func _ready() -> void:
	noise.seed = randi()
	noise.noise_type = FastNoiseLite.TYPE_PERLIN

func add_trauma(amount: float) -> void:
	if not accessibility_screenshake_enabled: return
	trauma = clamp(trauma + amount, 0.0, 1.0)

func _process(delta: float) -> void:
	if trauma > 0.0:
		trauma = max(trauma - trauma_reduction_rate * delta, 0.0)
		_shake(delta)
	else:
		h_offset = 0.0
		v_offset = 0.0
		rotation_degrees = Vector3.ZERO 

func _shake(delta: float) -> void:
	# Increment time by delta to remain framerate independent
	time += delta * noise_speed
	var amount: float = pow(trauma, 2)
	
	h_offset = max_x * amount * noise.get_noise_2d(noise.seed, time)
	v_offset = max_y * amount * noise.get_noise_2d(noise.seed + 1, time)
	rotation_degrees.z = max_r * amount * noise.get_noise_2d(noise.seed + 2, time)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shake"):
		add_trauma(0.6)
