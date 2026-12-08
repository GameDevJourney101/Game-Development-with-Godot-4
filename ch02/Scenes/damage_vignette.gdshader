shader_type canvas_item;

uniform vec4 vignette_color : source_color = vec4(0.85, 0.05, 0.05, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float softness : hint_range(0.05, 1.0) = 0.45;

void fragment() {
	// Shift UVs from [0.0, 1.0] to [-0.5, 0.5] so (0, 0) sits at the screen center
	vec2 centered_uv = UV - vec2(0.5);
	
	// Calculate radial distance from center and normalize corners to ~1.0
	float dist = length(centered_uv) * 1.4142;
	
	// Blend transparency smoothly from the clear center to the colored edges
	float vignette = smoothstep(1.0 - softness, 1.0, dist * (1.0 + intensity));
	COLOR = vec4(vignette_color.rgb, vignette * intensity * vignette_color.a);
}