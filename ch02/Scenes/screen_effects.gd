extends CanvasLayer
class_name ScreenEffectsController

@export var accessibility_flashes_enabled: bool = true
@export var hitstop_time_scale: float = 0.05

@onready var flash_rect: ColorRect = $FlashRect
@onready var vignette_rect: ColorRect = $VignetteRect

var vignette_material: ShaderMaterial
var flash_tween: Tween
var vignette_tween: Tween
var is_hitstop_active: bool = false

func _ready() -> void:
	vignette_material = vignette_rect.material as ShaderMaterial

func trigger_hitstop(duration: float = 0.08) -> void:
	if is_hitstop_active:
		return
		
	is_hitstop_active = true
	Engine.time_scale = hitstop_time_scale
	
	# Final 'true' sets ignore_time_scale so the timer finishes in real-world time
	await get_tree().create_timer(duration, true, false, true).timeout
	
	Engine.time_scale = 1.0
	is_hitstop_active = false

func trigger_flash(color: Color = Color.WHITE, duration: float = 0.15, max_alpha: float = 0.45) -> void:
	if not accessibility_flashes_enabled:
		return
		
	if flash_tween and flash_tween.is_valid():
		flash_tween.kill()
		
	flash_rect.color = Color(color.r, color.g, color.b, max_alpha)
	flash_tween = create_tween()
	flash_tween.tween_property(flash_rect, "color:a", 0.0, duration) \
		.set_trans(Tween.TRANS_QUAD) \
		.set_ease(Tween.EASE_OUT)

func pulse_vignette(peak_intensity: float = 0.85, duration: float = 0.5) -> void:
	if not vignette_material:
		return
		
	if vignette_tween and vignette_tween.is_valid():
		vignette_tween.kill()
		
	_set_vignette_intensity(peak_intensity)
	vignette_tween = create_tween()
	vignette_tween.tween_method(_set_vignette_intensity, peak_intensity, 0.0, duration) \
		.set_trans(Tween.TRANS_CUBIC) \
		.set_ease(Tween.EASE_OUT)

func _set_vignette_intensity(value: float) -> void:
	if vignette_material:
		vignette_material.set_shader_parameter("intensity", value)
