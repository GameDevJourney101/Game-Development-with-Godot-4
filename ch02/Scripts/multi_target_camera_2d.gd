extends Camera2D

@export var targets: Array[Node2D] = []
@export var min_zoom: float = 0.5
@export var max_zoom: float = 1.5
@export var margin: Vector2 = Vector2(100, 100)

func _process(delta: float) -> void:
	# Filter out deleted/freed targets to prevent crashes
	targets = targets.filter(func(t): return is_instance_valid(t))
	if targets.is_empty(): return
	
	# Seed the bounding box at the first target's position
	var rect = Rect2(targets[0].global_position, Vector2.ZERO)
	
	# Expand the box to encapsulate all other targets
	for target in targets:
		rect = rect.expand(target.global_position)
	
	# Add screen padding so players aren't touching the window edges
	rect = rect.grow_individual(margin.x, margin.y, margin.x, margin.y)
	
	# Smoothly pan the camera to the center of the bounding box
	global_position = global_position.lerp(rect.get_center(), 5.0 * delta)
	
	# Calculate the exact zoom required to fit the bounding box on screen
	var screen_size = get_viewport_rect().size
	var zoom_x = screen_size.x / max(rect.size.x, 1.0)
	var zoom_y = screen_size.y / max(rect.size.y, 1.0)
	
	# Use the most restrictive zoom axis and clamp it
	var target_zoom = clamp(min(zoom_x, zoom_y), min_zoom, max_zoom)
	zoom = zoom.lerp(Vector2(target_zoom, target_zoom), 5.0 * delta)
