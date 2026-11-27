shader_type canvas_item;
render_mode unshaded;
uniform float phase;
uniform float curl;
uniform float breath;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 uv = UV;
	// The contact point stays fixed while the upper ribbon rolls in the air.
	float height = clamp((0.96 - uv.y) / 0.86, 0.0, 1.0);
	uv.y += breath * height;
	uv.x += curl * height * (0.031 * sin(phase + uv.y * 7.0) + 0.014 * sin(phase * 1.8 - uv.y * 13.0));
	uv.y += height * 0.017 * cos(phase - uv.y * 8.0);
	COLOR = texture(TEXTURE, uv) * tint;
}
