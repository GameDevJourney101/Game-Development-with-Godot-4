@tool
extends Camera2D

@export var target: CharacterBody2D
@export var tilemap: TileMapLayer
@export var look_ahead_factor: float = 0.2
@export var look_ahead_speed: float = 3.0

var target_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	if not Engine.is_editor_hint():
		_setup_camera_limits()

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		# Continuously update the yellow bounds in the editor workspace
		_setup_camera_limits()
	else:
		# Gameplay look-ahead logic
		if target:
			var desired_offset = target.velocity * look_ahead_factor
			target_offset = target_offset.lerp(desired_offset, look_ahead_speed * delta)
			offset = target_offset

func _setup_camera_limits() -> void:
	if not tilemap: return
	var map_rect = tilemap.get_used_rect()
	var tile_size = tilemap.tile_set.tile_size
	
	limit_left = map_rect.position.x * tile_size.x
	limit_top = -10000000 # Leave the sky completely open
	limit_right = map_rect.end.x * tile_size.x
	limit_bottom = (map_rect.end.y * tile_size.y) + 180
