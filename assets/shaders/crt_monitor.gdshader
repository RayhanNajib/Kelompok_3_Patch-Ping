shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float scanline_count : hint_range(50.0, 500.0) = 180.0;
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.22;
uniform float tube_curvature : hint_range(0.0, 0.2) = 0.04;
uniform float crt_flicker_strength : hint_range(0.0, 0.2) = 0.035;
uniform float roll_speed : hint_range(0.0, 10.0) = 1.5;
uniform float roll_intensity : hint_range(0.0, 0.2) = 0.04;
uniform vec4 phosphor_tint : source_color = vec4(0.1, 1.0, 0.4, 0.08);

vec2 curve_uv(vec2 uv) {
	vec2 delta = uv - 0.5;
	float dist = dot(delta, delta);
	return uv + delta * dist * tube_curvature;
}

void fragment() {
	vec2 crt_uv = curve_uv(SCREEN_UV);
	vec4 col = texture(screen_texture, crt_uv);
	
	// Fallback phosphor base if screen texture is transparent or empty
	if (col.a < 0.05 || dot(col.rgb, vec3(1.0)) < 0.01) {
		col = vec4(0.02, 0.07, 0.03, 1.0);
	}
	
	// Scanlines
	float scanline = sin(crt_uv.y * scanline_count * 3.14159) * 0.5 + 0.5;
	col.rgb *= (1.0 - scanline * scanline_intensity);
	
	// Rolling refresh bar
	float roll = sin(crt_uv.y * 6.0 - TIME * roll_speed) * 0.5 + 0.5;
	col.rgb += roll * roll_intensity * vec3(0.2, 0.8, 0.4);
	
	// 60Hz CRT TV flicker
	float f_noise = fract(sin(dot(vec2(TIME, TIME * 0.5), vec2(12.9898, 78.233))) * 43758.5453);
	float tv_flicker = 1.0 - (sin(TIME * 60.0) * 0.015 + f_noise * crt_flicker_strength);
	col.rgb *= tv_flicker;
	
	// Tube vignette
	vec2 local_uv = curve_uv(UV);
	float dx = abs(local_uv.x - 0.5) * 2.0;
	float dy = abs(local_uv.y - 0.5) * 2.0;
	float edge_dist = pow(dx, 4.0) + pow(dy, 4.0);
	float tube_vignette = clamp(1.0 - edge_dist * 0.35, 0.0, 1.0);
	col.rgb *= tube_vignette;
	
	// Phosphor ambient tint
	col.rgb += phosphor_tint.rgb * phosphor_tint.a;
	
	COLOR = col;
}
