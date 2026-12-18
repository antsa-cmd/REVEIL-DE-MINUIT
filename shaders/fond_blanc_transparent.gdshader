shader_type canvas_item;

void fragment() {
	vec4 pixel = texture(TEXTURE, UV) * COLOR;
	if (pixel.r > 0.96 && pixel.g > 0.96 && pixel.b > 0.96) {
		discard;
	}
	COLOR = pixel;
}
