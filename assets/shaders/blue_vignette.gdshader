shader_type canvas_item;

uniform vec4 vignette_color : source_color = vec4(0.015, 0.065, 0.22, 0.88);
uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float vignette_radius : hint_range(0.1, 1.5) = 0.82;
uniform float vignette_softness : hint_range(0.05, 1.0) = 0.48;

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv);
	float vignette = smoothstep(vignette_radius, vignette_radius - vignette_softness, dist);
	
	vec4 col = vignette_color;
	col.a = (1.0 - vignette) * vignette_color.a * vignette_intensity;
	
	COLOR = col;
}
