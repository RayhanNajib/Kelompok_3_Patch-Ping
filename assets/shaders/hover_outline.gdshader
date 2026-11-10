shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 0.85, 0.2, 0.95);
uniform float outline_width : hint_range(0.0, 4.0) = 1.0;
uniform float hover_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	if (hover_amount > 0.01 && col.a < 0.1) {
		vec2 size = TEXTURE_PIXEL_SIZE * outline_width;
		float a = texture(TEXTURE, UV + vec2(0.0, -size.y)).a +
		          texture(TEXTURE, UV + vec2(0.0, size.y)).a +
		          texture(TEXTURE, UV + vec2(-size.x, 0.0)).a +
		          texture(TEXTURE, UV + vec2(size.x, 0.0)).a;
		if (a > 0.0) {
			float pulse = 0.75 + 0.25 * sin(TIME * 6.0);
			COLOR = vec4(outline_color.rgb, a * hover_amount * pulse);
		} else {
			COLOR = col;
		}
	} else {
		COLOR = col;
	}
}
